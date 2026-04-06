import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final Color color;
  final Color textColor;
  final double borderRadius;
  final double? width;
  final double height;
  final IconData? icon;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.color = const Color(0xFF1A237E), // اللون الكحلي المعتمد للمشروع (محفوظ بصرامة)
    this.textColor = Colors.white,
    this.borderRadius = 12.0,
    this.width,
    this.height = 55.0,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    // تحديد الحالة: هل الزر معطل (بسبب التحميل أو عدم وجود وظيفة)
    final bool isDisabled = isLoading || onPressed == null;

    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          // الحفاظ على لون الزر عند التعطيل بصرامة مع تقليل الشفافية
          disabledBackgroundColor: color.withOpacity(0.6),
          disabledForegroundColor: textColor.withOpacity(0.8),
          elevation: isDisabled ? 0 : 3,
          shadowColor: color.withOpacity(0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          // إضافة تأثير بصري عند الضغط ليتناسب مع احترافية التطبيق
          visualDensity: VisualDensity.standard,
        ),
        child: isLoading
            ? SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(
                  color: textColor,
                  strokeWidth: 2.5,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min, // لضمان توسيط المحتوى بدقة
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 22), // تم ضبط الحجم قليلاً للتوافق البصري
                    const SizedBox(width: 12),
                  ],
                  Text(
                    text,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                      letterSpacing: 0.5,
                      fontFamily: 'Tajawal', // ضمان استخدام خط المشروع إذا وجد
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}