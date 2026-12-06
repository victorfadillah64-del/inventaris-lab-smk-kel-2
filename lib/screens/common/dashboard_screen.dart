import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/models.dart';
import '../../services/auth_controller.dart';
import '../../services/prefs.dart';
import '../../services/repo.dart';
import '../../theme.dart';
import '../../widgets/common.dart';
import '../admin/pengaturan_screen.dart';
import '../admin/users_screen.dart';
import 'barang_browser.dart';
import 'barang_form_screen.dart';
import 'laporan_screen.dart';

class _DashData {
  final List<Barang> barang;
  final Map<String, String> settings;
  _DashData(this.barang, this.settings);
}

class DashboardScreen extends StatelessWidget {
  final bool admin;
  final void Function(int tab) onTab;
  const DashboardScreen({super.key, required this.admin, required this.onTab});

  Future<_DashData> _load() async {
    final barang = await Repo.barang();
    Map<String, String> s = {};
    try {
      s = await Repo.settings();
    } catch (_) {}
    return _DashData(barang, s);
  }

  Future<void> _showAlerts(BuildContext context, List<Barang> all) async {
    final enabled = await Prefs.notifEnabled();
    if (!context.mounted) return;
    final alerts = all.where((b) => b.kondisi != 'Baik' || b.jumlah == 0).toList();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Notifikasi',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
          ),
          if (!enabled)
            const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Notifikasi dinonaktifkan di Pengaturan.',
                    style: TextStyle(color: AppColors.muted)))
          else if (alerts.isEmpty)
            const Padding(
                padding: EdgeInsets.all(24),
                child: Text('Tidak ada peringatan. Semua barang dalam kondisi baik.',
                    style: TextStyle(color: AppColors.muted)))
          else
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (final b in alerts)
                  ListTile(
                    leading: Icon(
                        b.jumlah == 0 ? Icons.remove_shopping_cart_outlined : Icons.warning_amber_rounded,
                        color: b.jumlah == 0 ? AppColors.red : AppColors.kondisi(b.kondisi)),
                    title: Text(b.nama),
                    subtitle: Text(b.jumlah == 0
                        ? 'Stok habis (${b.kode})'
                        : '${b.kondisi} • ${b.jumlah} unit (${b.kode})'),
                  ),
              ]),
            ),
        ]),
      ),
    );
  }

  Widget _menuItem(IconData icon, String label, VoidCallback onTap, {Color? color}) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.06),
                blurRadius: 8,
                offset: const Offset(0, 2))
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, color: color ?? AppColors.blue, size: 26),
          const SizedBox(height: 6),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<AuthController>().profile;
    final firstName = (profile?.nama ?? '').trim().split(' ').first;

    void push(Widget w) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => w));

    final menu = admin
        ? <Widget>[
            _menuItem(Icons.add_box_outlined, 'Tambah\nBarang', () => push(const BarangFormScreen())),
            _menuItem(Icons.swap_vert, 'Mutasi\nBarang', () => onTab(2)),
            _menuItem(Icons.people_outline, 'Data\nPengguna', () => push(const UsersScreen())),
            _menuItem(Icons.settings_outlined, 'Pengaturan', () => push(const PengaturanScreen())),
          ]
        : <Widget>[
            _menuItem(Icons.inventory_2_outlined, 'Data\nBarang', () => onTab(1)),
            _menuItem(Icons.search, 'Pencarian', () => onTab(2)),
            _menuItem(Icons.history, 'Riwayat\nMutasi', () => onTab(3)),
            _menuItem(Icons.bar_chart, 'Laporan',
                () => push(const LaporanScreen(admin: false, showBack: true))),
            _menuItem(Icons.person_outline, 'Profil', () => onTab(4)),
          ];

    return Scaffold(
      body: FutureView<_DashData>(
        load: _load,
        builder: (context, data, reload) {
          final stats = InvStats.from(data.barang);
          final terbaru = data.barang.take(3).toList();
          final appName = data.settings['nama_aplikasi'] ?? 'Inventaris Laboratorium';
          final school = data.settings['nama_sekolah'] ?? 'SMK Cibitung 1';
          return Column(children: [
            Container(
              color: AppColors.navy,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 8, 12),
                  child: Row(children: [
                    const AppLogo(size: 40),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(appName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                        Text(school,
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      ]),
                    ),
                    IconButton(
                      icon: const Icon(Icons.notifications_none, color: Colors.white),
                      onPressed: () => _showAlerts(context, data.barang),
                    ),
                  ]),
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: reload,
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  Text(admin ? 'Selamat Datang, Admin!' : 'Halo, $firstName!',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  Text(
                      admin
                          ? 'Kelola inventaris laboratorium dengan mudah.'
                          : 'Selamat datang di aplikasi inventaris.',
                      style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                  const SizedBox(height: 14),
                  Row(children: [
                    Expanded(
                        child: StatTile(
                            icon: Icons.inventory_2,
                            color: AppColors.blue,
                            value: stats.total,
                            label: 'Total Barang')),
                    const SizedBox(width: 10),
                    Expanded(
                        child: StatTile(
                            icon: Icons.check_circle,
                            color: AppColors.green,
                            value: stats.baik,
                            label: 'Baik')),
                    const SizedBox(width: 10),
                    Expanded(
                        child: StatTile(
                            icon: Icons.warning_rounded,
                            color: AppColors.red,
                            value: stats.rusak,
                            label: 'Rusak')),
                  ]),
                  const SizedBox(height: 14),
                  if (!admin) ...[
                    InkWell(
                      onTap: () => onTab(2),
                      child: IgnorePointer(
                        child: TextField(
                          readOnly: true,
                          decoration: const InputDecoration(
                              hintText: 'Cari barang...',
                              prefixIcon: Icon(Icons.search, color: AppColors.blue)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  GridView.count(
                    crossAxisCount: admin ? 4 : 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: admin ? 0.9 : 1.15,
                    children: menu,
                  ),
                  const SizedBox(height: 16),
                  if (admin) ...[
                    SectionCard(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          const Expanded(
                              child: Text('Statistik Inventaris',
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800))),
                          GestureDetector(
                            onTap: () => onTab(3),
                            child: const Text('Lihat Detail →',
                                style: TextStyle(
                                    color: AppColors.blue,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ]),
                        const SizedBox(height: 12),
                        Row(children: [
                          DonutChart(
                              baik: stats.baik,
                              rusak: stats.rusak,
                              perbaikan: stats.perbaikan,
                              size: 130,
                              stroke: 16),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(children: [
                              LegendRow(color: AppColors.green, label: 'Baik', value: stats.baik),
                              LegendRow(color: AppColors.red, label: 'Rusak', value: stats.rusak),
                              LegendRow(
                                  color: AppColors.orange,
                                  label: 'Perbaikan',
                                  value: stats.perbaikan),
                            ]),
                          ),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Row(children: [
                    const Expanded(
                        child: Text('Barang Terbaru',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800))),
                    GestureDetector(
                      onTap: () => onTab(1),
                      child: const Text('Lihat Semua >',
                          style: TextStyle(
                              color: AppColors.blue, fontSize: 12, fontWeight: FontWeight.w700)),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  if (terbaru.isEmpty)
                    const SectionCard(
                        child: Text('Belum ada data barang.',
                            style: TextStyle(color: AppColors.muted)))
                  else
                    for (final b in terbaru) BarangTile(barang: b, admin: admin),
                ]),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
