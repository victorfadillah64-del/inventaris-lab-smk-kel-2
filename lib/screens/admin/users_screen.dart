import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../services/auth_controller.dart';
import '../../services/repo.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  Future<void> _delete(BuildContext context, Profile u) async {
    final ok = await confirmDialog(context,
        title: 'Hapus Pengguna',
        message: 'Hapus akun "${u.nama}" (${u.username})? Tindakan ini tidak dapat dibatalkan.',
        yes: 'Hapus',
        danger: true);
    if (!ok) return;
    try {
      await Repo.deleteUser(u.id);
      if (context.mounted) snack(context, 'Pengguna dihapus');
    } catch (e) {
      if (context.mounted) snack(context, errMsg(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = context.watch<AuthController>().profile;
    return Scaffold(
      appBar: AppBar(title: const Text('Data Pengguna')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.blue,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const UserFormScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Tambah User'),
      ),
      body: FutureView<List<Profile>>(
        load: Repo.users,
        builder: (context, users, reload) => RefreshIndicator(
          onRefresh: reload,
          child: users.isEmpty
              ? ListView(children: const [SizedBox(height: 300, child: EmptyView('Belum ada pengguna.'))])
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
                  itemCount: users.length,
                  itemBuilder: (_, i) {
                    final u = users[i];
                    final isMe = u.id == me?.id;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      decoration: BoxDecoration(
                          color: Colors.white, borderRadius: BorderRadius.circular(14)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.lightBlue,
                          child: Text(initials(u.nama),
                              style: const TextStyle(
                                  color: AppColors.navy, fontWeight: FontWeight.w800)),
                        ),
                        title: Text(u.nama + (isMe ? ' (Anda)' : ''),
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text.rich(TextSpan(children: [
                          TextSpan(text: '${u.username} • ${u.isAdmin ? 'Admin' : 'User'} • '),
                          TextSpan(
                              text: u.aktif ? 'Aktif' : 'Nonaktif',
                              style: TextStyle(
                                  color: u.aktif ? AppColors.green : AppColors.red,
                                  fontWeight: FontWeight.w700)),
                        ]), style: const TextStyle(fontSize: 12)),
                        trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(
                            tooltip: 'Edit',
                            icon: const Icon(Icons.edit_outlined, color: AppColors.green),
                            onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => UserFormScreen(existing: u))),
                          ),
                          if (!isMe)
                            IconButton(
                              tooltip: 'Hapus',
                              icon: const Icon(Icons.delete_outline, color: AppColors.red),
                              onPressed: () => _delete(context, u),
                            ),
                        ]),
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class UserFormScreen extends StatefulWidget {
  final Profile? existing;
  const UserFormScreen({super.key, this.existing});

  @override
  State<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends State<UserFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _user;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  final _pw = TextEditingController();
  late String _role;
  late bool _aktif;
  bool _loading = false;

  bool get _edit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final u = widget.existing;
    _nama = TextEditingController(text: u?.nama ?? '');
    _user = TextEditingController(text: u?.username ?? '');
    _email = TextEditingController(text: u?.email ?? '');
    _phone = TextEditingController(text: u?.phone ?? '');
    _role = u?.role ?? 'user';
    _aktif = u?.aktif ?? true;
  }

  @override
  void dispose() {
    for (final c in [_nama, _user, _email, _phone, _pw]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      if (_edit) {
        await Repo.updateUser(widget.existing!.id,
            nama: _nama.text, phone: _phone.text, role: _role, aktif: _aktif);
      } else {
        await Repo.createUser(
            nama: _nama.text,
            username: _user.text,
            password: _pw.text,
            email: _email.text,
            phone: _phone.text,
            role: _role);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      snack(context, _edit ? 'Pengguna diperbarui' : 'Pengguna ditambahkan');
    } catch (e) {
      if (mounted) snack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = context.read<AuthController>().profile;
    final isMe = _edit && widget.existing!.id == me?.id;
    return Scaffold(
      appBar: AppBar(title: Text(_edit ? 'Edit Pengguna' : 'Tambah Pengguna')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Labeled(
              label: 'Nama Lengkap',
              child: AppTextField(
                  controller: _nama,
                  hint: 'Nama lengkap',
                  validator: (v) => requiredField(v, 'Nama'))),
          Labeled(
              label: 'Username',
              child: AppTextField(
                  controller: _user,
                  hint: 'Username',
                  enabled: !_edit,
                  validator: validateUsername)),
          if (!_edit)
            Labeled(
                label: 'Email (opsional)',
                child: AppTextField(
                    controller: _email,
                    hint: 'Email',
                    keyboardType: TextInputType.emailAddress,
                    validator: validateEmailOptional)),
          Labeled(
              label: 'Nomor Telepon',
              child: AppTextField(
                  controller: _phone, hint: 'Nomor telepon', keyboardType: TextInputType.phone)),
          if (!_edit)
            Labeled(
                label: 'Password',
                child: AppTextField(
                    controller: _pw,
                    hint: 'Minimal 6 karakter',
                    obscure: true,
                    validator: validatePassword)),
          Labeled(
              label: 'Hak Akses',
              child: IgnorePointer(
                ignoring: isMe,
                child: Opacity(
                  opacity: isMe ? 0.5 : 1,
                  child: PickerField<String>(
                    hint: 'Pilih hak akses',
                    title: 'Hak Akses',
                    value: _role,
                    options: const ['user', 'admin'],
                    labelOf: (r) => r == 'admin' ? 'Admin' : 'User',
                    onChanged: (r) => setState(() => _role = r),
                    icon: Icons.admin_panel_settings_outlined,
                  ),
                ),
              )),
          if (_edit)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Akun Aktif', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(isMe
                  ? 'Tidak dapat menonaktifkan akun sendiri'
                  : 'Akun nonaktif tidak bisa login'),
              value: _aktif,
              onChanged: isMe ? null : (v) => setState(() => _aktif = v),
            ),
          const SizedBox(height: 10),
          PrimaryButton(label: 'Simpan', onPressed: _save, loading: _loading),
        ]),
      ),
    );
  }
}
