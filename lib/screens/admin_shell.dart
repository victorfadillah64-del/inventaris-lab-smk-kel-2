import 'package:flutter/material.dart';

import '../theme.dart';
import 'common/barang_browser.dart';
import 'common/dashboard_screen.dart';
import 'common/laporan_screen.dart';
import 'common/mutasi_list.dart';
import 'common/profil_screen.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardScreen(admin: true, onTab: (i) => setState(() => _index = i)),
      const BarangBrowser(title: 'Data Barang', admin: true),
      const MutasiScreen(admin: true),
      const LaporanScreen(admin: true, showBack: false),
      const ProfilScreen(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.blue,
        unselectedItemColor: AppColors.muted,
        selectedFontSize: 11,
        unselectedFontSize: 11,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Beranda'),
          BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), label: 'Barang'),
          BottomNavigationBarItem(icon: Icon(Icons.swap_vert), label: 'Mutasi'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Laporan'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}
