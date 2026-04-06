class OrderModel {
  final String? id;
  final String? productId; // تم جعله اختياري ليتوافق مع علاقة الـ Foreign Key
  final String productName;
  final double price;
  final String customerName;
  final String? customerPhone;
  final String status; // يقابل delivery_status في قاعدة البيانات
  final double latitude;  // يقابل current_lat (GPS)
  final double longitude; // يقابل current_lng (GPS)
  final String? receiptUrl; // رابط صورة وصل بريدي موب (Cloudinary)
  final String? notes;      // ملاحظات إضافية للطلب
  final DateTime? createdAt; // يقابل updated_at أو created_at العام

  OrderModel({
    this.id,
    this.productId,
    required this.productName,
    required this.price,
    required this.customerName,
    this.customerPhone,
    this.status = 'pending',
    required this.latitude,
    required this.longitude,
    this.receiptUrl,
    this.notes,
    this.createdAt,
  });

  // 1. تحويل JSON من Supabase إلى كائن (Object) بصرامة واحترافية (محفوظ بدقة)
  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id']?.toString(),
      productId: json['product_id']?.toString(),
      productName: json['product_name'] ?? 'منتج غير معروف',
      price: (json['total_price'] ?? json['price'] ?? 0).toDouble(),
      customerName: json['customer_name'] ?? 'زبون مجهول',
      customerPhone: json['customer_phone'],
      status: json['delivery_status'] ?? json['status'] ?? 'pending',
      latitude: (json['current_lat'] ?? json['latitude'] ?? 0).toDouble(),
      longitude: (json['current_lng'] ?? json['longitude'] ?? 0).toDouble(),
      receiptUrl: json['receipt_url'],
      notes: json['notes'],
      createdAt: json['updated_at'] != null || json['created_at'] != null
          ? DateTime.parse(json['updated_at'] ?? json['created_at']) 
          : null,
    );
  }

  // 2. تحويل الكائن إلى JSON لإرسال الطلب (محفوظ بدقة للتوافق مع الـ Schema)
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      'product_name': productName,
      'total_price': price, // التسمية الموحدة في جدول الطلبات المتقدمة
      'customer_name': customerName,
      if (customerPhone != null) 'customer_phone': customerPhone,
      'delivery_status': status,
      'current_lat': latitude,
      'current_lng': longitude,
      if (receiptUrl != null) 'receipt_url': receiptUrl,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'updated_at': createdAt!.toIso8601String(),
    };
  }

  // 3. دوال ذكية لتحديد حالة الطلب (محفوظة بصرامة)
  bool get isCompleted => status == 'delivered';
  bool get isCancelled => status == 'cancelled';
  bool get isPending => status == 'pending';

  // 4. ميزة النسخ (Copy-With) لتحديث حالة الطلب بصرامة تامة (محفوظة بدقة)
  OrderModel copyWith({
    String? id,
    String? productId,
    String? productName,
    double? price,
    String? customerName,
    String? customerPhone,
    String? status,
    double? latitude,
    double? longitude,
    String? receiptUrl,
    String? notes,
    DateTime? createdAt,
  }) {
    return OrderModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      price: price ?? this.price,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}