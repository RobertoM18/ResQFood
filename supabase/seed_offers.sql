-- Optional demo offers, only after seed products and explicit development opt-in.
do $$
declare
  demo_products uuid[] := array[
    'd0000000-0000-4000-8000-000000000020','d0000000-0000-4000-8000-000000000021',
    'd0000000-0000-4000-8000-000000000040','d0000000-0000-4000-8000-000000000041','d0000000-0000-4000-8000-000000000042','d0000000-0000-4000-8000-000000000043','d0000000-0000-4000-8000-000000000044','d0000000-0000-4000-8000-000000000045','d0000000-0000-4000-8000-000000000046','d0000000-0000-4000-8000-000000000047',
    'd0000000-0000-4000-8000-000000000050','d0000000-0000-4000-8000-000000000051','d0000000-0000-4000-8000-000000000052','d0000000-0000-4000-8000-000000000053','d0000000-0000-4000-8000-000000000054','d0000000-0000-4000-8000-000000000055','d0000000-0000-4000-8000-000000000056','d0000000-0000-4000-8000-000000000057',
    'd0000000-0000-4000-8000-000000000060','d0000000-0000-4000-8000-000000000061','d0000000-0000-4000-8000-000000000062','d0000000-0000-4000-8000-000000000063','d0000000-0000-4000-8000-000000000064','d0000000-0000-4000-8000-000000000065','d0000000-0000-4000-8000-000000000066','d0000000-0000-4000-8000-000000000067'
  ]::uuid[];
  required_count integer := coalesce(array_length(demo_products, 1), 0);
  found_count integer;
begin
 if current_setting('resqfood.allow_demo_seed',true) is distinct from 'development' then
  raise exception 'Demo offers require explicit development opt-in.';
 end if;
 select count(*) into found_count
 from public.products
 where id = any (demo_products)
   and name like '[DEMO]%';
 if found_count <> required_count then
  raise exception 'Load the labeled demo products first (expected %, found %).', required_count, found_count;
 end if;
end $$;

