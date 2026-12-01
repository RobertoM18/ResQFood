create function public.publish_offer(
 p_product_id uuid, p_quantity integer, p_offer_price numeric,
 p_minimum_price numeric, p_pickup_start timestamptz, p_pickup_end timestamptz,
 p_consumption_deadline timestamptz
) returns uuid language plpgsql security definer set search_path = '' as $$
declare product public.products%rowtype; result uuid;
begin
 if auth.uid() is null or not private.active_user() then raise exception 'No autorizado.' using errcode='42501'; end if;
 select * into product from public.products where id=p_product_id for share;
 if not found or not private.can_manage(product.establishment_id) then raise exception 'No autorizado.' using errcode='42501'; end if;
 if product.status<>'active' or not exists(select 1 from public.establishments where id=product.establishment_id and status='approved')
 or not exists(select 1 from public.categories where id=product.category_id and status='active') then
 raise exception 'Producto no comercializable.' using errcode='22023'; end if;
 if p_quantity is null or p_quantity not between 1 and 100000
 or p_offer_price is null or p_offer_price<=0 or p_offer_price>product.original_price or p_offer_price<>round(p_offer_price,2)
 or p_minimum_price is null or p_minimum_price<=0 or p_minimum_price>p_offer_price or p_minimum_price<>round(p_minimum_price,2)
 or p_pickup_start is null or p_pickup_end is null or p_consumption_deadline is null
 or p_pickup_start>=p_pickup_end or p_pickup_end<=clock_timestamp() or p_pickup_end>p_consumption_deadline then
 raise exception 'Oferta inválida.' using errcode='22023'; end if;
 insert into public.offers(product_id,initial_quantity,available_quantity,offer_price,minimum_price,pickup_start,pickup_end,consumption_deadline)
 values(p_product_id,p_quantity,p_quantity,p_offer_price,p_minimum_price,p_pickup_start,p_pickup_end,p_consumption_deadline)
 returning id into result;
 return result;
end $$;

create function public.set_offer_status(p_offer_id uuid,p_status text) returns void
language plpgsql security definer set search_path = '' as $$
declare business uuid;
begin
 select p.establishment_id into business from public.offers o join public.products p on p.id=o.product_id where o.id=p_offer_id for update of o;
 if not found or not private.can_manage(business) then raise exception 'No autorizado.' using errcode='42501'; end if;
 if p_status is null or p_status not in ('active','inactive') then raise exception 'Estado inválido.' using errcode='22023'; end if;
 update public.offers set status=p_status where id=p_offer_id;
end $$;

-- Client supplies a fresh cryptographically random UUID v4 pickup secret, kept
-- in memory. Only its SHA-256 hash is retained; retries reuse the same payload.
create function public.create_reservation(
 p_items jsonb,p_idempotency_key uuid,p_pickup_code uuid,p_food_info_acknowledged boolean
) returns uuid language plpgsql security definer set search_path = '' as $$
declare
 uid uuid := auth.uid(); item record; row_data record;
 canonical jsonb; fingerprint text; code_hash text;
 existing public.reservations%rowtype; result uuid := gen_random_uuid();
 business uuid; start_at timestamptz; end_at timestamptz; amount numeric(12,2):=0;
