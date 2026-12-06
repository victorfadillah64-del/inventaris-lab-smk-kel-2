import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventaris_lab/screens/auth/splash_screen.dart';
import 'package:inventaris_lab/theme.dart';
import 'package:inventaris_lab/widgets/common.dart';

void main() {
  testWidgets('ConditionBadge menampilkan teks kondisi', (tester) async {
    await tester.pumpWidget(MaterialApp(
        theme: buildTheme(), home: const Scaffold(body: ConditionBadge('Rusak'))));
    expect(find.text('Rusak'), findsOneWidget);
  });

  testWidgets('DonutChart menampilkan total barang', (tester) async {
    await tester.pumpWidget(MaterialApp(
        theme: buildTheme(),
        home: const Scaffold(body: Center(child: DonutChart(baik: 95, rusak: 15, perbaikan: 10)))));
    expect(find.text('120'), findsOneWidget);
    expect(find.text('Total Barang'), findsOneWidget);
  });

  testWidgets('StatTile menampilkan nilai dan label', (tester) async {
    await tester.pumpWidget(MaterialApp(
        theme: buildTheme(),
        home: const Scaffold(
            body: StatTile(
                icon: Icons.inventory_2, color: AppColors.blue, value: 42, label: 'Total Barang'))));
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('Layar konfigurasi muncul bila Supabase belum diatur', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: buildTheme(), home: const SetupErrorScreen()));
    expect(find.textContaining('Konfigurasi Supabase'), findsOneWidget);
  });
}
