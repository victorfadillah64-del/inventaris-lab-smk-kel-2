import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config.dart';
import '../../services/auth_controller.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';
import '../admin/pengaturan_screen.dart';
import '../admin/users_screen.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  Widget _info(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [
          SizedBox(
              width: 90,
              child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.muted))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final p = auth.profile;
    if (p == null) return const SizedBox.shrink();
    final emailShown = (p.email == null || p.email!.endsWith('@${AppConfig.emailDomain}'))
        ? '-'
        : p.email!;
    void push(Widget w) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

    return Scaffold(
      appBar: AppBar(title: const Text('Profil Saya'), automaticallyImplyLeading: false),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Center(
          child: CircleAvatar(
            radius: 46,
            backgroundColor: AppColors.lightBlue,
            child: Text(initials(p.nama),
                style: const TextStyle(
                    fontSize: 30, fontWeight: FontWeight.w800, color: AppColors.navy)),
          ),
        ),
        const SizedBox(height: 12),
        Center(
            child: Text(p.nama,
                style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800))),
        Center(
            child: Text(p.isAdmin ? 'Administrator' : p.username,
                style: const TextStyle(color: AppColors.muted))),
        const SizedBox(height: 16),
        SectionCard(
          child: Column(children: [
            _info('Username', p.username),
            _info('Email', emailShown),
            _info('No. Telepon', (p.phone == null || p.phone!.isEmpty) ? '-' : p.phone!),
            _info('Peran', p.isAdmin ? 'Administrator' : 'User'),
          ]),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => push(const EditProfilScreen()),
          icon: const Icon(Icons.edit_outlined, size: 18),
          label: const Text('Edit Profil'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => push(const GantiPasswordScreen()),
          icon: const Icon(Icons.lock_reset, size: 18),
          label: const Text('Ganti Password'),
        ),
        if (p.isAdmin) ...[
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => push(const UsersScreen()),
            icon: const Icon(Icons.people_outline, size: 18),
            label: const Text('Manajemen Pengguna'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => push(const PengaturanScreen()),
            icon: const Icon(Icons.settings_outlined, size: 18),
            label: const Text('Pengaturan Sistem'),
          ),
        ],
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => showAboutDialog(
            context: context,
            applicationName: 'Inventaris Laboratorium',
            applicationVersion: '1.0.0',
            applicationIcon: const AppLogo(size: 48),
            children: const [
              Text('Aplikasi pengelolaan inventaris laboratorium SMK Cibitung 1. '
                  'Dikembangkan oleh Kelompok 2 PPLG.'),
            ],
          ),
          icon: const Icon(Icons.info_outline, size: 18),
          label: const Text('Tentang Aplikasi'),
        ),
        const SizedBox(height: 14),
        PrimaryButton(
          label: 'Logout',
          icon: Icons.logout,
          color: AppColors.orange,
          onPressed: () async {
            final ok = await confirmDialog(context,
                title: 'Logout', message: 'Keluar dari aplikasi?', yes: 'Ya');
            if (!ok || !context.mounted) return;
            Navigator.of(context).popUntil((r) => r.isFirst);
            await context.read<AuthController>().signOut();
          },
        ),
      ]),
    );
  }
}

class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _phone;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<AuthController>().profile!;
    _nama = TextEditingController(text: p.nama);
    _phone = TextEditingController(text: p.phone ?? '');
  }

  @override
  void dispose() {
    _nama.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await context.read<AuthController>().updateMyProfile(nama: _nama.text, phone: _phone.text);
      if (!mounted) return;
      Navigator.of(context).pop();
      snack(context, 'Profil diperbarui');
    } catch (e) {
      if (mounted) snack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.read<AuthController>().profile!;
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profil')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Labeled(
              label: 'Nama Lengkap',
              child: AppTextField(
                  controller: _nama, hint: 'Nama lengkap', validator: (v) => requiredField(v, 'Nama'))),
          Labeled(
              label: 'Username',
              child: AppTextField(
                  controller: TextEditingController(text: p.username),
                  hint: 'Username',
                  enabled: false)),
          Labeled(
              label: 'Nomor Telepon',
              child: AppTextField(
                  controller: _phone, hint: 'Nomor telepon', keyboardType: TextInputType.phone)),
          const SizedBox(height: 8),
          PrimaryButton(label: 'Simpan', onPressed: _save, loading: _loading),
        ]),
      ),
    );
  }
}

class GantiPasswordScreen extends StatefulWidget {
  const GantiPasswordScreen({super.key});

  @override
  State<GantiPasswordScreen> createState() => _GantiPasswordScreenState();
}

class _GantiPasswordScreenState extends State<GantiPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  final _new2 = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    _new2.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    final auth = context.read<AuthController>();
    try {
      try {
        await auth.verifyPassword(_old.text);
      } catch (_) {
        throw Exception('Password lama salah');
      }
      await auth.changePassword(_new.text);
      if (!mounted) return;
      Navigator.of(context).pop();
      snack(context, 'Password berhasil diubah');
    } catch (e) {
      if (mounted) snack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ganti Password')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Labeled(
              label: 'Password Lama',
              child: AppTextField(
                  controller: _old,
                  hint: 'Password lama',
                  obscure: true,
                  validator: (v) => requiredField(v, 'Password lama'))),
          Labeled(
              label: 'Password Baru',
              child: AppTextField(
                  controller: _new,
                  hint: 'Minimal 6 karakter',
                  obscure: true,
                  validator: validatePassword)),
          Labeled(
              label: 'Konfirmasi Password Baru',
              child: AppTextField(
                  controller: _new2,
                  hint: 'Ulangi password baru',
                  obscure: true,
                  validator: (v) => v != _new.text ? 'Konfirmasi tidak sama' : null)),
          const SizedBox(height: 8),
          PrimaryButton(label: 'Simpan Password', onPressed: _save, loading: _loading),
        ]),
      ),
    );
  }
}
