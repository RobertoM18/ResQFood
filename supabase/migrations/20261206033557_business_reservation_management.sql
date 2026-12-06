alter table public.reservations
add column ready_at timestamptz;

grant select (ready_at)
on public.reservations to authenticated;

create function public.manage_business_reservation(
    p_establishment_id uuid,
    p_reservation_id uuid,
    p_cancel boolean
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
    r public.reservations%rowtype;
    item record;
begin
    if auth.uid() is null
       or not private.active_user()
       or not private.can_manage(p_establishment_id) then
        raise exception 'No autorizado.' using errcode='42501';
    end if;

    if p_cancel is null then
        raise exception 'Operacion invalida.' using errcode='22023';
    end if;

    select * into r
    from public.reservations
    where id = p_reservation_id
      and establishment_id = p_establishment_id
    for update;

    if not found then
        raise exception 'No autorizado.' using errcode='42501';
    end if;

    if p_cancel and r.status = 'cancelled' then
        return;
    end if;

    if r.status <> 'confirmed'
       or clock_timestamp() >= r.pickup_end then
        raise exception 'Estado no permitido.' using errcode='22023';
    end if;

    if not p_cancel then
        update public.reservations
        set ready_at = coalesce(ready_at, clock_timestamp())
        where id = r.id;

        return;
    end if;

    for item in
        select o.id, i.quantity
        from public.reservation_items i
        join public.offers o on o.id = i.offer_id
        where i.reservation_id = r.id
        order by o.id
        for update of o
    loop
        update public.offers o
        set available_quantity = o.available_quantity + item.quantity
        from public.products p,
             public.establishments e,
             public.categories c
        where o.id = item.id
          and p.id = o.product_id
          and e.id = p.establishment_id
          and c.id = p.category_id
          and o.status = 'active'
          and p.status = 'active'
          and e.status = 'approved'
          and c.status = 'active'
          and o.pickup_end > clock_timestamp()
          and o.consumption_deadline > clock_timestamp();
    end loop;

    update public.reservations
    set status = 'cancelled',
        cancelled_at = clock_timestamp()
    where id = r.id;
end;
$$;

revoke all on function public.manage_business_reservation(uuid,uuid,boolean)
from public, anon, authenticated;

grant execute on function public.manage_business_reservation(uuid,uuid,boolean)
to authenticated;

create or replace function public.get_my_reservations(p_id uuid default null,p_offset integer default 0)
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
     when r.ready_at is not null then 'ready' else 'confirmed' end,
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
