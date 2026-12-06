import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../config.dart';
import '../../models/models.dart';
import '../../services/repo.dart';
import '../../theme.dart';
import '../../utils.dart';
import '../../widgets/common.dart';

class BarangFormScreen extends StatefulWidget {
  final Barang? existing;
  const BarangFormScreen({super.key, this.existing});

  @override
  State<BarangFormScreen> createState() => _BarangFormScreenState();
}

class _BarangFormScreenState extends State<BarangFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _nama;
  late final TextEditingController _kode;
  late final TextEditingController _jumlah;
  late final TextEditingController _lokasi;
  late final TextEditingController _ket;
  late String _kondisi;
  late DateTime _tanggal;
  Kategori? _kategori;
  List<Kategori> _kategoriList = [];
  Uint8List? _fotoBytes;
  String? _fotoName;
  String? _fotoUrl;
  bool _loading = false;
  bool _kategoriLoaded = false;

  bool get _edit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final b = widget.existing;
    _nama = TextEditingController(text: b?.nama ?? '');
    _kode = TextEditingController(text: b?.kode ?? '');
    _jumlah = TextEditingController(text: b == null ? '1' : '${b.jumlah}');
    _lokasi = TextEditingController(text: b?.lokasi ?? '');
    _ket = TextEditingController(text: b?.keterangan ?? '');
    _kondisi = b?.kondisi ?? 'Baik';
    _tanggal = b?.tanggal ?? DateTime.now();
    _fotoUrl = b?.fotoUrl;
    _loadKategori();
  }

  Future<void> _loadKategori() async {
    try {
      final list = await Repo.kategori();
      if (!mounted) return;
      setState(() {
        _kategoriList = list;
        _kategoriLoaded = true;
        final id = widget.existing?.kategoriId;
        if (id != null) {
          for (final k in list) {
            if (k.id == id) _kategori = k;
          }
        }
      });
    } catch (e) {
      if (mounted) snack(context, errMsg(e), error: true);
    }
  }

  @override
  void dispose() {
    for (final c in [_nama, _kode, _jumlah, _lokasi, _ket]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickFoto() async {
    final src = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari Galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery)),
          ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Ambil dengan Kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera)),
        ]),
      ),
    );
    if (src == null) return;
    try {
      final x = await ImagePicker().pickImage(source: src, maxWidth: 1280, imageQuality: 80);
      if (x == null) return;
      final bytes = await x.readAsBytes();
      setState(() {
        _fotoBytes = bytes;
        _fotoName = x.name;
      });
    } catch (e) {
      if (mounted) snack(context, 'Tidak dapat mengambil foto: ${errMsg(e)}', error: true);
    }
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      var url = _fotoUrl;
      if (_fotoBytes != null) {
        url = await Repo.uploadFoto(_fotoBytes!, _fotoName ?? 'foto.jpg');
      }
      final jumlah = int.parse(_jumlah.text.trim());
      if (_edit) {
        await Repo.updateBarang(widget.existing!.id,
            kode: _kode.text,
            nama: _nama.text,
            kategoriId: _kategori?.id,
            jumlah: jumlah,
            kondisi: _kondisi,
            lokasi: _lokasi.text,
            tanggal: _tanggal,
            keterangan: _ket.text,
            fotoUrl: url);
      } else {
        await Repo.addBarang(
            kode: _kode.text,
            nama: _nama.text,
            kategoriId: _kategori?.id,
            jumlah: jumlah,
            kondisi: _kondisi,
            lokasi: _lokasi.text,
            tanggal: _tanggal,
            keterangan: _ket.text,
            fotoUrl: url);
      }
      if (!mounted) return;
      Navigator.of(context).pop();
      snack(context, _edit ? 'Barang diperbarui' : 'Barang ditambahkan');
    } catch (e) {
      if (mounted) snack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget preview;
    if (_fotoBytes != null) {
      preview = Image.memory(_fotoBytes!, fit: BoxFit.cover);
    } else if (_fotoUrl != null && _fotoUrl!.isNotEmpty) {
      preview = Image.network(_fotoUrl!, fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined));
    } else {
      preview = Column(mainAxisAlignment: MainAxisAlignment.center, children: const [
        Icon(Icons.photo_camera, size: 34, color: AppColors.blue),
        SizedBox(height: 6),
        Text('Upload Foto',
            style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w700)),
      ]);
    }

    return Scaffold(
      appBar: AppBar(title: Text(_edit ? 'Edit Barang' : 'Tambah Barang')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          InkWell(
            onTap: _pickFoto,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 150,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.lightBlue.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: SizedBox.expand(child: preview),
            ),
          ),
          const SizedBox(height: 16),
          Labeled(
              label: 'Nama Barang',
              child: AppTextField(
                  controller: _nama,
                  hint: 'Contoh: Mikroskop',
                  validator: (v) => requiredField(v, 'Nama barang'))),
          Labeled(
              label: 'Kode Inventaris',
              child: AppTextField(
                  controller: _kode,
                  hint: 'KB-001',
                  validator: (v) => requiredField(v, 'Kode inventaris'))),
          Labeled(
              label: 'Kategori',
              child: PickerField<Kategori>(
                hint: _kategoriLoaded ? 'Pilih Kategori' : 'Memuat kategori...',
                title: 'Pilih Kategori',
                value: _kategori,
                options: _kategoriList,
                labelOf: (k) => k.nama,
                onChanged: (k) => setState(() => _kategori = k),
              )),
          Labeled(
              label: 'Jumlah Barang',
              child: AppTextField(
                  controller: _jumlah,
                  hint: '1',
                  keyboardType: TextInputType.number,
                  validator: (v) => validatePositiveInt(v, allowZero: true))),
          Labeled(
              label: 'Kondisi',
              child: PickerField<String>(
                hint: 'Pilih Kondisi',
                title: 'Pilih Kondisi',
                value: _kondisi,
                options: AppConfig.kondisiList,
                labelOf: (k) => k,
                onChanged: (k) => setState(() => _kondisi = k),
              )),
          Labeled(
              label: 'Lokasi',
              child: AppTextField(controller: _lokasi, hint: 'Contoh: Laboratorium IPA')),
          Labeled(
              label: 'Tanggal Pendataan',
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
            Expanded(
                child: PrimaryButton(label: 'Simpan', onPressed: _save, loading: _loading)),
          ]),
          const SizedBox(height: 24),
        ]),
      ),
    );
  }
}
