import 'package:flutter/material.dart';
import '../../data/services/supabase_service.dart';
import '../../data/models/media_model.dart';

class GalleryProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();

  // قائمة الوسائط التي سيتم عرضها في المعرض العام (محفوظة بصرامة)
  List<MediaModel> _galleryItems = [];
  bool _isLoading = false;
  String _errorMessage = '';

  // Getters للوصول للبيانات من الواجهات (محفوظة بصرامة تامة)
  List<MediaModel> get galleryItems => _galleryItems;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;

  /// دالة جلب كافة الوسائط العامة من السحاب بصرامة ودقة (محفوظة بالكامل)
  Future<void> fetchGallery() async {
    _setLoading(true);
    _errorMessage = '';

    try {
      // جلب البيانات الخام من الخدمة المحدثة بصرامة
      final List<Map<String, dynamic>> data = await _supabaseService.getGlobalGallery();
      
      // تحويل البيانات الخام إلى نماذج MediaModel بذكاء وتوافق مطلق
      _galleryItems = data.map((item) {
        // نضمن هنا أن البيانات القادمة من جداول الربط مدمجة في النموذج
        return MediaModel.fromJson(item);
      }).toList();
      
      // تحديث الواجهات فوراً بعد جلب البيانات بنجاح
      notifyListeners();
    } catch (e) {
      _errorMessage = 'فشل تحديث المعرض السحابي: $e';
      debugPrint("Gallery Error: $_errorMessage");
    } finally {
      _setLoading(false);
    }
  }

  /// إضافة محتوى جديد يدوياً إلى القائمة (محفوظة بصرامة لسرعة الاستجابة اللحظية)
  void addNewMedia(MediaModel media) {
    // التحقق الصارم من عدم تكرار العنصر قبل الإضافة لضمان نظافة المعرض
    if (!_galleryItems.any((item) => item.id == media.id)) {
      _galleryItems.insert(0, media); // الإضافة في بداية القائمة (الأحدث أولاً)
      notifyListeners();
    }
  }

  /// البحث داخل المعرض (ميزة احترافية محفوظة بصرامة للبحث بالوصف أو اسم المالك)
  List<MediaModel> searchGallery(String query) {
    if (query.isEmpty) return _galleryItems;
    final lowercaseQuery = query.toLowerCase();
    
    return _galleryItems.where((item) {
      final descriptionMatch = item.description.toLowerCase().contains(lowercaseQuery);
      final ownerMatch = item.ownerName.toLowerCase().contains(lowercaseQuery);
      return descriptionMatch || ownerMatch;
    }).toList();
  }

  /// فرز الوسائط حسب النوع (صورة فقط أو فيديو فقط) - ميزة توافقية (محفوظة بصرامة)
  List<MediaModel> filterByType(String type) {
    if (type == 'all') return _galleryItems;
    return _galleryItems.where((item) => item.mediaType == type).toList();
  }

  /// ميزة جديدة بصرامة: جلب الوسائط العامة فقط (الموافق عليها من الإدارة)
  List<MediaModel> get publicGalleryItems => 
      _galleryItems.where((item) => item.isPublic).toList();

  // دالة التحكم في حالة التحميل (محفوظة بصرامة لضمان استقرار الـ UI)
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  /// دالة بصرامة لتفريغ الذاكرة عند الحاجة (مثلاً عند تسجيل الخروج)
  void clearGallery() {
    _galleryItems = [];
    _errorMessage = '';
    notifyListeners();
  }
}