import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/models.dart';
import '../../services/repo.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';
import 'barang_form_screen.dart';

class BarangDetailScreen extends StatelessWidget {
  final String barangId;
  final bool admin;
  const BarangDetailScreen({super.key, required this.barangId, required this.admin});

  Widget _row(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 18, color: AppColors.navy),
          const SizedBox(width: 10),
          SizedBox(
              width: 120,
              child: Text(label, style: const TextStyle(fontSize: 13, color: AppColors.muted))),
          const Text(': '),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
        ]),
      );

  Future<void> _delete(BuildContext context, Barang b) async {
    final ok = await confirmDialog(context,
        title: 'Hapus Barang',
        message: 'Hapus "${b.nama}"? Riwayat mutasinya tetap tersimpan.',
        yes: 'Hapus',
        danger: true);
    if (!ok) return;
    try {
      await Repo.deleteBarang(b.id);
      if (context.mounted) {
        Navigator.of(context).pop();
        snack(context, 'Barang dihapus');
      }
    } catch (e) {
      if (context.mounted) snack(context, errMsg(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Barang'),
      ),
      body: FutureView<Barang>(
        load: () => Repo.barangById(barangId),
        builder: (context, b, reload) => RefreshIndicator(
          onRefresh: reload,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            SectionCard(
              padding: EdgeInsets.zero,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  child: Container(
                    height: 210,
                    width: double.infinity,
                    color: AppColors.lightBlue.withValues(alpha: 0.35),
                    child: (b.fotoUrl == null || b.fotoUrl!.isEmpty)
                        ? const Icon(Icons.science_outlined, size: 80, color: AppColors.blue)
                        : Image.network(b.fotoUrl!,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined,
                                size: 60, color: AppColors.muted)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                          child: Text(b.nama,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800))),
                      ConditionBadge(b.kondisi),
                    ]),
                    const SizedBox(height: 8),
                    _row(Icons.qr_code_2, 'Kode Inventaris', b.kode),
                    _row(Icons.category_outlined, 'Kategori', b.kategoriNama ?? '-'),
                    _row(Icons.numbers, 'Jumlah', '${b.jumlah} Unit'),
                    _row(Icons.place_outlined, 'Lokasi', b.lokasi ?? '-'),
                    _row(Icons.event_outlined, 'Tanggal Pendataan', fmtDate(b.tanggal)),
                    const Divider(height: 24),
                    const Text('Keterangan:',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text((b.keterangan == null || b.keterangan!.isEmpty) ? '-' : b.keterangan!,
                        style: const TextStyle(fontSize: 13)),
                  ]),
                ),
              ]),
            ),
            const SizedBox(height: 16),
            if (admin) ...[
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => BarangFormScreen(existing: b))),
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _delete(context, b),
                    icon: const Icon(Icons.delete_outline, size: 18),
                    label: const Text('Hapus'),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.red,
                        side: const BorderSide(color: AppColors.red)),
                  ),
                ),
              ]),
              const SizedBox(height: 12),
            ],
            OutlinedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(
                    text: '${b.nama} (${b.kode})\nKategori: ${b.kategoriNama ?? '-'}\n'
                        'Jumlah: ${b.jumlah} unit\nKondisi: ${b.kondisi}\n'
                        'Lokasi: ${b.lokasi ?? '-'}'));
                snack(context, 'Informasi barang disalin');
              },
              icon: const Icon(Icons.copy, size: 18),
              label: const Text('Salin Informasi'),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Kembali',
              icon: Icons.arrow_back,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ]),
        ),
      ),
    );
  }
}
