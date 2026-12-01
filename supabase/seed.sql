
-- Explicit opt-in required. Never run automatically during app startup.
do $$
begin
 if current_setting('resqfood.allow_demo_seed',true) is distinct from 'development' then
 raise exception 'Seed deshabilitado: SET LOCAL resqfood.allow_demo_seed = development dentro de una transacción de desarrollo.';
 end if;
end $$;
insert into public.categories(id,name,description,icon) values
 ('d0000000-0000-4000-8000-000000000001','[DEMO] Panadería','Datos ficticios de demostración','bakery_dining'),
 ('d0000000-0000-4000-8000-000000000002','[DEMO] Frutas','Datos ficticios de demostración','nutrition')
on conflict(id) do nothing;
insert into public.establishments(id,name,description,address,status) values
 ('d0000000-0000-4000-8000-000000000010','[DEMO] Panadería Amanecer','Establecimiento ficticio, no comercial','Dirección ficticia','approved'),
 ('d0000000-0000-4000-8000-000000000011','[DEMO] Frutería del Barrio','Establecimiento ficticio, no comercial','Dirección ficticia','approved')
on conflict(id) do nothing;
insert into public.products(id,establishment_id,category_id,name,description,original_price,allergens,storage_conditions) values
 ('d0000000-0000-4000-8000-000000000020','d0000000-0000-4000-8000-000000000010','d0000000-0000-4000-8000-000000000001','[DEMO] Pan integral','Ejemplo sin venta real',4.00,'Gluten; puede contener sésamo','Mantener en un lugar seco'),
 ('d0000000-0000-4000-8000-000000000021','d0000000-0000-4000-8000-000000000011','d0000000-0000-4000-8000-000000000002','[DEMO] Fruta de temporada','Ejemplo sin venta real',5.00,'Sin alérgenos declarados','Refrigerar y lavar antes de consumir')
on conflict(id) do nothing;
-- No auth accounts, roles, memberships, live offers or reservations in demo seed.
