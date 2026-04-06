class OrderItemModel {
  final String? id;
  final String orderId;    // الربط مع المعرف الفرعي للطلب الكلي
  final String productId;  // الربط مع المنتج المختار
  final String productName; // تخزين الاسم لضمان بقاء السجل حتى لو حُذف المنتج
  final int quantity;
  final double priceAtPurchase; // السعر عند الشراء (لتجنب مشاكل تغيير الأسعار لاحقاً)

  OrderItemModel({
    this.id,
    required this.orderId,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.priceAtPurchase,
  });

  // 1. تحويل JSON من Supabase إلى كائن (Object) بصرامة تامة
  factory OrderItemModel.fromJson(Map<String, dynamic> json) {
    return OrderItemModel(
      id: json['id']?.toString(),
      orderId: json['order_id']?.toString() ?? '',
      productId: json['product_id']?.toString() ?? '',
      productName: json['product_name']?.toString() ?? 'منتج غير معروف',

      quantity: int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,

      priceAtPurchase: double.tryParse(
            json['price_at_purchase']?.toString() ?? '0.0',
          ) ??
          0.0,
    );
  }

  // 2. تحويل الكائن إلى JSON للإرسال (Insert Operation)
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'order_id': orderId,
      'product_id': productId,
      'product_name': productName,
      'quantity': quantity,
      'price_at_purchase': priceAtPurchase,
    };
  }

  // 3. حساب المجموع الفرعي لهذا البند بصرامة
  double get subTotal => quantity * priceAtPurchase;

  // 4. ميزة النسخ (Copy-With) لإدارة الحالة بدقة
  OrderItemModel copyWith({
    String? id,
    String? orderId,
    String? productId,
    String? productName,
    int? quantity,
    double? priceAtPurchase,
  }) {
    return OrderItemModel(
      id: id ?? this.id,
      orderId: orderId ?? this.orderId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      priceAtPurchase: priceAtPurchase ?? this.priceAtPurchase,
    );
  }
}