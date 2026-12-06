-- Data contoh (opsional) untuk demo. Jalankan SETELAH schema.sql.
insert into public.barang (kode, nama, kategori_id, jumlah, kondisi, lokasi, tanggal_pendataan, keterangan)
select v.kode, v.nama, k.id, v.jumlah, v.kondisi, v.lokasi, v.tgl::date, v.ket
from (values
  ('KB-001', 'Mikroskop',   'Alat',       5, 'Baik',      'Laboratorium IPA', '2025-07-10', 'Mikroskop untuk praktikum biologi.'),
  ('LB-010', 'Laptop',      'Elektronik', 30,'Baik',      'Lab PPLG 1',       '2025-07-12', 'Laptop praktik pemrograman.'),
  ('PR-012', 'Proyektor',   'Elektronik', 4, 'Rusak',     'Lab PPLG 2',       '2025-08-01', 'Lampu proyektor perlu diganti.'),
  ('TB-020', 'Tabung Reaksi','Alat',      60,'Baik',      'Laboratorium IPA', '2025-08-15', 'Tabung reaksi kaca 20 ml.'),
  ('BH-030', 'Alkohol 70%', 'Bahan',      10,'Baik',      'Gudang Lab',       '2025-09-02', 'Botol 1 liter.'),
  ('SW-040', 'Switch 24 Port','Elektronik',3,'Perbaikan', 'Lab TKJ',          '2025-09-20', 'Sedang diservis.')
) as v(kode, nama, kat, jumlah, kondisi, lokasi, tgl, ket)
join public.kategori k on k.nama = v.kat
on conflict (kode) do nothing;
