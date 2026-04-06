import 'product_model.dart';

class CartItemModel {
  final ProductModel product;
  final int quantity;

  CartItemModel({
    required this.product,
    this.quantity = 1,
  });

  /// حساب الإجمالي لهذا العنصر (السعر × الكمية)
  double get totalItemPrice => product.price * quantity;

  /// تحويل البيانات من JSON (مفيد عند استرجاع السلة المحفوظة)
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      product: ProductModel.fromJson(json['product']),
      quantity: json['quantity'] ?? 1,
    );
  }

  /// تحويل البيانات إلى JSON (مفيد عند حفظ السلة في التخزين المحلي أو Supabase)
  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'item_total': totalItemPrice, // اختياري للحسابات السريعة
    };
  }

  /// إنشاء نسخة جديدة مع تعديل الكمية (بصرامة تامة)
  CartItemModel copyWith({
    ProductModel? product,
    int? quantity,
  }) {
    return CartItemModel(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  // ميزة المقارنة لضمان دقة العمليات داخل الـ Provider
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CartItemModel &&
          runtimeType == other.runtimeType &&
          product.id == other.product.id;

  @override
  int get hashCode => product.id.hashCode;
}