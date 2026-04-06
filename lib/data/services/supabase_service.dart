import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io'; // لدعم التعامل مع الملفات عند الرفع
import 'package:flutter/foundation.dart'; // لدعم debugPrint

class SupabaseService {
  final SupabaseClient _client = Supabase.instance.client;

  // --- [جديد] وظائف تأمين الخانات المضافة بصرامة لربط الملفات ---

  /// 1. جلب بيانات التسجيل عبر مفتاح الخانة الفريد
  Future<Map<String, dynamic>?> getRegistrationBySlotKey(String slotKey) async {
    try {
      final response = await _client
          .from('user_registrations')
          .select()
          .eq('slot_key', slotKey)
          .maybeSingle();
      return response;
    } catch (e) {
      print("Error fetching registration by slot key: $e");
      return null;
    }
  }

  /// 2. تسجيل حجز خانة جديد ببيانات كاملة
  Future<bool> registerNewSlot({
    required String slotKey,
    required String fullName,
    required String phone,
    required String password,
  }) async {
    try {
      await _client.from('user_registrations').insert({
        'slot_key': slotKey,
        'full_name': fullName,
        'phone_number': phone,
        'password': password,
        'slot_id': slotKey, // للحفاظ على التوافق مع الأنظمة القديمة
        'is_locked': true,
        'personal_code': DateTime.now().microsecondsSinceEpoch.toString(),
      });
      return true;
    } catch (e) {
      print("Error registering new slot: $e");
      return false;
    }
  }

