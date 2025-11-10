
class InvoiceItem {
  String description;
  int qty;
  double unitPrice;
  InvoiceItem({required this.description, required this.qty, required this.unitPrice});

  Map<String, dynamic> toMap() => {
    'description': description,
    'qty': qty,
    'unitPrice': unitPrice,
  };
}

class InvoiceData {
  final String businessName;
  final String address;
  final String phone;
  final String website;
  final String invoiceId;
  final String billToName;
  final String billToEmail;
  final List<InvoiceItem> items;
  final double taxPercent;

  InvoiceData({
    required this.businessName,
    required this.address,
    required this.phone,
    required this.website,
    required this.invoiceId,
    required this.billToName,
    required this.billToEmail,
    required this.items,
    required this.taxPercent,
  });

  List<Map<String, dynamic>> get itemsAsMap => items.map((e) => e.toMap()).toList();
}
