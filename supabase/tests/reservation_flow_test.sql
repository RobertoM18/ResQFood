-- New phase 5 RPCs: fixtures and all effects roll back.
begin;
do $$
declare
 buyer uuid:=gen_random_uuid(); stranger uuid:=gen_random_uuid(); member_id uuid:=gen_random_uuid();
 business uuid:=gen_random_uuid(); category uuid:=gen_random_uuid(); product uuid:=gen_random_uuid();
 offer uuid:=gen_random_uuid(); ready_offer uuid:=gen_random_uuid(); request_id uuid:=gen_random_uuid();
 code uuid:=gen_random_uuid(); replacement uuid:=gen_random_uuid(); r uuid; ready_r uuid; data jsonb;
 failed boolean; marked_at timestamptz;
begin
 insert into auth.users(id,email,raw_user_meta_data) values
 (buyer,buyer||'@example.invalid','{}'),(stranger,stranger||'@example.invalid','{}'),(member_id,member_id||'@example.invalid','{}');
 insert into public.establishments(id,name,address,status) values(business,'QA phase 5','QA','approved');
 insert into public.categories(id,name) values(category,'QA phase 5 '||category);
 insert into public.products(id,establishment_id,category_id,name,original_price,allergens,storage_conditions)
 values(product,business,category,'QA food',10,'Original allergens','Original storage');
 insert into public.establishment_members(establishment_id,user_id,membership_role) values(business,member_id,'staff');
 insert into public.offers(id,product_id,initial_quantity,available_quantity,offer_price,minimum_price,pickup_start,pickup_end,consumption_deadline)
 values(offer,product,1,1,5,2,now()+interval '1 hour',now()+interval '2 hours',now()+interval '3 hours'),
 (ready_offer,product,2,2,5,2,now()-interval '1 hour',now()+interval '2 hours',now()+interval '3 hours');
 perform set_config('request.jwt.claim.sub',buyer::text,true); execute 'set local role authenticated';
 failed:=false; begin perform public.reserve_offer(offer,1,4,request_id,code,true); exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL price change accepted'; end if;
 r:=public.reserve_offer(offer,1,5,request_id,code,true);
 if public.reserve_offer(offer,1,5,request_id,code,true)<>r then raise exception 'FAIL duplicate retry'; end if;
 data:=public.get_my_reservations(r);
 if jsonb_array_length(data->'reservations')<>1 or data#>>'{reservations,0,status}'<>'confirmed'
 or (data#>>'{reservations,0,total}')::numeric<>5 then raise exception 'FAIL receipt'; end if;
 perform public.rotate_pickup_code(r,replacement);
 perform public.rotate_pickup_code(r,replacement);
 execute 'reset role';
 if (select available_quantity from public.offers where id=offer)<>0 then raise exception 'FAIL stock'; end if;
 if (select code_hash from public.pickup_codes where reservation_id=r)<>encode(extensions.digest(replacement::text,'sha256'),'hex') then raise exception 'FAIL rotate hash'; end if;
 update public.products set original_price=20,allergens='New allergens',storage_conditions='New storage',status='inactive' where id=product;
 perform set_config('request.jwt.claim.sub',buyer::text,true); execute 'set local role authenticated';
 data:=public.get_my_reservations(r);
 if data#>>'{reservations,0,items,0,allergens}'<>'Original allergens' or (data#>>'{reservations,0,items,0,original_unit_price}')::numeric<>10 then raise exception 'FAIL frozen receipt or hidden catalog'; end if;
 perform set_config('request.jwt.claim.sub',stranger::text,true);
 if jsonb_array_length(public.get_my_reservations(r)->'reservations')<>0 then raise exception 'FAIL other receipt exposed'; end if;
 failed:=false; begin perform public.rotate_pickup_code(r,code); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL other code rotated'; end if;
 failed:=false; begin perform public.cancel_reservation(r); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL other reservation cancelled'; end if;
 execute 'reset role'; update public.products set status='active' where id=product;
 perform set_config('request.jwt.claim.sub',buyer::text,true); execute 'set local role authenticated';
 perform public.cancel_reservation(r); perform public.cancel_reservation(r);
 if public.get_my_reservations(r)#>>'{reservations,0,status}'<>'cancelled' then raise exception 'FAIL cancelled state'; end if;
 failed:=false; begin perform public.rotate_pickup_code(r,code); exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL cancelled code'; end if;
 ready_r:=public.reserve_offer(ready_offer,1,5,gen_random_uuid(),code,true);
 -- Opening the pickup window alone does not mean the merchant prepared it.
 if public.get_my_reservations(ready_r)#>>'{reservations,0,status}'<>'confirmed' then raise exception 'FAIL automatic ready state'; end if;
 failed:=false; begin perform public.manage_business_reservation(business,ready_r,false); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL buyer marked ready'; end if;
 perform set_config('request.jwt.claim.sub',member_id::text,true);
 failed:=false; begin perform public.manage_business_reservation(business,ready_r,false); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL staff marked ready'; end if;
 execute 'reset role';
 update public.establishment_members set membership_role='manager' where establishment_id=business and user_id=member_id;
 execute 'set local role authenticated';
 perform public.manage_business_reservation(business,ready_r,false);
 select ready_at into marked_at from public.reservations where id=ready_r;
 perform public.manage_business_reservation(business,ready_r,false);
 if marked_at is null or (select ready_at from public.reservations where id=ready_r) is distinct from marked_at then raise exception 'FAIL ready retry'; end if;
 perform set_config('request.jwt.claim.sub',buyer::text,true);
 if public.get_my_reservations(ready_r)#>>'{reservations,0,status}'<>'ready' then raise exception 'FAIL ready state'; end if;
 failed:=false; begin perform public.cancel_reservation(ready_r); exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL late cancel'; end if;
 perform set_config('request.jwt.claim.sub',member_id::text,true);
 perform public.confirm_delivery(ready_r,code);
 perform set_config('request.jwt.claim.sub',buyer::text,true);
 if public.get_my_reservations(ready_r)#>>'{reservations,0,status}'<>'delivered' then raise exception 'FAIL delivered state'; end if;
 execute 'reset role';
 if (select available_quantity from public.offers where id=offer)<>1 then raise exception 'FAIL cancel stock repeated'; end if;
 -- Owner fixture adjustment simulates time passing without waiting two hours.
 update public.reservations set status='confirmed',delivered_at=null,pickup_start=now()-interval '2 hours',pickup_end=now()-interval '1 hour' where id=ready_r;
 perform set_config('request.jwt.claim.sub',buyer::text,true); execute 'set local role authenticated';
 if public.get_my_reservations(ready_r)#>>'{reservations,0,status}'<>'expired' then raise exception 'FAIL expired state'; end if;
 execute 'reset role';
 if has_function_privilege('anon','public.get_my_reservations(uuid,integer)','EXECUTE') or
 has_function_privilege('anon','public.reserve_offer(uuid,integer,numeric,uuid,uuid,boolean)','EXECUTE') or
 has_function_privilege('anon','public.rotate_pickup_code(uuid,uuid)','EXECUTE') then raise exception 'FAIL anon grant'; end if;
end $$;
select 'PASS phase 5: owner isolation, snapshots, price guard, retry, stock, rotation, cancellation and five states' as result;
rollback;
