-- Development demo only. Explicit opt-in; never renews dates or stock.
begin;
do $$ begin
 if current_setting('resqfood.allow_demo_seed',true) is distinct from 'development' then
  raise exception 'Enable resqfood.allow_demo_seed=development explicitly';
 end if;
end $$;
insert into public.offers(id,product_id,initial_quantity,available_quantity,offer_price,minimum_price,pickup_start,pickup_end,consumption_deadline)
values ('d0000000-0000-4000-8000-000000000034','d0000000-0000-4000-8000-000000000020',10,10,2,1,
 '2026-12-08T15:16:01.965408Z','2026-12-09T15:16:01.965408Z','2026-12-10T15:16:01.965408Z')
on conflict(id) do nothing;
commit;
