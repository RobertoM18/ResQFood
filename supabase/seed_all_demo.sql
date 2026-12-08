-- ResQFood demo seed (desarrollo). Ejecutar completo en SQL Editor.
-- Conserva validación y evita duplicados/conflictos con ofertas inmutables.
BEGIN;
SET LOCAL resqfood.allow_demo_seed = 'development';

-- Explicit opt-in required. Never run automatically during app startup.
do $$
begin
 if current_setting('resqfood.allow_demo_seed',true) is distinct from 'development' then
 raise exception 'Seed deshabilitado: SET LOCAL resqfood.allow_demo_seed = development dentro de una transacción de desarrollo.';
 end if;
end $$;

insert into public.categories(id,name,description,icon) values
 ('d0000000-0000-4000-8000-000000000001','[DEMO] Panadería','Datos ficticios de demostración','bakery_dining'),
 ('d0000000-0000-4000-8000-000000000002','[DEMO] Frutas','Datos ficticios de demostración','nutrition'),
 ('d0000000-0000-4000-8000-000000000003','[DEMO] Productos de aseo','Datos ficticios de demostración','cleaning_services')
on conflict(id) do update set
 name = excluded.name,
 description = excluded.description,
 icon = excluded.icon;

insert into public.establishments(id,name,description,address,status,image_url) values
 ('d0000000-0000-4000-8000-000000000010','[DEMO] Panadería Amanecer','Establecimiento ficticio, no comercial','Dirección ficticia','approved','https://images.unsplash.com/photo-1517433670267-08bbd4be890f?auto=format&fit=crop&w=1200&q=80'),
 ('d0000000-0000-4000-8000-000000000011','[DEMO] Frutería del Barrio','Establecimiento ficticio, no comercial','Dirección ficticia','approved','https://images.unsplash.com/photo-1488459716781-31db52582fe9?auto=format&fit=crop&w=1200&q=80'),
 ('d0000000-0000-4000-8000-000000000012','[DEMO] Aseo y Hogar','Establecimiento ficticio, no comercial','Dirección ficticia','approved','https://images.unsplash.com/photo-1583947215259-38e31be8751f?auto=format&fit=crop&w=1200&q=80')
on conflict(id) do update set
 name = excluded.name,
 description = excluded.description,
 address = excluded.address,
 status = excluded.status,
 image_url = excluded.image_url;

-- Fix existing demo records (IDs already present in dev) so images are correct.
update public.products
set image_url = 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?auto=format&fit=crop&w=800&q=80'
where id = 'cb7bc610-116d-4074-9f7e-3d93b7def512';
update public.products
set image_url = 'https://images.pexels.com/photos/166021/pexels-photo-166021.jpeg?auto=compress&cs=tinysrgb&w=800'
where id = 'd0000000-0000-4000-8000-000000000020';
update public.products
set image_url = 'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?auto=format&fit=crop&w=800&q=80'
where id = 'd0000000-0000-4000-8000-000000000021';

