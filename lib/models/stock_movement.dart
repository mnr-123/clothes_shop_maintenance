/// One change to a product's stock (restock, sale or adjustment).
class StockMovement {
  const StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.change,
    required this.reason,
    required this.note,
    required this.createdAt,
  });

  final int id;
  final int productId;
  final String productName;

  /// Positive when stock goes up, negative when it goes down.
  final int change;

  /// One of: opening, restock, sale, adjustment.
  final String reason;
  final String note;
  final DateTime createdAt;

  String get reasonLabel {
    switch (reason) {
      case 'opening':
        return 'Opening stock';
      case 'restock':
        return 'Restock';
      case 'sale':
        return 'Sale';
      default:
        return 'Adjustment';
    }
  }

  factory StockMovement.fromMap(Map<String, Object?> map) {
    return StockMovement(
      id: map['id'] as int,
      productId: map['product_id'] as int,
      productName: map['product_name'] as String,
      change: map['change'] as int,
      reason: map['reason'] as String,
      note: map['note'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }
}