-- Offers: immutable fields enforced by private.validate_offer() are product_id,
-- initial_quantity, pickup_start, pickup_end, consumption_deadline.
-- Existing demo offers may have reservations/history, so on conflict DO NOTHING
-- (no update to any field). Trigger stays active; existing rows preserved.
insert into public.offers(
  id,
  product_id,
  initial_quantity,
  available_quantity,
  offer_price,
  minimum_price,
  pickup_start,
  pickup_end,
  consumption_deadline
)
values
 -- existing demo products
 ('d0000000-0000-4000-8000-000000000030','d0000000-0000-4000-8000-000000000020',8,8,2.00,2.00,now(),now() + interval '2 days',now() + interval '2 days 6 hours'),
 ('d0000000-0000-4000-8000-000000000031','d0000000-0000-4000-8000-000000000021',12,12,3.00,3.00,now(),now() + interval '2 days',now() + interval '2 days 6 hours'),

 -- new bakery
 ('d0000000-0000-4000-8000-000000000040','d0000000-0000-4000-8000-000000000040',12,12,1.70,1.70,now(),now() + interval '1 day 6 hours',now() + interval '1 day 10 hours'),
 ('d0000000-0000-4000-8000-000000000041','d0000000-0000-4000-8000-000000000041',6,6,2.10,2.10,now(),now() + interval '1 day 8 hours',now() + interval '1 day 12 hours'),
 ('d0000000-0000-4000-8000-000000000042','d0000000-0000-4000-8000-000000000042',5,5,1.95,1.95,now(),now() + interval '2 days',now() + interval '2 days 6 hours'),
 ('d0000000-0000-4000-8000-000000000043','d0000000-0000-4000-8000-000000000043',4,4,2.25,2.25,now(),now() + interval '1 day 4 hours',now() + interval '1 day 8 hours'),
 ('d0000000-0000-4000-8000-000000000044','d0000000-0000-4000-8000-000000000044',8,8,1.85,1.85,now(),now() + interval '2 days 2 hours',now() + interval '2 days 8 hours'),
 ('d0000000-0000-4000-8000-000000000045','d0000000-0000-4000-8000-000000000045',9,9,1.65,1.65,now(),now() + interval '1 day 10 hours',now() + interval '1 day 14 hours'),
 ('d0000000-0000-4000-8000-000000000046','d0000000-0000-4000-8000-000000000046',6,6,1.55,1.55,now(),now() + interval '2 days',now() + interval '2 days 5 hours'),
 ('d0000000-0000-4000-8000-000000000047','d0000000-0000-4000-8000-000000000047',7,7,2.40,2.40,now(),now() + interval '1 day 5 hours',now() + interval '1 day 9 hours'),

 -- new fruits
 ('d0000000-0000-4000-8000-000000000050','d0000000-0000-4000-8000-000000000050',10,10,2.10,2.10,now(),now() + interval '1 day 10 hours',now() + interval '1 day 16 hours'),
 ('d0000000-0000-4000-8000-000000000051','d0000000-0000-4000-8000-000000000051',12,12,1.60,1.60,now(),now() + interval '2 days 2 hours',now() + interval '2 days 8 hours'),
 ('d0000000-0000-4000-8000-000000000052','d0000000-0000-4000-8000-000000000052',15,15,1.05,1.05,now(),now() + interval '1 day 12 hours',now() + interval '1 day 18 hours'),
 ('d0000000-0000-4000-8000-000000000053','d0000000-0000-4000-8000-000000000053',8,8,1.90,1.90,now(),now() + interval '2 days',now() + interval '2 days 6 hours'),
 ('d0000000-0000-4000-8000-000000000054','d0000000-0000-4000-8000-000000000054',5,5,2.30,2.30,now(),now() + interval '2 days 4 hours',now() + interval '2 days 10 hours'),
 ('d0000000-0000-4000-8000-000000000055','d0000000-0000-4000-8000-000000000055',14,14,1.40,1.40,now(),now() + interval '2 days 1 hour',now() + interval '2 days 7 hours'),
 ('d0000000-0000-4000-8000-000000000056','d0000000-0000-4000-8000-000000000056',6,6,1.95,1.95,now(),now() + interval '1 day 8 hours',now() + interval '1 day 14 hours'),
 ('d0000000-0000-4000-8000-000000000057','d0000000-0000-4000-8000-000000000057',10,10,2.05,2.05,now(),now() + interval '2 days 3 hours',now() + interval '2 days 9 hours'),

 -- non-food (aseo): pickup window valid; consumption_deadline kept valid for model compatibility
 ('d0000000-0000-4000-8000-000000000060','d0000000-0000-4000-8000-000000000060',10,10,1.75,1.75,now(),now() + interval '30 days',now() + interval '365 days'),
 ('d0000000-0000-4000-8000-000000000061','d0000000-0000-4000-8000-000000000061',8,8,3.90,3.90,now(),now() + interval '30 days',now() + interval '365 days'),
 ('d0000000-0000-4000-8000-000000000062','d0000000-0000-4000-8000-000000000062',12,12,1.45,1.45,now(),now() + interval '30 days',now() + interval '365 days'),
 ('d0000000-0000-4000-8000-000000000063','d0000000-0000-4000-8000-000000000063',9,9,1.60,1.60,now(),now() + interval '30 days',now() + interval '365 days'),
 ('d0000000-0000-4000-8000-000000000064','d0000000-0000-4000-8000-000000000064',15,15,1.20,1.20,now(),now() + interval '45 days',now() + interval '365 days'),
 ('d0000000-0000-4000-8000-000000000065','d0000000-0000-4000-8000-000000000065',7,7,3.25,3.25,now(),now() + interval '45 days',now() + interval '365 days'),
 ('d0000000-0000-4000-8000-000000000066','d0000000-0000-4000-8000-000000000066',11,11,2.05,2.05,now(),now() + interval '45 days',now() + interval '365 days'),
 ('d0000000-0000-4000-8000-000000000067','d0000000-0000-4000-8000-000000000067',10,10,1.80,1.80,now(),now() + interval '45 days',now() + interval '365 days')
on conflict(id) do nothing;

-- If a demo product has no currently visible active offer (e.g. fixed demo offer
-- expired/immutable, or missing), create ONE new demo offer with valid dates.
-- NOT EXISTS guard prevents duplicates when an active visible offer already exists.
insert into public.offers(
  id,
  product_id,
  initial_quantity,
  available_quantity,
  offer_price,
  minimum_price,
  pickup_start,
  pickup_end,
  consumption_deadline
)
select
  ('d0000000-0000-4000-8001-' || substr(v.product_id::text, 25))::uuid,
  v.product_id,
  v.initial_quantity,
  v.initial_quantity,
  v.offer_price,
  v.minimum_price,
  now(),
  now() + v.pickup_interval,
  now() + v.consumption_interval
