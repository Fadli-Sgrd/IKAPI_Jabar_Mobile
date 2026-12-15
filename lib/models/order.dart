class OrderRecord {
  final String invoiceNumber;
  final int totalAmount;
  final int itemCount;
  final String status; // Lunas
  final String bookTitles;
  final DateTime createdAt;

  const OrderRecord({
    required this.invoiceNumber,
    required this.totalAmount,
    required this.itemCount,
    required this.status,
    required this.bookTitles,
    required this.createdAt,
  });

  factory OrderRecord.fromMap(Map<String, dynamic> map) {
    return OrderRecord(
      invoiceNumber: (map['invoice_number'] ?? '').toString(),
      totalAmount: int.tryParse(map['total_amount'].toString()) ?? 0,
      itemCount: int.tryParse(map['item_count'].toString()) ?? 0,
      status: (map['status'] ?? 'Lunas').toString(),
      bookTitles: (map['book_titles'] ?? '').toString(),
      createdAt:
          DateTime.tryParse((map['created_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'invoice_number': invoiceNumber,
        'total_amount': totalAmount,
        'item_count': itemCount,
        'status': status,
        'book_titles': bookTitles,
        'created_at': createdAt.toUtc().toIso8601String(),
      };
}
