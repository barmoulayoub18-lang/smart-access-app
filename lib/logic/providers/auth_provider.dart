import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthProvider with ChangeNotifier {
  final SupabaseClient _supabase = Supabase.instance.client;

  User? _user;
  Map<String, dynamic>? _userData; // لتخزين بيانات المستخدم الإضافية من الجدول بصرامة
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters للوصول للحالة من الواجهات (محفوظة بصرامة تامة وبدقة)
  User? get user => _user;
  Map<String, dynamic>? get userData => _userData;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  // إضافات بصرامة للوصول السريع للبيانات الأساسية (محفوظة بدقة كما هي)
  String get userName => _userData?['full_name'] ?? _user?.userMetadata?['full_name'] ?? 'مستخدم';
  String get userPhone => _userData?['phone_number'] ?? _userData?['phone'] ?? 'غير متوفر';

  AuthProvider() {
    // التحقق من حالة الجلسة فور تشغيل التطبيق (Auto-Login) محفوظ بصرامة تامة
    _user = _supabase.auth.currentUser;
    if (_user != null) {
      _fetchFullUserData();
    }
    _listenToAuthChanges();
  }

  // الاستماع لتغييرات حالة الدخول بدقة بصرامة (محفوظة بالكامل كما هي)
  void _listenToAuthChanges() {
    _supabase.auth.onAuthStateChange.listen((data) {
      final AuthChangeEvent event = data.event;
      final Session? session = data.session;

      _user = session?.user;
      
      if (event == AuthChangeEvent.signedIn && _user != null) {
        _fetchFullUserData();
      }

      if (event == AuthChangeEvent.signedOut || event == AuthChangeEvent.userDeleted) {
        _user = null;
        _userData = null;
        notifyListeners();
      }
      
      notifyListeners();
    });
  }

  // جلب بيانات المستخدم الإضافية من جدول user_registrations (محفوظ بصرامة تامة وبدقة)
  Future<void> _fetchFullUserData() async {
    try {
      if (_user == null) return;
      
      // التخاطب مع جدول التسجيلات بصرامة لجلب الاسم ورقم الهاتف الفعليين
      final data = await _supabase
          .from('user_registrations')
          .select()
          .eq('user_id', _user!.id)
          .maybeSingle(); 
      
      _userData = data;
      notifyListeners();
    } catch (e) {
      debugPrint("فشل جلب بيانات المستخدم الإضافية بصرامة: $e");
    }
  }

  /// تسجيل دخول مجهول (Anonymous) - محفوظ بصرامة تامة ودقة مطلقة
  Future<bool> signInAnonymously() async {
    _setLoading(true);
    _errorMessage = '';
    try {
      await _supabase.auth.signInAnonymously();
      return true;
    } catch (e) {
      _errorMessage = "فشل تسجيل الدخول المجهول: $e";
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// تسجيل الدخول بالبريد الإلكتروني - محفوظ بصرامة (دقة تامة)
  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = '';
    try {
      await _supabase.auth.signInWithPassword(email: email, password: password);
      return true;
    } catch (e) {
      _errorMessage = _handleAuthError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// إنشاء حساب جديد بصرامة تامة (دعم البيانات الوصفية والربط الجدولي)
  Future<bool> signUp({
    required String email, 
    required String password, 
    required String fullName,
    required String phone,
  }) async {
    _setLoading(true);
    _errorMessage = '';
    try {
      // 1. إنشاء الحساب في Supabase Auth مع تخزين Metadata بصرامة تامة
      final AuthResponse response = await _supabase.auth.signUp(
        email: email, 
        password: password,
        data: {'full_name': fullName, 'phone': phone}, 
      );
      
      if (response.user != null) {
        // 2. تسجيل البيانات في جدول user_registrations بصرامة تامة
        // نستخدم upsert لضمان عدم حدوث خطأ في حال تكرار المحاولة
        await _supabase.from('user_registrations').upsert({
          'user_id': response.user!.id,
          'full_name': fullName,
          'phone_number': phone,
          'email': email,
          'created_at': DateTime.now().toIso8601String(),
        });
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = _handleAuthError(e);
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// تسجيل الخروج بصرامة تامة - محفوظ بالكامل بدقة متناهية
  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      debugPrint("Error signing out: $e");
    } finally {
      _user = null;
      _userData = null;
      notifyListeners();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // معالجة الأخطاء الاحترافية بالعربية بصرامة تامة (محفوظة بالكامل كما هي)
  String _handleAuthError(dynamic e) {
    if (e is AuthException) {
      final String msg = e.message.toLowerCase();
      if (msg.contains('invalid login credentials')) {
        return "بيانات الدخول غير صحيحة، تأكد من الإيميل وكلمة السر.";
      }
      if (msg.contains('already registered') || msg.contains('already exists')) {
        return "هذا البريد الإلكتروني مسجل بالفعل في نظامنا.";
      }
      if (msg.contains('password should be')) {
        return "كلمة السر ضعيفة جداً، يرجى استخدام مزيج من الرموز.";
      }
      return "خطأ في المصادقة: ${e.message}";
    }
    return "حدث خطأ غير متوقع في نظام الحماية، يرجى المحاولة لاحقاً.";
  }
}