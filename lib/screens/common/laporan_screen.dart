import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../models/models.dart';
import '../../services/report_pdf.dart';
import '../../services/repo.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';

class _LapSource {
  final List<Barang> barang;
  final List<Mutasi> mutasi;
  final Map<String, String> settings;
  _LapSource(this.barang, this.mutasi, this.settings);
}

class LaporanScreen extends StatefulWidget {
  final bool admin;
  final bool showBack;
  const LaporanScreen({super.key, required this.admin, this.showBack = true});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  int _periode = DateTime.now().year;
  bool _busy = false;

  Future<_LapSource> _load() async {
    final barang = await Repo.barang();
    final mutasi = await Repo.mutasi();
    Map<String, String> s = {};
    try {
      s = await Repo.settings();
    } catch (_) {}
    return _LapSource(barang, mutasi, s);
  }

  Future<void> _export(LaporanData d, String sekolah, {required bool print}) async {
    setState(() => _busy = true);
    try {
      final bytes = await buildLaporanPdf(d, sekolah: sekolah);
      if (print) {
        await Printing.layoutPdf(
            onLayout: (_) async => bytes, name: 'Laporan Inventaris ${d.periode}');
      } else {
        await Printing.sharePdf(bytes: bytes, filename: 'Laporan-Inventaris-${d.periode}.pdf');
      }
    } catch (e) {
      if (mounted) snack(context, 'Gagal membuat laporan: ${errMsg(e)}', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.admin ? 'Laporan Inventaris' : 'Laporan Inventaris'),
        automaticallyImplyLeading: widget.showBack,
      ),
      body: FutureView<_LapSource>(
        load: _load,
        builder: (context, src, reload) {
          final nowY = DateTime.now().year;
          var minY = nowY;
          for (final b in src.barang) {
            if (b.tanggal.year < minY) minY = b.tanggal.year;
          }
          final years = [for (var y = nowY; y >= minY; y--) y];
          final periode = years.contains(_periode) ? _periode : nowY;
          final d = LaporanData.build(periode, src.barang, src.mutasi);
          final sekolah = src.settings['nama_sekolah'] ?? 'SMK Cibitung 1';

          return RefreshIndicator(
            onRefresh: reload,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Labeled(
                label: 'Periode',
                child: PickerField<int>(
                  hint: 'Pilih periode',
                  title: 'Pilih Periode',
                  value: periode,
                  options: years,
                  labelOf: (y) => '$y',
                  icon: Icons.calendar_month_outlined,
                  onChanged: (y) => setState(() => _periode = y),
                ),
              ),
              SectionCard(
                child: Column(children: [
                  Center(
                      child: DonutChart(
                          baik: d.stats.baik,
                          rusak: d.stats.rusak,
                          perbaikan: d.stats.perbaikan,
                          size: 190,
                          stroke: 22)),
                  const SizedBox(height: 18),
                  LegendRow(color: AppColors.green, label: 'Baik', value: d.stats.baik),
                  LegendRow(color: AppColors.red, label: 'Rusak', value: d.stats.rusak),
                  LegendRow(color: AppColors.orange, label: 'Perbaikan', value: d.stats.perbaikan),
                  const Divider(height: 24),
                  Row(children: [
                    Expanded(
                        child: _MiniStat(
                            icon: Icons.arrow_upward,
                            color: AppColors.green,
                            label: 'Masuk $periode',
                            value: '${d.mutasiMasuk} unit')),
                    Expanded(
                        child: _MiniStat(
                            icon: Icons.arrow_downward,
                            color: AppColors.orange,
                            label: 'Keluar $periode',
                            value: '${d.mutasiKeluar} unit')),
                  ]),
                ]),
              ),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Lihat Detail Laporan',
                icon: Icons.description_outlined,
                color: AppColors.blue,
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => LaporanDetailScreen(data: d))),
              ),
              if (widget.admin) ...[
                const SizedBox(height: 10),
                PrimaryButton(
                  label: 'Unduh Laporan',
                  icon: Icons.file_download_outlined,
                  loading: _busy,
                  onPressed: () => _export(d, sekolah, print: false),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _export(d, sekolah, print: true),
                  icon: const Icon(Icons.print_outlined, size: 18),
                  label: const Text('Cetak Laporan'),
                ),
              ],
              const SizedBox(height: 12),
              Text(
                'Laporan memuat barang yang terdata sampai akhir $periode dan mutasi pada tahun $periode.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 11, color: AppColors.muted),
              ),
            ]),
          );
        },
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  const _MiniStat(
      {required this.icon, required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Row(children: [
        CircleAvatar(
            radius: 16,
            backgroundColor: color.withValues(alpha: 0.14),
            child: Icon(icon, size: 16, color: color)),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800)),
        ]),
      ]);
}

class LaporanDetailScreen extends StatelessWidget {
  final LaporanData data;
  const LaporanDetailScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final items = data.items;
    return Scaffold(
      appBar: AppBar(title: Text('Detail Laporan ${data.periode}')),
      body: items.isEmpty
          ? const EmptyView('Belum ada barang terdata pada periode ini.')
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: items.length + 1,
              itemBuilder: (_, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                        '${data.stats.jenis} jenis barang  •  ${data.stats.total} unit',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  );
                }
                final b = items[i - 1];
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(b.nama, style: const TextStyle(fontWeight: FontWeight.w700)),
                        Text('${b.kode} • ${b.kategoriNama ?? '-'} • ${b.lokasi ?? '-'}',
                            style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                      ]),
                    ),
                    Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                      Text('${b.jumlah} unit',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      const SizedBox(height: 4),
                      ConditionBadge(b.kondisi),
                    ]),
                  ]),
                );
              },
            ),
    );
  }
}
