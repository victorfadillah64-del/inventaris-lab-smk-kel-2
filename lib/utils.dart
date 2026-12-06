import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Ubah error apa pun menjadi pesan Bahasa Indonesia yang ramah.
String errMsg(Object e) {
  if (e is AuthException) {
    final m = e.message;
    if (m.contains('Invalid login credentials')) {
      return 'Username/email atau password salah.';
    }
    if (m.contains('already registered') || m.contains('already been registered')) {
      return 'Email sudah terdaftar.';
    }
    if (m.contains('Email not confirmed')) {
      return 'Email belum dikonfirmasi. Matikan "Confirm email" di Supabase (Auth > Providers > Email).';
    }
    if (m.contains('at least')) return 'Password minimal 6 karakter.';
    if (m.contains('invalid') && m.toLowerCase().contains('email')) {
      return 'Format email tidak valid atau domain ditolak Supabase.';
    }
    return m;
  }
  if (e is PostgrestException) {
    if (e.code == '23505') return 'Data duplikat: kode/username sudah digunakan.';
    if (e.code == '23503') return 'Data masih dipakai oleh data lain.';
    if (e.code == '42501') return 'Anda tidak memiliki izin untuk aksi ini.';
    return e.message;
  }
  if (e is StorageException) return e.message;
  final s = e.toString();
  if (s.contains('SocketException') ||
      s.contains('ClientException') ||
      s.contains('Failed host lookup') ||
      s.contains('TimeoutException')) {
    return 'Tidak dapat terhubung ke server. Periksa koneksi internet.';
  }
  return s.replaceFirst('Exception: ', '');
}

final DateFormat _dmy = DateFormat('dd/MM/yyyy');
final DateFormat _iso = DateFormat('yyyy-MM-dd');

String fmtDate(DateTime d) => _dmy.format(d);
String isoDate(DateTime d) => _iso.format(d);

DateTime parseDate(dynamic v) {
  if (v == null) return DateTime.now();
  return DateTime.tryParse(v.toString()) ?? DateTime.now();
}

String? requiredField(String? v, String label) =>
    (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

String? validateUsername(String? v) {
  final s = (v ?? '').trim();
  if (s.isEmpty) return 'Username wajib diisi';
  if (s.length < 3) return 'Username minimal 3 karakter';
  if (!RegExp(r'^[A-Za-z0-9_.]+$').hasMatch(s)) {
    return 'Hanya huruf, angka, titik, dan _';
  }
  return null;
}

String? validatePassword(String? v) {
  if (v == null || v.isEmpty) return 'Password wajib diisi';
  if (v.length < 6) return 'Password minimal 6 karakter';
  return null;
}

String? validateEmailOptional(String? v) {
  final s = (v ?? '').trim();
  if (s.isEmpty) return null;
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) {
    return 'Format email tidak valid';
  }
  return null;
}

String? validatePositiveInt(String? v, {bool allowZero = false}) {
  final n = int.tryParse((v ?? '').trim());
  if (n == null) return 'Masukkan angka yang valid';
  if (n < 0 || (!allowZero && n == 0)) {
    return allowZero ? 'Tidak boleh negatif' : 'Harus lebih dari 0';
  }
  return null;
}

String initials(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts.first.substring(0, 1) + parts.last.substring(0, 1)).toUpperCase();
}
