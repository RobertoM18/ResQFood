alter table public.offers
drop constraint offers_dynamic_discount_enabled_check;

create function public.effective_price(o public.offers)
returns numeric
language sql
stable
security invoker
set search_path = ''
as $$
  select case
    when not o.dynamic_discount_enabled
      then o.offer_price
    when o.pickup_end <= statement_timestamp()
      then o.offer_price
    when o.pickup_end - statement_timestamp() <= interval '1 hour'
      then greatest(o.minimum_price, round(o.offer_price * 0.80, 2))
    when o.pickup_end - statement_timestamp() <= interval '2 hours'
      then greatest(o.minimum_price, round(o.offer_price * 0.90, 2))
    else o.offer_price
  end;
$$;

revoke all on function public.effective_price(public.offers)
from public;

grant execute on function public.effective_price(public.offers)
to anon, authenticated;

create function public.set_dynamic_discount(
  p_offer_id uuid,
  p_enabled boolean
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  business uuid;
begin
  if auth.uid() is null or not private.active_user() then
    raise exception 'No autorizado.' using errcode='42501';
  end if;

  select p.establishment_id into business
  from public.offers o
  join public.products p on p.id=o.product_id
  where o.id=p_offer_id
  for update of o;

  if not found or not private.can_manage(business) then
    raise exception 'No autorizado.' using errcode='42501';
  end if;

  if p_enabled is null then
    raise exception 'Configuracion invalida.' using errcode='22023';
  end if;

  update public.offers
  set dynamic_discount_enabled=p_enabled
  where id=p_offer_id;
end;
$$;

revoke all on function public.set_dynamic_discount(uuid,boolean)
from public,anon,authenticated;

grant execute on function public.set_dynamic_discount(uuid,boolean)
to authenticated;

create or replace function public.create_reservation(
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
 amount:=amount + item.quantity*(select public.effective_price(o) from public.offers o where o.id=item.offer_id);
 end loop;
 if start_at>=end_at then raise exception 'Horarios de retiro incompatibles.' using errcode='22023'; end if;
 insert into public.reservations(id,user_id,establishment_id,total,pickup_start,pickup_end,idempotency_key,request_fingerprint)
 values(result,uid,business,amount,start_at,end_at,p_idempotency_key,fingerprint);
 for item in select (value->>'offer_id')::uuid as offer_id,(value->>'quantity')::integer as quantity from jsonb_array_elements(canonical) loop
 insert into public.reservation_items(reservation_id,offer_id,quantity,original_unit_price,unit_price,allergens_snapshot,storage_conditions_snapshot)
 select result,o.id,item.quantity,p.original_price,public.effective_price(o),p.allergens,p.storage_conditions
 from public.offers o join public.products p on p.id=o.product_id where o.id=item.offer_id;
 update public.offers set available_quantity=available_quantity-item.quantity where id=item.offer_id;
 end loop;
 insert into public.pickup_codes(reservation_id,code_hash,expires_at) values(result,code_hash,end_at);
 return result;
end $$;
create or replace function public.reserve_offer(p_offer_id uuid,p_quantity integer,p_expected_price numeric,
 p_idempotency_key uuid,p_pickup_code uuid,p_food_info_acknowledged boolean)
returns uuid language plpgsql security definer set search_path='' as $$
declare uid uuid:=auth.uid(); current_price numeric; payload jsonb;
begin
 if uid is null or not private.active_user() then raise exception 'No autorizado.' using errcode='42501'; end if;
 if p_idempotency_key is null then raise exception 'Identificadores inválidos.' using errcode='22023'; end if;
 payload:=jsonb_build_array(jsonb_build_object('offer_id',p_offer_id,'quantity',p_quantity));
 perform pg_advisory_xact_lock(hashtextextended(uid::text||p_idempotency_key::text,0));
 if not exists(select 1 from public.reservations where user_id=uid and idempotency_key=p_idempotency_key) then
  select public.effective_price(o) into current_price from public.offers o where o.id=p_offer_id for update;
  if not found then raise exception 'Oferta no disponible.' using errcode='22023'; end if;
  if p_expected_price is null or current_price is distinct from p_expected_price then
   raise exception 'El precio cambió. Actualiza la oferta.' using errcode='22023';
  end if;
 end if;
 return public.create_reservation(payload,p_idempotency_key,p_pickup_code,p_food_info_acknowledged);
end $$;
