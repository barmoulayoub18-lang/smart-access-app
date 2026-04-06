import 'package:flutter/material.dart'; 
import 'package:geolocator/geolocator.dart';
import '../../data/services/supabase_service.dart';
import '../../data/models/product_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StoreProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  final SupabaseClient _supabaseClient = Supabase.instance.client;

  List<ProductModel> _products = [];
  // 📦 قائمة الطلبات - أساسية لواجهة الإدارة وتدعم البيانات الموسعة
  List<Map<String, dynamic>> _orders = []; 
  
  bool _isLoading = false;
  String _errorMessage = '';

  // ميزات التحميل السريع (Lazy Loading) - محفوظة بصرامة تامة
  bool _isMoreLoading = false;
  bool _hasMore = true;
  int _currentOffset = 0;
  final int _limit = 10; 

  List<ProductModel> get products => _products;
  // 🔥 الـ Getter للطلبات المستخدم في شاشات الإدارة
  List<Map<String, dynamic>> get orders => _orders; 
  bool get isLoading => _isLoading;
  bool get isMoreLoading => _isMoreLoading;
  bool get hasMore => _hasMore;
  String get errorMessage => _errorMessage;

  /// 🔥 جلب المنتجات (التحميل الأولي السريع) - محفوظة بدقة
  Future<void> fetchProducts() async {
    if (_isLoading) return;

    _isLoading = true;
    _errorMessage = '';
    _currentOffset = 0; 
    _hasMore = true;
    notifyListeners();

    try {
      final raw = await _supabaseService.getStoreProductsLazy(0, _limit - 1);
      final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(raw);

      _products = data.map((e) {
        try {
          return ProductModel.fromJson(e);
        } catch (err) {
          debugPrint("❌ Product parse error: $err");
          return null;
        }
      }).whereType<ProductModel>().toList();

      _currentOffset = _products.length;
      if (data.length < _limit) {
        _hasMore = false;
      }
    } catch (e) {
      _errorMessage = "فشل تحميل المنتجات";
      debugPrint("❌ fetchProducts error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 🟢 ميزة التحميل المتدرج (Lazy Loading) - محفوظة بدقة
  Future<void> fetchMoreProducts() async {
    if (_isMoreLoading || !_hasMore) return;

    _isMoreLoading = true;
    notifyListeners();

    try {
      final raw = await _supabaseService.getStoreProductsLazy(
        _currentOffset, 
        _currentOffset + _limit - 1
      );

      final List<Map<String, dynamic>> data = List<Map<String, dynamic>>.from(raw);
      
      if (data.isEmpty) {
        _hasMore = false;
      } else {
        final List<ProductModel> newProducts = data.map((e) {
          try {
            return ProductModel.fromJson(e);
          } catch (err) {
            return null;
          }
        }).whereType<ProductModel>().toList();

        _products.addAll(newProducts);
        _currentOffset += newProducts.length;
        
        if (data.length < _limit) _hasMore = false;
      }
    } catch (e) {
      debugPrint("❌ fetchMoreProducts error: $e");
    } finally {
      _isMoreLoading = false;
      notifyListeners();
    }
  }

  /// 📦 [دالة جلب الطلبات] محدثة لجلب كافة الحقول (الهاتف، الموقع، الوصل) بصرامة
  Future<void> fetchOrders() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      // استخدام الخدمة المحدثة لضمان جلب كافة التفاصيل (الهاتف، الإحداثيات، وصل الدفع)
      final List<Map<String, dynamic>> data = await _supabaseService.getUserOrders();
      _orders = data;
    } catch (e) {
      _errorMessage = "فشل جلب الطلبات";
      debugPrint("❌ fetchOrders error: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ✅ [تحديث الحالة] بصرامة باستخدام الـ Service لضمان التوافق مع SQL
  Future<void> updateOrderStatus(dynamic orderId, String status) async {
    try {
      final bool success = await _supabaseService.updateOrderStatus(orderId.toString(), status);

      if (success) {
        int index = _orders.indexWhere((o) => o['id'].toString() == orderId.toString());
        if (index != -1) {
          _orders[index]['order_status'] = status;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint("❌ updateOrderStatus error: $e");
    }
  }

  /// 🔥 إضافة منتج - محفوظة
  Future<bool> addProduct(ProductModel product) async {
    try {
      final result = await _supabaseService.addStoreProduct(
        title: product.title,
        description: product.description,
        price: product.price,
        imageUrl: product.imageUrl,
        stock: product.stockQuantity,
      );

      if (result) {
        await fetchProducts(); 
      }
      return result;
    } catch (e) {
      debugPrint("❌ addProduct error: $e");
      return false;
    }
  }

  /// 🟢 تعديل منتج - محفوظة
  Future<bool> updateProduct(ProductModel product) async {
    try {
      _setLoading(true);
      await _supabaseClient
          .from('store_products')
          .update(product.toJson())
          .eq('id', product.id);

      await fetchProducts(); 
      return true;
    } catch (e) {
      _errorMessage = "فشل تعديل المنتج";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// 🔴 حذف منتج - محفوظة
  Future<bool> deleteProduct(String productId) async {
    try {
      _setLoading(true);
      await _supabaseClient
          .from('store_products')
          .delete()
          .eq('id', productId);

      _products.removeWhere((p) => p.id == productId);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = "فشل حذف المنتج";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// 🔥 طلب متقدم - محدث ليتوافق مع الحقول الجديدة (customer_phone, payment_receipt_url)
  Future<bool> placeAdvancedOrder({
    required ProductModel product,
    required double lat,
    required double lng,
    required String receiptUrl,
    required String phone, // إضافة الهاتف المطلوب
    String? notes,
  }) async {
    _setLoading(true);
    _errorMessage = '';

    try {
      final user = _supabaseClient.auth.currentUser;
      final orderId = await _supabaseService.createAdvancedOrder(
        customerName: user?.email ?? "زبون",
        phone: phone, // تمرير الهاتف الممرر من الواجهة
        address: "GPS Location",
        totalAmount: product.price,
        receiptUrl: receiptUrl,
        lat: lat,
        lng: lng,
        notes: notes ?? product.title,
        items: [
          {
            'product_id': product.id,
            'quantity': 1,
            'price': product.price,
          }
        ],
      );

      if (orderId != null) {
        await fetchOrders(); // تحديث القائمة فوراً
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = "فشل الطلب";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// 🔥 طلب سريع - محفوظة بصرامة
  Future<bool> placeOrder(ProductModel product) async {
    try {
      if (product.id.isEmpty) return false;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return false;
      }

      final position = await Geolocator.getCurrentPosition();

      return await _supabaseService.placeOrder(
        productId: product.id,
        customerName: _supabaseClient.auth.currentUser?.email ?? "زبون",
        lat: position.latitude,
        lng: position.longitude,
      );
    } catch (e) {
      _errorMessage = "خطأ في الطلب";
      notifyListeners();
      return false;
    }
  }

  ProductModel? getProductById(String id) {
    try {
      return _products.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}