insert into public.products(id,establishment_id,category_id,name,description,original_price,image_url,allergens,storage_conditions) values
 -- Panadería (2 existentes en DB + 8 adicionales = 10)
 ('d0000000-0000-4000-8000-000000000020','d0000000-0000-4000-8000-000000000010','d0000000-0000-4000-8000-000000000001','[DEMO] Pan integral','Pan integral tajado, 500 g. Ejemplo sin venta real.',4.00,'https://images.pexels.com/photos/166021/pexels-photo-166021.jpeg?auto=compress&cs=tinysrgb&w=800','Gluten; puede contener sésamo','Mantener en un lugar seco'),
 ('d0000000-0000-4000-8000-000000000040','d0000000-0000-4000-8000-000000000010','d0000000-0000-4000-8000-000000000001','[DEMO] Pan de yuca','Pan de yuca suave y tibio, paquete de 6 unidades.',3.40,'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=800&q=80','Lácteos; huevo','Mantener en lugar fresco y consumir pronto'),
 ('d0000000-0000-4000-8000-000000000041','d0000000-0000-4000-8000-000000000010','d0000000-0000-4000-8000-000000000001','[DEMO] Pan brioche','Brioche esponjoso con mantequilla, 400 g.',4.20,'https://images.unsplash.com/photo-1597079910443-60c43fc4f729?auto=format&fit=crop&w=800&q=80','Gluten; lácteos; huevo','Mantener en lugar fresco y seco'),
 ('d0000000-0000-4000-8000-000000000042','d0000000-0000-4000-8000-000000000010','d0000000-0000-4000-8000-000000000001','[DEMO] Pan campesino','Pan campesino de corteza dorada, 600 g.',3.90,'https://images.unsplash.com/photo-1549931319-a545dcf3bc73?auto=format&fit=crop&w=800&q=80','Gluten','Mantener en un lugar seco'),
 ('d0000000-0000-4000-8000-000000000043','d0000000-0000-4000-8000-000000000010','d0000000-0000-4000-8000-000000000001','[DEMO] Focaccia','Focaccia con hierbas y aceite de oliva, 1 pieza.',4.50,'https://images.unsplash.com/photo-1600628421055-4d30de868b8f?auto=format&fit=crop&w=800&q=80','Gluten','Mantener en lugar fresco y consumir pronto'),
 ('d0000000-0000-4000-8000-000000000044','d0000000-0000-4000-8000-000000000010','d0000000-0000-4000-8000-000000000001','[DEMO] Bagel','Bagels artesanales, paquete de 4 unidades.',3.70,'https://images.unsplash.com/photo-1585445490387-f47934b73b54?auto=format&fit=crop&w=800&q=80','Gluten; puede contener sésamo','Mantener en un lugar seco'),
 ('d0000000-0000-4000-8000-000000000045','d0000000-0000-4000-8000-000000000010','d0000000-0000-4000-8000-000000000001','[DEMO] Pan de chocolate','Pan relleno de chocolate, 3 unidades.',3.30,'https://images.unsplash.com/photo-1608198093002-ad4e005484ec?auto=format&fit=crop&w=800&q=80','Gluten; lácteos; puede contener soya','Mantener en lugar fresco y seco'),
 ('d0000000-0000-4000-8000-000000000046','d0000000-0000-4000-8000-000000000010','d0000000-0000-4000-8000-000000000001','[DEMO] Pan de maíz','Pan de maíz suave, molde de 450 g.',3.10,'https://images.unsplash.com/photo-1556471013-0001958d2f12?auto=format&fit=crop&w=800&q=80','Gluten; lácteos; huevo','Mantener en un lugar seco'),
 ('d0000000-0000-4000-8000-000000000047','d0000000-0000-4000-8000-000000000010','d0000000-0000-4000-8000-000000000001','[DEMO] Rollo de canela','Rollos de canela glaseados, bandeja de 4 unidades.',4.80,'https://images.unsplash.com/photo-1509365465985-25d11c17e812?auto=format&fit=crop&w=800&q=80','Gluten; lácteos; huevo','Mantener en lugar fresco y consumir pronto'),

 -- Frutas (2 existentes en DB + 8 adicionales = 10)
 ('d0000000-0000-4000-8000-000000000021','d0000000-0000-4000-8000-000000000011','d0000000-0000-4000-8000-000000000002','[DEMO] Fruta de temporada','Mix de fruta de temporada, bandeja de 1 kg. Ejemplo sin venta real.',5.00,'https://images.unsplash.com/photo-1619566636858-adf3ef46400b?auto=format&fit=crop&w=800&q=80','Sin alérgenos declarados','Refrigerar y lavar antes de consumir'),
 ('d0000000-0000-4000-8000-000000000050','d0000000-0000-4000-8000-000000000011','d0000000-0000-4000-8000-000000000002','[DEMO] Uvas rojas','Uvas rojas sin semilla, bandeja de 500 g.',4.20,'https://images.unsplash.com/photo-1537640538966-79f369143f8f?auto=format&fit=crop&w=800&q=80','Sin alérgenos declarados','Refrigerar y lavar antes de consumir'),
 ('d0000000-0000-4000-8000-000000000051','d0000000-0000-4000-8000-000000000011','d0000000-0000-4000-8000-000000000002','[DEMO] Manzana verde','Manzana verde fresca, bolsa de 1 kg.',3.20,'https://images.unsplash.com/photo-1567306226416-28f0efdc88ce?auto=format&fit=crop&w=800&q=80','Sin alérgenos declarados','Mantener refrigeradas o en lugar fresco'),
 ('d0000000-0000-4000-8000-000000000052','d0000000-0000-4000-8000-000000000011','d0000000-0000-4000-8000-000000000002','[DEMO] Banana','Bananas maduras, racimo de 6 unidades.',2.10,'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&fit=crop&w=800&q=80','Sin alérgenos declarados','Conservar a temperatura ambiente'),
 ('d0000000-0000-4000-8000-000000000053','d0000000-0000-4000-8000-000000000011','d0000000-0000-4000-8000-000000000002','[DEMO] Mango','Mango dulce y jugoso, 2 unidades.',3.80,'https://images.unsplash.com/photo-1553279768-865429fa0078?auto=format&fit=crop&w=800&q=80','Sin alérgenos declarados','Conservar en lugar fresco; refrigerar al madurar'),
 ('d0000000-0000-4000-8000-000000000054','d0000000-0000-4000-8000-000000000011','d0000000-0000-4000-8000-000000000002','[DEMO] Piña','Piña fresca entera, 1 unidad (aprox. 1,5 kg).',4.60,'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?auto=format&fit=crop&w=800&q=80','Sin alérgenos declarados','Conservar en lugar fresco; refrigerar una vez cortada'),
 ('d0000000-0000-4000-8000-000000000055','d0000000-0000-4000-8000-000000000011','d0000000-0000-4000-8000-000000000002','[DEMO] Mandarina','Mandarinas fáciles de pelar, bolsa de 1 kg.',2.80,'https://images.unsplash.com/photo-1611080626919-7cf5a9dbab5b?auto=format&fit=crop&w=800&q=80','Sin alérgenos declarados','Conservar en lugar fresco o refrigerar'),
 ('d0000000-0000-4000-8000-000000000056','d0000000-0000-4000-8000-000000000011','d0000000-0000-4000-8000-000000000002','[DEMO] Papaya','Papaya madura, 1 unidad (aprox. 1 kg).',3.90,'https://images.unsplash.com/photo-1517282009859-f000ec3b26fe?auto=format&fit=crop&w=800&q=80','Sin alérgenos declarados','Refrigerar y consumir pronto una vez madura'),
 ('d0000000-0000-4000-8000-000000000057','d0000000-0000-4000-8000-000000000011','d0000000-0000-4000-8000-000000000002','[DEMO] Kiwi','Kiwis frescos, paquete de 6 unidades.',4.10,'https://images.unsplash.com/photo-1585059895524-72359e06133a?auto=format&fit=crop&w=800&q=80','Sin alérgenos declarados','Refrigerar para conservar su frescura'),

 -- Productos de aseo (8 nuevos)
 ('d0000000-0000-4000-8000-000000000060','d0000000-0000-4000-8000-000000000012','d0000000-0000-4000-8000-000000000003','[DEMO] Jabón de manos','Jabón líquido para manos, presentación 500 ml.',3.50,'https://images.pexels.com/photos/5864264/pexels-photo-5864264.jpeg?auto=compress&cs=tinysrgb&w=800','No comestible; evitar contacto con ojos','Mantener en lugar fresco y seco; cerrar después de usar'),
 ('d0000000-0000-4000-8000-000000000061','d0000000-0000-4000-8000-000000000012','d0000000-0000-4000-8000-000000000003','[DEMO] Detergente para ropa','Detergente líquido para ropa, botella de 2 L.',7.80,'https://images.pexels.com/photos/5591581/pexels-photo-5591581.jpeg?auto=compress&cs=tinysrgb&w=800','No comestible; puede causar irritación','Mantener en lugar seco, lejos de niños y mascotas'),
 ('d0000000-0000-4000-8000-000000000062','d0000000-0000-4000-8000-000000000012','d0000000-0000-4000-8000-000000000003','[DEMO] Lavavajillas líquido','Lavavajillas líquido desengrasante, 750 ml.',2.90,'https://images.pexels.com/photos/4239013/pexels-photo-4239013.jpeg?auto=compress&cs=tinysrgb&w=800','No comestible; evitar contacto con ojos','Mantener en lugar fresco y seco'),
 ('d0000000-0000-4000-8000-000000000063','d0000000-0000-4000-8000-000000000012','d0000000-0000-4000-8000-000000000003','[DEMO] Limpiador multiusos','Limpiador multiusos para superficies, 900 ml.',3.20,'https://images.pexels.com/photos/4239113/pexels-photo-4239113.jpeg?auto=compress&cs=tinysrgb&w=800','No comestible; usar en áreas ventiladas','Mantener en lugar fresco, lejos del sol'),
 ('d0000000-0000-4000-8000-000000000064','d0000000-0000-4000-8000-000000000012','d0000000-0000-4000-8000-000000000003','[DEMO] Esponjas de cocina','Esponjas de cocina multiuso, paquete de 6 unidades.',2.40,'https://images.pexels.com/photos/4239146/pexels-photo-4239146.jpeg?auto=compress&cs=tinysrgb&w=800','No comestible','Guardar en lugar seco'),
 ('d0000000-0000-4000-8000-000000000065','d0000000-0000-4000-8000-000000000012','d0000000-0000-4000-8000-000000000003','[DEMO] Papel higiénico','Papel higiénico suave, paquete de 12 rollos.',6.50,'https://images.unsplash.com/photo-1584556812952-905ffd0c611a?auto=format&fit=crop&w=800&q=80','No comestible','Guardar en lugar seco, protegido de la humedad'),
 ('d0000000-0000-4000-8000-000000000066','d0000000-0000-4000-8000-000000000012','d0000000-0000-4000-8000-000000000003','[DEMO] Bolsas de basura','Bolsas de basura resistentes, paquete de 30 unidades.',4.10,'https://images.pexels.com/photos/6591427/pexels-photo-6591427.jpeg?auto=compress&cs=tinysrgb&w=800','No comestible; mantener fuera del alcance de niños','Guardar en lugar seco'),
 ('d0000000-0000-4000-8000-000000000067','d0000000-0000-4000-8000-000000000012','d0000000-0000-4000-8000-000000000003','[DEMO] Paños de microfibra','Paños de microfibra reutilizables, paquete de 5 unidades.',3.60,'https://images.pexels.com/photos/4239091/pexels-photo-4239091.jpeg?auto=compress&cs=tinysrgb&w=800','No comestible','Guardar en lugar seco; lavar antes del primer uso')
on conflict(id) do update set
 establishment_id = excluded.establishment_id,
 category_id = excluded.category_id,
 name = excluded.name,
 description = excluded.description,
 original_price = excluded.original_price,
 image_url = excluded.image_url,
 allergens = excluded.allergens,
 storage_conditions = excluded.storage_conditions;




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



COMMIT;