from (
  values
    ('d0000000-0000-4000-8000-000000000020'::uuid, 8,  2.00::numeric, 2.00::numeric, interval '2 days',          interval '2 days 6 hours'),
    ('d0000000-0000-4000-8000-000000000021'::uuid, 12, 3.00::numeric, 3.00::numeric, interval '2 days',          interval '2 days 6 hours'),
    ('d0000000-0000-4000-8000-000000000040'::uuid, 12, 1.70::numeric, 1.70::numeric, interval '1 day 6 hours',   interval '1 day 10 hours'),
    ('d0000000-0000-4000-8000-000000000041'::uuid, 6,  2.10::numeric, 2.10::numeric, interval '1 day 8 hours',   interval '1 day 12 hours'),
    ('d0000000-0000-4000-8000-000000000042'::uuid, 5,  1.95::numeric, 1.95::numeric, interval '2 days',          interval '2 days 6 hours'),
    ('d0000000-0000-4000-8000-000000000043'::uuid, 4,  2.25::numeric, 2.25::numeric, interval '1 day 4 hours',   interval '1 day 8 hours'),
    ('d0000000-0000-4000-8000-000000000044'::uuid, 8,  1.85::numeric, 1.85::numeric, interval '2 days 2 hours',  interval '2 days 8 hours'),
    ('d0000000-0000-4000-8000-000000000045'::uuid, 9,  1.65::numeric, 1.65::numeric, interval '1 day 10 hours',  interval '1 day 14 hours'),
    ('d0000000-0000-4000-8000-000000000046'::uuid, 6,  1.55::numeric, 1.55::numeric, interval '2 days',          interval '2 days 5 hours'),
    ('d0000000-0000-4000-8000-000000000047'::uuid, 7,  2.40::numeric, 2.40::numeric, interval '1 day 5 hours',   interval '1 day 9 hours'),
    ('d0000000-0000-4000-8000-000000000050'::uuid, 10, 2.10::numeric, 2.10::numeric, interval '1 day 10 hours',  interval '1 day 16 hours'),
    ('d0000000-0000-4000-8000-000000000051'::uuid, 12, 1.60::numeric, 1.60::numeric, interval '2 days 2 hours',  interval '2 days 8 hours'),
    ('d0000000-0000-4000-8000-000000000052'::uuid, 15, 1.05::numeric, 1.05::numeric, interval '1 day 12 hours',  interval '1 day 18 hours'),
    ('d0000000-0000-4000-8000-000000000053'::uuid, 8,  1.90::numeric, 1.90::numeric, interval '2 days',          interval '2 days 6 hours'),
    ('d0000000-0000-4000-8000-000000000054'::uuid, 5,  2.30::numeric, 2.30::numeric, interval '2 days 4 hours',  interval '2 days 10 hours'),
    ('d0000000-0000-4000-8000-000000000055'::uuid, 14, 1.40::numeric, 1.40::numeric, interval '2 days 1 hour',   interval '2 days 7 hours'),
    ('d0000000-0000-4000-8000-000000000056'::uuid, 6,  1.95::numeric, 1.95::numeric, interval '1 day 8 hours',   interval '1 day 14 hours'),
    ('d0000000-0000-4000-8000-000000000057'::uuid, 10, 2.05::numeric, 2.05::numeric, interval '2 days 3 hours',  interval '2 days 9 hours'),
    ('d0000000-0000-4000-8000-000000000060'::uuid, 10, 1.75::numeric, 1.75::numeric, interval '30 days',         interval '365 days'),
    ('d0000000-0000-4000-8000-000000000061'::uuid, 8,  3.90::numeric, 3.90::numeric, interval '30 days',         interval '365 days'),
    ('d0000000-0000-4000-8000-000000000062'::uuid, 12, 1.45::numeric, 1.45::numeric, interval '30 days',         interval '365 days'),
    ('d0000000-0000-4000-8000-000000000063'::uuid, 9,  1.60::numeric, 1.60::numeric, interval '30 days',         interval '365 days'),
    ('d0000000-0000-4000-8000-000000000064'::uuid, 15, 1.20::numeric, 1.20::numeric, interval '45 days',         interval '365 days'),
    ('d0000000-0000-4000-8000-000000000065'::uuid, 7,  3.25::numeric, 3.25::numeric, interval '45 days',         interval '365 days'),
    ('d0000000-0000-4000-8000-000000000066'::uuid, 11, 2.05::numeric, 2.05::numeric, interval '45 days',         interval '365 days'),
    ('d0000000-0000-4000-8000-000000000067'::uuid, 10, 1.80::numeric, 1.80::numeric, interval '45 days',         interval '365 days')
) as v(product_id, initial_quantity, offer_price, minimum_price, pickup_interval, consumption_interval)
where not exists (
  select 1
  from public.offers o
  where o.product_id = v.product_id
    and o.status = 'active'
    and o.available_quantity > 0
    and o.pickup_end > now()
    and o.consumption_deadline > now()
);

-- Re-running this seed is safe: fixed demo IDs use ON CONFLICT DO NOTHING; refresh
-- offers are inserted only when no active visible offer exists.

