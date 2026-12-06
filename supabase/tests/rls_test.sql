\set ON_ERROR_STOP off
\pset format unaligned
\pset tuples_only on
-- signups
insert into auth.users(id,email,raw_user_meta_data) values ('00000000-0000-0000-0000-0000000000a1','admin@x.id','{"nama":"Ahmad Fauzi","username":"Admin001","admin_code":"SMKC1-ADMIN-2026"}');
insert into auth.users(id,email,raw_user_meta_data) values ('00000000-0000-0000-0000-0000000000b1','budi@x.id','{"nama":"Budi","username":"budi123"}');
\echo '--- EXPECT ERROR wrong code'
insert into auth.users(id,email,raw_user_meta_data) values (gen_random_uuid(),'bad@x.id','{"username":"bad","admin_code":"salah"}');
\echo '--- EXPECT ERROR duplicate username (case-insens)'
insert into auth.users(id,email,raw_user_meta_data) values (gen_random_uuid(),'dup@x.id','{"username":"BUDI123"}');
\echo '--- EXPECT ERROR role escalation via metadata ignored (role must be user)'
insert into auth.users(id,email,raw_user_meta_data) values ('00000000-0000-0000-0000-0000000000c1','c@x.id','{"username":"cc","role":"admin"}');
select username||':'||role from profiles order by username;

\echo '--- anon rpc'
set role anon;
select public.email_dari_username('ADMIN001'), public.username_tersedia('budi123'), public.cek_kode_admin('x'), public.cek_kode_admin('SMKC1-ADMIN-2026');
\echo '--- EXPECT ERROR anon cannot read barang / get_admin_code'
select count(*) from barang;
select public.get_admin_code();
reset role;

\echo '--- USER'
set role authenticated; set request.jwt.claim.sub='00000000-0000-0000-0000-0000000000b1';
select 'user sees barang: '||count(*) from barang;
\echo '--- EXPECT ERROR (RLS) user insert barang'
insert into barang(kode,nama,jumlah) values ('X1','x',1);
update profiles set role='admin' where id=auth.uid();
select 'user role after self-promote attempt: '||role from profiles where id=auth.uid();
select 'user sees profiles count (expect 1): '||count(*) from profiles;
\echo '--- EXPECT ERROR user read secrets'
select * from app_secrets;
\echo '--- EXPECT ERROR user mutasi insert'
insert into mutasi(barang_id,jenis,jumlah) select id,'masuk',1 from barang limit 1;
reset role;

\echo '--- ADMIN'
set role authenticated; set request.jwt.claim.sub='00000000-0000-0000-0000-0000000000a1';
insert into barang(kode,nama,kategori_id,jumlah,kondisi) values ('MK-1','Mikroskop',1,5,'Baik') returning kode;
insert into mutasi(barang_id,jenis,jumlah) select id,'masuk',3 from barang where kode='MK-1';
select 'stok after masuk 3 (8): '||jumlah from barang where kode='MK-1';
insert into mutasi(barang_id,jenis,jumlah) select id,'keluar',2 from barang where kode='MK-1';
select 'stok after keluar 2 (6): '||jumlah from barang where kode='MK-1';
\echo '--- EXPECT ERROR stok tidak cukup'
insert into mutasi(barang_id,jenis,jumlah) select id,'keluar',99 from barang where kode='MK-1';
select 'mutasi snapshot: '||nama_barang||'/'||kode_barang||'/'||jenis from mutasi order by created_at limit 1;
delete from mutasi where jenis='keluar';
select 'stok after deleting keluar (8): '||jumlah from barang where kode='MK-1';
select 'admin sees profiles (3): '||count(*) from profiles;
update profiles set aktif=false where username='budi123';
select 'admin code: '||public.get_admin_code();
select public.set_admin_code('BARU-KODE-1'); select public.get_admin_code();
\echo '--- EXPECT ERROR delete self'
select public.admin_delete_user('00000000-0000-0000-0000-0000000000a1');
select public.admin_delete_user('00000000-0000-0000-0000-0000000000c1');
select 'profiles after delete (2): '||count(*) from profiles;
reset role;

\echo '--- inactive user blocked'
set role authenticated; set request.jwt.claim.sub='00000000-0000-0000-0000-0000000000b1';
select 'inactive user barang visible (0): '||count(*) from barang;
reset role;
\echo '--- delete barang keeps history'
delete from barang where kode='MK-1';
select 'mutasi kept: '||count(*)||' barang_id null: '||count(*) filter (where barang_id is null) from mutasi;
