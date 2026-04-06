import 'package:flutter/material.dart';
import '../../data/models/product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get total => product.price * quantity;
}

class CartProvider with ChangeNotifier {
  // تخزين العناصر في Map حيث المفتاح هو ID المنتج لسهولة الوصول والتعديل
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => {..._items};

  int get itemCount => _items.length;

  /// حساب المبلغ الإجمالي لكل السلة (بصرامة تامة)
  double get totalAmount {
    double total = 0.0;
    _items.forEach((key, cartItem) {
      total += cartItem.total;
    });
    return total;
  }

  /// إضافة منتج للسلة (أو زيادة الكمية إذا كان موجوداً) مع التحقق من المخزون
  void addToCart(ProductModel product) {
    if (_items.containsKey(product.id)) {
      // التحقق من عدم تجاوز الكمية المتوفرة في المخزون (بصرامة)
      if (_items[product.id]!.quantity < product.stockQuantity) {
        _items.update(
          product.id,
          (existingItem) => CartItem(
            product: existingItem.product,
            quantity: existingItem.quantity + 1,
          ),
        );
      }
    } else {
      // إذا كان منتجاً جديداً، أضفه للسلة (بشرط وجود مخزون)
      if (product.stockQuantity > 0) {
        _items.putIfAbsent(
          product.id,
          () => CartItem(product: product),
        );
      }
    }
    notifyListeners();
  }

  /// إنقاص الكمية أو حذف المنتج إذا وصلت للصفر (محفوظة بصرامة)
  void removeSingleItem(String productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items.update(
        productId,
        (existingItem) => CartItem(
          product: existingItem.product,
          quantity: existingItem.quantity - 1,
        ),
      );
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  /// حذف المنتج نهائياً من السلة بغض النظر عن الكمية
  void removeItem(String productId) {
    _items.remove(productId);
    notifyListeners();
  }

  /// تفريغ السلة بالكامل (بعد نجاح عملية الشراء مثلاً)
  void clearCart() {
    _items.clear();
    notifyListeners();
  }

  /// ميزة متقدمة: التحقق من وجود منتج معين في السلة
  bool isInCart(String productId) {
    return _items.containsKey(productId);
  }

  /// ميزة متقدمة: الحصول على كمية منتج معين في السلة
  int getProductQuantity(String productId) {
    return _items[productId]?.quantity ?? 0;
  }

  // --- الميزات والتعديلات الجديدة اللازمة للتوافق مع نظام الدفع والمخزون ---

  /// ميزة جديدة بصرامة: حساب إجمالي عدد القطع (Units) وليس فقط عدد الأنواع
  int get totalUnitsCount {
    int total = 0;
    _items.forEach((key, cartItem) {
      total += cartItem.quantity;
    });
    return total;
  }

  /// ميزة جديدة بصرامة: التحقق مما إذا كانت السلة تحتوي على منتجات غير متوفرة
  /// مفيدة جداً قبل الانتقال لصفحة الدفع لضمان عدم حدوث خطأ
  bool validateStock() {
    for (var item in _items.values) {
      if (item.quantity > item.product.stockQuantity) {
        return false;
      }
    }
    return true;
  }

  /// ميزة جديدة بصرامة: تحديث كمية المنتج مباشرة (مفيدة لواجهة سلة المشتريات)
  void updateQuantity(String productId, int newQuantity) {
    if (!_items.containsKey(productId) || newQuantity < 1) return;
    
    // التأكد من أن الكمية الجديدة لا تتجاوز المخزون
    if (newQuantity <= _items[productId]!.product.stockQuantity) {
      _items[productId]!.quantity = newQuantity;
      notifyListeners();
    }
  }

  /// ميزة جديدة بصرامة: تحويل السلة إلى صيغة قائمة (List) لسهولة التعامل مع Supabase
  /// تم تحديث المفاتيح لتطابق تماماً ما تطلبه دالة createAdvancedOrder في الخدمة
  List<Map<String, dynamic>> get cartAsList {
    return _items.values.map((item) => {
      'product_id': item.product.id,
      'title': item.product.title,
      'quantity': item.quantity,
      'price': item.product.price, // هذا سيتحول لـ price_at_time في السيرفس
      'subtotal': item.total,
    }).toList();
  }

  /// ميزة إضافية: تحديث المخزون محلياً بعد جلب بيانات جديدة من السيرفر
  /// لضمان عدم محاولة المستخدم طلب كمية أكبر مما هو متاح حالياً
  void syncWithLatestStock(String productId, int latestStock) {
    if (_items.containsKey(productId)) {
       if (_items[productId]!.quantity > latestStock) {
         if (latestStock > 0) {
           _items[productId]!.quantity = latestStock;
         } else {
           _items.remove(productId);
         }
         notifyListeners();
       }
    }
  }
}