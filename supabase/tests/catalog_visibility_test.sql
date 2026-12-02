-- Development only, as database owner. Fixtures never persist.
begin;
do $$
declare
 business uuid := gen_random_uuid(); category uuid := gen_random_uuid();
 product uuid := gen_random_uuid(); offer uuid := gen_random_uuid();
 scenario integer; visible integer;
begin
 insert into public.establishments(id,name,address,status) values(business,'QA catalog','QA address','approved');
 insert into public.categories(id,name) values(category,'QA catalog ' || category);
 insert into public.products(id,establishment_id,category_id,name,original_price,allergens,storage_conditions)
 values(product,business,category,'QA product',10,'Contains wheat','Keep dry');
 insert into public.offers(id,product_id,initial_quantity,available_quantity,offer_price,minimum_price,pickup_start,pickup_end,consumption_deadline)
 values(offer,product,2,2,5,4,now()+interval '1 hour',now()+interval '2 hours',now()+interval '3 hours');
 for scenario in 0..6 loop
  update public.establishments set status='approved' where id=business;
  update public.categories set status='active' where id=category;
  update public.products set status='active' where id=product;
  update public.offers set status='active',available_quantity=2,pickup_start=now()+interval '1 hour',pickup_end=now()+interval '2 hours',consumption_deadline=now()+interval '3 hours' where id=offer;
  case scenario
   when 1 then update public.offers set available_quantity=0 where id=offer;
   when 2 then update public.offers set status='inactive' where id=offer;
   when 3 then update public.products set status='inactive' where id=product;
   when 4 then update public.categories set status='inactive' where id=category;
   when 5 then update public.establishments set status='suspended' where id=business;
   when 6 then
    offer := gen_random_uuid();
    insert into public.offers(id,product_id,initial_quantity,available_quantity,offer_price,minimum_price,pickup_start,pickup_end,consumption_deadline)
    values(offer,product,2,2,5,4,now()-interval '3 hours',now()-interval '2 hours',now()-interval '1 hour');
   else null;
  end case;
  execute 'set local role anon';
  select count(*) into visible from public.offers where id=offer;
  if visible <> (case when scenario=0 then 1 else 0 end) then
   raise exception 'Catalog visibility failed for scenario %',scenario;
  end if;
  execute 'reset role';
 end loop;
end $$;
select 'PASS: 7 catalog RLS availability scenarios; fixtures rolled back' as result;
rollback;
