-- Consumer checkout protects the price shown in the summary; all stock writes
-- remain inside the existing transaction and its deterministic locking protocol.
create function public.reserve_offer(p_offer_id uuid,p_quantity integer,p_expected_price numeric,
 p_idempotency_key uuid,p_pickup_code uuid,p_food_info_acknowledged boolean)
returns uuid language plpgsql security definer set search_path='' as $$
declare uid uuid:=auth.uid(); current_price numeric; payload jsonb;
begin
 if uid is null or not private.active_user() then raise exception 'No autorizado.' using errcode='42501'; end if;
 if p_idempotency_key is null then raise exception 'Identificadores inválidos.' using errcode='22023'; end if;
 payload:=jsonb_build_array(jsonb_build_object('offer_id',p_offer_id,'quantity',p_quantity));
 perform pg_advisory_xact_lock(hashtextextended(uid::text||p_idempotency_key::text,0));
 if not exists(select 1 from public.reservations where user_id=uid and idempotency_key=p_idempotency_key) then
  select offer_price into current_price from public.offers where id=p_offer_id for update;
  if not found then raise exception 'Oferta no disponible.' using errcode='22023'; end if;
  if p_expected_price is null or current_price is distinct from p_expected_price then
   raise exception 'El precio cambió. Actualiza la oferta.' using errcode='22023';
  end if;
 end if;
 return public.create_reservation(payload,p_idempotency_key,p_pickup_code,p_food_info_acknowledged);
end $$;

-- Owner-only historical projection. Definer is needed because catalog RLS hides
-- sold-out or retired offers; it must not hide the buyer's frozen receipt.
create function public.get_my_reservations(p_id uuid default null,p_offset integer default 0)
returns jsonb language plpgsql security definer set search_path='' as $$
declare uid uuid:=auth.uid(); checked_at timestamptz:=clock_timestamp(); result jsonb;
begin
 if uid is null or not private.active_user() then raise exception 'No autorizado.' using errcode='42501'; end if;
 if p_offset is null or p_offset<0 or p_offset>100000 then raise exception 'Página inválida.' using errcode='22023'; end if;
 select coalesce(jsonb_agg(row_data order by created_at desc,id desc),'[]'::jsonb) into result from (
  select r.id,r.created_at,jsonb_build_object(
   'id',r.id,'establishment_name',e.name,'address',e.address,'total',r.total,
   'created_at',r.created_at,'pickup_start',r.pickup_start,'pickup_end',r.pickup_end,
   'status',case when r.status<>'confirmed' then r.status when checked_at>=r.pickup_end then 'expired'
     when checked_at>=r.pickup_start then 'ready' else 'confirmed' end,
   'can_cancel',r.status='confirmed' and checked_at<r.pickup_start,
   'can_rotate_code',r.status='confirmed' and checked_at<r.pickup_end,
   'items',(select coalesce(jsonb_agg(jsonb_build_object('offer_id',i.offer_id,'name',p.name,
     'quantity',i.quantity,'original_unit_price',i.original_unit_price,'unit_price',i.unit_price,
     'allergens',i.allergens_snapshot,'storage_conditions',i.storage_conditions_snapshot) order by i.id),'[]'::jsonb)
     from public.reservation_items i join public.offers o on o.id=i.offer_id join public.products p on p.id=o.product_id
     where i.reservation_id=r.id)) as row_data
  from public.reservations r join public.establishments e on e.id=r.establishment_id
  where r.user_id=uid and (p_id is null or r.id=p_id)
  order by r.created_at desc,r.id desc limit 21 offset p_offset
 ) rows;
 return jsonb_build_object('server_now',checked_at,'reservations',result);
end $$;

-- The owner may replace a lost code, never read stored hashes or change expiry.
create function public.rotate_pickup_code(p_reservation_id uuid,p_pickup_code uuid)
returns void language plpgsql security definer set search_path='' as $$
declare r public.reservations%rowtype;
begin
 if auth.uid() is null or not private.active_user() then raise exception 'No autorizado.' using errcode='42501'; end if;
 if p_pickup_code is null or substr(p_pickup_code::text,15,1)<>'4' then
  raise exception 'Identificadores inválidos.' using errcode='22023'; end if;
 select * into r from public.reservations where id=p_reservation_id for update;
 if not found or r.user_id<>auth.uid() then raise exception 'No autorizado.' using errcode='42501'; end if;
 if r.status<>'confirmed' or clock_timestamp()>=r.pickup_end then
  raise exception 'La reserva ya no admite código de retiro.' using errcode='22023'; end if;
 update public.pickup_codes set code_hash=encode(extensions.digest(p_pickup_code::text,'sha256'),'hex')
 where reservation_id=r.id and used_at is null and expires_at>clock_timestamp();
 if not found then raise exception 'La reserva ya no admite código de retiro.' using errcode='22023'; end if;
end $$;
revoke all on function public.reserve_offer(uuid,integer,numeric,uuid,uuid,boolean),
 public.get_my_reservations(uuid,integer),public.rotate_pickup_code(uuid,uuid) from public,anon,authenticated;
grant execute on function public.reserve_offer(uuid,integer,numeric,uuid,uuid,boolean),
 public.get_my_reservations(uuid,integer),public.rotate_pickup_code(uuid,uuid) to authenticated;
