import 'package:flutter/material.dart';

import '../../models/models.dart';
import '../../services/repo.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';

class MutasiFormScreen extends StatefulWidget {
  final String initialJenis;
  const MutasiFormScreen({super.key, this.initialJenis = 'masuk'});

  @override
  State<MutasiFormScreen> createState() => _MutasiFormScreenState();
}

class _MutasiFormScreenState extends State<MutasiFormScreen> {
  final _form = GlobalKey<FormState>();
  final _jumlah = TextEditingController(text: '1');
  final _ket = TextEditingController();
  late String _jenis = widget.initialJenis;
  DateTime _tanggal = DateTime.now();
  Barang? _barang;
  List<Barang> _barangList = [];
  bool _loaded = false;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadBarang();
  }

  Future<void> _loadBarang() async {
    try {
      final list = await Repo.barang();
      if (mounted) {
        setState(() {
          _barangList = list;
          _loaded = true;
        });
      }
    } catch (e) {
      if (mounted) snack(context, errMsg(e), error: true);
    }
  }

  @override
  void dispose() {
    _jumlah.dispose();
    _ket.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_barang == null) {
      snack(context, 'Pilih barang terlebih dahulu', error: true);
      return;
    }
    final n = int.parse(_jumlah.text.trim());
    if (_jenis == 'keluar' && n > _barang!.jumlah) {
      snack(context, 'Stok tidak cukup (tersisa ${_barang!.jumlah} unit)', error: true);
      return;
    }
    setState(() => _loading = true);
    try {
      await Repo.addMutasi(
          barangId: _barang!.id,
          jenis: _jenis,
          jumlah: n,
          tanggal: _tanggal,
          keterangan: _ket.text);
      if (!mounted) return;
      Navigator.of(context).pop();
      snack(context, 'Mutasi ${_jenis == 'masuk' ? 'barang masuk' : 'barang keluar'} dicatat');
    } catch (e) {
      if (mounted) snack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _jenisChip(String value, String label, Color color) {
    final sel = _jenis == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _jenis = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          margin: EdgeInsets.only(right: value == 'masuk' ? 8 : 0),
          decoration: BoxDecoration(
            color: sel ? color : Colors.white,
            border: Border.all(color: sel ? color : AppColors.border),
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w700, color: sel ? Colors.white : AppColors.text)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Mutasi')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Labeled(
              label: 'Jenis Mutasi',
              child: Row(children: [
                _jenisChip('masuk', 'Barang Masuk', AppColors.green),
                _jenisChip('keluar', 'Barang Keluar', AppColors.orange),
              ])),
          Labeled(
              label: 'Barang',
              child: PickerField<Barang>(
                hint: _loaded ? 'Pilih Barang' : 'Memuat barang...',
                title: 'Pilih Barang',
                value: _barang,
                options: _barangList,
                searchable: true,
                labelOf: (b) => '${b.nama} (${b.kode})',
                subtitleOf: (b) => 'Stok: ${b.jumlah} unit',
                onChanged: (b) => setState(() => _barang = b),
                icon: Icons.inventory_2_outlined,
              )),
          if (_barang != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 14, left: 2),
              child: Text('Stok saat ini: ${_barang!.jumlah} unit',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ),
          Labeled(
              label: 'Jumlah (Unit)',
              child: AppTextField(
                  controller: _jumlah,
                  hint: '1',
                  keyboardType: TextInputType.number,
                  validator: (v) => validatePositiveInt(v))),
          Labeled(
              label: 'Tanggal',
              child: DateField(value: _tanggal, onChanged: (d) => setState(() => _tanggal = d))),
          Labeled(
              label: 'Keterangan',
              child: AppTextField(controller: _ket, hint: 'Keterangan (opsional)', maxLines: 3)),
          const SizedBox(height: 6),
          Row(children: [
            Expanded(
                child: OutlinedButton(
                    onPressed: _loading ? null : () => Navigator.of(context).pop(),
                    child: const Text('Batal'))),
            const SizedBox(width: 12),
            Expanded(child: PrimaryButton(label: 'Simpan', onPressed: _save, loading: _loading)),
          ]),
        ]),
      ),
    );
  }
}