begin
 if uid is null or not private.active_user() then raise exception 'No autorizado.' using errcode='42501'; end if;
 if p_food_info_acknowledged is distinct from true then raise exception 'Revisa alérgenos y conservación.' using errcode='22023'; end if;
 if p_idempotency_key is null or p_pickup_code is null or substr(p_pickup_code::text,15,1)<>'4' then
 raise exception 'Identificadores inválidos.' using errcode='22023'; end if;
 if p_items is null or jsonb_typeof(p_items)<>'array' then raise exception 'Detalles inválidos.' using errcode='22023'; end if;
 if jsonb_array_length(p_items) not between 1 and 20 then raise exception 'Cantidad de detalles inválida.' using errcode='22023'; end if;
 for item in select value from jsonb_array_elements(p_items) loop
 if jsonb_typeof(item.value)<>'object' or coalesce(item.value->>'quantity','') !~ '^[1-9][0-9]{0,4}$'
 or coalesce(item.value->>'offer_id','') !~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$'
 then raise exception 'Detalles inválidos.' using errcode='22023'; end if;
 end loop;
 if (select count(distinct (value->>'offer_id')::uuid) from jsonb_array_elements(p_items))<>jsonb_array_length(p_items) then
 raise exception 'Oferta duplicada.' using errcode='22023'; end if;
 select jsonb_agg(jsonb_build_object('offer_id',(value->>'offer_id')::uuid,'quantity',(value->>'quantity')::integer) order by (value->>'offer_id')::uuid)
 into canonical from jsonb_array_elements(p_items);
 code_hash := encode(extensions.digest(p_pickup_code::text,'sha256'),'hex');
 fingerprint := encode(extensions.digest(canonical::text||code_hash,'sha256'),'hex');
 perform pg_advisory_xact_lock(hashtextextended(uid::text||p_idempotency_key::text,0));
 select * into existing from public.reservations where user_id=uid and idempotency_key=p_idempotency_key;
 if found then
 if existing.request_fingerprint<>fingerprint then raise exception 'La solicitud ya existe con otros datos.' using errcode='22023'; end if;
 return existing.id;
 end if;
 -- Deterministic lock order avoids deadlocks for baskets submitted in reverse order.
 for item in select (value->>'offer_id')::uuid as offer_id,(value->>'quantity')::integer as quantity
 from jsonb_array_elements(canonical) order by (value->>'offer_id')::uuid loop
 select o.*,p.establishment_id,p.original_price,p.allergens,p.storage_conditions,
 p.status as product_status,e.status as establishment_status,c.status as category_status
 into row_data from public.offers o join public.products p on p.id=o.product_id
 join public.establishments e on e.id=p.establishment_id join public.categories c on c.id=p.category_id
 where o.id=item.offer_id for update of o for share of p,e,c;
 if not found then raise exception 'Oferta no disponible.' using errcode='22023'; end if;
 if row_data.status<>'active' or row_data.product_status<>'active' or row_data.establishment_status<>'approved' or row_data.category_status<>'active'
 or row_data.pickup_end<=clock_timestamp() or row_data.consumption_deadline<=clock_timestamp()
 or row_data.available_quantity<item.quantity or row_data.offer_price>row_data.original_price then
 raise exception 'Oferta no disponible.' using errcode='22023'; end if;
 if business is null then business:=row_data.establishment_id;
 elsif business<>row_data.establishment_id then raise exception 'Solo un establecimiento por reserva.' using errcode='22023'; end if;
 start_at:=greatest(start_at,row_data.pickup_start); end_at:=least(end_at,row_data.pickup_end);
 amount:=amount + item.quantity*row_data.offer_price;
 end loop;
 if start_at>=end_at then raise exception 'Horarios de retiro incompatibles.' using errcode='22023'; end if;
 insert into public.reservations(id,user_id,establishment_id,total,pickup_start,pickup_end,idempotency_key,request_fingerprint)
 values(result,uid,business,amount,start_at,end_at,p_idempotency_key,fingerprint);
 for item in select (value->>'offer_id')::uuid as offer_id,(value->>'quantity')::integer as quantity from jsonb_array_elements(canonical) loop
 insert into public.reservation_items(reservation_id,offer_id,quantity,original_unit_price,unit_price,allergens_snapshot,storage_conditions_snapshot)
 select result,o.id,item.quantity,p.original_price,o.offer_price,p.allergens,p.storage_conditions
 from public.offers o join public.products p on p.id=o.product_id where o.id=item.offer_id;
 update public.offers set available_quantity=available_quantity-item.quantity where id=item.offer_id;
 end loop;
 insert into public.pickup_codes(reservation_id,code_hash,expires_at) values(result,code_hash,end_at);
 return result;
end $$;

