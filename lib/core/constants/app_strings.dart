class AppStrings {
  // 1. نصوص عامة للمشروع (محفوظة بصرامة لتطابق ملف main.dart والاختبارات)
  static const String appName = "نظام الوصول الذكي";
  static const String welcomeMessage = "مرحباً بك في منصتنا الاحترافية";
  static const String loading = "جاري التحميل...";
  static const String errorOccurred = "حدث خطأ غير متوقع، حاول ثانية.";
  static const String noData = "لا توجد بيانات لعرضها حالياً.";

  // 2. نصوص المصادقة (Auth) - محفوظة بدقة
  static const String login = "تسجيل الدخول";
  static const String signUp = "إنشاء حساب جديد";
  static const String logout = "تسجيل الخروج";
  static const String email = "البريد الإلكتروني";
  static const String password = "كلمة المرور";
  static const String confirmPassword = "تأكيد كلمة المرور";
  static const String forgotPassword = "نسيت كلمة المرور؟";
  static const String dontHaveAccount = "ليس لديك حساب؟ سجل الآن";

  // 3. نصوص الفئات والخانات (Slots) - محفوظة بدقة
  static const String categories = "الفئات المتاحة";
  static const String selectCategory = "اختر الفئة المناسبة";
  static const String slotDetails = "تفاصيل الخانة";
  static const String reserveSlot = "حجز هذه الخانة";
  static const String slotOccupied = "عذراً، هذه الخانة محجوزة";
  static const String enterVerificationCode = "أدخل كود الوصول للفئة";

  // 4. نصوص المتجر والطلبات (Store & Orders) - محفوظة بصرامة
  static const String store = "المتجر الذكي";
  static const String addToCart = "إضافة إلى السلة";
  static const String buyNow = "شراء الآن";
  static const String orderSummary = "ملخص الطلب";
  static const String trackOrder = "تتبع طلبك الآن";
  static const String locationRequired = "يجب تفعيل الموقع لإتمام الطلب";
  static const String orderSuccess = "تم إرسال طلبك بنجاح!";

  // 5. نصوص التتبع والـ GPS - محفوظة بصرامة
  static const String liveTracking = "تتبع مباشر (GPS)";
  static const String driverLocation = "موقع المندوب الحالي";
  static const String destinationLocation = "موقع التسليم";
  static const String distanceRemaining = "المسافة المتبقية:";

  // 6. نصوص التنبيهات والأزرار - محفوظة بصرامة
  static const String confirm = "تأكيد";
  static const String cancel = "إلغاء";
  static const String save = "حفظ التغييرات";
  static const String edit = "تعديل";
  static const String delete = "حذف";

  // ---------------------------------------------------------
  // 7. نصوص الدفع ورفع الوصل (محفوظة بصرامة للتوافق مع PaymentScreen)
  // ---------------------------------------------------------
  static const String paymentTitle = "إتمام عملية الدفع";
  static const String baridimobInfo = "معلومات الدفع عبر بريدي موب";
  static const String uploadReceipt = "ارفع صورة وصل الدفع";
  static const String receiptRequired = "يرجى إرفاق صورة الوصل للمتابعة";
  static const String processingOrder = "جاري معالجة طلبك ورفع البيانات...";
  static const String notesHint = "أضف ملاحظات إضافية عن الطلب (اختياري)";
  static const String paymentSuccess = "تم رفع الوصل بنجاح، سيتم تأكيد طلبك قريباً.";
}