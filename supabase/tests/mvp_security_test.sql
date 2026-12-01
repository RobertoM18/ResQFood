-- Run as project database owner in development. All fixtures roll back.
begin;
do $$
declare
 buyer uuid:=gen_random_uuid(); stranger uuid:=gen_random_uuid(); member_id uuid:=gen_random_uuid();
 admin_id uuid:=gen_random_uuid(); business uuid:=gen_random_uuid(); other_business uuid:=gen_random_uuid();
 category uuid:=gen_random_uuid(); product uuid:=gen_random_uuid(); other_product uuid:=gen_random_uuid();
 offer uuid; other_offer uuid; delivery_offer uuid; reservation uuid; delivered uuid; cancelled uuid;
 token uuid:=gen_random_uuid(); request_id uuid:=gen_random_uuid(); payload jsonb;
 n integer; failed boolean; start_stock integer; tests integer:=0;
begin
 insert into auth.users(id,email,raw_user_meta_data) values
 (buyer,buyer::text||'@example.invalid','{"full_name":"DEMO comprador","role":"admin","status":"active"}'),
 (stranger,stranger::text||'@example.invalid','{"full_name":"DEMO ajeno"}'),
 (member_id,member_id::text||'@example.invalid','{"full_name":"DEMO miembro"}'),
 (admin_id,admin_id::text||'@example.invalid','{"full_name":"DEMO administrador"}');
 if not exists(select 1 from public.profiles where id=buyer and status='active') or
 exists(select 1 from public.user_roles where user_id=buyer and role='admin') then
 raise exception 'FAIL secure profile'; end if; tests:=tests+1;
 insert into public.user_roles values(admin_id,'admin',now());
 insert into public.establishments(id,name,address,status) values(business,'DEMO negocio A','Ficticia','approved'),(other_business,'DEMO negocio B','Ficticia','approved');
 insert into public.establishment_members(establishment_id,user_id,membership_role) values(business,member_id,'manager');
 insert into public.categories(id,name) values(category,'DEMO-'||category);
 insert into public.products(id,establishment_id,category_id,name,original_price,allergens,storage_conditions) values
 (product,business,category,'DEMO pan',10,'Contiene gluten','Conservar en seco'),
 (other_product,other_business,category,'DEMO fruta',8,'Sin alérgenos declarados','Refrigerar');
 perform set_config('request.jwt.claim.sub',buyer::text,true);
 execute 'set local role authenticated';
 select count(*) into n from public.profiles;
 if n<>1 then raise exception 'FAIL profiles isolation'; end if; tests:=tests+1;
 failed:=false; begin insert into public.user_roles(user_id,role) values(buyer,'admin'); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL role escalation'; end if; tests:=tests+1;
 failed:=false; begin update public.profiles set status='suspended' where id=buyer; exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL profile status'; end if; tests:=tests+1;
 failed:=false; begin insert into public.establishment_members(establishment_id,user_id,membership_role) values(business,buyer,'owner'); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL membership escalation'; end if; tests:=tests+1;
 update public.products set name='Attack' where id=product;
 get diagnostics n = row_count;
 if n<>0 then raise exception 'FAIL product ownership'; end if; tests:=tests+1;
 failed:=false; begin perform public.publish_offer(product,5,5,2,now()+interval '1 hour',now()+interval '2 hours',now()+interval '3 hours');
 exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL unauthorized offer'; end if; tests:=tests+1;

 execute 'reset role'; perform set_config('request.jwt.claim.sub',member_id::text,true); execute 'set local role authenticated';
 offer:=public.publish_offer(product,5,5,2,now()+interval '1 hour',now()+interval '2 hours',now()+interval '3 hours');
 delivery_offer:=public.publish_offer(product,5,4,2,now()-interval '1 hour',now()+interval '2 hours',now()+interval '3 hours');
 failed:=false; begin perform public.publish_offer(product,5,11,2,now(),now()+interval '2 hours',now()+interval '3 hours');
 exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL offer price'; end if; tests:=tests+1;
 failed:=false; begin update public.offers set available_quantity=999 where id=offer; exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL direct stock write'; end if; tests:=tests+1;
 execute 'reset role';
 insert into public.offers(product_id,initial_quantity,available_quantity,offer_price,minimum_price,pickup_start,pickup_end,consumption_deadline)
 values(other_product,5,5,4,2,now(),now()+interval '2 hours',now()+interval '3 hours') returning id into other_offer;

 perform set_config('request.jwt.claim.sub',buyer::text,true); execute 'set local role authenticated';
 payload:=jsonb_build_array(jsonb_build_object('offer_id',offer,'quantity',2));
 reservation:=public.create_reservation(payload,request_id,token,true);
 if reservation<>public.create_reservation(payload,request_id,token,true) then raise exception 'FAIL idempotency'; end if; tests:=tests+1;
 select available_quantity into n from public.offers where id=offer;
 if n<>3 then raise exception 'FAIL stock reduction'; end if; tests:=tests+1;
 if (select total from public.reservations where id=reservation)<>10 then raise exception 'FAIL server total'; end if; tests:=tests+1;
 failed:=false; begin perform public.create_reservation(jsonb_build_array(jsonb_build_object('offer_id',offer,'quantity',1)),request_id,token,true);
 exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL changed retry'; end if; tests:=tests+1;
 failed:=false; begin perform public.create_reservation(jsonb_build_array(jsonb_build_object('offer_id',offer,'quantity',9)),gen_random_uuid(),gen_random_uuid(),true);
 exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL overbooking'; end if; tests:=tests+1;
 failed:=false; begin perform public.create_reservation(jsonb_build_array(jsonb_build_object('offer_id',offer,'quantity',1),jsonb_build_object('offer_id',other_offer,'quantity',1)),gen_random_uuid(),gen_random_uuid(),true);
 exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL mixed business'; end if; tests:=tests+1;
 if (select available_quantity from public.offers where id=offer)<>3 then raise exception 'FAIL rollback'; end if; tests:=tests+1;
 failed:=false; begin perform public.create_reservation(payload,gen_random_uuid(),gen_random_uuid(),false);
 exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL food acknowledgement'; end if; tests:=tests+1;
 failed:=false; begin perform 1 from public.pickup_codes; exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL code hash disclosure'; end if; tests:=tests+1;
 failed:=false; begin update public.reservations set total=1 where id=reservation; exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL direct reservation write'; end if; tests:=tests+1;

 execute 'reset role'; perform set_config('request.jwt.claim.sub',stranger::text,true); execute 'set local role authenticated';
 if exists(select 1 from public.reservations where id=reservation) or exists(select 1 from public.reservation_items where reservation_id=reservation) then raise exception 'FAIL reservation isolation'; end if; tests:=tests+1;
 failed:=false; begin perform public.cancel_reservation(reservation); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL outsider cancellation'; end if; tests:=tests+1;
 execute 'reset role'; perform set_config('request.jwt.claim.sub',buyer::text,true); execute 'set local role authenticated';
 perform public.cancel_reservation(reservation); perform public.cancel_reservation(reservation);
 if (select available_quantity from public.offers where id=offer)<>5 then raise exception 'FAIL cancel idempotency'; end if; tests:=tests+1;
 token:=gen_random_uuid();
 delivered:=public.create_reservation(jsonb_build_array(jsonb_build_object('offer_id',delivery_offer,'quantity',1)),gen_random_uuid(),token,true);
 failed:=false; begin perform public.confirm_delivery(delivered,token); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL self delivery'; end if; tests:=tests+1;
 execute 'reset role'; perform set_config('request.jwt.claim.sub',member_id::text,true); execute 'set local role authenticated';
 if not exists(select 1 from public.reservations where id=delivered) then raise exception 'FAIL member visibility'; end if; tests:=tests+1;
 failed:=false; begin perform public.confirm_delivery(delivered,gen_random_uuid()); exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL wrong code'; end if; tests:=tests+1;
 perform public.confirm_delivery(delivered,token);
 if (select status from public.reservations where id=delivered)<>'delivered' then raise exception 'FAIL delivery state'; end if; tests:=tests+1;
 failed:=false; begin perform public.confirm_delivery(delivered,token); exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL code reuse'; end if; tests:=tests+1;
 if not private.can_write_image('product-images',business||'/'||product||'/photo.jpg') or
 private.can_write_image('product-images',other_business||'/'||other_product||'/photo.jpg') or
 private.can_write_image('product-images',business||'/'||product||'/attack.svg') then raise exception 'FAIL storage path'; end if; tests:=tests+1;


 execute 'reset role'; perform set_config('request.jwt.claim.sub',buyer::text,true); execute 'set local role authenticated';
 cancelled:=public.create_reservation(payload,gen_random_uuid(),gen_random_uuid(),true);
 execute 'reset role'; perform set_config('request.jwt.claim.sub',member_id::text,true); execute 'set local role authenticated';
 perform public.set_offer_status(offer,'inactive');
 execute 'reset role'; perform set_config('request.jwt.claim.sub',buyer::text,true); execute 'set local role authenticated';
 perform public.cancel_reservation(cancelled);
 execute 'reset role';
 if (select available_quantity from public.offers where id=offer)<>3 then raise exception 'FAIL inactive stock restored'; end if; tests:=tests+1;
 perform set_config('request.jwt.claim.sub',buyer::text,true); execute 'set local role authenticated';
 failed:=false; begin perform public.create_reservation(payload,gen_random_uuid(),gen_random_uuid(),true); exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL inactive offer reservation'; end if; tests:=tests+1;
 execute 'reset role';
 insert into public.offers(product_id,initial_quantity,available_quantity,offer_price,minimum_price,pickup_start,pickup_end,consumption_deadline)
 values(product,2,2,3,1,now()-interval '3 hours',now()-interval '2 hours',now()-interval '1 hour') returning id into other_offer;
 perform set_config('request.jwt.claim.sub',buyer::text,true); execute 'set local role authenticated';
 failed:=false; begin perform public.create_reservation(jsonb_build_array(jsonb_build_object('offer_id',other_offer,'quantity',1)),gen_random_uuid(),gen_random_uuid(),true); exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL expired offer'; end if; tests:=tests+1;
 failed:=false; begin perform public.create_reservation(jsonb_build_array(jsonb_build_object('offer_id',offer,'quantity',-1)),gen_random_uuid(),gen_random_uuid(),true); exception when invalid_parameter_value then failed:=true; end;
 if not failed then raise exception 'FAIL negative quantity'; end if; tests:=tests+1;
 execute 'reset role'; perform set_config('request.jwt.claim.sub',member_id::text,true); execute 'set local role authenticated';
 update public.products set original_price=12 where id=product;
 if (select unit_price from public.reservation_items where reservation_id=delivered)<>4 or
 (select original_unit_price from public.reservation_items where reservation_id=delivered)<>10 then raise exception 'FAIL frozen prices'; end if; tests:=tests+1;
 failed:=false; begin update public.products set original_price='NaN'::numeric where id=product; exception when check_violation then failed:=true; end;
 if not failed then raise exception 'FAIL NaN price'; end if; tests:=tests+1;
 failed:=false; begin perform public.publish_offer(other_product,2,3,1,now(),now()+interval '1 hour',now()+interval '2 hours'); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL other business publication'; end if; tests:=tests+1;
 execute 'reset role'; perform set_config('request.jwt.claim.sub',admin_id::text,true); execute 'set local role authenticated';
 if not exists(select 1 from public.profiles where id=buyer) or not exists(select 1 from public.reservations where id=reservation) then raise exception 'FAIL authorized admin read'; end if; tests:=tests+1;


 execute 'reset role'; perform set_config('request.jwt.claim.sub',member_id::text,true); execute 'set local role authenticated';
 insert into storage.objects(bucket_id,name) values('product-images',business||'/'||product||'/qa.jpg');
 if not exists(select 1 from storage.objects where name=business||'/'||product||'/qa.jpg') then raise exception 'FAIL authorized storage'; end if; tests:=tests+1;
 failed:=false; begin insert into storage.objects(bucket_id,name) values('product-images',other_business||'/'||other_product||'/qa.jpg'); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL cross business upload'; end if; tests:=tests+1;
 failed:=false; begin insert into storage.objects(bucket_id,name) values('product-images',business||'/'||product||'/qa.svg'); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL SVG upload'; end if; tests:=tests+1;
 failed:=false; begin update storage.objects set name=other_business||'/'||other_product||'/qa.jpg' where name=business||'/'||product||'/qa.jpg'; exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL image ownership move'; end if; tests:=tests+1;
 execute 'reset role'; perform set_config('request.jwt.claim.sub',stranger::text,true); execute 'set local role authenticated';
 failed:=false; begin insert into storage.objects(bucket_id,name) values('establishment-images',business||'/qa.jpg'); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL stranger image upload'; end if; tests:=tests+1;

 execute 'reset role'; update public.profiles set status='suspended' where id=buyer;
 perform set_config('request.jwt.claim.sub',buyer::text,true); execute 'set local role authenticated';
 failed:=false; begin perform public.create_reservation(payload,gen_random_uuid(),gen_random_uuid(),true); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL suspended user'; end if; tests:=tests+1;
 execute 'reset role'; perform set_config('request.jwt.claim.sub','',true); execute 'set local role anon';
 if public.backend_health()<>'resqfood-mvp-v1' then raise exception 'FAIL health'; end if; tests:=tests+1;
 failed:=false; begin perform public.create_reservation(payload,gen_random_uuid(),gen_random_uuid(),true); exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL anon reservation'; end if; tests:=tests+1;
 failed:=false; begin update public.establishments set name='Attack'; exception when insufficient_privilege then failed:=true; end;
 if not failed then raise exception 'FAIL anon write'; end if; tests:=tests+1;
 execute 'reset role';
 if (select count(*) from pg_class c join pg_namespace s on s.oid=c.relnamespace where s.nspname='public' and c.relkind='r' and c.relrowsecurity)<>10 then raise exception 'FAIL RLS'; end if; tests:=tests+1;
 perform set_config('resqfood.test_result',tests::text,true);
end $$;
select current_setting('resqfood.test_result')::integer as assertions_passed, 'fixtures rolled back' as cleanup;
rollback;
