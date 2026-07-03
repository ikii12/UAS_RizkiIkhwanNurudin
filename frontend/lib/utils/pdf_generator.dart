import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:intl/intl.dart';
import '../models/servis_model.dart';

class PdfGenerator {
  static Future<void> printNota(ServisModel servis) async {
    final pdf = pw.Document();
    
    // Load logo
    final logoImage = pw.MemoryImage(
      (await rootBundle.load('assets/images/logo.png')).buffer.asUint8List(),
    );

    final font = await PdfGoogleFonts.interRegular();
    final fontBold = await PdfGoogleFonts.interBold();

    final currencyFormat = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Row(
                    children: [
                      pw.Image(logoImage, width: 50, height: 50),
                      pw.SizedBox(width: 10),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('Ikhwan Gadget Solution', style: pw.TextStyle(font: fontBold, fontSize: 20)),
                          pw.Text('Service Handphone & Laptop', style: pw.TextStyle(font: font, fontSize: 12, color: PdfColors.grey700)),
                        ],
                      ),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('NOTA SERVIS', style: pw.TextStyle(font: fontBold, fontSize: 24, color: PdfColors.blue800)),
                      pw.Text('#INV-${servis.idServis.toString().padLeft(4, '0')}', style: pw.TextStyle(font: font, fontSize: 14)),
                      pw.Text('Tanggal: ${servis.tanggal}', style: pw.TextStyle(font: font, fontSize: 12)),
                    ],
                  ),
                ],
              ),
              pw.Divider(thickness: 2, height: 30),
              
              // Info Pelanggan & Perangkat
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Informasi Pelanggan:', style: pw.TextStyle(font: fontBold, fontSize: 12)),
                        pw.SizedBox(height: 4),
                        pw.Text('Nama: ${servis.namaPelanggan}', style: pw.TextStyle(font: font, fontSize: 12)),
                        pw.Text('No. HP: ${servis.noHp}', style: pw.TextStyle(font: font, fontSize: 12)),
                      ],
                    ),
                  ),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text('Informasi Perangkat:', style: pw.TextStyle(font: fontBold, fontSize: 12)),
                        pw.SizedBox(height: 4),
                        pw.Text('Perangkat: ${servis.merkPerangkat} - ${servis.modelPerangkat}', style: pw.TextStyle(font: font, fontSize: 12)),
                        pw.Text('Status: ${servis.statusPengerjaan}', style: pw.TextStyle(font: font, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
              pw.SizedBox(height: 16),
              pw.Text('Keluhan:', style: pw.TextStyle(font: fontBold, fontSize: 12)),
              pw.Text(servis.keluhan, style: pw.TextStyle(font: font, fontSize: 12)),
              if (servis.catatan.isNotEmpty) ...[
                pw.SizedBox(height: 8),
                pw.Text('Catatan Teknisi:', style: pw.TextStyle(font: fontBold, fontSize: 12)),
                pw.Text(servis.catatan, style: pw.TextStyle(font: font, fontSize: 12)),
              ],
              
              pw.SizedBox(height: 24),
              
              // Tabel Sparepart/Jasa
              pw.Text('Rincian Biaya & Jasa:', style: pw.TextStyle(font: fontBold, fontSize: 14)),
              pw.SizedBox(height: 8),
              pw.Table.fromTextArray(
                headers: ['Deskripsi', 'Jenis', 'Harga'],
                data: servis.spareparts.map((item) {
                  return [item.nama, item.isJasa ? 'Jasa' : 'Sparepart', currencyFormat.format(item.harga)];
                }).toList(),
                headerStyle: pw.TextStyle(font: fontBold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.blue800),
                cellStyle: pw.TextStyle(font: font),
                cellAlignment: pw.Alignment.centerLeft,
                columnWidths: {
                  0: const pw.FlexColumnWidth(3),
                  1: const pw.FlexColumnWidth(1),
                  2: const pw.FlexColumnWidth(1.5),
                },
              ),
              pw.SizedBox(height: 16),
              
              // Total Biaya
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.end,
                children: [
                  pw.Text('Total Biaya: ', style: pw.TextStyle(font: fontBold, fontSize: 16)),
                  pw.Text(currencyFormat.format(servis.totalBiaya), style: pw.TextStyle(font: fontBold, fontSize: 16, color: PdfColors.blue800)),
                ],
              ),
              
              pw.SizedBox(height: 24),
              if (servis.garansi)
                pw.Container(
                  padding: const pw.EdgeInsets.all(8),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.green),
                    borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
                  ),
                  child: pw.Text('Bergaransi Servis 30 Hari', style: pw.TextStyle(font: fontBold, color: PdfColors.green)),
                ),
                
              pw.Spacer(),
              pw.Divider(),
              pw.Center(
                child: pw.Text('Terima kasih telah mempercayakan servis perangkat Anda kepada kami.', style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey700)),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Nota_Servis_${servis.namaPelanggan.replaceAll(' ', '_')}.pdf',
    );
  }
}
