
"""Reproduce migrations and test concurrency in an isolated PostgreSQL cluster.
Requires PostgreSQL 17 binaries. Does not use the app's data or remote database.
The auth/storage bootstrap is a minimal QA substitute, not the Supabase services.
"""
import argparse
import json
import os
from pathlib import Path
import socket
import subprocess
import tempfile
import time
import uuid

ROOT = Path(__file__).resolve().parents[1]
parser = argparse.ArgumentParser()
parser.add_argument("--pg-bin", default=r"C:\Program Files\PostgreSQL\bin")
args = parser.parse_args()
bin_dir = Path(args.pg_bin)
flags = subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0
work = Path(tempfile.mkdtemp(prefix="resqfood-db-qa-"))
data = work / "data"
with socket.socket() as s:
    s.bind(("127.0.0.1", 0))
    port = s.getsockname()[1]
base = [str(bin_dir / "psql"), "-X", "-v", "ON_ERROR_STOP=1", "-h", "127.0.0.1",
        "-p", str(port), "-U", "postgres", "-d", "postgres", "-A", "-t"]

def run(command, **kw):
    result = subprocess.run(command, text=True, encoding="utf-8", errors="replace",
                            capture_output=True, creationflags=flags, **kw)
    if result.returncode:
        raise RuntimeError(result.stderr or result.stdout)
    return result.stdout.strip()

def sql(query):
    # psql -c can transcode Unicode argv through the Windows ANSI code page.
    query_file = work / (str(uuid.uuid4()) + ".sql")
    query_file.write_text(query, encoding="utf-8")
    return run(base + ["-f", str(query_file)])

def file(path):
    return run(base + ["-f", str(path)])

started = False
try:
    run([str(bin_dir / "initdb"), "-D", str(data), "-U", "postgres", "--auth=trust", "--no-locale", "--encoding=UTF8"])
    # Windows background servers can retain inherited PIPE handles.
    with (work / "pg_ctl.log").open("w") as log:
        subprocess.run([str(bin_dir / "pg_ctl"), "-D", str(data), "-l", str(work / "postgres.log"),
            "-o", f"-h 127.0.0.1 -p {port}", "-w", "start"],
            stdout=log, stderr=subprocess.STDOUT, check=True, creationflags=flags)
    started = True
    file(ROOT / "supabase/tests/standalone_bootstrap.sql")
    for migration in sorted((ROOT / "supabase/migrations").glob("*.sql")):
        file(migration)
    print("REPLAY: all versioned migrations applied to empty PostgreSQL.")
    print("SECURITY:", file(ROOT / "supabase/tests/mvp_security_test.sql"))
    print("CATALOG:", file(ROOT / "supabase/tests/catalog_visibility_test.sql"))
    print("RESERVATIONS:", file(ROOT / "supabase/tests/reservation_flow_test.sql"))
    # Seed refuses implicit loading, and is repeatable only with explicit opt-in.
    try:
        file(ROOT / "supabase/seed.sql")
        raise AssertionError("Seed ran without opt-in")
    except RuntimeError as error:
        assert "Seed deshabilitado" in str(error)
    seed = (ROOT / "supabase/seed.sql").read_text(encoding="utf-8-sig")
    sql("begin; set local resqfood.allow_demo_seed='development';" + seed + seed + "commit;")
    assert sql("select count(*) from public.products where name like '[DEMO]%'") == "2"
    print("SEED: opt-in enforced; repeated load retains exactly two demo products.")

    users = [str(uuid.uuid4()) for _ in range(2)]
    biz, cat, prod = [str(uuid.uuid4()) for _ in range(3)]
    sql(f"""insert into auth.users(id,email,raw_user_meta_data) values
      ('{users[0]}','qa-a@example.invalid','{{}}'),('{users[1]}','qa-b@example.invalid','{{}}');
      insert into public.establishments(id,name,address,status) values('{biz}','QA','QA','approved');
      insert into public.categories(id,name) values('{cat}','QA');
      insert into public.products(id,establishment_id,category_id,name,original_price,allergens,storage_conditions)
      values('{prod}','{biz}','{cat}','QA',10,'QA','QA');""")

    def race(same_request):
        offer, request, secret = [str(uuid.uuid4()) for _ in range(3)]
        sql(f"""insert into public.offers(id,product_id,initial_quantity,available_quantity,offer_price,minimum_price,pickup_start,pickup_end,consumption_deadline)
          values('{offer}','{prod}',1,1,5,2,now()+interval '1 hour',now()+interval '2 hours',now()+interval '3 hours');""")
        procs = []
        for i in range(2):
            uid = users[0] if same_request else users[i]
            req = request if same_request else str(uuid.uuid4())
            token = secret if same_request else str(uuid.uuid4())
            lock = ""
            if i == 0:
                # Preserve the production lock order: idempotency before stock.
                target_lock = (f"select pg_advisory_xact_lock(hashtextextended('{uid}'||'{req}',0));"
                               if same_request else f"select id from public.offers where id='{offer}' for update;")
                lock = target_lock + " select pg_sleep(2);"
            query = f"""begin; {lock} set local request.jwt.claim.sub='{uid}'; set local role authenticated;
              select public.reserve_offer('{offer}',1,5,'{req}','{token}',true); commit;"""
            env = dict(os.environ, PGAPPNAME=f"resqfood_qa_race_{i}")
            procs.append(subprocess.Popen(base + ["-c", query], text=True, encoding="utf-8",
                         stdout=subprocess.PIPE, stderr=subprocess.PIPE, env=env, creationflags=flags))
            if i == 0:
                time.sleep(0.3)
        observed_lock = False
        for _ in range(6):
            if sql("select count(*) from pg_stat_activity where application_name like 'resqfood_qa_race_%' and wait_event_type='Lock'") != "0":
                observed_lock = True
                break
            time.sleep(0.15)
        results = [p.communicate(timeout=30) for p in procs]
        assert observed_lock, "Did not observe lock contention; concurrency not proven"
        codes = [p.returncode for p in procs]
        if same_request:
            assert codes == [0, 0], results
        else:
            assert sorted(codes) == [0, 1], results
            assert any("Oferta no disponible" in err for out, err in results)
        assert sql(f"select available_quantity from public.offers where id='{offer}'") == "0"
        assert sql(f"select count(*) from public.reservation_items where offer_id='{offer}'") == "1"
        print("CONCURRENCY:", "same request returns one reservation" if same_request else "last unit sold exactly once",
              "(database lock contention observed)")
    race(False)
    race(True)
    print("PASS: replay, 46 security assertions, seed guards and two concurrent scenarios.")
finally:
    if started:
        run([str(bin_dir / "pg_ctl"), "-D", str(data), "-m", "fast", "-w", "stop"])
    print("QA cluster stopped; disposable diagnostics:", work)
