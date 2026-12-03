-- Optional demo offers, only after seed.sql and explicit development opt-in.
-- Run both scripts inside one transaction. No automatic renewal or stock reset.
do $$
begin
 if current_setting('resqfood.allow_demo_seed',true) is distinct from 'development' then
  raise exception 'Demo offers require explicit development opt-in.';
 end if;
 if (select count(*) from public.products where id in
 ('d0000000-0000-4000-8000-000000000020','d0000000-0000-4000-8000-000000000021')
 and name like '[DEMO]%') <> 2 then
  raise exception 'Load the two labeled demo products first.';
 end if;
end $$;
-- Fictional seven-day window for UI review, not real food availability.
insert into public.offers(id,product_id,initial_quantity,available_quantity,
 offer_price,minimum_price,pickup_start,pickup_end,consumption_deadline)
values
 ('d0000000-0000-4000-8000-000000000030','d0000000-0000-4000-8000-000000000020',8,8,2.00,2.00,now(),now()+interval '7 days',now()+interval '7 days'),
 ('d0000000-0000-4000-8000-000000000031','d0000000-0000-4000-8000-000000000021',12,12,3.00,3.00,now(),now()+interval '7 days',now()+interval '7 days')
on conflict(id) do nothing;
