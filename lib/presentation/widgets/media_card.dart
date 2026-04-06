import 'package:flutter/material.dart';
import '../../data/models/media_model.dart';

class MediaCard extends StatelessWidget {
  final MediaModel media;
  final VoidCallback? onTap;

  const MediaCard({
    super.key,
    required this.media,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15), // الحفاظ على حواف التفاعل بصرامة
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. الجزء العلوي: الصورة مع ClipRRect (محفوظ بصرامة تامة)
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                    child: Image.network(
                      media.mediaUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      // تحسين: استخدام جودة متوسطة لضمان أداء عالي في القوائم الكبيرة
                      filterQuality: FilterQuality.medium,
                      // معالجة حالة التحميل بصرامة واحترافية
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey[50],
                          child: Center(
                            child: CircularProgressIndicator(
                              value: loadingProgress.expectedTotalBytes != null
                                  ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                  : null,
                              strokeWidth: 2,
                              color: const Color(0xFF1A237E), // صرامة اللون الأزرق الداكن
                            ),
                          ),
                        );
                      },
                      // معالجة الخطأ في الرابط بصرامة
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: double.infinity,
                        height: double.infinity,
                        color: Colors.grey[200],
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.broken_image_outlined, color: Colors.grey[400], size: 30),
                            const SizedBox(height: 4),
                            const Text(
                              "خطأ في التحميل", 
                              style: TextStyle(fontSize: 10, color: Colors.grey, fontFamily: 'Almarai')
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // ملصق الخصوصية (Public/Private) محفوظ بصرامة تامة
                  if (media.isPublic)
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.public, size: 14, color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),

            // 2. الجزء السفلي: الوصف والمعلومات (تصميم أصلي 100% مع تحسين الخطوط)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    media.description.isEmpty ? 'بدون وصف' : media.description,
                    maxLines: 1, // تم ضبطه لسطر واحد لضمان تناسق الشبكة (Grid)
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D3436),
                      fontFamily: 'Almarai', // استخدام الخط الموحد للمشروع بصرامة
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'عرض التفاصيل',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF1A237E),
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Almarai',
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 10,
                        color: Colors.grey[400],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}