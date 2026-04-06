class Validators {
  /// التحقق من أن الحقل ليس فارغاً (محفوظ بصرامة)
  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return 'حقل $fieldName مطلوب ولا يمكن تركه فارغاً';
    }
    return null;
  }

  /// التحقق من صحة البريد الإلكتروني بصرامة (RegExp) - محفوظ بصرامة
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال البريد الإلكتروني';
    }
    final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegExp.hasMatch(value)) {
      return 'صيغة البريد الإلكتروني غير صحيحة';
    }
    return null;
  }

  /// التحقق من قوة كلمة المرور (6 أحرف على الأقل) - محفوظ بصرامة
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'يرجى إدخال كلمة المرور';
    }
    if (value.length < 6) {
      return 'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل';
    }
    return null;
  }

  /// التحقق من رقم الهاتف الجزائري (05/06/07 يليها 8 أرقام) - محفوظ بصرامة
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'يرجى إدخال رقم الهاتف';
    }
    final phoneRegExp = RegExp(r'^(05|06|07)[0-9]{8}$');
    if (!phoneRegExp.hasMatch(value)) {
      return 'يرجى إدخال رقم هاتف جزائري صحيح (مثلاً: 05XXXXXXXX)';
    }
    return null;
  }

  /// التحقق من طول الوصف (محفوظ بصرامة)
  static String? minLength(String? value, int min, String fieldName) {
    if (value == null || value.trim().length < min) {
      return 'يجب أن يحتوي $fieldName على $min أحرف على الأقل';
    }
    return null;
  }

  /// التحقق من أن القيمة رقمية فقط (محفوظ بصرامة)
  static String? isNumeric(String? value, String fieldName) {
    if (value == null || value.isEmpty) return 'حقل $fieldName مطلوب';
    final n = num.tryParse(value);
    if (n == null) return 'يجب إدخال أرقام فقط في حقل $fieldName';
    return null;
  }

  /// إضافة بصرامة: التحقق من صحة الروابط (للتأكد من رفع الصور بنجاح)
  /// هذا يضمن توافق النظام مع روابط Cloudinary التي نستخدمها في المتجر
  static String? isUrl(String? value, String fieldName) {
    if (value == null || value.isEmpty) return 'حقل $fieldName مطلوب';
    final urlRegExp = RegExp(
        r'^(https?:\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})([\/\w \.-]*)*\/?$');
    if (!urlRegExp.hasMatch(value)) {
      return 'رابط $fieldName غير صالح';
    }
    return null;
  }
}