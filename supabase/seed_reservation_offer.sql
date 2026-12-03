-- Optional development fixture for reviewing pre-pickup cancellation.
-- Execute only with the explicit demo opt-in, after seed.sql.
do $$
begin
 if current_setting('resqfood.allow_demo_seed',true) is distinct from 'development' then
  raise exception 'Reservation demo requires development opt-in.';
 end if;
 if not exists(select 1 from public.products where id='d0000000-0000-4000-8000-000000000020' and name like '[DEMO]%') then
  raise exception 'Labeled demo product missing.';
 end if;
end $$;
insert into public.offers(id,product_id,initial_quantity,available_quantity,offer_price,minimum_price,pickup_start,pickup_end,consumption_deadline)
values('d0000000-0000-4000-8000-000000000032','d0000000-0000-4000-8000-000000000020',4,4,2,2,
 now()+interval '1 day',now()+interval '2 days',now()+interval '2 days')
on conflict(id) do nothing;
