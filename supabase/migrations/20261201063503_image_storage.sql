insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values
 ('establishment-images','establishment-images',false,5242880,array['image/jpeg','image/png','image/webp']),
 ('product-images','product-images',false,5242880,array['image/jpeg','image/png','image/webp'])
on conflict(id) do nothing;

create function private.can_read_image(p_bucket text,p_name text) returns boolean
language sql stable security definer set search_path = '' as $$
 select case
 when p_bucket='establishment-images' then exists(
 select 1 from public.establishments e where e.id::text=split_part(p_name,'/',1)
 and (e.status='approved' or private.is_member(e.id) or private.is_admin()))
 when p_bucket='product-images' then exists(
 select 1 from public.products p join public.establishments e on e.id=p.establishment_id
 join public.categories c on c.id=p.category_id
 where e.id::text=split_part(p_name,'/',1) and p.id::text=split_part(p_name,'/',2)
 and ((e.status='approved' and p.status='active' and c.status='active') or private.is_member(e.id) or private.is_admin()))
 else false end
$$;
create function private.can_write_image(p_bucket text,p_name text) returns boolean
language sql stable security definer set search_path = '' as $$
 select private.active_user() and p_name ~* '\.(jpg|jpeg|png|webp)$' and
 case
 when p_bucket='establishment-images' then
 array_length(string_to_array(p_name,'/'),1)=2 and exists(
 select 1 from public.establishments e where e.id::text=split_part(p_name,'/',1) and private.can_manage(e.id))
 when p_bucket='product-images' then
 array_length(string_to_array(p_name,'/'),1)=3 and exists(
 select 1 from public.products p where p.establishment_id::text=split_part(p_name,'/',1)
 and p.id::text=split_part(p_name,'/',2) and private.can_manage(p.establishment_id))
 else false end
$$;
revoke all on function private.can_read_image(text,text),private.can_write_image(text,text) from public,anon,authenticated;
grant execute on function private.can_read_image(text,text) to anon,authenticated;
grant execute on function private.can_write_image(text,text) to authenticated;
create policy resqfood_images_read on storage.objects for select to anon,authenticated using(private.can_read_image(bucket_id,name));
create policy resqfood_images_insert on storage.objects for insert to authenticated with check(private.can_write_image(bucket_id,name));
create policy resqfood_images_update on storage.objects for update to authenticated using(private.can_write_image(bucket_id,name)) with check(private.can_write_image(bucket_id,name));
create policy resqfood_images_delete on storage.objects for delete to authenticated using(private.can_write_image(bucket_id,name));
