-- ResQFood MVP. Development schema; no business seed in this migration.
create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated, anon;
create extension if not exists pgcrypto with schema extensions;

create table public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '' check (length(full_name) <= 120),
 phone text check (length(phone) <= 30),
 avatar_url text check (avatar_url is null or avatar_url ~ '^https://'),
 status text not null default 'active' check (status in ('active','suspended')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table public.user_roles (
 user_id uuid not null references public.profiles(id) on delete cascade,
 role text not null check (role in ('consumer','admin')),
 created_at timestamptz not null default now(), primary key(user_id,role)
);
create table public.establishments (
 id uuid primary key default gen_random_uuid(),
 name text not null check (length(trim(name)) between 1 and 160),
 description text not null default '', address text not null,
 latitude numeric(10,7) check (latitude between -90 and 90),
 longitude numeric(10,7) check (longitude between -180 and 180),
 phone text, image_url text check (image_url is null or image_url ~ '^https://'),
 status text not null default 'pending' check(status in ('pending','approved','suspended')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check ((latitude is null) = (longitude is null))
);
create table public.establishment_members (
 establishment_id uuid not null references public.establishments(id) on delete restrict,
 user_id uuid not null references public.profiles(id) on delete cascade,
 membership_role text not null check(membership_role in ('owner','manager','staff')),
 created_at timestamptz not null default now(), primary key(establishment_id,user_id)
);
create index establishment_members_user_idx on public.establishment_members(user_id);
create table public.categories (
 id uuid primary key default gen_random_uuid(),
 name text not null unique check(length(trim(name)) between 1 and 80),
 description text not null default '', icon text,
 status text not null default 'active' check(status in ('active','inactive'))
);
create table public.products (
 id uuid primary key default gen_random_uuid(),
 establishment_id uuid not null references public.establishments(id) on delete restrict,
 category_id uuid not null references public.categories(id) on delete restrict,
 name text not null check(length(trim(name)) between 1 and 160),
 description text not null default '',
 original_price numeric(12,2) not null check(original_price > 0),
 image_url text check(image_url is null or image_url ~ '^https://'),
 allergens text not null check(length(trim(allergens)) > 0),
 storage_conditions text not null check(length(trim(storage_conditions)) > 0),
 status text not null default 'active' check(status in ('active','inactive')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index products_establishment_idx on public.products(establishment_id);
create index products_category_idx on public.products(category_id);
create table public.offers (
 id uuid primary key default gen_random_uuid(),
 product_id uuid not null references public.products(id) on delete restrict,
 initial_quantity integer not null check(initial_quantity > 0),
 available_quantity integer not null check(available_quantity >= 0 and available_quantity <= initial_quantity),
 offer_price numeric(12,2) not null check(offer_price > 0),
 minimum_price numeric(12,2) not null check(minimum_price > 0 and minimum_price <= offer_price),
 pickup_start timestamptz not null, pickup_end timestamptz not null,
 consumption_deadline timestamptz not null,
 dynamic_discount_enabled boolean not null default false check(not dynamic_discount_enabled),
 status text not null default 'active' check(status in ('active','inactive')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check(pickup_start < pickup_end and pickup_end <= consumption_deadline)
);
create index offers_product_idx on public.offers(product_id);
create index offers_active_pickup_idx on public.offers(pickup_end) where status='active';
create table public.reservations (
 id uuid primary key default gen_random_uuid(),
 user_id uuid not null references public.profiles(id) on delete restrict,
 establishment_id uuid not null references public.establishments(id) on delete restrict,
 total numeric(12,2) not null check(total > 0),
 status text not null default 'confirmed' check(status in ('confirmed','cancelled','delivered')),
 created_at timestamptz not null default now(),
 pickup_start timestamptz not null, pickup_end timestamptz not null,
 delivered_at timestamptz, cancelled_at timestamptz,
 idempotency_key uuid not null, request_fingerprint text not null,
 unique(user_id,idempotency_key),
 check(pickup_start < pickup_end),
 check(
   (status='confirmed' and delivered_at is null and cancelled_at is null) or
   (status='cancelled' and cancelled_at is not null and delivered_at is null) or
   (status='delivered' and delivered_at is not null and cancelled_at is null)
 )
);
create index reservations_user_created_idx on public.reservations(user_id,created_at desc);
create index reservations_establishment_status_idx on public.reservations(establishment_id,status);
create table public.reservation_items (
 id uuid primary key default gen_random_uuid(),
 reservation_id uuid not null references public.reservations(id) on delete restrict,
 offer_id uuid not null references public.offers(id) on delete restrict,
 quantity integer not null check(quantity > 0),
 original_unit_price numeric(12,2) not null check(original_unit_price > 0),
 unit_price numeric(12,2) not null check(unit_price > 0 and unit_price <= original_unit_price),
 subtotal numeric(12,2) generated always as (quantity * unit_price) stored,
 allergens_snapshot text not null, storage_conditions_snapshot text not null,
 unique(reservation_id,offer_id)
);
create index reservation_items_offer_idx on public.reservation_items(offer_id);
create table public.pickup_codes (
 id uuid primary key default gen_random_uuid(),
 reservation_id uuid not null unique references public.reservations(id) on delete restrict,
 code_hash text not null unique,
 validated_by uuid references public.profiles(id) on delete restrict,
 expires_at timestamptz not null, used_at timestamptz,
 created_at timestamptz not null default now(),
 check((used_at is null) = (validated_by is null))
);
create index pickup_codes_validator_idx on public.pickup_codes(validated_by);

create function private.active_user() returns boolean
language sql stable security definer set search_path = '' as $$
 select exists(select 1 from public.profiles where id=(select auth.uid()) and status='active')
$$;
create function private.is_admin() returns boolean
language sql stable security definer set search_path = '' as $$
 select private.active_user() and exists(select 1 from public.user_roles where user_id=(select auth.uid()) and role='admin')
$$;
create function private.is_member(p_establishment uuid) returns boolean
language sql stable security definer set search_path = '' as $$
 select private.active_user() and exists(select 1 from public.establishment_members where establishment_id=p_establishment and user_id=(select auth.uid()))
$$;
create function private.can_manage(p_establishment uuid) returns boolean
language sql stable security definer set search_path = '' as $$
 select private.active_user() and exists(select 1 from public.establishment_members where establishment_id=p_establishment and user_id=(select auth.uid()) and membership_role in ('owner','manager'))
$$;
create function private.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin new.updated_at := now(); return new; end $$;

create function private.handle_new_user() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
 insert into public.profiles(id,full_name) values(new.id,left(coalesce(new.raw_user_meta_data->>'full_name',''),120));
 insert into public.user_roles(user_id,role) values(new.id,'consumer');
 return new;
end $$;
create trigger on_auth_user_created after insert on auth.users
for each row execute function private.handle_new_user();
-- Backfill existing accounts safely, never trusting role/status from metadata.
insert into public.profiles(id,full_name)
select id,left(coalesce(raw_user_meta_data->>'full_name',''),120) from auth.users
on conflict(id) do nothing;
insert into public.user_roles(user_id,role) select id,'consumer' from public.profiles on conflict do nothing;

do $$ declare t text;
begin
 foreach t in array array['profiles','establishments','products','offers'] loop
 execute format('create trigger touch_updated_at before update on public.%I for each row execute function private.touch_updated_at()',t);
 end loop;
 foreach t in array array['profiles','user_roles','establishments','establishment_members','categories','products','offers','reservations','reservation_items','pickup_codes'] loop
 execute format('alter table public.%I enable row level security',t);
 execute format('revoke all on public.%I from anon, authenticated',t);
 end loop;
end $$;

grant select on public.establishments, public.categories, public.products, public.offers to anon, authenticated;
grant select on public.profiles,public.user_roles,public.establishment_members,public.reservations,public.reservation_items to authenticated;
grant update(full_name,phone,avatar_url) on public.profiles to authenticated;
grant update(name,description,address,latitude,longitude,phone,image_url) on public.establishments to authenticated;
grant insert(establishment_id,category_id,name,description,original_price,image_url,allergens,storage_conditions,status),
 update(category_id,name,description,original_price,image_url,allergens,storage_conditions,status) on public.products to authenticated;
-- No client writes on roles, memberships, categories, inventory, reservations or codes.
create policy profiles_read on public.profiles for select to authenticated using(id=(select auth.uid()) or (select private.is_admin()));
create policy profiles_update on public.profiles for update to authenticated using(id=(select auth.uid()) and (select private.active_user())) with check(id=(select auth.uid()));
create policy roles_read on public.user_roles for select to authenticated using(user_id=(select auth.uid()) or (select private.is_admin()));
create policy memberships_read on public.establishment_members for select to authenticated using(user_id=(select auth.uid()) or (select private.is_admin()));
create policy establishments_read on public.establishments for select to anon,authenticated using(status='approved' or private.is_member(id) or (select private.is_admin()));
create policy establishments_update on public.establishments for update to authenticated using(private.can_manage(id)) with check(private.can_manage(id));
create policy categories_read on public.categories for select to anon,authenticated using(status='active' or (select private.is_admin()));
create policy products_read on public.products for select to anon,authenticated using(
 (status='active' and exists(select 1 from public.establishments e where e.id=establishment_id and e.status='approved')
 and exists(select 1 from public.categories c where c.id=category_id and c.status='active'))
 or private.is_member(establishment_id) or (select private.is_admin())
);
create policy products_insert on public.products for insert to authenticated with check(private.can_manage(establishment_id));
create policy products_update on public.products for update to authenticated using(private.can_manage(establishment_id)) with check(private.can_manage(establishment_id));
create policy offers_read on public.offers for select to anon,authenticated using(
 exists(select 1 from public.products p join public.establishments e on e.id=p.establishment_id join public.categories c on c.id=p.category_id
 where p.id=product_id and ((p.status='active' and e.status='approved' and c.status='active' and offers.status='active' and available_quantity>0 and pickup_end>now() and consumption_deadline>now()) or private.is_member(e.id)))
 or (select private.is_admin())
);
create policy reservations_read on public.reservations for select to authenticated using(
 (select private.active_user()) and (user_id=(select auth.uid()) or private.is_member(establishment_id) or (select private.is_admin()))
);
create policy items_read on public.reservation_items for select to authenticated using(
 exists(select 1 from public.reservations r where r.id=reservation_id)
);
-- pickup_codes has RLS and zero client grants/policies: even the hash is private.

create function private.validate_product() returns trigger
language plpgsql security definer set search_path = '' as $$
begin
 if new.original_price < coalesce((select max(offer_price) from public.offers where product_id=new.id and status='active'),0) then
   raise exception 'El precio original no puede ser inferior a una oferta activa.' using errcode='23514';
 end if;
 return new;
end $$;
create trigger validate_product before update on public.products for each row execute function private.validate_product();

create function private.validate_offer() returns trigger
language plpgsql security definer set search_path = '' as $$
declare price numeric;
begin
 select original_price into price from public.products where id=new.product_id for share;
 if not found or new.offer_price>price then raise exception 'Precio de oferta inválido.' using errcode='23514'; end if;
 if TG_OP='UPDATE' and (new.product_id<>old.product_id or new.initial_quantity<>old.initial_quantity
 or new.pickup_start<>old.pickup_start or new.pickup_end<>old.pickup_end or new.consumption_deadline<>old.consumption_deadline) then
 raise exception 'Producto, inventario inicial y horarios de una oferta son inmutables.' using errcode='23514';
 end if;
 return new;
end $$;
create trigger validate_offer before insert or update on public.offers for each row execute function private.validate_offer();

revoke all on all functions in schema private from public,anon,authenticated;
grant execute on function private.active_user(), private.is_admin(), private.is_member(uuid), private.can_manage(uuid) to anon,authenticated;
