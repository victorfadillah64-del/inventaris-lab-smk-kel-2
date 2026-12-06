import '../utils.dart';

class Profile {
  final String id;
  final String nama;
  final String username;
  final String? email;
  final String? phone;
  final String role;
  final bool aktif;

  const Profile({
    required this.id,
    required this.nama,
    required this.username,
    this.email,
    this.phone,
    required this.role,
    required this.aktif,
  });

  bool get isAdmin => role == 'admin';

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
        id: m['id'] as String,
        nama: (m['nama'] as String?) ?? '',
        username: (m['username'] as String?) ?? '',
        email: m['email'] as String?,
        phone: m['phone'] as String?,
        role: (m['role'] as String?) ?? 'user',
        aktif: (m['aktif'] as bool?) ?? true,
      );
}

class Kategori {
  final int id;
  final String nama;
  const Kategori({required this.id, required this.nama});

  factory Kategori.fromMap(Map<String, dynamic> m) =>
      Kategori(id: (m['id'] as num).toInt(), nama: m['nama'] as String);
}

class Barang {
  final String id;
  final String kode;
  final String nama;
  final int? kategoriId;
  final String? kategoriNama;
  final int jumlah;
  final String kondisi;
  final String? lokasi;
  final DateTime tanggal;
  final String? keterangan;
  final String? fotoUrl;
  final DateTime? createdAt;

  const Barang({
    required this.id,
    required this.kode,
    required this.nama,
    this.kategoriId,
    this.kategoriNama,
    required this.jumlah,
    required this.kondisi,
    this.lokasi,
    required this.tanggal,
    this.keterangan,
    this.fotoUrl,
    this.createdAt,
  });

  factory Barang.fromMap(Map<String, dynamic> m) {
    final kat = m['kategori'];
    return Barang(
      id: m['id'] as String,
      kode: (m['kode'] as String?) ?? '',
      nama: (m['nama'] as String?) ?? '',
      kategoriId: (m['kategori_id'] as num?)?.toInt(),
      kategoriNama: kat is Map ? kat['nama'] as String? : null,
      jumlah: (m['jumlah'] as num?)?.toInt() ?? 0,
      kondisi: (m['kondisi'] as String?) ?? 'Baik',
      lokasi: m['lokasi'] as String?,
      tanggal: parseDate(m['tanggal_pendataan']),
      keterangan: m['keterangan'] as String?,
      fotoUrl: m['foto_url'] as String?,
      createdAt: m['created_at'] == null
          ? null
          : DateTime.tryParse(m['created_at'].toString()),
    );
  }
}

class Mutasi {
  final String id;
  final String? barangId;
  final String namaBarang;
  final String kodeBarang;
  final String jenis; // 'masuk' | 'keluar'
  final int jumlah;
  final DateTime tanggal;
  final String? keterangan;

  const Mutasi({
    required this.id,
    this.barangId,
    required this.namaBarang,
    required this.kodeBarang,
    required this.jenis,
    required this.jumlah,
    required this.tanggal,
    this.keterangan,
  });

  bool get masuk => jenis == 'masuk';

  factory Mutasi.fromMap(Map<String, dynamic> m) => Mutasi(
        id: m['id'] as String,
        barangId: m['barang_id'] as String?,
        namaBarang: (m['nama_barang'] as String?) ?? '(barang dihapus)',
        kodeBarang: (m['kode_barang'] as String?) ?? '-',
        jenis: (m['jenis'] as String?) ?? 'masuk',
        jumlah: (m['jumlah'] as num?)?.toInt() ?? 0,
        tanggal: parseDate(m['tanggal']),
        keterangan: m['keterangan'] as String?,
      );
}

/// Ringkasan jumlah unit barang per kondisi.
class InvStats {
  final int total;
  final int baik;
  final int rusak;
  final int perbaikan;
  final int jenis; // jumlah jenis barang (baris)

  const InvStats(
      {required this.total,
      required this.baik,
      required this.rusak,
      required this.perbaikan,
      required this.jenis});

  factory InvStats.from(Iterable<Barang> items) {
    var baik = 0, rusak = 0, perbaikan = 0, jenis = 0;
    for (final b in items) {
      jenis++;
      switch (b.kondisi) {
        case 'Rusak':
          rusak += b.jumlah;
          break;
        case 'Perbaikan':
          perbaikan += b.jumlah;
          break;
        default:
          baik += b.jumlah;
      }
    }
    return InvStats(
        total: baik + rusak + perbaikan,
        baik: baik,
        rusak: rusak,
        perbaikan: perbaikan,
        jenis: jenis);
  }
}

/// Laporan inventaris untuk satu periode (tahun).
class LaporanData {
  final int periode;
  final List<Barang> items; // barang yang sudah terdata sampai akhir periode
  final InvStats stats;
  final int mutasiMasuk;
  final int mutasiKeluar;

  const LaporanData({
    required this.periode,
    required this.items,
    required this.stats,
    required this.mutasiMasuk,
    required this.mutasiKeluar,
  });

  static LaporanData build(int periode, List<Barang> semua, List<Mutasi> mutasi) {
    final items = semua.where((b) => b.tanggal.year <= periode).toList();
    var masuk = 0, keluar = 0;
    for (final m in mutasi) {
      if (m.tanggal.year != periode) continue;
      if (m.masuk) {
        masuk += m.jumlah;
      } else {
        keluar += m.jumlah;
      }
    }
    return LaporanData(
      periode: periode,
      items: items,
      stats: InvStats.from(items),
      mutasiMasuk: masuk,
      mutasiKeluar: keluar,
    );
  }
}
