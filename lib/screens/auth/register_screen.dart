import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/auth_controller.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';
import 'auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  final bool admin;
  const RegisterScreen({super.key, this.admin = false});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _user = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();
  final _code = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    for (final c in [_nama, _user, _email, _phone, _pw, _pw2, _code]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await context.read<AuthController>().signUp(
            nama: _nama.text,
            username: _user.text,
            password: _pw.text,
            email: _email.text,
            phone: _phone.text,
            adminCode: widget.admin ? _code.text : null,
          );
      if (!mounted) return;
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
        child: Column(children: [
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
              child: Form(
                key: _form,
                child: Column(children: [
                  const AppLogo(size: 76),
                  const SizedBox(height: 10),
                  Text(admin ? 'Daftar Akun Administrator' : 'Buat Akun Baru',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.navy)),
                  const SizedBox(height: 4),
                  Text(
                      admin
                          ? 'Gunakan kode registrasi resmi'
                          : 'Daftar untuk mengakses aplikasi',
                      style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                  const SizedBox(height: 18),
                  AppTextField(
                      controller: _nama,
                      hint: 'Nama Lengkap',
                      icon: Icons.person,
                      action: TextInputAction.next,
                      validator: (v) => requiredField(v, 'Nama')),
                  const SizedBox(height: 10),
                  AppTextField(
                      controller: _user,
                      hint: 'Username',
                      icon: Icons.person_outline,
                      action: TextInputAction.next,
                      validator: validateUsername),
                  const SizedBox(height: 10),
                  AppTextField(
                      controller: _email,
                      hint: admin ? 'Email' : 'Email (opsional)',
                      icon: Icons.mail_outline,
                      keyboardType: TextInputType.emailAddress,
                      action: TextInputAction.next,
                      validator: (v) => admin
                          ? (requiredField(v, 'Email') ?? validateEmailOptional(v))
                          : validateEmailOptional(v)),
                  if (admin) ...[
                    const SizedBox(height: 10),
                    AppTextField(
                        controller: _phone,
                        hint: 'Nomor Telepon',
                        icon: Icons.phone,
                        keyboardType: TextInputType.phone,
                        action: TextInputAction.next,
                        validator: (v) => requiredField(v, 'Nomor telepon')),
                  ],
                  const SizedBox(height: 10),
                  AppTextField(
                      controller: _pw,
                      hint: 'Password',
                      icon: Icons.lock_outline,
                      obscure: true,
                      action: TextInputAction.next,
                      validator: validatePassword),
                  const SizedBox(height: 10),
                  AppTextField(
                      controller: _pw2,
                      hint: 'Konfirmasi Password',
                      icon: Icons.lock_outline,
                      obscure: true,
                      action: admin ? TextInputAction.next : TextInputAction.done,
                      validator: (v) => v != _pw.text ? 'Konfirmasi password tidak sama' : null),
                  if (admin) ...[
                    const SizedBox(height: 10),
                    AppTextField(
                        controller: _code,
                        hint: 'Kode Registrasi Admin',
                        icon: Icons.vpn_key_outlined,
                        action: TextInputAction.done,
                        validator: (v) => requiredField(v, 'Kode registrasi')),
                  ],
                  const SizedBox(height: 20),
                  PrimaryButton(
                      label: admin ? 'Daftar' : 'Daftar', onPressed: _submit, loading: _loading),
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    const Text('Sudah punya akun? ', style: TextStyle(fontSize: 13)),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Text('Login',
                          style: TextStyle(
                              fontSize: 13, color: AppColors.blue, fontWeight: FontWeight.w700)),
                    ),
                  ]),
                  const SizedBox(height: 24),
                ]),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
