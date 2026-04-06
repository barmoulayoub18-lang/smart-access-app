import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

// استيراد الثوابت والتنسيقات (محفوظة بصرامة)
import 'core/constants/api_keys.dart';
import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';

// استيراد المزودات (Logic Layer)
import 'logic/providers/auth_provider.dart';
import 'logic/providers/store_provider.dart';
import 'logic/providers/gallery_provider.dart';
import 'logic/providers/cart_provider.dart'; 
import 'logic/providers/slot_provider.dart'; // [إضافة] مزود نظام الخانات الجديد لضمان التوافق

// استيراد الشاشات الأساسية
import 'presentation/screens/home/main_navigation_screen.dart';

Future<void> main() async {
  // التأكد من تهيئة روابط منصة فلاتر قبل أي عملية أخرى
  WidgetsFlutterBinding.ensureInitialized();

  // 🔴 تهيئة Supabase بشكل صارم + إيقاف أي crash صامت مع تفعيل وضع التصحيح
  await Supabase.initialize(
    url: ApiKeys.supabaseUrl,
    anonKey: ApiKeys.supabaseAnonKey,
    debug: true,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // الحفاظ على المزودات الحالية بصرامة وإضافة المزودات الجديدة المطلوبة
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => StoreProvider()),
        ChangeNotifierProvider(create: (_) => GalleryProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        
        // [جديد] إضافة SlotProvider لإدارة عمليات حجز الخانات ورفع الصور الجديدة
        ChangeNotifierProvider(create: (_) => SlotProvider()), 
      ],
      child: MaterialApp(
        // إعدادات تعريف التطبيق الأساسية (محفوظة بصرامة وبدقة تامة)
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,

        // تطبيق السمة (Theme) النيلية المعتمدة
        theme: AppTheme.lightTheme,

        // إعدادات اللغة العربية والترجمة لدولة الجزائر (محفوظة بصرامة)
        locale: const Locale('ar', 'DZ'),
        supportedLocales: const [
          Locale('ar', 'DZ'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        // الشاشة الرئيسية للتطبيق (نظام التنقل الموحد)
        home: const MainNavigationScreen(),

        // 🔴 حماية الواجهة: تخصيص الـ builder لمنع تأثر النصوص بإعدادات الهاتف الخارجية
        builder: (context, child) {
          if (child == null) {
            return const SizedBox();
          }

          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              // الحفاظ على ثبات حجم الخط بنسبة 1.0 لضمان سلامة التصميم (بصرامة)
              textScaler: const TextScaler.linear(1.0),
            ),
            child: child,
          );
        },
      ),
    );
  }
}