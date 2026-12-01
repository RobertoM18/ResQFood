-- Additional hardening after reviewing the first deployed schema.
alter table public.products add constraint products_price_finite check(original_price <> 'NaN'::numeric);
alter table public.offers add constraint offers_prices_finite check(offer_price <> 'NaN'::numeric and minimum_price <> 'NaN'::numeric);
alter table public.reservations add constraint reservations_total_finite check(total <> 'NaN'::numeric);
alter table public.reservation_items add constraint items_prices_finite check(original_unit_price <> 'NaN'::numeric and unit_price <> 'NaN'::numeric);
alter table public.offers add constraint offers_times_finite check(isfinite(pickup_start) and isfinite(pickup_end) and isfinite(consumption_deadline));
alter table public.reservations add constraint reservations_times_finite check(isfinite(pickup_start) and isfinite(pickup_end));
alter table public.pickup_codes add constraint pickup_hash_sha256 check(code_hash ~ '^[0-9a-f]{64}$');
alter table public.reservations add constraint request_hash_sha256 check(request_fingerprint ~ '^[0-9a-f]{64}$');

-- Keep the two master entities consistent with their transactional details,
-- even for future authorized writers outside the initial RPC implementation.
create function private.validate_reservation_item() returns trigger
language plpgsql security definer set search_path = '' as $$
declare reservation_business uuid; offer_business uuid;
begin
 select establishment_id into reservation_business from public.reservations where id=new.reservation_id;
 select p.establishment_id into offer_business from public.offers o join public.products p on p.id=o.product_id where o.id=new.offer_id;
 if reservation_business is null or offer_business is null or reservation_business<>offer_business then
 raise exception 'El detalle pertenece a otro establecimiento.' using errcode='23514'; end if;
 return new;
end $$;
revoke all on function private.validate_reservation_item() from public,anon,authenticated;
create trigger validate_reservation_item before insert or update on public.reservation_items
for each row execute function private.validate_reservation_item();
