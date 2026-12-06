import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/splash_screen.dart';
import 'screens/admin_shell.dart';
import 'screens/user_shell.dart';
import 'services/auth_controller.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (AppConfig.configured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      anonKey: AppConfig.supabaseAnonKey,
    );
  }
  runApp(const InventarisApp());
}

class InventarisApp extends StatelessWidget {
  const InventarisApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.configured) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const SetupErrorScreen(),
      );
    }
    return ChangeNotifierProvider(
      create: (_) => AuthController()..init(),
      child: MaterialApp(
        title: 'Inventaris Laboratorium',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const BootGate(),
      ),
    );
  }
}

/// Menampilkan splash, lalu mengarahkan sesuai status login dan peran.
class BootGate extends StatefulWidget {
  const BootGate({super.key});

  @override
  State<BootGate> createState() => _BootGateState();
}

class _BootGateState extends State<BootGate> {
  bool _splash = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _splash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    if (_splash || auth.initializing) return const SplashScreen();
    final p = auth.profile;
    if (p == null) return const LoginScreen();
    return p.isAdmin ? const AdminShell() : const UserShell();
  }
}
