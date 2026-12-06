import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/repo.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';
import 'mutasi_form_screen.dart';

/// Admin: "Manajemen Mutasi" (tab Masuk/Keluar + tambah/hapus).
/// User: "Riwayat Mutasi" (hanya lihat, filter Semua/Masuk/Keluar).
class MutasiScreen extends StatefulWidget {
  final bool admin;
  const MutasiScreen({super.key, required this.admin});

  @override
  State<MutasiScreen> createState() => _MutasiScreenState();
}

class _MutasiScreenState extends State<MutasiScreen> {
  String? _jenis; // null = semua (user), 'masuk' / 'keluar'

  @override
  void initState() {
    super.initState();
    if (widget.admin) _jenis = 'masuk';
  }

  Future<void> _delete(Mutasi m) async {
    final ok = await confirmDialog(context,
        title: 'Hapus Mutasi',
        message:
            'Hapus riwayat ini? Stok barang akan dikembalikan seperti sebelum mutasi dicatat.',
        yes: 'Hapus',
        danger: true);
    if (!ok) return;
    try {
      await Repo.deleteMutasi(m.id);
      if (mounted) snack(context, 'Mutasi dihapus');
    } catch (e) {
      if (mounted) snack(context, errMsg(e), error: true);
    }
  }

  Widget _tab(String label, String? value) {
    final sel = _jenis == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _jenis = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: sel ? AppColors.blue : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                  color: sel ? Colors.white : AppColors.navy,
                  fontWeight: FontWeight.w700,
                  fontSize: 13)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = widget.admin;
    return Scaffold(
      appBar: AppBar(
          title: Text(admin ? 'Mutasi Barang' : 'Riwayat Mutasi'),
          automaticallyImplyLeading: false),
      floatingActionButton: admin
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.blue,
              foregroundColor: Colors.white,
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => MutasiFormScreen(initialJenis: _jenis ?? 'masuk'))),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Mutasi'),
            )
          : null,
      body: Column(children: [
        Container(
          margin: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
              color: AppColors.lightBlue.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(14)),
          child: Row(children: [
            if (!admin) _tab('Semua', null),
            _tab('Barang Masuk', 'masuk'),
            _tab('Barang Keluar', 'keluar'),
          ]),
        ),
        Expanded(
          child: FutureView<List<Mutasi>>(
            load: Repo.mutasi,
            builder: (context, all, reload) {
              final list = all.where((m) => _jenis == null || m.jenis == _jenis).toList();
              return RefreshIndicator(
                onRefresh: reload,
                child: list.isEmpty
                    ? ListView(children: const [
                        SizedBox(height: 300, child: EmptyView('Belum ada riwayat mutasi.'))
                      ])
                    : ListView.builder(
                        padding: EdgeInsets.fromLTRB(16, 8, 16, admin ? 90 : 16),
                        itemCount: list.length,
                        itemBuilder: (_, i) => _MutasiTile(
                            m: list[i], onDelete: admin ? () => _delete(list[i]) : null),
                      ),
              );
            },
          ),
        ),
      ]),
    );
  }
}

class _MutasiTile extends StatelessWidget {
  final Mutasi m;
  final VoidCallback? onDelete;
  const _MutasiTile({required this.m, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final color = m.masuk ? AppColors.green : AppColors.orange;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2))
        ],
      ),
      child: Row(children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          child: Icon(m.masuk ? Icons.arrow_upward : Icons.arrow_downward,
              color: Colors.white, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(m.namaBarang,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
            const SizedBox(height: 2),
            Text('${fmtDate(m.tanggal)}  •  ${m.masuk ? 'Masuk' : 'Keluar'}  •  ${m.jumlah} Unit',
                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            if ((m.keterangan ?? '').isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(m.keterangan!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12)),
              ),
          ]),
        ),
        if (onDelete != null)
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline, color: AppColors.red),
            onPressed: onDelete,
          ),
      ]),
    );
  }
}
