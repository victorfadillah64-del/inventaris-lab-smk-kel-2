-- =====================================================================
--  Inventaris Laboratorium SMK Cibitung 1 - Skema Database Supabase
--  Jalankan seluruh file ini di Supabase Dashboard > SQL Editor > Run.
--  Aman dijalankan ulang (idempotent).
-- =====================================================================

create extension if not exists pgcrypto;

-- ---------------------------------------------------------------------
-- TABEL
-- ---------------------------------------------------------------------
create table if not exists public.profiles (
  id         uuid primary key references auth.users(id) on delete cascade,
  nama       text not null,
  username   text not null,
  email      text,
  phone      text,
  role       text not null default 'user' check (role in ('admin', 'user')),
  aktif      boolean not null default true,
  created_at timestamptz not null default now()
);
create unique index if not exists profiles_username_key
  on public.profiles (lower(username));

create table if not exists public.kategori (
  id   serial primary key,
  nama text not null unique
);

create table if not exists public.barang (
  id                 uuid primary key default gen_random_uuid(),
  kode               text not null unique,
  nama               text not null,
  kategori_id        int references public.kategori(id) on delete set null,
  jumlah             int  not null default 0 check (jumlah >= 0),
  kondisi            text not null default 'Baik'
                     check (kondisi in ('Baik', 'Rusak', 'Perbaikan')),
  lokasi             text,
  tanggal_pendataan  date not null default current_date,
  keterangan         text,
  foto_url           text,
  created_by         uuid default auth.uid(),
  created_at         timestamptz not null default now(),
  updated_at         timestamptz not null default now()
);
create index if not exists barang_nama_idx on public.barang (lower(nama));

create table if not exists public.mutasi (
  id           uuid primary key default gen_random_uuid(),
  barang_id    uuid references public.barang(id) on delete set null,
  nama_barang  text,
  kode_barang  text,
  jenis        text not null check (jenis in ('masuk', 'keluar')),
  jumlah       int  not null check (jumlah > 0),
  tanggal      date not null default current_date,
  keterangan   text,
  dibuat_oleh  uuid default auth.uid(),
  created_at   timestamptz not null default now()
);
create index if not exists mutasi_tanggal_idx on public.mutasi (tanggal desc);

create table if not exists public.pengaturan (
  key   text primary key,
  value text
);

-- Rahasia aplikasi (kode registrasi admin). RLS aktif tanpa policy =
-- tidak bisa dibaca langsung dari aplikasi, hanya lewat fungsi di bawah.
create table if not exists public.app_secrets (
  key   text primary key,
  value text not null
);

-- ---------------------------------------------------------------------
-- FUNGSI BANTU
-- ---------------------------------------------------------------------
create or replace function public.is_admin()
returns boolean language sql stable security definer
set search_path = public as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and aktif
  );
$$;

create or replace function public.is_active()
returns boolean language sql stable security definer
set search_path = public as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and aktif
  );
$$;

-- ---------------------------------------------------------------------
-- TRIGGER: buat profil saat akun dibuat (registrasi)
-- Peran 'admin' HANYA diberikan bila kode registrasi admin benar.
-- ---------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer
set search_path = public as $$
declare
  v_role text := 'user';
  v_code text;
  v_user text;
  v_meta jsonb := coalesce(new.raw_user_meta_data, '{}'::jsonb);
begin
  v_user := lower(trim(coalesce(v_meta->>'username', '')));
  if v_user = '' then
    raise exception 'Username wajib diisi';
  end if;
  if exists (select 1 from public.profiles where lower(username) = v_user) then
    raise exception 'Username sudah digunakan';
  end if;

  if coalesce(v_meta->>'admin_code', '') <> '' then
    select value into v_code from public.app_secrets where key = 'admin_code';
    if v_code is null or v_code <> v_meta->>'admin_code' then
      raise exception 'Kode registrasi admin salah';
    end if;
    v_role := 'admin';
  end if;

  insert into public.profiles (id, nama, username, email, phone, role)
  values (
    new.id,
    coalesce(nullif(trim(v_meta->>'nama'), ''), v_user),
    v_user,
    new.email,
    nullif(trim(coalesce(v_meta->>'phone', '')), ''),
    v_role
  );
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Pengguna biasa tidak boleh mengubah role / status aktif miliknya sendiri
create or replace function public.guard_profile_update()
returns trigger language plpgsql security definer
set search_path = public as $$
begin
  if not public.is_admin() then
    new.role  := old.role;
    new.aktif := old.aktif;
  end if;
  new.id := old.id;
  return new;
