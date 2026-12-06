import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../models/models.dart';
import '../utils.dart';
import 'data_bus.dart';

SupabaseClient get _sb => Supabase.instance.client;

class Repo {
  // ---------------------------------------------------------------- Kategori
  static Future<List<Kategori>> kategori() async {
    final r = await _sb.from('kategori').select().order('nama');
    return r.map<Kategori>((m) => Kategori.fromMap(m)).toList();
  }

  // ------------------------------------------------------------------ Barang
  static Future<List<Barang>> barang() async {
    final r = await _sb
        .from('barang')
        .select('*, kategori(nama)')
        .order('created_at', ascending: false);
    return r.map<Barang>((m) => Barang.fromMap(m)).toList();
  }

  static Future<Barang> barangById(String id) async {
    final m = await _sb.from('barang').select('*, kategori(nama)').eq('id', id).single();
    return Barang.fromMap(m);
  }

  static Map<String, dynamic> _barangMap({
    required String kode,
    required String nama,
    required int? kategoriId,
    required int jumlah,
    required String kondisi,
    required String? lokasi,
    required DateTime tanggal,
    required String? keterangan,
    required String? fotoUrl,
  }) =>
      {
        'kode': kode.trim(),
        'nama': nama.trim(),
        'kategori_id': kategoriId,
        'jumlah': jumlah,
        'kondisi': kondisi,
        'lokasi': (lokasi ?? '').trim().isEmpty ? null : lokasi!.trim(),
        'tanggal_pendataan': isoDate(tanggal),
        'keterangan': (keterangan ?? '').trim().isEmpty ? null : keterangan!.trim(),
        'foto_url': fotoUrl,
      };

  static Future<void> addBarang({
    required String kode,
    required String nama,
    required int? kategoriId,
    required int jumlah,
    required String kondisi,
    String? lokasi,
    required DateTime tanggal,
    String? keterangan,
    String? fotoUrl,
  }) async {
    await _sb.from('barang').insert(_barangMap(
        kode: kode,
        nama: nama,
        kategoriId: kategoriId,
        jumlah: jumlah,
        kondisi: kondisi,
        lokasi: lokasi,
        tanggal: tanggal,
        keterangan: keterangan,
        fotoUrl: fotoUrl));
    DataBus.instance.bump();
  }

  static Future<void> updateBarang(
    String id, {
    required String kode,
    required String nama,
    required int? kategoriId,
    required int jumlah,
    required String kondisi,
    String? lokasi,
    required DateTime tanggal,
    String? keterangan,
    String? fotoUrl,
  }) async {
    await _sb.from('barang').update(_barangMap(
        kode: kode,
        nama: nama,
        kategoriId: kategoriId,
        jumlah: jumlah,
        kondisi: kondisi,
        lokasi: lokasi,
        tanggal: tanggal,
        keterangan: keterangan,
        fotoUrl: fotoUrl)).eq('id', id);
    DataBus.instance.bump();
  }

  static Future<void> deleteBarang(String id) async {
    await _sb.from('barang').delete().eq('id', id);
    DataBus.instance.bump();
  }

  static Future<String> uploadFoto(Uint8List bytes, String fileName) async {
    var ext = fileName.contains('.') ? fileName.split('.').last.toLowerCase() : 'jpg';
    if (!['jpg', 'jpeg', 'png', 'webp'].contains(ext)) ext = 'jpg';
    final type = ext == 'jpg' ? 'image/jpeg' : 'image/$ext';
    final path = '${DateTime.now().millisecondsSinceEpoch}.$ext';
    await _sb.storage.from(AppConfig.bucketFoto).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: type, upsert: true),
        );
    return _sb.storage.from(AppConfig.bucketFoto).getPublicUrl(path);
  }

  // ------------------------------------------------------------------ Mutasi
  static Future<List<Mutasi>> mutasi() async {
    final r = await _sb
        .from('mutasi')
        .select()
        .order('tanggal', ascending: false)
        .order('created_at', ascending: false);
    return r.map<Mutasi>((m) => Mutasi.fromMap(m)).toList();
  }

  static Future<void> addMutasi({
    required String barangId,
    required String jenis,
    required int jumlah,
    required DateTime tanggal,
    String? keterangan,
  }) async {
    await _sb.from('mutasi').insert({
      'barang_id': barangId,
      'jenis': jenis,
      'jumlah': jumlah,
      'tanggal': isoDate(tanggal),
      'keterangan': (keterangan ?? '').trim().isEmpty ? null : keterangan!.trim(),
    });
    DataBus.instance.bump();
  }

  static Future<void> deleteMutasi(String id) async {
    await _sb.from('mutasi').delete().eq('id', id);
    DataBus.instance.bump();
  }

  // -------------------------------------------------------------- Pengaturan
  static Future<Map<String, String>> settings() async {
    final r = await _sb.from('pengaturan').select();
    return {
      for (final m in r) m['key'] as String: (m['value'] as String?) ?? '',
    };
  }

  static Future<void> setSetting(String key, String value) async {
    await _sb.from('pengaturan').upsert({'key': key, 'value': value});
    DataBus.instance.bump();
  }

  static Future<String> getAdminCode() async {
    final r = await _sb.rpc('get_admin_code');
    return (r as String?) ?? '';
  }

  static Future<void> setAdminCode(String kode) async {
    await _sb.rpc('set_admin_code', params: {'p_kode': kode});
  }

  // ---------------------------------------------------------------- Pengguna
  static Future<List<Profile>> users() async {
    final r = await _sb.from('profiles').select().order('created_at', ascending: false);
    return r.map<Profile>((m) => Profile.fromMap(m)).toList();
  }

  static Future<void> updateUser(
    String id, {
    required String nama,
    String? phone,
    required String role,
    required bool aktif,
  }) async {
    await _sb.from('profiles').update({
      'nama': nama.trim(),
      'phone': (phone ?? '').trim().isEmpty ? null : phone!.trim(),
      'role': role,
      'aktif': aktif,
    }).eq('id', id);
    DataBus.instance.bump();
  }

  static Future<void> deleteUser(String id) async {
    await _sb.rpc('admin_delete_user', params: {'p_uid': id});
    DataBus.instance.bump();
  }

  /// Admin membuat akun baru. Memakai klien kedua (tanpa menyimpan sesi)
  /// agar sesi admin yang sedang login tidak berganti.
  static Future<void> createUser({
    required String nama,
    required String username,
    required String password,
    String? email,
    String? phone,
    required String role,
  }) async {
    final uname = username.trim().toLowerCase();
    final tersedia = await _sb.rpc('username_tersedia', params: {'p_username': uname});
    if (tersedia != true) throw Exception('Username sudah digunakan');

    final temp = SupabaseClient(
      AppConfig.supabaseUrl,
      AppConfig.supabaseAnonKey,
      authOptions: const AuthClientOptions(autoRefreshToken: false),
    );
    try {
      final mail = (email == null || email.trim().isEmpty)
          ? '$uname@${AppConfig.emailDomain}'
          : email.trim();
      final res = await temp.auth.signUp(
        email: mail,
        password: password,
        data: {
          'nama': nama.trim(),
          'username': uname,
          'phone': (phone ?? '').trim(),
        },
      );
      final newId = res.user?.id;
      if (newId == null) throw Exception('Gagal membuat akun');
      if (role == 'admin') {
        await _sb.from('profiles').update({'role': 'admin'}).eq('id', newId);
      }
    } finally {
      await temp.dispose();
    }
    DataBus.instance.bump();
  }
}
