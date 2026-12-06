import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_controller.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';
import 'auth_widgets.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  final bool admin;
  const LoginScreen({super.key, this.admin = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _pw = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final auth = context.read<AuthController>();
    try {
      await auth.signIn(_id.text, _pw.text, adminMode: widget.admin);
      if (!mounted) return;
      // Root otomatis berpindah ke dashboard; tutup halaman login yang bertumpuk.
      Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) snack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin = widget.admin;
    return Scaffold(
      backgroundColor: Colors.white,
      body: AuthBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Form(
              key: _form,
              child: Column(children: [
                const AppLogo(size: 96),
                const SizedBox(height: 14),
                Text(admin ? 'Login Administrator' : 'Inventaris\nLaboratorium',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.navy, height: 1.15)),
                const SizedBox(height: 4),
                Text(admin ? 'Inventaris Laboratorium\nSMK Cibitung 1' : 'SMK Cibitung 1',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 26),
                AppTextField(
                  controller: _id,
                  hint: admin ? 'Username atau Email' : 'Username',
                  icon: Icons.person,
                  action: TextInputAction.next,
                  validator: (v) => requiredField(v, 'Username'),
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: _pw,
                  hint: 'Password',
                  icon: Icons.lock,
                  obscure: true,
                  action: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  validator: (v) => requiredField(v, 'Password'),
                ),
                const SizedBox(height: 20),
                PrimaryButton(label: 'Login', onPressed: _submit, loading: _loading),
                const SizedBox(height: 14),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Text('Belum punya akun? ', style: TextStyle(fontSize: 13)),
                  GestureDetector(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => RegisterScreen(admin: admin))),
                    child: Text(admin ? 'Daftar Admin' : 'Daftar Sekarang',
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.blue, fontWeight: FontWeight.w700)),
                  ),
                ]),
                const SizedBox(height: 22),
                InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    final nav = Navigator.of(context);
                    final next = MaterialPageRoute(builder: (_) => LoginScreen(admin: !admin));
                    if (admin) {
                      nav.pop();
                    } else {
                      nav.push(next);
                    }
                  },
                  child: RoleChip(
                    icon: admin ? Icons.person_outline : Icons.shield_outlined,
                    text: admin ? 'Kembali ke Login User' : 'Akses Khusus Administrator',
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
