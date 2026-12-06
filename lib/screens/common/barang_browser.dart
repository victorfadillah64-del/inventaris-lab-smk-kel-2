import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/repo.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';
import 'barang_detail_screen.dart';
import 'barang_form_screen.dart';

class BarangTile extends StatelessWidget {
  final Barang barang;
  final bool admin;
  final VoidCallback? onChanged;
  const BarangTile({super.key, required this.barang, required this.admin, this.onChanged});

  Future<void> _delete(BuildContext context) async {
    final ok = await confirmDialog(context,
        title: 'Hapus Barang',
        message: 'Hapus "${barang.nama}"? Riwayat mutasinya tetap tersimpan.',
        yes: 'Hapus',
        danger: true);
    if (!ok) return;
    try {
      await Repo.deleteBarang(barang.id);
      if (context.mounted) snack(context, 'Barang dihapus');
    } catch (e) {
      if (context.mounted) snack(context, errMsg(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final b = barang;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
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
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        leading: ThumbImage(url: b.fotoUrl),
        title: Text(b.nama,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text.rich(TextSpan(children: [
          TextSpan(text: '${b.kode} • '),
          TextSpan(
              text: b.kondisi,
              style: TextStyle(
                  color: AppColors.kondisi(b.kondisi), fontWeight: FontWeight.w700)),
          TextSpan(text: ' • ${b.jumlah} unit'),
        ]), style: const TextStyle(fontSize: 12)),
        trailing: admin
            ? PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'edit') {
                    await Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => BarangFormScreen(existing: b)));
                  } else if (v == 'hapus') {
                    await _delete(context);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(
                      value: 'hapus', child: Text('Hapus', style: TextStyle(color: AppColors.red))),
                ],
              )
            : const Icon(Icons.chevron_right, color: AppColors.muted),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => BarangDetailScreen(barangId: b.id, admin: admin))),
      ),
    );
  }
}

class _BrowserData {
  final List<Barang> barang;
  final List<Kategori> kategori;
  _BrowserData(this.barang, this.kategori);
}

class BarangBrowser extends StatefulWidget {
  final String title;
  final bool admin;
  final bool searchMode; // tampilkan filter kondisi + fokus ke pencarian
  const BarangBrowser(
      {super.key, required this.title, required this.admin, this.searchMode = false});

  @override
  State<BarangBrowser> createState() => _BarangBrowserState();
}

class _BarangBrowserState extends State<BarangBrowser> {
  final _q = TextEditingController();
  int? _kategoriId;
  String? _kondisi;

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  Future<_BrowserData> _load() async {
    final barang = await Repo.barang();
    final kategori = await Repo.kategori();
    return _BrowserData(barang, kategori);
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) => onTap(),
          selectedColor: AppColors.blue,
          backgroundColor: AppColors.lightBlue.withValues(alpha: 0.5),
          labelStyle: TextStyle(
              color: selected ? Colors.white : AppColors.navy,
              fontWeight: FontWeight.w600,
              fontSize: 12),
          side: BorderSide.none,
          showCheckmark: false,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: widget.admin
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.blue,
              foregroundColor: Colors.white,
              onPressed: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const BarangFormScreen())),
              icon: const Icon(Icons.add),
              label: const Text('Tambah Barang'),
            )
          : null,
      body: FutureView<_BrowserData>(
        load: _load,
        builder: (context, data, reload) {
          final q = _q.text.trim().toLowerCase();
          final list = data.barang.where((b) {
            if (_kategoriId != null && b.kategoriId != _kategoriId) return false;
            if (_kondisi != null && b.kondisi != _kondisi) return false;
            if (q.isEmpty) return true;
            return b.nama.toLowerCase().contains(q) ||
                b.kode.toLowerCase().contains(q) ||
                (b.lokasi ?? '').toLowerCase().contains(q);
          }).toList();

          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              child: AppTextField(
                controller: _q,
                hint: 'Cari nama atau kode barang...',
                icon: Icons.search,
                onChanged: (_) => setState(() {}),
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _chip('Semua', _kategoriId == null, () => setState(() => _kategoriId = null)),
                  for (final k in data.kategori)
                    _chip(k.nama, _kategoriId == k.id, () => setState(() => _kategoriId = k.id)),
                ],
              ),
            ),
            if (widget.searchMode)
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _chip('Semua kondisi', _kondisi == null, () => setState(() => _kondisi = null)),
                    for (final k in ['Baik', 'Rusak', 'Perbaikan'])
                      _chip(k, _kondisi == k, () => setState(() => _kondisi = k)),
                  ],
                ),
              ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: reload,
                child: list.isEmpty
                    ? ListView(children: [
                        SizedBox(
                            height: 300,
                            child: EmptyView(q.isEmpty && _kategoriId == null && _kondisi == null
                                ? 'Belum ada data barang.'
                                : 'Barang tidak ditemukan.')),
                      ])
                    : ListView.builder(
                        padding: EdgeInsets.fromLTRB(16, 8, 16, widget.admin ? 90 : 16),
                        itemCount: list.length,
                        itemBuilder: (_, i) => BarangTile(barang: list[i], admin: widget.admin),
                      ),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
