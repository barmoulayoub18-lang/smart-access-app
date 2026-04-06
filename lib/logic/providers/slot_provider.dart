import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SlotProvider with ChangeNotifier {
  final SupabaseClient _supabaseClient = Supabase.instance.client;

  List<Map<String, dynamic>> _slots = [];
  bool _isLoading = false;
  String _errorMessage = '';

  List<Map<String, dynamic>> get slots => _slots;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  /// 1. جلب الخانات بصرامة (تحميل الجزء الظاهر فقط عند الحاجة)
  /// تم تحديث الاستعلام ليشمل البيانات من الجدول الجديد user_registrations
  Future<void> fetchSlots() async {
    _setLoading(true);
    try {
      // جلب الخانات ودمج بيانات الحجز من الجدول الجديد
      final data = await _supabaseClient
          .from('user_registrations')
          .select('id, slot_key, is_locked, slot_id, full_name')
          .order('created_at', ascending: true);

      _slots = List<Map<String, dynamic>>.from(data);
      _errorMessage = '';
    } catch (e) {
      _errorMessage = "فشل تحميل الخانات: $e";
      debugPrint("❌ fetchSlots error: $e");
    } finally {
      _setLoading(false);
    }
  }

  /// 2. الدخول إلى الخانة أو حجزها (نظام كلمة السر الصارم)
  /// [slotId]: هنا يمثل الـ slot_key (مثل page1_slot5)
  Future<bool> accessSlot({required String slotId, required String password}) async {
    try {
      // البحث عن الخانة في جدول التسجيلات الجديد
      final response = await _supabaseClient
          .from('user_registrations')
          .select('id, is_locked, password')
          .eq('slot_key', slotId)
          .maybeSingle();

      if (response == null) {
        // الحالة: الخانة غير موجودة أصلاً في التسجيلات (غير محجوزة)
        // ملاحظة: الحجز الفعلي يتم عبر واجهة التسجيل التي تستدعي SupabaseService.registerNewSlot
        _errorMessage = "الخانة غير محجوزة، يرجى إتمام عملية الحجز أولاً.";
        notifyListeners();
        return false;
      }

      bool isLocked = response['is_locked'] ?? false;
      String? savedPassword = response['password'];

      if (isLocked) {
        // التحقق من كلمة السر بصرامة
        if (savedPassword == password) {
          return true; 
        } else {
          _errorMessage = "كلمة السر خاطئة! لا يمكنك الدخول.";
          notifyListeners();
          return false;
        }
      }
      return true;
    } catch (e) {
      _errorMessage = "خطأ في عملية التحقق: $e";
      notifyListeners();
      return false;
    }
  }

  /// 3. رفع محتوى جديد للخانة (يتم الحفظ في جدول slot_images الجديد)
  Future<bool> updateSlotContent({
    required String registrationId, // معرف السجل في user_registrations
    String? imageUrl,
    String? description,
  }) async {
    try {
      if (imageUrl == null) return false;

      await _supabaseClient.from('slot_images').insert({
        'registration_id': registrationId,
        'image_url': imageUrl,
        'content_description': description ?? '',
        'created_at': DateTime.now().toIso8601String(),
      });

      await fetchSlots();
      return true;
    } catch (e) {
      debugPrint("❌ updateSlotContent error: $e");
      _errorMessage = "فشل رفع المحتوى: $e";
      notifyListeners();
      return false;
    }
  }

  /// 4. جلب محتوى "المعرض العام" بصرامة من جدول الصور الجديد
  Future<List<Map<String, dynamic>>> fetchAllPublicContent({int start = 0, int end = 15}) async {
    try {
      final data = await _supabaseClient
          .from('slot_images')
          .select('id, image_url, content_description, registration_id, user_registrations(full_name)')
          .range(start, end)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint("❌ fetchAllPublicContent error: $e");
      return [];
    }
  }

  // --- وظائف إضافية جديدة للتوافق مع التعديلات المتقدمة ---

  /// ميزة جديدة: جلب كافة صور خانة معينة للمستخدم
  Future<List<Map<String, dynamic>>> getMySlotImages(String registrationId) async {
    try {
      final data = await _supabaseClient
          .from('slot_images')
          .select()
          .eq('registration_id', registrationId)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      return [];
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = '';
    notifyListeners();
  }
}