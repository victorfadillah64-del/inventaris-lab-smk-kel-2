import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/models.dart';
import '../utils.dart';

Future<Uint8List> buildLaporanPdf(LaporanData d, {String sekolah = 'SMK Cibitung 1'}) async {
  final doc = pw.Document();
  final s = d.stats;

  pw.Widget cell(String t, {bool bold = false, PdfColor? color, pw.TextAlign? align}) => pw.Padding(
        padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
        child: pw.Text(t,
            textAlign: align,
            style: pw.TextStyle(
                fontSize: 9,
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                color: color)),
      );

  final rows = <pw.TableRow>[
    pw.TableRow(
      decoration: const pw.BoxDecoration(color: PdfColors.blue900),
      children: [
        cell('No', bold: true, color: PdfColors.white),
        cell('Kode', bold: true, color: PdfColors.white),
        cell('Nama Barang', bold: true, color: PdfColors.white),
        cell('Kategori', bold: true, color: PdfColors.white),
        cell('Jumlah', bold: true, color: PdfColors.white),
        cell('Kondisi', bold: true, color: PdfColors.white),
        cell('Lokasi', bold: true, color: PdfColors.white),
      ],
    ),
    for (var i = 0; i < d.items.length; i++)
      pw.TableRow(
        decoration: pw.BoxDecoration(color: i.isOdd ? PdfColors.grey100 : PdfColors.white),
        children: [
          cell('${i + 1}'),
          cell(d.items[i].kode),
          cell(d.items[i].nama),
          cell(d.items[i].kategoriNama ?? '-'),
          cell('${d.items[i].jumlah}'),
          cell(d.items[i].kondisi),
          cell(d.items[i].lokasi ?? '-'),
        ],
      ),
  ];

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      header: (ctx) => pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text('LAPORAN INVENTARIS LABORATORIUM',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
        pw.Text(sekolah, style: const pw.TextStyle(fontSize: 12)),
        pw.Text('Periode: ${d.periode}', style: const pw.TextStyle(fontSize: 11)),
        pw.Divider(),
      ]),
      footer: (ctx) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text('Halaman ${ctx.pageNumber} / ${ctx.pagesCount}',
            style: const pw.TextStyle(fontSize: 8)),
      ),
      build: (ctx) => [
        pw.SizedBox(height: 6),
        pw.Text('Ringkasan', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        pw.Bullet(text: 'Jenis barang terdata: ${s.jenis}', style: const pw.TextStyle(fontSize: 10)),
        pw.Bullet(text: 'Total unit barang: ${s.total}', style: const pw.TextStyle(fontSize: 10)),
        pw.Bullet(text: 'Kondisi Baik: ${s.baik}', style: const pw.TextStyle(fontSize: 10)),
        pw.Bullet(text: 'Kondisi Rusak: ${s.rusak}', style: const pw.TextStyle(fontSize: 10)),
        pw.Bullet(text: 'Kondisi Perbaikan: ${s.perbaikan}', style: const pw.TextStyle(fontSize: 10)),
        pw.Bullet(
            text: 'Mutasi masuk ${d.periode}: ${d.mutasiMasuk} unit',
            style: const pw.TextStyle(fontSize: 10)),
        pw.Bullet(
            text: 'Mutasi keluar ${d.periode}: ${d.mutasiKeluar} unit',
            style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 12),
        pw.Text('Daftar Barang', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 6),
        pw.Table(
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
          columnWidths: const {
            0: pw.FixedColumnWidth(26),
            1: pw.FixedColumnWidth(52),
            2: pw.FlexColumnWidth(3),
            3: pw.FlexColumnWidth(2),
            4: pw.FixedColumnWidth(40),
            5: pw.FixedColumnWidth(52),
            6: pw.FlexColumnWidth(2.5),
          },
          children: rows,
        ),
        pw.SizedBox(height: 14),
        pw.Text('Dicetak: ${fmtDate(DateTime.now())}', style: const pw.TextStyle(fontSize: 9)),
      ],
    ),
  );
  return doc.save();
}