end;
$$;

drop trigger if exists guard_profile_update on public.profiles;
create trigger guard_profile_update
  before update on public.profiles
  for each row execute function public.guard_profile_update();

-- ---------------------------------------------------------------------
-- TRIGGER: updated_at barang
-- ---------------------------------------------------------------------
create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists barang_touch on public.barang;
create trigger barang_touch
  before update on public.barang
  for each row execute function public.touch_updated_at();

-- ---------------------------------------------------------------------
-- TRIGGER: mutasi otomatis menambah / mengurangi stok barang
-- ---------------------------------------------------------------------
create or replace function public.mutasi_before_insert()
returns trigger language plpgsql security definer
set search_path = public as $$
declare
  v_stok int;
  v_nama text;
  v_kode text;
begin
  select jumlah, nama, kode into v_stok, v_nama, v_kode
  from public.barang where id = new.barang_id for update;
  if not found then
    raise exception 'Barang tidak ditemukan';
  end if;

  new.nama_barang := v_nama;
  new.kode_barang := v_kode;

  if new.jenis = 'masuk' then
    update public.barang set jumlah = jumlah + new.jumlah where id = new.barang_id;
  else
    if v_stok < new.jumlah then
      raise exception 'Stok tidak cukup (tersisa % unit)', v_stok;
    end if;
    update public.barang set jumlah = jumlah - new.jumlah where id = new.barang_id;
  end if;
  return new;
end;
$$;

create or replace function public.mutasi_before_delete()
returns trigger language plpgsql security definer
set search_path = public as $$
begin
  -- Menghapus riwayat mutasi mengembalikan stok seperti sebelum mutasi.
  if old.barang_id is not null then
    if old.jenis = 'masuk' then
      update public.barang set jumlah = jumlah - old.jumlah where id = old.barang_id;
    else
      update public.barang set jumlah = jumlah + old.jumlah where id = old.barang_id;
    end if;
  end if;
  return old;
end;
$$;

drop trigger if exists mutasi_ins on public.mutasi;
create trigger mutasi_ins before insert on public.mutasi
  for each row execute function public.mutasi_before_insert();

drop trigger if exists mutasi_del on public.mutasi;
create trigger mutasi_del before delete on public.mutasi
  for each row execute function public.mutasi_before_delete();

-- ---------------------------------------------------------------------
-- FUNGSI RPC
-- ---------------------------------------------------------------------
-- Login memakai username: cari email dari username (boleh dipanggil anon)
create or replace function public.email_dari_username(p_username text)
returns text language sql stable security definer
set search_path = public as $$
  select email from public.profiles
  where lower(username) = lower(trim(p_username)) limit 1;
$$;

create or replace function public.username_tersedia(p_username text)
returns boolean language sql stable security definer
set search_path = public as $$
  select not exists (
    select 1 from public.profiles where lower(username) = lower(trim(p_username))
  );
$$;

create or replace function public.cek_kode_admin(p_kode text)
returns boolean language sql stable security definer
set search_path = public as $$
  select coalesce(
    (select value = p_kode from public.app_secrets where key = 'admin_code'),
    false);
$$;

create or replace function public.get_admin_code()
returns text language plpgsql stable security definer
set search_path = public as $$
declare v text;
begin
  if not public.is_admin() then raise exception 'Hanya admin'; end if;
  select value into v from public.app_secrets where key = 'admin_code';
  return v;
end;
$$;

create or replace function public.set_admin_code(p_kode text)
returns void language plpgsql security definer
set search_path = public as $$
begin
  if not public.is_admin() then raise exception 'Hanya admin'; end if;
  if length(trim(coalesce(p_kode, ''))) < 6 then
    raise exception 'Kode minimal 6 karakter';
  end if;
  insert into public.app_secrets (key, value) values ('admin_code', trim(p_kode))
  on conflict (key) do update set value = excluded.value;
end;
$$;

create or replace function public.admin_delete_user(p_uid uuid)
returns void language plpgsql security definer
set search_path = public, auth as $$
begin
  if not public.is_admin() then raise exception 'Hanya admin'; end if;
  if p_uid = auth.uid() then raise exception 'Tidak dapat menghapus akun sendiri'; end if;
  delete from auth.users where id = p_uid;
end;
$$;

