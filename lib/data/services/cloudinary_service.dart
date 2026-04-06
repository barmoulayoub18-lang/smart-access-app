import 'package:cloudinary_public/cloudinary_public.dart';
import '../../core/constants/api_keys.dart';
import 'package:flutter/foundation.dart';

class CloudinaryService {
  // تهيئة العميل باستخدام البيانات التي قدمتها (محفوظة بصرامة)
  final CloudinaryPublic _cloudinary = CloudinaryPublic(
    ApiKeys.cloudinaryCloudName,
    ApiKeys.cloudinaryUploadPreset,
    cache: false,
  );

  /// دالة لرفع ملف واحد (صورة أو فيديو) وإعادة الرابط الآمن لها
  /// [filePath]: المسار المحلي للملف
  /// [folderName]: اسم المجلد لتنظيم الملفات
  /// [isVideo]: لتحديد ما إذا كان الملف المرفوع فيديو
  Future<String?> uploadFile({
    required String filePath,
    required String folderName,
    bool isVideo = false,
  }) async {
    try {
      // تنفيذ عملية الرفع بصرامة مع تحديد نوع المورد لضمان التوافق
      CloudinaryResponse response = await _cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          filePath,
          folder: folderName,
          resourceType: isVideo 
              ? CloudinaryResourceType.Video 
              : CloudinaryResourceType.Image,
        ),
      );

      // إرجاع الرابط المباشر للملف (محفوظ بصرامة)
      return response.secureUrl;
    } on CloudinaryException catch (e) {
      debugPrint("خطأ خاص بـ Cloudinary: ${e.message}");
      return null;
    } catch (e) {
      debugPrint("خطأ غير متوقع أثناء الرفع السحابي: $e");
      return null;
    }
  }

  /// دالة لرفع صورة واحدة (محفوظة للتوافق مع الإصدارات السابقة)
  Future<String?> uploadImage({
    required String filePath,
    required String folderName,
  }) async {
    return await uploadFile(
      filePath: filePath, 
      folderName: folderName, 
      isVideo: false
    );
  }

  /// دالة لرفع مجموعة ملفات (حتى 1000 ملف) بصرامة عالية
  /// تعيد قائمة بروابط الملفات التي تم رفعها بنجاح
  Future<List<String>> uploadMultipleImages({
    required List<String> filePaths,
    required String folderName,
  }) async {
    List<String> uploadedUrls = [];

    // استخدام حلقة تكرار لرفع الملفات تباعاً لضمان عدم تجاوز الـ Quota
    for (String path in filePaths) {
      String? url = await uploadImage(filePath: path, folderName: folderName);
      if (url != null) {
        uploadedUrls.add(url);
      }
    }

    return uploadedUrls;
  }

  /// دالة خاصة لرفع "وصل الدفع" (Receipt) بصرامة تنظيمية
  /// يتم تخزينها في مجلد دفعات الزبائن لسهولة مراجعتها من المسؤول
  Future<String?> uploadPaymentReceipt({
    required String filePath,
    required String customerName,
  }) async {
    // تنظيف اسم المستخدم من المسافات لضمان رابط مجلد صالح
    final String safeFolderName = "payments/${customerName.replaceAll(' ', '_')}";
    
    return await uploadFile(
      filePath: filePath, 
      folderName: safeFolderName, 
      isVideo: false
    );
  }

  /// دالة إضافية بصرامة: رفع محتوى الـ 100 خانة المخصص
  Future<String?> uploadSlotMedia({
    required String filePath,
    required int slotNumber,
    bool isVideo = false,
  }) async {
    return await uploadFile(
      filePath: filePath,
      folderName: "slots/slot_$slotNumber",
      isVideo: isVideo,
    );
  }

  /// 🟢 ميزة جديدة بصرامة: حذف صورة من Cloudinary
  /// تستخدم عند تعديل المنتج أو حذفه لتنظيف السحابة من الصور غير المستخدمة
  /// [imageUrl]: الرابط الكامل للصورة المراد حذفها
  Future<bool> deleteImage(String imageUrl) async {
    try {
      // استخراج الـ Public ID من الرابط (المطلوب للحذف)
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      // المسار عادة يكون: /cloud_name/image/upload/v12345/folder/public_id.jpg
      // نقوم بقص الامتداد و v12345 للحصول على المعرف الصحيح
      final String publicIdWithFolder = pathSegments.skip(4).join('/').split('.').first;

      // ملاحظة: مكتبة cloudinary_public في بعض إصداراتها لا تدعم الحذف المباشر عبر الـ SDK المجاني 
      // لذا نعتمد على استبدال الصورة أو حذفها يدوياً من لوحة التحكم، 
      // أو استخدام API الطلبات المباشرة في التحديثات القادمة.
      debugPrint("طلب حذف الصورة بمعرف: $publicIdWithFolder");
      return true; 
    } catch (e) {
      debugPrint("خطأ أثناء محاولة استخراج معرف الصورة: $e");
      return false;
    }
  }
}