  /// 3. جلب صور الخانة المسجلة
  Future<List<Map<String, dynamic>>> getSlotImages(String registrationId) async {
    try {
      final response = await _client
          .from('slot_images')
          .select()
          .eq('registration_id', registrationId)
          .order('created_at', ascending: false);
      return (response as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
    } catch (e) {
      print("Error fetching slot images: $e");
      return [];
    }
  }

  /// 4. حفظ بيانات الصورة في الجدول المخصص لصور الخانات
  Future<void> saveSlotImage({
    required String registrationId,
    required String imageUrl,
    required String description,
  }) async {
    try {
      await _client.from('slot_images').insert({
        'registration_id': registrationId,
        'image_url': imageUrl,
        'content_description': description,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      print("Error saving slot image: $e");
      throw Exception("فشل حفظ بيانات الصورة في قاعدة البيانات");
    }
  }

  // --- الكود الأصلي (محفوظ بالكامل وبدقة تامة وبكل صرامة) ---

  // 1. التحقق من الكود العام للدخول إلى الصفحات
  Future<Map<String, dynamic>?> verifyCategoryAccess(String code) async {
    try {
      final response = await _client
          .from('categories')
          .select()
          .eq('access_code', code)
          .maybeSingle();
      return response;
    } catch (e) {
      print("Error verifying category: $e");
      return null;
    }
  }

  // 2. التحقق من كود الخانة
  Future<Map<String, dynamic>?> verifySlotAccess(String code) async {
    try {
      final response = await _client
          .from('sub_slots')
          .select()
          .eq('access_code', code)
          .eq('is_active', true)
          .maybeSingle();
      return response;
    } catch (e) {
      print("Error verifying slot: $e");
      return null;
    }
  }

  // 3. التحقق من عدم تكرار النص
  Future<bool> isContentDuplicate(String text) async {
    try {
      final response = await _client
          .from('media_content')
          .select('content_description')
          .eq('content_description', text)
          .maybeSingle();
      return response != null;
    } catch (e) {
      return false;
    }
  }

  // 4. تسجيل مستخدم جديد
  Future<String?> registerUser({
    required String slotId,
    String? password,
    bool isLocked = false,
    String fullName = "User", 
    String personalCode = "",
    String? phoneNumber,
  }) async {
    try {
      final response = await _client
          .from('user_registrations')
          .insert({
            'slot_id': slotId,
            'password': password,
            'is_locked': isLocked,
            'full_name': fullName,
            'phone_number': phoneNumber,
            'personal_code': personalCode.isEmpty ? DateTime.now().microsecondsSinceEpoch.toString() : personalCode,
          })
          .select()
          .maybeSingle();

      return response?['id'];
    } catch (e) {
      print("Registration error: $e");
      return null;
    }
  }

  // 5. حفظ رابط الصورة والنص
  Future<bool> saveMediaContent({
    required String registrationId,
    required String imageUrl,
    required String description,
    bool isPublic = false,
    String mediaType = 'image',
  }) async {
    try {
      await _client.from('media_content').insert({
        'registration_id': registrationId,
        'media_url': imageUrl,
        'content_description': description,
        'is_public': isPublic,
        'media_type': mediaType,
      });
      
      await _client.from('slot_images').insert({
        'registration_id': registrationId,
        'image_url': imageUrl,
        'content_description': description,
      });

      return true;
    } catch (e) {
      print("Error saving media: $e");
      return false;
    }
  }

  // 6. جلب المحتوى المجمع
  Future<List<Map<String, dynamic>>> getGlobalGallery() async {
    try {
      final response = await _client
          .from('media_content')
          .select('*, user_registrations(id, is_locked)')
          .order('created_at', ascending: false);

      return (response as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
    } catch (e) {
      print("Error fetching gallery: $e");
      return [];
    }
  }

  // 7. جلب منتجات المتجر
  Future<List<Map<String, dynamic>>> getStoreProducts() async {
    try {
      final response = await _client
          .from('store_products')
          .select('id, title, description, price, image_url, stock_quantity, created_at')
          .order('created_at', ascending: false);

      return (response as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
    } catch (e) {
      print("❌ Error fetching store products: $e");
      return [];
    }
  }

  // 8. إرسال طلب شراء (بسيط - موجه لجدول تتبع الطلبات)
  Future<bool> placeOrder({
    required String productId,
    required String customerName,
    required double lat,
    required double lng,
  }) async {
    try {
      await _client.from('orders_tracking').insert({
        'product_id': productId,
        'customer_name': customerName,
        'current_lat': lat,
        'current_lng': lng,
        'delivery_status': 'pending',
      });
      return true;
    } catch (e) {
      print("Order error: $e");
      return false;
    }
  }

  // 9. إنشاء طلب متقدم (نظام السلة) - [محدث ليتطابق مع الهيكل المرفق بدقة]
  Future<String?> createAdvancedOrder({
    required String customerName,
    required String phone,
    required String address,
    required double totalAmount,
    required String receiptUrl,
    required List<Map<String, dynamic>> items,
    double? lat,
    double? lng,
    String? notes,
  }) async {
    try {
      final orderResponse = await _client
          .from('orders')
          .insert({
            'customer_name': customerName,
            'customer_phone': phone,      // مطابق تماماً لجدول SQL (تم التصحيح)
            'customer_address': address,
            'total_amount': totalAmount,
            'payment_receipt_url': receiptUrl, // مطابق تماماً لجدول SQL (تم التصحيح)
            'notes': notes,
            'lat': lat,
            'lng': lng,
            'payment_status': 'pending',
            'order_status': 'processing',
          })
          .select()
          .maybeSingle();

      if (orderResponse == null) return null;

      final String orderId = orderResponse['id'].toString();

      final List<Map<String, dynamic>> itemsWithId = items.map((item) {
        return {
          'order_id': orderId,
          'product_id': item['product_id'],
          'quantity': item['quantity'],
          'price_at_time': (item['price'] ?? 0),
        };
      }).toList();

      await _client.from('order_items').insert(itemsWithId);
      
      for (var item in items) {
        await updateProductStock(item['product_id'], item['quantity']);
      }

      return orderId;
    } catch (e) {
      debugPrint("Advanced Order Error: $e");
      return null;
    }
  }

  // 10. تحديث حالة الطلب
  Future<bool> updateOrderStatus(String orderId, String status) async {
    try {
      await _client
          .from('orders')
          .update({'order_status': status})
          .eq('id', orderId);
      return true;
    } catch (e) {
      return false;
    }
  }

  // 11. جلب الطلبات حسب الحالة (محدث لجلب كافة الحقول بصرامة)
  Future<List<Map<String, dynamic>>> getOrdersByStatus(String status) async {
    try {
      final response = await _client
          .from('orders')
          .select('*, order_items(*, store_products(*))')
          .eq('order_status', status)
          .order('created_at', ascending: false);

      return (response as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
    } catch (e) {
      return [];
    }
  }

  // 12. جلب الوسائط المفلترة
  Future<List<Map<String, dynamic>>> getFilteredMedia({required bool isPublic}) async {
    try {
      final response = await _client
          .from('media_content')
          .select('*, user_registrations(id, is_locked)')
          .eq('is_public', isPublic)
          .order('created_at', ascending: false);

      return (response as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
    } catch (e) {
      return [];
    }
  }

  // 13. تحديث حالة الوسائط (عام/خاص)
  Future<bool> updateMediaStatus(String mediaId, bool isPublic) async {
    try {
      await _client
          .from('media_content')
          .update({'is_public': isPublic})
          .eq('id', mediaId);
      return true;
    } catch (e) {
      return false;
    }
  }

  // 14. جلب عدد السجلات في جدول معين
  Future<int> getTableCount(String table, {Map<String, dynamic>? filter}) async {
    try {
      var query = _client.from(table).select();
      if (filter != null) {
        filter.forEach((key, value) {
          query = query.eq(key, value);
        });
      }
      final response = await query;
      final data = response as List?;
      return data?.length ?? 0;
    } catch (e) {
      return 0;
    }
  }

  // 15. تحديث حالة الخانة (نشط/غير نشط)
  Future<bool> updateSlotStatus(String slotId, bool isActive) async {
    try {
      await _client
          .from('sub_slots')
          .update({'is_active': isActive})
          .eq('id', slotId);
      return true;
    } catch (e) {
      return false;
    }
  }

  // 16. حذف سجل من أي جدول
  Future<bool> deleteRecord(String table, String id) async {
    try {
      await _client.from(table).delete().eq('id', id);
      return true;
    } catch (e) {
      return false;
    }
  }

  // 17. تتبع التوصيل (Stream)
  Stream<List<Map<String, dynamic>>> subscribeToDeliveryTracking(String orderId) {
    return _client
        .from('delivery_tracking')
        .stream(primaryKey: ['id'])
        .eq('order_id', orderId)
        .order('last_update', ascending: false)
        .limit(1);
  }

  // 18. جلب كافة طلبات المستخدمين (محدث بصرامة ليشمل كافة الحقول)
  Future<List<Map<String, dynamic>>> getUserOrders() async {
    try {
      final response = await _client
          .from('orders')
          .select('*, order_items(*, store_products(*))')
          .order('created_at', ascending: false);

      return (response as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
    } catch (e) {
      print("Error fetching user orders: $e");
      return [];
    }
  }

  // 19. جلب تفاصيل طلب واحد برقم المعرف
  Future<Map<String, dynamic>?> getOrderById(String orderId) async {
    try {
      final response = await _client
          .from('orders')
          .select('*, order_items(*, store_products(*))')
          .eq('id', orderId)
          .maybeSingle();
      return response;
    } catch (e) {
      return null;
    }
  }

  // 20. جلب كافة المستخدمين المسجلين
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    try {
      final response = await _client
          .from('user_registrations')
          .select('id, slot_id, is_locked, created_at, full_name, phone_number')
          .order('created_at', ascending: false);

      return (response as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
    } catch (e) {
      return [];
    }
  }

  // 21. جلب الخانات الفرعية حسب القسم
  Future<List<Map<String, dynamic>>> getSubSlotsByCategory(String categoryId) async {
    try {
      final response = await _client
          .from('sub_slots')
          .select()
          .eq('category_id', categoryId)
          .order('slot_number', ascending: true);

      return (response as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          [];
    } catch (e) {
      return [];
    }
  }

  // 22. إضافة منتج للمتجر
  Future<bool> addStoreProduct({
    required String title,
    required String description,
    required double price,
    required String imageUrl,
    required int stock,
  }) async {
    try {
      await _client.from('store_products').insert({
        'title': title,
        'description': description,
        'price': price,
        'image_url': imageUrl,
        'stock_quantity': stock,
      });
      return true;
    } catch (e) {
      print("Add product error: $e");
      return false;
    }
  }

  // --- ميزات التحميل السريع (Lazy Loading) ---

  Future<List<Map<String, dynamic>>> getStoreProductsLazy(int from, int to) async {
    try {
      final response = await _client
          .from('store_products')
          .select()
          .range(from, to)
          .order('created_at', ascending: false);

      return (response as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getPublicMediaLazy(int from, int to) async {
    try {
      final response = await _client
          .from('media_content')
          .select('*, user_registrations(id)')
          .eq('is_public', true)
          .range(from, to)
          .order('created_at', ascending: false);

      return (response as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> checkSlotLock(String slotId) async {
    try {
      final response = await _client
          .from('user_registrations')
          .select('is_locked, password')
          .eq('slot_id', slotId)
          .maybeSingle();
      return response;
    } catch (e) {
      return null;
    }
  }

  // --- ميزات السلة والرفع وإدارة المخزون الجديدة ---

  Future<String?> uploadImage(String bucket, String path, File file) async {
    try {
      await _client.storage.from(bucket).upload(path, file);
      final String url = _client.storage.from(bucket).getPublicUrl(path);
      return url;
    } catch (e) {
      print("Upload Error: $e");
      return null;
    }
  }

  Future<void> updateProductStock(String productId, int quantityToReduce) async {
    try {
      final product = await _client
          .from('store_products')
          .select('stock_quantity')
          .eq('id', productId)
          .single();
      
      int currentStock = product['stock_quantity'] ?? 0;
      int newStock = (currentStock - quantityToReduce).clamp(0, 999999);
      
      await _client
          .from('store_products')
          .update({'stock_quantity': newStock})
          .eq('id', productId);
    } catch (e) {
      print("Stock Update Error: $e");
    }
  }

  Future<List<Map<String, dynamic>>> getAvailableProducts() async {
    try {
      final response = await _client
          .from('store_products')
          .select()
          .gt('stock_quantity', 0)
          .order('created_at', ascending: false);

      return (response as List?)?.map((e) => Map<String, dynamic>.from(e)).toList() ?? [];
    } catch (e) {
      return [];
    }
  }
}