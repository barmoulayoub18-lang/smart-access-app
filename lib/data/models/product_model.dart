class ProductModel {
  final String id;
  final String title;
  final String description;
  final double price;
  final String imageUrl;
  final int stockQuantity;
  final DateTime? createdAt;
  final DateTime? updatedAt; // ميزة جديدة متوافقة مع SQL

  ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.stockQuantity,
    this.createdAt,
    this.updatedAt,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // --- المحافظة على دوال التحقق الأصلية بدقة تامة ---
    double parsePrice(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    int parseStock(dynamic val) {
      if (val == null) return 0;
      if (val is int) return val;
      return int.tryParse(val.toString()) ?? 0;
    }

    String safeString(dynamic val, {String fallback = ''}) {
      if (val == null) return fallback;
      return val.toString();
    }

    DateTime? parseDate(dynamic val) {
      if (val == null) return null;
      return DateTime.tryParse(val.toString());
    }

    // تم الضبط ليتوافق 100% مع أسماء الحقول في جدول public.store_products
    return ProductModel(
      id: safeString(json['id']),
      title: safeString(json['title'], fallback: 'منتج غير مسمى'),
      description: safeString(json['description']),
      price: parsePrice(json['price']),
      // الأولوية لـ image_url كما هو محدد في السكيما الخاصة بك
      imageUrl: safeString(json['image_url'] ?? json['imageUrl'], fallback: ''),
      stockQuantity: parseStock(json['stock_quantity'] ?? json['stockQuantity']),
      createdAt: parseDate(json['created_at'] ?? json['createdAt']),
      updatedAt: parseDate(json['updated_at'] ?? json['updatedAt']),
    );
  }

  // 🔥 تحويل الكائن إلى JSON لعمليات الإضافة والتعديل (CRUD)
  // تم ضبطه ليكون متوافقاً 100% مع أسماء الحقول في Supabase (snake_case)
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'title': title,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'stock_quantity': stockQuantity,
    };
    
    // عند التعديل نرسل الـ ID، أما عند الإضافة فنتركه ليتم توليده تلقائياً من Supabase
    if (id.isNotEmpty && id != '0' && id != 'null') {
      data['id'] = id;
    }
    return data;
  }

  // --- الخصائص المساعدة (Helpers) محفوظة كما هي ---
  
  bool get isAvailable => stockQuantity > 0;

  String get formattedPrice => "${price.toStringAsFixed(0)} د.ج";

  // دالة نسخ الكائن مع تعديل قيم محددة (محفوظة بدقة كما طلبت)
  ProductModel copyWith({
    String? id,
    String? title,
    String? description,
    double? price,
    String? imageUrl,
    int? stockQuantity,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}