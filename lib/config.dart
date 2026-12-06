/// Konfigurasi dibaca saat build lewat --dart-define, contoh:
///   flutter build apk --release \
///     --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
///     --dart-define=SUPABASE_ANON_KEY=eyJ...
class AppConfig {
  static const String supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: '');
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  /// Domain email "teknis" untuk pengguna yang mendaftar tanpa email.
  /// Jika Supabase menolak domain ini, ganti lewat --dart-define=EMAIL_DOMAIN=...
  static const String emailDomain =
      String.fromEnvironment('EMAIL_DOMAIN', defaultValue: 'smkcibitung1.sch.id');

  static bool get configured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static const String bucketFoto = 'barang-foto';
  static const List<String> kondisiList = ['Baik', 'Rusak', 'Perbaikan'];
}
