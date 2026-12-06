import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/prefs.dart';
import '../../services/repo.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';
import '../common/profil_screen.dart';
import 'users_screen.dart';

class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  bool _notif = true;

  @override
  void initState() {
    super.initState();
    Prefs.notifEnabled().then((v) {
      if (mounted) setState(() => _notif = v);
    });
  }

  Widget _tile(IconData icon, String title, String subtitle, {Widget? trailing, VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: AppColors.lightBlue.withValues(alpha: 0.5), shape: BoxShape.circle),
          child: Icon(icon, color: AppColors.navy, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: trailing ?? const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  void _push(Widget w) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        _tile(Icons.apps, 'Identitas Aplikasi', 'Nama aplikasi & sekolah',
            onTap: () => _push(const IdentitasScreen())),
        _tile(
          Icons.notifications_active_outlined,
          'Notifikasi',
          _notif ? 'Aktif' : 'Nonaktif',
          trailing: Switch(
            value: _notif,
            onChanged: (v) async {
              setState(() => _notif = v);
              await Prefs.setNotifEnabled(v);
            },
          ),
        ),
        _tile(Icons.lock_outline, 'Keamanan', 'Ubah password & kode registrasi admin',
            onTap: () => _push(const KeamananScreen())),
        _tile(Icons.admin_panel_settings_outlined, 'Hak Akses', 'Kelola akses pengguna',
            onTap: () => _push(const UsersScreen())),
      ]),
    );
  }
}

class IdentitasScreen extends StatefulWidget {
  const IdentitasScreen({super.key});

  @override
  State<IdentitasScreen> createState() => _IdentitasScreenState();
}

class _IdentitasScreenState extends State<IdentitasScreen> {
  final _form = GlobalKey<FormState>();
  final _app = TextEditingController();
  final _school = TextEditingController();
  bool _loading = false;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    Repo.settings().then((s) {
      if (!mounted) return;
      setState(() {
        _app.text = s['nama_aplikasi'] ?? 'Inventaris Laboratorium';
        _school.text = s['nama_sekolah'] ?? 'SMK Cibitung 1';
        _ready = true;
      });
    }).catchError((e) {
      if (mounted) {
        snack(context, errMsg(e as Object), error: true);
        setState(() => _ready = true);
      }
    });
  }

  @override
  void dispose() {
    _app.dispose();
    _school.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await Repo.setSetting('nama_aplikasi', _app.text.trim());
      await Repo.setSetting('nama_sekolah', _school.text.trim());
      if (!mounted) return;
      Navigator.of(context).pop();
      snack(context, 'Identitas aplikasi disimpan');
    } catch (e) {
      if (mounted) snack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Identitas Aplikasi')),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _form,
              child: ListView(padding: const EdgeInsets.all(16), children: [
                Labeled(
                    label: 'Nama Aplikasi',
                    child: AppTextField(
                        controller: _app,
                        hint: 'Inventaris Laboratorium',
                        validator: (v) => requiredField(v, 'Nama aplikasi'))),
                Labeled(
                    label: 'Nama Sekolah',
                    child: AppTextField(
                        controller: _school,
                        hint: 'SMK Cibitung 1',
                        validator: (v) => requiredField(v, 'Nama sekolah'))),
                const SizedBox(height: 8),
                PrimaryButton(label: 'Simpan Perubahan', onPressed: _save, loading: _loading),
              ]),
            ),
    );
  }
}

class KeamananScreen extends StatefulWidget {
  const KeamananScreen({super.key});

  @override
  State<KeamananScreen> createState() => _KeamananScreenState();
}

class _KeamananScreenState extends State<KeamananScreen> {
  final _code = TextEditingController();
  bool _loading = false;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _loadCode();
  }

  Future<void> _loadCode() async {
    try {
      final c = await Repo.getAdminCode();
      if (mounted) _code.text = c;
    } catch (e) {
      if (mounted) snack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _ready = true);
    }
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _saveCode() async {
    setState(() => _loading = true);
    try {
      await Repo.setAdminCode(_code.text.trim());
      if (mounted) snack(context, 'Kode registrasi admin diperbarui');
    } catch (e) {
      if (mounted) snack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keamanan')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
          child: ListTile(
            leading: const Icon(Icons.lock_reset, color: AppColors.navy),
            title: const Text('Ubah Password', style: TextStyle(fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const GantiPasswordScreen())),
          ),
        ),
        const SizedBox(height: 18),
        Labeled(
          label: 'Kode Registrasi Admin',
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AppTextField(
                controller: _code,
                hint: _ready ? 'Kode registrasi' : 'Memuat...',
                icon: Icons.vpn_key_outlined),
            const SizedBox(height: 6),
            const Text(
                'Kode ini dibutuhkan untuk mendaftar sebagai administrator. Rahasiakan dan ganti secara berkala (minimal 6 karakter).',
                style: TextStyle(fontSize: 11, color: AppColors.muted)),
          ]),
        ),
        Row(children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _code.text));
                snack(context, 'Kode disalin');
              },
              icon: const Icon(Icons.copy, size: 16),
              label: const Text('Salin'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: PrimaryButton(
                  label: 'Simpan Kode', onPressed: _ready ? _saveCode : null, loading: _loading)),
        ]),
      ]),
    );
  }
}
