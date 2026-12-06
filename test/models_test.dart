import 'package:flutter_test/flutter_test.dart';
import 'package:inventaris_lab/models/models.dart';
import 'package:inventaris_lab/utils.dart';

Map<String, dynamic> _b(String kode, int jumlah, String kondisi, String tgl,
        {String kat = 'Alat'}) =>
    {
      'id': kode,
      'kode': kode,
      'nama': 'Barang $kode',
      'kategori_id': 1,
      'kategori': {'nama': kat},
      'jumlah': jumlah,
      'kondisi': kondisi,
      'lokasi': 'Lab',
      'tanggal_pendataan': tgl,
      'keterangan': null,
      'foto_url': null,
      'created_at': '2025-07-10T08:00:00Z',
    };

void main() {
  group('Barang & InvStats', () {
    test('fromMap membaca kategori bersarang dan tanggal', () {
      final b = Barang.fromMap(_b('KB-001', 5, 'Baik', '2025-07-10'));
      expect(b.kategoriNama, 'Alat');
      expect(b.jumlah, 5);
      expect(b.tanggal.year, 2025);
      expect(b.tanggal.month, 7);
      expect(b.tanggal.day, 10);
    });

    test('InvStats menjumlahkan unit per kondisi', () {
      final items = [
        Barang.fromMap(_b('A', 95, 'Baik', '2025-01-01')),
        Barang.fromMap(_b('B', 15, 'Rusak', '2025-01-01')),
        Barang.fromMap(_b('C', 10, 'Perbaikan', '2025-01-01')),
      ];
      final s = InvStats.from(items);
      expect(s.total, 120);
      expect(s.baik, 95);
      expect(s.rusak, 15);
      expect(s.perbaikan, 10);
      expect(s.jenis, 3);
    });

    test('InvStats kosong', () {
      final s = InvStats.from(const []);
      expect(s.total, 0);
      expect(s.jenis, 0);
    });
  });

  group('LaporanData', () {
    final barang = [
      Barang.fromMap(_b('A', 10, 'Baik', '2024-03-01')),
      Barang.fromMap(_b('B', 4, 'Rusak', '2025-05-01')),
      Barang.fromMap(_b('C', 2, 'Perbaikan', '2026-01-01')),
    ];
    final mutasi = [
      Mutasi.fromMap({
        'id': '1', 'jenis': 'masuk', 'jumlah': 5, 'tanggal': '2025-02-01',
        'nama_barang': 'A', 'kode_barang': 'A'
      }),
      Mutasi.fromMap({
        'id': '2', 'jenis': 'keluar', 'jumlah': 2, 'tanggal': '2025-06-01',
        'nama_barang': 'A', 'kode_barang': 'A'
      }),
      Mutasi.fromMap({
        'id': '3', 'jenis': 'masuk', 'jumlah': 9, 'tanggal': '2024-06-01',
        'nama_barang': 'A', 'kode_barang': 'A'
      }),
    ];

    test('hanya barang sampai akhir periode dan mutasi tahun periode', () {
      final d = LaporanData.build(2025, barang, mutasi);
      expect(d.items.length, 2);
      expect(d.stats.total, 14);
      expect(d.mutasiMasuk, 5);
      expect(d.mutasiKeluar, 2);
    });

    test('periode awal', () {
      final d = LaporanData.build(2024, barang, mutasi);
      expect(d.items.length, 1);
      expect(d.mutasiMasuk, 9);
      expect(d.mutasiKeluar, 0);
    });
  });

  group('Mutasi & Profile', () {
    test('Mutasi default barang dihapus', () {
      final m = Mutasi.fromMap({'id': 'x', 'jenis': 'keluar', 'jumlah': 1, 'tanggal': '2025-01-01'});
      expect(m.namaBarang, '(barang dihapus)');
      expect(m.masuk, false);
    });

    test('Profile.isAdmin', () {
      final a = Profile.fromMap({'id': '1', 'nama': 'A', 'username': 'a', 'role': 'admin', 'aktif': true});
      final u = Profile.fromMap({'id': '2', 'nama': 'U', 'username': 'u', 'role': 'user', 'aktif': false});
      expect(a.isAdmin, true);
      expect(u.isAdmin, false);
      expect(u.aktif, false);
    });
  });

  group('Validator', () {
    test('username', () {
      expect(validateUsername(''), isNotNull);
      expect(validateUsername('ab'), isNotNull);
      expect(validateUsername('budi 123'), isNotNull);
      expect(validateUsername('budi_123'), isNull);
    });

    test('password', () {
      expect(validatePassword('12345'), isNotNull);
      expect(validatePassword('123456'), isNull);
    });

    test('email opsional', () {
      expect(validateEmailOptional(''), isNull);
      expect(validateEmailOptional('abc'), isNotNull);
      expect(validateEmailOptional('a@b.id'), isNull);
    });

    test('angka positif', () {
      expect(validatePositiveInt('0'), isNotNull);
      expect(validatePositiveInt('0', allowZero: true), isNull);
      expect(validatePositiveInt('-1', allowZero: true), isNotNull);
      expect(validatePositiveInt('abc'), isNotNull);
      expect(validatePositiveInt('3'), isNull);
    });

    test('initials & tanggal', () {
      expect(initials('Budi Santoso'), 'BS');
      expect(initials('admin'), 'A');
      expect(initials('  '), '?');
      expect(fmtDate(DateTime(2025, 7, 1)), '01/07/2025');
      expect(isoDate(DateTime(2025, 7, 1)), '2025-07-01');
    });
  });
}
