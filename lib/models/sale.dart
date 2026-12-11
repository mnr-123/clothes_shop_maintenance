/// One line of an invoice (a product and how many were sold).
class SaleItem {
  const SaleItem({
    required this.productId,
    required this.productName,
    required this.unitPrice,
    required this.quantity,
  });

  final int? productId;
  final String productName;
  final double unitPrice;
  final int quantity;

  double get lineTotal => unitPrice * quantity;

  factory SaleItem.fromMap(Map<String, Object?> map) {
    return SaleItem(
      productId: map['product_id'] as int?,
      productName: map['product_name'] as String,
      unitPrice: (map['unit_price'] as num).toDouble(),
      quantity: map['quantity'] as int,
    );
  }
}

/// One invoice.
class Sale {
  const Sale({
    required this.id,
    required this.invoiceNo,
    required this.customerName,
    required this.total,
    required this.isPaid,
    required this.createdAt,
    required this.itemCount,
    this.items = const [],
  });

  final int id;
  final String invoiceNo;
  final String customerName;
  final double total;
  final bool isPaid;
  final DateTime createdAt;
  final int itemCount;
  final List<SaleItem> items;

  factory Sale.fromMap(Map<String, Object?> map, {List<SaleItem>? items}) {
    return Sale(
      id: map['id'] as int,
      invoiceNo: map['invoice_no'] as String,
      customerName: map['customer_name'] as String,
      total: (map['total'] as num).toDouble(),
      isPaid: (map['is_paid'] as int) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      itemCount: (map['item_count'] as num?)?.toInt() ?? 0,
      items: items ?? const [],
    );
  }
}
