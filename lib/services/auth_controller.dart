import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../models/models.dart';

class AuthController extends ChangeNotifier {
  final SupabaseClient _sb = Supabase.instance.client;

  Profile? profile;
  bool initializing = true;

  Future<void> init() async {
    try {
      if (_sb.auth.currentSession != null) {
        await _loadProfile();
      }
    } catch (_) {
      profile = null;
    }
    initializing = false;
    notifyListeners();
  }

  Future<void> _loadProfile() async {
    final user = _sb.auth.currentUser;
    if (user == null) throw Exception('Sesi tidak ditemukan');
    final m = await _sb.from('profiles').select().eq('id', user.id).maybeSingle();
    if (m == null) throw Exception('Profil pengguna tidak ditemukan');
    final p = Profile.fromMap(m);
    if (!p.aktif) {
      await _sb.auth.signOut();
      throw Exception('Akun dinonaktifkan. Hubungi administrator.');
    }
    profile = p;
  }

  Future<void> refreshProfile() async {
    await _loadProfile();
    notifyListeners();
  }

  /// [identifier] boleh username atau email.
  Future<void> signIn(String identifier, String password,
      {required bool adminMode}) async {
    var email = identifier.trim();
    if (!email.contains('@')) {
      final r = await _sb.rpc('email_dari_username', params: {'p_username': email});
      if (r == null) throw Exception('Username tidak ditemukan');
      email = r as String;
    }
    await _sb.auth.signInWithPassword(email: email, password: password);
    try {
      await _loadProfile();
    } catch (e) {
      await _sb.auth.signOut();
      rethrow;
    }
    if (adminMode && !(profile?.isAdmin ?? false)) {
      await _sb.auth.signOut();
      profile = null;
      throw Exception('Akun ini bukan administrator. Gunakan Login User.');
    }
    notifyListeners();
  }

  Future<void> signUp({
    required String nama,
    required String username,
    required String password,
    String? email,
    String? phone,
    String? adminCode,
  }) async {
    final uname = username.trim().toLowerCase();
    final tersedia = await _sb.rpc('username_tersedia', params: {'p_username': uname});
    if (tersedia != true) throw Exception('Username sudah digunakan');

    final code = (adminCode ?? '').trim();
    if (code.isNotEmpty) {
      final ok = await _sb.rpc('cek_kode_admin', params: {'p_kode': code});
      if (ok != true) throw Exception('Kode registrasi admin salah');
    }

    final mail = (email == null || email.trim().isEmpty)
        ? '$uname@${AppConfig.emailDomain}'
        : email.trim();

    final res = await _sb.auth.signUp(
      email: mail,
      password: password,
      data: {
        'nama': nama.trim(),
        'username': uname,
        'phone': (phone ?? '').trim(),
        if (code.isNotEmpty) 'admin_code': code,
      },
    );
    if (res.session == null) {
      throw Exception(
          'Akun dibuat, tetapi Supabase meminta konfirmasi email. Nonaktifkan "Confirm email" di Auth > Providers > Email.');
    }
    try {
      await _loadProfile();
    } catch (e) {
      await _sb.auth.signOut();
      rethrow;
    }
    notifyListeners();
  }

  Future<void> signOut() async {
    try {
      await _sb.auth.signOut();
    } catch (_) {}
    profile = null;
    notifyListeners();
  }

  Future<void> updateMyProfile({required String nama, String? phone}) async {
    final p = profile;
    if (p == null) return;
    await _sb.from('profiles').update({
      'nama': nama.trim(),
      'phone': (phone ?? '').trim().isEmpty ? null : phone!.trim(),
    }).eq('id', p.id);
    await _loadProfile();
    notifyListeners();
  }

  Future<void> changePassword(String newPassword) async {
    await _sb.auth.updateUser(UserAttributes(password: newPassword));
  }

  /// Verifikasi password lama dengan login ulang (tanpa mengubah profil).
  Future<void> verifyPassword(String password) async {
    final email = _sb.auth.currentUser?.email;
    if (email == null) throw Exception('Sesi tidak ditemukan');
    await _sb.auth.signInWithPassword(email: email, password: password);
  }
}
