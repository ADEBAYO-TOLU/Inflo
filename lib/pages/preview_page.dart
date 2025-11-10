
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import '../models/invoice.dart';
import '../services/invoice_pdf_service.dart';

class PreviewPage extends StatelessWidget {
  final Uint8List bytes;
  final InvoiceData invoice;
  const PreviewPage({Key? key, required this.bytes, required this.invoice}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice Preview')),
      body: Column(
        children: [
          Expanded(
            child: PdfPreview(
              build: (format) async => bytes,
              allowPrinting: true,
              allowSharing: true,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    // Save / download
                    await InvoicePdfService.generateAndSave(invoice);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Download triggered.')));
                  },
                  icon: const Icon(Icons.download),
                  label: const Text('Download'),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  onPressed: () async {
                    await Printing.layoutPdf(onLayout: (format) async => bytes);
                  },
                  icon: const Icon(Icons.print),
                  label: const Text('Print'),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
