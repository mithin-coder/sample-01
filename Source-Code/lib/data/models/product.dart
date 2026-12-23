import 'category.dart';

/// A single tracked product and its expiry date.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.createdAt,
    this.barcode,
    this.category = Category.other,
    this.quantity = 1,
    this.notes,
    this.notifiedAt,
  });

  final String id;
  final String name;
  final String? barcode;
  final Category category;
  final DateTime expiryDate;
  final int quantity;
  final String? notes;
  final DateTime createdAt;

  /// Last time a reminder was shown for this product, to avoid duplicates.
  final DateTime? notifiedAt;

  Product copyWith({
    String? name,
    String? barcode,
    Category? category,
    DateTime? expiryDate,
    int? quantity,
    String? notes,
    DateTime? notifiedAt,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      barcode: barcode ?? this.barcode,
      category: category ?? this.category,
      expiryDate: expiryDate ?? this.expiryDate,
      quantity: quantity ?? this.quantity,
      notes: notes ?? this.notes,
      createdAt: createdAt,
      notifiedAt: notifiedAt ?? this.notifiedAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'barcode': barcode,
      'category': category.name,
      'expiryDate': expiryDate.toIso8601String(),
      'quantity': quantity,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'notifiedAt': notifiedAt?.toIso8601String(),
    };
  }

  factory Product.fromMap(Map<dynamic, dynamic> map) {
    final String? notified = map['notifiedAt'] as String?;
    return Product(
      id: map['id'] as String,
      name: map['name'] as String,
      barcode: map['barcode'] as String?,
      category: Category.fromName(map['category'] as String?),
      expiryDate: DateTime.parse(map['expiryDate'] as String),
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
      notes: map['notes'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      notifiedAt: notified == null ? null : DateTime.parse(notified),
    );
  }
}
