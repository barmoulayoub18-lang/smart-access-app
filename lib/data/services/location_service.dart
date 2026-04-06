import 'package:geolocator/geolocator.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';

class LocationService {
  /// الحصول على الموقع الحالي للمستخدم بصرامة ودقة عالية (محفوظة بالكامل وبدقة)
  Future<Position?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. التحقق مما إذا كانت خدمة الـ GPS مفعلة (محفوظة بصرامة)
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('خدمة الموقع (GPS) معطلة في جهازك، يرجى تفعيلها.');
    }

    // 2. التحقق من أذونات التطبيق بصرامة (Permissions)
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('تم رفض إذن الوصول للموقع الجغرافي.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
          'أذونات الموقع مرفوضة نهائياً، يرجى تفعيلها من إعدادات الهاتف يدوياً.');
    }

    // 3. جلب الإحداثيات بأعلى دقة ممكنة مع صمام أمان مطور للوقت (Timeout)
    try {
      // جلب آخر موقع معروف مسبقاً كخطة بديلة سريعة جداً بصرامة
      Position? lastKnown = await Geolocator.getLastKnownPosition();

      // إعدادات الموقع: تم تقليل الدقة قليلاً إلى high لسرعة الاستجابة وتجنب الـ Timeout
      const LocationSettings settings = LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 12), // مهلة الطلب المباشر
      );

      return await Geolocator.getCurrentPosition(
        locationSettings: settings,
      ).timeout(const Duration(seconds: 15), onTimeout: () async {
        // في حال حدوث Timeout، نعود بآخر موقع معروف بدلاً من رمي خطأ
        if (lastKnown != null) {
          debugPrint('تم استخدام آخر موقع معروف بسبب تأخر استجابة الـ GPS');
          return lastKnown;
        }
        throw TimeoutException("استغرق تحديد الموقع وقتاً طويلاً جداً.");
      });
    } catch (e) {
      // محاولة أخيرة بصرامة: إذا فشل كل شيء، نحاول جلب آخر موقع معروف مرة أخرى
      Position? fallback = await Geolocator.getLastKnownPosition();
      if (fallback != null) return fallback;

      debugPrint('خطأ تقني في جلب الموقع: $e');
      return Future.error('حدث خطأ أثناء محاولة تحديد موقعك، حاول مرة أخرى في مكان مفتوح.');
    }
  }

  /// الاستماع لتحديثات الموقع بشكل مستمر (لالتتبع الحي للموصلين - Real-time)
  /// تم تحديث الإعدادات لتدعم العمل بكفاءة عالية وبأقل استهلاك للبطارية (محفوظة بصرامة)
  Stream<Position> getLocationStream() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 15, // تحديث الموقع فقط إذا تحرك المستخدم 15 متراً
    );
    return Geolocator.getPositionStream(locationSettings: locationSettings);
  }

  /// حساب المسافة بين نقطتين بالكيلومتر (مفيد جداً لتقدير وصول الطلبات بدقة)
  double calculateDistance(
      double startLat, double startLng, double endLat, double endLng) {
    // تعيد القيمة بالمتر، نقسمها على 1000 للحصول على الكيلومتر (بصرامة تامة)
    double distanceInMeters =
        Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
    return distanceInMeters / 1000;
  }

  /// دالة إضافية بصرامة: التحقق السريع من الحالة (مفيدة لواجهة المستخدم UX)
  Future<bool> checkLocationPermissions() async {
    LocationPermission permission = await Geolocator.checkPermission();
    return permission == LocationPermission.always ||
        permission == LocationPermission.whileInUse;
  }

  /// دالة بصرامة: فتح إعدادات الموقع مباشرة (UX Improvement)
  Future<void> openSettings() async {
    await Geolocator.openAppSettings();
  }

  // --- التعديلات والوظائف الجديدة اللازمة للتوافق مع نظام المتجر والدفع ---

  /// دالة جديدة بصرامة: الحصول على الإحداثيات كنص منسق (لأغراض العرض أو الحفظ)
  Future<String> getFormattedLocation() async {
    try {
      Position? pos = await getCurrentLocation();
      if (pos != null) {
        return "${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}";
      }
      return "الموقع غير متاح";
    } catch (e) {
      return "خطأ في جلب الموقع";
    }
  }

  /// دالة جديدة بصرامة: التأكد من جاهزية النظام قبل الانتقال لصفحة الدفع
  /// تضمن أن المستخدم لن يواجه رسائل خطأ مفاجئة أثناء الدفع
  Future<bool> isReadyForOrder() async {
    bool enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) return false;

    LocationPermission perm = await Geolocator.checkPermission();
    return (perm == LocationPermission.always ||
        perm == LocationPermission.whileInUse);
  }
}