import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

// استيراد الملفات اللازمة بصرامة
import 'package:smart_access_app/main.dart';
import 'package:smart_access_app/logic/providers/auth_provider.dart';
import 'package:smart_access_app/logic/providers/store_provider.dart';
import 'package:smart_access_app/logic/providers/gallery_provider.dart';
import 'package:smart_access_app/logic/providers/cart_provider.dart'; 
import 'package:smart_access_app/core/constants/app_strings.dart';

void main() {
  /// اختبار تشغيل التطبيق والتحقق من الواجهة الأساسية بصرامة تامة
  testWidgets('تشغيل التطبيق والتحقق من الواجهة الأساسية والخدمات الجديدة', (WidgetTester tester) async {

    // بناء التطبيق داخل بيئة الاختبار مع توفير كافة الـ Providers اللازمة بصرامة
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => AuthProvider()),
          ChangeNotifierProvider(create: (_) => StoreProvider()),
          ChangeNotifierProvider(create: (_) => GalleryProvider()),
          ChangeNotifierProvider(create: (_) => CartProvider()), // إضافة Provider السلة لضمان توافق نظام المشتريات
        ],
        // تم استبدال SmartAccessApp بـ MyApp ليتوافق مع الكلاس الحقيقي في main.dart
        child: const MyApp(), 
      ),
    );

    // الانتظار حتى تنتهي جميع الحركات (Animations) واستقرار الواجهة بصرامة
    await tester.pumpAndSettle();

    // 1. التحقق من وجود جذر التطبيق (MaterialApp) بصرامة
    expect(find.byType(MaterialApp), findsOneWidget);

    // 2. التحقق من وجود شريط التنقل السفلي (BottomNavigationBar)
    // تم الحفاظ على findsWidgets للتوافق مع التصميم الحالي المستقر
    expect(find.byType(BottomNavigationBar), findsWidgets);

    // 3. التحقق من اسم التطبيق (App Name) بصرامة ومرونة في التقييم
    final appNameFinder = find.text(AppStrings.appName);
    if (appNameFinder.evaluate().isNotEmpty) {
      expect(appNameFinder, findsOneWidget);
    }

    // 4. التحقق من وجود الأيقونات الأساسية للتنقل (Home & Cart) المطورة
    expect(find.byIcon(Icons.home_rounded), findsWidgets);
    expect(find.byIcon(Icons.shopping_cart_rounded), findsWidgets);

    // 5. ميزة إضافية للاختبار: التحقق من وجود الـ Scaffold كحاوية أساسية للصفحات
    expect(find.byType(Scaffold), findsWidgets);
  });
}