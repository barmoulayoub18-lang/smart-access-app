import 'package:flutter/material.dart';

class AppTheme {
  // 1. تعريف الألوان الأساسية (محفوظة بصرامة مع إضافة ألوان مساعدة للتصميم الاحترافي)
  static const Color primaryColor = Color(0xFF1A237E); 
  static const Color accentColor = Color(0xFF3949AB);  
  static const Color backgroundColor = Color(0xFFF8F9FA); 
  static const Color errorColor = Color(0xFFD32F2F);   
  static const Color successColor = Color(0xFF2E7D32); // لون جديد للطلبات الناجحة
  static const Color goldAccent = Color(0xFFFFD700);   // لون التميز لنظام الـ XP والبطاقات الخاصة

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: backgroundColor,
      
      // توحيد الألوان عبر ColorScheme (تم إضافة التوافق مع المتجر ولوحة التحكم)
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
        secondary: accentColor,
        tertiary: goldAccent, // يستخدم للتمييز في الـ 1000 بطاقة
        error: errorColor,
        surface: Colors.white,
        onSurface: const Color(0xFF2D3436),
      ),

      // 2. تنسيق الخطوط (محفوظ بصرامة)
      fontFamily: 'Almarai', 

      // 3. تنسيق الـ AppBar (تصميم ملكي مع إضافة ظل خفيف جداً للاحترافية)
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: Colors.white),
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          fontFamily: 'Almarai',
          letterSpacing: 0.5,
        ),
      ),

      // 4. تنسيق البطاقات (تم تطوير الظلال لتكون Soft Shadow احترافية)
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 4, // تم رفع الارتفاع قليلاً لتعزيز البعد البصري
        surfaceTintColor: Colors.white,
        shadowColor: Colors.black.withOpacity(0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20), // زوايا أكثر نعومة للاحترافية
        ),
        margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
      ),

      // 5. تنسيق الأزرار (ElevatedButton) - محفوظ بصرامة مع تحسين الاستجابة البصرية
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 55),
          elevation: 3,
          shadowColor: primaryColor.withOpacity(0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          textStyle: const TextStyle(
            fontWeight: FontWeight.bold, 
            fontSize: 16,
            fontFamily: 'Almarai',
          ),
        ),
      ),

      // 6. تنسيق حقول الإدخال (InputDecoration) - محفوظ بصرامة مع تحسين مظهر التركيز
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        labelStyle: const TextStyle(color: primaryColor, fontSize: 14, fontWeight: FontWeight.w600),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey.shade100),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: primaryColor, width: 2), // سماكة أكبر عند التركيز
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: errorColor),
        ),
      ),

      // 7. تنسيق الأيقونات (محفوظ بصرامة)
      iconTheme: const IconThemeData(
        color: primaryColor,
        size: 24,
      ),

      // 8. تنسيق الـ SnackBar (تم تحسينه ليكون أكثر بروزاً في المتجر)
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: primaryColor.withOpacity(0.9),
        contentTextStyle: const TextStyle(fontFamily: 'Almarai', color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 6,
      ),

      // 9. إضافة تنسيق لـ Badge (خاص بإشعارات السلة ولوحة التحكم)
      badgeTheme: const BadgeThemeData(
        backgroundColor: errorColor,
        textColor: Colors.white,
        alignment: Alignment.topRight,
      ),
    );
  }
}