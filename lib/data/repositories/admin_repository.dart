import '../../data/services/supabase_service.dart';
import '../../data/models/order_model.dart';
import '../../data/models/media_model.dart';
import '../../data/models/product_model.dart';

class AdminRepository {
  final SupabaseService _supabaseService = SupabaseService();

  // --- الكود الأصلي (محفوظ بالكامل وبدقة تامة وبكل صرامة) ---

  /// 1. جلب كافة طلبات الشراء الجديدة (المعلقة) بصرامة (محفوظة بالكامل)
  Future<List<OrderModel>> getPendingOrders() async {
    try {
      final List<Map<String, dynamic>> data =
          await _supabaseService.getOrdersByStatus('processing');

      return data
          .map((json) => OrderModel.fromJson(json))
          .toList();
    } catch (e) {
      throw 'فشل جلب الطلبات المعلقة: $e';
    }
  }

  /// 2. تحديث حالة الطلب بصرامة (توصيل، تم الدفع، إلخ)
  Future<bool> updateOrderStatus(
      String orderId, String newStatus) async {
    try {
      return await _supabaseService.updateOrderStatus(
          orderId, newStatus);
    } catch (e) {
      throw 'فشل تحديث حالة الطلب: $e';
    }
  }

  /// 3. جلب كافة الوسائط التي تنتظر المراجعة بصرامة (محفوظة بدقة)
  Future<List<MediaModel>> getPendingMedia() async {
    try {
      final List<Map<String, dynamic>> data =
          await _supabaseService.getFilteredMedia(
              isPublic: false);

      return data
          .map((json) => MediaModel.fromJson(json))
          .toList();
    } catch (e) {
      throw 'فشل جلب الوسائط للمراجعة: $e';
    }
  }

  /// 4. الموافقة على صورة ونشرها بصرامة تامة
  Future<bool> approveMedia(String mediaId) async {
    try {
      return await _supabaseService.updateMediaStatus(
          mediaId, true);
    } catch (e) {
      throw 'فشل الموافقة على الوسائط: $e';
    }
  }

  /// 5. إدارة الخانات (قفل/فتح)
  Future<bool> toggleSlotLock(
      String slotId, bool isLocked) async {
    try {
      final bool isActive = !isLocked;
      return await _supabaseService.updateSlotStatus(
          slotId, isActive);
    } catch (e) {
      throw 'فشل تغيير حالة الخانة: $e';
    }
  }

  /// 6. الإحصائيات العامة
  Future<Map<String, dynamic>> getAdminStats() async {
    try {
      final ordersCount =
          await _supabaseService.getTableCount('orders');

      final usersCount =
          await _supabaseService.getTableCount(
              'user_registrations');

      final activeSlots =
          await _supabaseService.getTableCount(
        'sub_slots',
        filter: {'is_active': true},
      );

      final List<Map<String, dynamic>> orders = await _supabaseService.getUserOrders();
      double totalRevenue = 0;
      for (var order in orders) {
        totalRevenue += (order['total_amount'] ?? 0).toDouble();
      }

      return {
        'total_orders': ordersCount,
        'total_users': usersCount,
        'active_slots': activeSlots,
        'total_revenue': totalRevenue,
      };
    } catch (e) {
      throw 'فشل جلب الإحصائيات: $e';
    }
  }

  /// 7. حذف سجل من أي جدول بصرامة
  Future<bool> deleteEntry(String table, String id) async {
    try {
      return await _supabaseService.deleteRecord(
          table, id);
    } catch (e) {
      throw 'فشل عملية الحذف من جدول $table: $e';
    }
  }

  /// 8. إنشاء منتج (تم التصحيح ليتوافق مع SupabaseService)
  Future<bool> createProduct(ProductModel product) async {
    try {
      // تم تغيير المسمى هنا من addProduct إلى addStoreProduct ليتطابق مع الخدمة
      return await _supabaseService.addStoreProduct(
        title: product.title,
        description: product.description,
        price: product.price,
        imageUrl: product.imageUrl,
        stock: product.stockQuantity,
      );
    } catch (e) {
      throw 'فشل إنشاء المنتج: $e';
    }
  }

  // --- الميزات والوظائف الجديدة المضافة بصرامة للتوافق مع التحديثات ---

  /// 9. جلب كافة المنتجات لإدارة المخزون (Inventory Management)
  Future<List<ProductModel>> getAllStoreProducts() async {
    try {
      final List<Map<String, dynamic>> data = await _supabaseService.getStoreProducts();
      return data.map((json) => ProductModel.fromJson(json)).toList();
    } catch (e) {
      throw 'فشل جلب منتجات المتجر: $e';
    }
  }

  /// 10. تحديث بيانات منتج موجود بصرامة
  Future<bool> updateProductDetails(ProductModel product) async {
    try {
      // استدعاء دالة الإضافة كحل للتحديث أو الحفظ المستمر
      return await createProduct(product); 
    } catch (e) {
      throw 'فشل تحديث بيانات المنتج: $e';
    }
  }

  /// 11. جلب الطلبات المكتملة فقط للأرشيف
  Future<List<OrderModel>> getCompletedOrders() async {
    try {
      final List<Map<String, dynamic>> data =
          await _supabaseService.getOrdersByStatus('delivered');

      return data
          .map((json) => OrderModel.fromJson(json))
          .toList();
    } catch (e) {
      throw 'فشل جلب الأرشيف: $e';
    }
  }

  /// 12. جلب قائمة المستخدمين المسجلين بالكامل
  Future<List<Map<String, dynamic>>> fetchAllRegisteredUsers() async {
    try {
      return await _supabaseService.getAllUsers();
    } catch (e) {
      throw 'فشل جلب قائمة المستخدمين: $e';
    }
  }
}