revoke execute on function public.get_admin_code()          from public, anon;
revoke execute on function public.set_admin_code(text)      from public, anon;
revoke execute on function public.admin_delete_user(uuid)   from public, anon;
grant  execute on function public.get_admin_code()          to authenticated;
grant  execute on function public.set_admin_code(text)      to authenticated;
grant  execute on function public.admin_delete_user(uuid)   to authenticated;
grant  execute on function public.email_dari_username(text) to anon, authenticated;
grant  execute on function public.username_tersedia(text)   to anon, authenticated;
grant  execute on function public.cek_kode_admin(text)      to anon, authenticated;

-- ---------------------------------------------------------------------
-- ROW LEVEL SECURITY
-- ---------------------------------------------------------------------
alter table public.profiles    enable row level security;
alter table public.kategori    enable row level security;
alter table public.barang      enable row level security;
alter table public.mutasi      enable row level security;
alter table public.pengaturan  enable row level security;
alter table public.app_secrets enable row level security;

-- profiles
drop policy if exists profiles_select on public.profiles;
create policy profiles_select on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_admin());
drop policy if exists profiles_update on public.profiles;
create policy profiles_update on public.profiles for update to authenticated
  using (id = auth.uid() or public.is_admin())
  with check (id = auth.uid() or public.is_admin());

-- kategori
drop policy if exists kategori_select on public.kategori;
create policy kategori_select on public.kategori for select to authenticated
  using (public.is_active());
drop policy if exists kategori_admin on public.kategori;
create policy kategori_admin on public.kategori for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- barang
drop policy if exists barang_select on public.barang;
create policy barang_select on public.barang for select to authenticated
  using (public.is_active());
drop policy if exists barang_admin on public.barang;
create policy barang_admin on public.barang for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- mutasi (tidak ada UPDATE: koreksi dilakukan dengan hapus + tambah ulang)
drop policy if exists mutasi_select on public.mutasi;
create policy mutasi_select on public.mutasi for select to authenticated
  using (public.is_active());
drop policy if exists mutasi_insert on public.mutasi;
create policy mutasi_insert on public.mutasi for insert to authenticated
  with check (public.is_admin());
drop policy if exists mutasi_delete on public.mutasi;
create policy mutasi_delete on public.mutasi for delete to authenticated
  using (public.is_admin());

-- pengaturan
drop policy if exists pengaturan_select on public.pengaturan;
create policy pengaturan_select on public.pengaturan for select
  using (true);
drop policy if exists pengaturan_admin on public.pengaturan;
create policy pengaturan_admin on public.pengaturan for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- ---------------------------------------------------------------------
-- STORAGE: bucket foto barang
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public)
values ('barang-foto', 'barang-foto', true)
on conflict (id) do nothing;

drop policy if exists foto_read on storage.objects;
create policy foto_read on storage.objects for select
  using (bucket_id = 'barang-foto');
drop policy if exists foto_insert on storage.objects;
create policy foto_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'barang-foto' and public.is_admin());
drop policy if exists foto_update on storage.objects;
create policy foto_update on storage.objects for update to authenticated
  using (bucket_id = 'barang-foto' and public.is_admin());
drop policy if exists foto_delete on storage.objects;
create policy foto_delete on storage.objects for delete to authenticated
  using (bucket_id = 'barang-foto' and public.is_admin());

-- ---------------------------------------------------------------------
-- DATA AWAL
-- ---------------------------------------------------------------------
insert into public.kategori (nama) values
  ('Alat'), ('Bahan'), ('Elektronik'), ('Furnitur'), ('Lainnya')
on conflict (nama) do nothing;

insert into public.pengaturan (key, value) values
  ('nama_aplikasi', 'Inventaris Laboratorium'),
  ('nama_sekolah',  'SMK Cibitung 1')
on conflict (key) do nothing;

-- GANTI kode ini setelah login pertama (Pengaturan > Keamanan > Kode Registrasi Admin)
insert into public.app_secrets (key, value) values
  ('admin_code', 'SMKC1-ADMIN-2026')
on conflict (key) do nothing;

-- ===== Hak akses tabel (wajib di Supabase baru) =====
grant usage on schema public to anon, authenticated;

grant select, insert, update, delete on public.profiles   to authenticated;
grant select, insert, update, delete on public.kategori   to authenticated;
grant select, insert, update, delete on public.barang     to authenticated;
grant select, insert, update, delete on public.mutasi     to authenticated;
grant select, insert, update, delete on public.pengaturan to authenticated;

-- Halaman login/daftar (belum login) hanya perlu membaca pengaturan identitas
grant select on public.pengaturan to anon;

-- app_secrets sengaja TIDAK diberi akses (kode admin diakses lewat fungsi saja)
revoke all on public.app_secrets from anon, authenticated;

grant usage, select on all sequences in schema public to authenticated;
