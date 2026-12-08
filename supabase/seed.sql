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


