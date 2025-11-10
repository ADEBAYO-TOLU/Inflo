
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/invoice.dart';
import '../services/invoice_pdf_service.dart';
import 'preview_page.dart';

class InvoiceFormPage extends StatefulWidget {
  const InvoiceFormPage({Key? key}) : super(key: key);
  @override
  State<InvoiceFormPage> createState() => _InvoiceFormPageState();
}

class _InvoiceFormPageState extends State<InvoiceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController(text: 'BLD brand');
  final _addressController = TextEditingController(text: 'Lagos, Nigeria');
  final _phoneController = TextEditingController(text: '0814230809');
  final _websiteController = TextEditingController(text: 'www.inflow.com');
  final _invoiceIdController = TextEditingController();
  final _billToNameController = TextEditingController(text: 'Nifesi Odumirin');
  final _billToEmailController = TextEditingController(text: 'nifesiodumirin@gmail.com');
  final _taxPercentController = TextEditingController(text: '6.103275');

  List<InvoiceItem> items = [];

  @override
  void initState() {
    super.initState();
    items.add(InvoiceItem(description: 'Air Force 1 (Jordan white)', qty: 1, unitPrice: 40000));
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    _invoiceIdController.dispose();
    _billToNameController.dispose();
    _billToEmailController.dispose();
    _taxPercentController.dispose();
    super.dispose();
  }

  void _addItem() => setState(() => items.add(InvoiceItem(description: '', qty: 1, unitPrice: 0)));
  void _removeItem(int i) => setState(() => items.removeAt(i));

  Future<void> _onGenerate() async {
    if (!_formKey.currentState!.validate()) return;
    final id = _invoiceIdController.text.trim().isEmpty ? const Uuid().v4().substring(0,10) : _invoiceIdController.text.trim();
    final invoice = InvoiceData(
      businessName: _businessNameController.text.trim(),
      address: _addressController.text.trim(),
      phone: _phoneController.text.trim(),
      website: _websiteController.text.trim(),
      invoiceId: id,
      billToName: _billToNameController.text.trim(),
      billToEmail: _billToEmailController.text.trim(),
      items: items,
      taxPercent: double.tryParse(_taxPercentController.text) ?? 0.0,
    );

    // Build bytes (so preview can render)
    final bytes = await InvoicePdfService.buildPdfBytes(invoice);

    // Navigate to preview page and pass bytes and invoice
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => PreviewPage(bytes: bytes, invoice: invoice)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Invoice Builder')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(children: [
            TextFormField(controller: _businessNameController, decoration: const InputDecoration(labelText: 'Business Name')),
            TextFormField(controller: _addressController, decoration: const InputDecoration(labelText: 'Address')),
            TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'Phone')),
            TextFormField(controller: _websiteController, decoration: const InputDecoration(labelText: 'Website')),
            const SizedBox(height: 12),
            TextFormField(controller: _invoiceIdController, decoration: const InputDecoration(labelText: 'Invoice ID (auto if blank)')),
            TextFormField(controller: _billToNameController, decoration: const InputDecoration(labelText: 'Bill To Name')),
            TextFormField(controller: _billToEmailController, decoration: const InputDecoration(labelText: 'Bill To Email')),
            const SizedBox(height: 12),
            TextFormField(controller: _taxPercentController, decoration: const InputDecoration(labelText: 'Tax %'), keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('Items', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(onPressed: _addItem, icon: const Icon(Icons.add), label: const Text('Add')),
            ]),
            const SizedBox(height: 8),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              itemBuilder: (context, idx) {
                final it = items[idx];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(children: [
                      TextFormField(initialValue: it.description, decoration: const InputDecoration(labelText: 'Description'), onChanged: (v) => it.description = v, validator: (v) => (v==null||v.trim().isEmpty)?'Required':null),
                      Row(children: [
                        Expanded(child: TextFormField(initialValue: it.qty.toString(), decoration: const InputDecoration(labelText: 'Qty'), keyboardType: TextInputType.number, onChanged: (v)=> it.qty = int.tryParse(v) ?? 1)),
                        const SizedBox(width: 8),
                        Expanded(child: TextFormField(initialValue: it.unitPrice.toStringAsFixed(2), decoration: const InputDecoration(labelText: 'Unit Price (NGN)'), keyboardType: TextInputType.number, onChanged: (v)=> it.unitPrice = double.tryParse(v) ?? 0.0)),
                        IconButton(onPressed: ()=> _removeItem(idx), icon: const Icon(Icons.delete, color: Colors.red)),
                      ]),
                    ]),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            SizedBox(width: double.infinity, child: ElevatedButton(onPressed: _onGenerate, child: const Text('Generate Invoice PDF'))),
          ]),
        ),
      ),
    );
  }
}
