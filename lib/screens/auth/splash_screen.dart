import 'package:flutter/material.dart';

import '../../theme.dart';
import '../../widgets/common.dart';

class SplashScreen extends StatelessWidget {
  final bool admin;
  const SplashScreen({super.key, this.admin = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.navy, AppColors.navyDark],
          ),
        ),
        child: SafeArea(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const AppLogo(size: 130),
            const SizedBox(height: 24),
            const Text('INVENTARIS\nLABORATORIUM',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5)),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
              decoration: BoxDecoration(
                  color: AppColors.orange, borderRadius: BorderRadius.circular(8)),
              child: Text(admin ? 'ADMIN PANEL' : 'SMK CIBITUNG 1',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
            ),
            const SizedBox(height: 56),
            const SizedBox(
                height: 34,
                width: 34,
                child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white70)),
            const SizedBox(height: 14),
            const Text('Memuat aplikasi...',
                style: TextStyle(color: Colors.white70, fontSize: 13)),
          ]),
        ),
      ),
    );
  }
}

class SetupErrorScreen extends StatelessWidget {
  const SetupErrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: const [
            Icon(Icons.settings_suggest_outlined, size: 64, color: AppColors.orange),
            SizedBox(height: 16),
            Text('Konfigurasi Supabase belum diatur',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            SizedBox(height: 12),
            Text(
              'APK ini dibangun tanpa SUPABASE_URL dan SUPABASE_ANON_KEY.\n'
              'Bangun ulang dengan --dart-define (lihat README.md).',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.muted),
            ),
          ]),
        ),
      ),
    );
  }
}
