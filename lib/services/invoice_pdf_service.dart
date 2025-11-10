
import 'dart:typed_data';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_filex/open_filex.dart';
import 'dart:html' as html; // web only
import '../models/invoice.dart';

class InvoicePdfService {
  static Future<Uint8List> buildPdfBytes(InvoiceData data) async {
    final pdf = pw.Document();
    final formatCurrency = NumberFormat.currency(symbol: 'NGN ', decimalDigits: 2, locale: 'en_US');
    final dateStr = DateFormat.yMMMMd().format(DateTime.now());

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(24),
      build: (pw.Context context) => [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(data.businessName, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 6),
                    pw.Text(data.address, style: pw.TextStyle(fontSize: 10)),
                    pw.Text('Phone: ' + data.phone, style: pw.TextStyle(fontSize: 10)),
                    pw.Text('Website: ' + data.website, style: pw.TextStyle(fontSize: 10)),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('INVOICE', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 6),
                    pw.Text('Invoice ID: ' + data.invoiceId, style: pw.TextStyle(fontSize: 10)),
                    pw.Text('Date: ' + dateStr, style: pw.TextStyle(fontSize: 10)),
                    pw.SizedBox(height: 10),
                    pw.Text('BILL TO:', style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold)),
                    pw.Text(data.billToName, style: pw.TextStyle(fontSize: 10)),
                    pw.Text(data.billToEmail, style: pw.TextStyle(fontSize: 10)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 12),
            pw.Text('Items Summary', style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 6),
            pw.Table.fromTextArray(
              headers: ['Item Description', 'Qty', 'Unit Price', 'Total'],
              data: data.itemsAsMap.map((it) {
                final desc = it['description'] ?? '';
                final qty = it['qty'] ?? 0;
                final unit = formatCurrency.format(it['unitPrice'] ?? 0.0);
                final total = formatCurrency.format((it['unitPrice'] ?? 0.0) * qty);
                return [desc, qty.toString(), unit, total];
              }).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              cellStyle: pw.TextStyle(fontSize: 10),
              headerDecoration: pw.BoxDecoration(color: PdfColors.grey200),
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              columnWidths: {0: pw.FlexColumnWidth(4), 1: pw.FlexColumnWidth(1), 2: pw.FlexColumnWidth(2), 3: pw.FlexColumnWidth(2)},
            ),
            pw.SizedBox(height: 12),
            pw.Container(
              alignment: pw.Alignment.centerRight,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  _rowTotal('Subtotal', _subtotal(data), formatCurrency),
                  pw.SizedBox(height: 6),
                  _rowTotal('Tax', _taxAmount(data), formatCurrency),
                  pw.Divider(),
                  _rowTotal('TOTAL DUE', _totalDue(data), formatCurrency, isBold: true),
                ],
              ),
            )
          ],
        )
      ],
    ));

    return pdf.save();
  }

  static pw.Widget _rowTotal(String label, double amount, NumberFormat fmt, {bool isBold = false}) {
    return pw.Row(mainAxisSize: pw.MainAxisSize.min, children: [
      pw.Text(label + ': ', style: pw.TextStyle(fontSize: 11, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      pw.SizedBox(width: 8),
      pw.Text(fmt.format(amount), style: pw.TextStyle(fontSize: 11, fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal)),
    ]);
  }

  static double _subtotal(InvoiceData data) => data.items.fold(0.0, (s, it) => s + it.unitPrice * it.qty);
  static double _taxAmount(InvoiceData data) => _subtotal(data) * (data.taxPercent / 100.0);
  static double _totalDue(InvoiceData data) => _subtotal(data) + _taxAmount(data);

  static Future<void> generateAndSave(InvoiceData data) async {
    final bytes = await buildPdfBytes(data);
    if (kIsWeb) {
      final blob = html.Blob([bytes], 'application/pdf');
      final url = html.Url.createObjectUrlFromBlob(blob);
      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', 'invoice_${data.invoiceId}.pdf')
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final path = '\${dir.path}/invoice_\${data.invoiceId}.pdf';
      final file = File(path);
      await file.writeAsBytes(bytes);
      await OpenFilex.open(path);
    }
  }
}
