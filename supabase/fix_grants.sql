-- Perbaikan error 42501 "permission denied for table profiles".
-- Aman dijalankan berulang kali. RLS tetap membatasi siapa boleh apa.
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
