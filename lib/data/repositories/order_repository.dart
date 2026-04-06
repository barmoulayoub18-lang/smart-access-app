import '../../data/services/supabase_service.dart';
import '../../data/models/order_model.dart';
import '../../data/models/product_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrderRepository {
  final SupabaseService _supabaseService = SupabaseService();
  final _supabase = Supabase.instance.client;

  /// 1. إرسال طلب شراء جديد بصرامة (محدث للتوافق مع ProductModel الجديد)
  Future<String?> placeNewOrder({
    required ProductModel product,
    required String customerName,
    required String phone,
    required String address,
    required double lat,
    required double lng,
    required String receiptUrl,
    String? notes,
  }) async {
    try {
      final List<Map<String, dynamic>> items = [
        {
          'product_id': product.id,
          'quantity': 1,
          'price': product.price, // السعر من الموديل المحدث
        }
      ];

      return await _supabaseService.createAdvancedOrder(
        customerName: customerName,
        phone: phone,
        address: address,
        totalAmount: product.price,
        receiptUrl: receiptUrl,
        items: items,
        lat: lat,
        lng: lng,
        // تم التعديل بصرامة لاستخدام title بدلاً من name لمطابقة الموديل الجديد
        notes: notes ?? "طلب منتج: ${product.title}", 
      );
    } catch (e) {
      throw 'فشل إرسال الطلب: $e';
    }
  }

  /// 2. جلب تاريخ طلبات المستخدم الحالي بصرامة
  Future<List<OrderModel>> getMyOrders() async {
    try {
      final List<Map<String, dynamic>> data = await _supabaseService.getUserOrders();
      return data.map((json) => OrderModel.fromJson(json)).toList();
    } catch (e) {
      throw 'فشل جلب تاريخ الطلبات: $e';
    }
  }

  /// 3. تتبع طلب معين في الوقت الفعلي بصرامة (نظام Stream المحفوظ)
  Stream<OrderModel> trackOrder(String orderId) {
    // استخدام نظام الجداول اللحظي في Supabase بصرامة تامة كما هو
    return _supabase
        .from('orders')
        .stream(primaryKey: ['id'])
        .eq('id', orderId)
        .map((data) => OrderModel.fromJson(data.first));
  }

  /// 4. إلغاء طلب بصرامة (محفوظ مع التحقق من الحالة)
  Future<bool> cancelOrder(String orderId) async {
    try {
      final orderData = await _supabaseService.getOrderById(orderId);
      if (orderData != null && orderData['order_status'] == 'processing') {
        return await _supabaseService.updateOrderStatus(orderId, 'cancelled');
      } else {
        throw 'لا يمكن إلغاء الطلب لأنه قيد الشحن أو تم تسليمه بالفعل';
      }
    } catch (e) {
      throw 'فشل إلغاء الطلب: $e';
    }
  }

  /// 5. جلب تفاصيل طلب محدد بصرامة
  Future<OrderModel> getOrderDetails(String orderId) async {
    try {
      final Map<String, dynamic>? data = await _supabaseService.getOrderById(orderId);
      if (data == null) throw 'الطلب غير موجود';
      return OrderModel.fromJson(data);
    } catch (e) {
      throw 'فشل جلب تفاصيل الطلب: $e';
    }
  }
}