create function public.cancel_reservation(p_reservation_id uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare r public.reservations%rowtype; item record;
begin
 if auth.uid() is null or not private.active_user() then raise exception 'No autorizado.' using errcode='42501'; end if;
 select * into r from public.reservations where id=p_reservation_id for update;
 if not found or r.user_id<>auth.uid() then raise exception 'No autorizado.' using errcode='42501'; end if;
 if r.status='cancelled' then return; end if;
 if r.status<>'confirmed' or clock_timestamp()>=r.pickup_start then raise exception 'No se permite cancelar esta reserva.' using errcode='22023'; end if;
 for item in select o.id,i.quantity from public.reservation_items i join public.offers o on o.id=i.offer_id
 where i.reservation_id=r.id order by o.id for update of o loop
 update public.offers o set available_quantity=o.available_quantity+item.quantity
 from public.products p,public.establishments e,public.categories c
 where o.id=item.id and p.id=o.product_id and e.id=p.establishment_id and c.id=p.category_id
 and o.status='active' and p.status='active' and e.status='approved' and c.status='active'
 and o.pickup_end>clock_timestamp() and o.consumption_deadline>clock_timestamp();
 end loop;
 update public.reservations set status='cancelled',cancelled_at=clock_timestamp() where id=r.id;
 -- Code cannot be used because delivery requires confirmed status.
end $$;

create function public.confirm_delivery(p_reservation_id uuid,p_pickup_code uuid) returns void
language plpgsql security definer set search_path = '' as $$
declare r public.reservations%rowtype; code public.pickup_codes%rowtype;
begin
 if auth.uid() is null or not private.active_user() then raise exception 'No autorizado.' using errcode='42501'; end if;
 select * into r from public.reservations where id=p_reservation_id for update;
 if not found or not private.is_member(r.establishment_id) or r.user_id=auth.uid() then raise exception 'No autorizado.' using errcode='42501'; end if;
 if r.status<>'confirmed' or clock_timestamp()<r.pickup_start or clock_timestamp()>=r.pickup_end then
 raise exception 'Entrega fuera de estado u horario permitido.' using errcode='22023'; end if;
 if exists(select 1 from public.reservation_items i join public.offers o on o.id=i.offer_id join public.products p on p.id=o.product_id
 join public.establishments e on e.id=p.establishment_id where i.reservation_id=r.id
 and (o.consumption_deadline<=clock_timestamp() or o.status<>'active' or p.status<>'active' or e.status<>'approved')) then
 raise exception 'Alimento no comercializable.' using errcode='22023'; end if;
 select * into code from public.pickup_codes where reservation_id=r.id for update;
 if not found or p_pickup_code is null or code.used_at is not null or code.expires_at<=clock_timestamp()
 or code.code_hash<>encode(extensions.digest(p_pickup_code::text,'sha256'),'hex') then
 raise exception 'Código de retiro inválido.' using errcode='22023'; end if;
 update public.pickup_codes set used_at=clock_timestamp(),validated_by=auth.uid() where id=code.id;
 update public.reservations set status='delivered',delivered_at=clock_timestamp() where id=r.id;
end $$;

-- Schema version probe uses no elevated rights or personal information.
create function public.backend_health() returns text
language sql immutable set search_path = '' as $$ select 'resqfood-mvp-v1'::text $$;

revoke all on function public.publish_offer(uuid,integer,numeric,numeric,timestamptz,timestamptz,timestamptz),
 public.set_offer_status(uuid,text), public.create_reservation(jsonb,uuid,uuid,boolean),
 public.cancel_reservation(uuid),public.confirm_delivery(uuid,uuid),public.backend_health() from public,anon,authenticated;
grant execute on function public.publish_offer(uuid,integer,numeric,numeric,timestamptz,timestamptz,timestamptz),
 public.set_offer_status(uuid,text), public.create_reservation(jsonb,uuid,uuid,boolean),
 public.cancel_reservation(uuid),public.confirm_delivery(uuid,uuid) to authenticated;
grant execute on function public.backend_health() to anon,authenticated;
