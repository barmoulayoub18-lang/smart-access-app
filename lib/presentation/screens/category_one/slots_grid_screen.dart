import 'package:flutter/material.dart';
import 'dart:async';
import 'personal_registration_screen.dart';
import 'personal_gallery_screen.dart';
import '../admin/admin_login_screen.dart';
import '../../widgets/slot_auth_dialog.dart';
import '../../../data/services/supabase_service.dart';

class SlotsGridScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;

  const SlotsGridScreen({
    super.key,
    this.categoryId = '1',
    this.categoryName = 'الخانات الذكية',
  });

  @override
  State<SlotsGridScreen> createState() => _SlotsGridScreenState();
}

class _SlotsGridScreenState extends State<SlotsGridScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  int _adminSecretCounter = 0;
  Timer? _counterResetTimer;

  String get _safeCategoryId => widget.categoryId.toString();
  int _getSlotsCount() => 100;

  void _handleAdminAccess() {
    _adminSecretCounter++;
    _counterResetTimer?.cancel();
    _counterResetTimer = Timer(const Duration(seconds: 2), () {
      _adminSecretCounter = 0;
    });

    if (_adminSecretCounter >= 10) {
      _adminSecretCounter = 0;
      _counterResetTimer?.cancel();
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AdminLoginScreen()),
      );
    }
  }

  /// دالة معالجة النقر - تم تحديثها لتعمل بانسجام مع التعديلات الجديدة في الـ Dialog
  Future<void> _onSlotTapped(BuildContext context, int number) async {
    final String slotKey = "CAT${_safeCategoryId}_SLOT$number";

    // 1. إظهار مؤشر فحص حالة الخانة
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: Color(0xFF1A237E)),
      ),
    );

    try {
      final existingUser = await _supabaseService.getRegistrationBySlotKey(
        slotKey,
      );

      if (!mounted) return;
      Navigator.pop(context); // إغلاق مؤشر التحميل

      // 2. إظهار نافذة التأمين
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => SlotAuthDialog(
          slotKey: slotKey,
          isReserved: existingUser != null,
          onConfirm: (data) async {
            // تنفيذ التوجيه في "context" الصفحة الأساسية لضمان الاستقرار
            if (existingUser != null) {
              // حالة الخانة محجوزة: نتحقق من كلمة السر
              if (existingUser['password'] == data['password']) {
                if (!mounted) return;
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PersonalGalleryScreen(
                      registrationId: existingUser['id'].toString(),
                    ),
                  ),
                );
              } else {
                _showErrorSnackBar("كلمة السر خاطئة! هذه الخانة محمية.");
              }
            } else {
              // حالة خانة جديدة: ننتقل لصفحة التسجيل
              if (!mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PersonalRegistrationScreen(
                    registrationData: {
                      'slot_key': slotKey,
                      'full_name': data['full_name'] ?? '',
                      'phone_number': data['phone_number'] ?? '',
                      'password': data['password'] ?? '',
                    },
                  ),
                ),
              );
            }
          },
        ),
      );
    } catch (e) {
      if (mounted) Navigator.pop(context);
      _showErrorSnackBar("خطأ في الاتصال بالخادم");
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontFamily: 'Almarai')),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalSlots = _getSlotsCount();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Color(0xFF1A237E)),
        title: GestureDetector(
          onTap: _handleAdminAccess,
          child: Text(
            widget.categoryName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontFamily: 'Almarai',
              color: Color(0xFF1A237E),
            ),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Color(0xFF1A237E)),
            onPressed: () => _showInfoDialog(context, totalSlots),
          ),
        ],
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1A237E).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'مرحباً بك في ${widget.categoryName}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontFamily: 'Almarai',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'تم تخصيص $totalSlots خانة ذكية لك. اختر خانة شاغرة وقم بتأمينها ببياناتك لتصبح ركنك الخاص والمحمي.',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontFamily: 'Almarai',
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.95,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) => _buildSlotCard(context, index + 1),
                childCount: totalSlots,
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }

  Widget _buildSlotCard(BuildContext context, int number) {
    return InkWell(
      onTap: () => _onSlotTapped(context, number),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF1A237E).withOpacity(0.05)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1A237E).withOpacity(0.07),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.layers_outlined,
                color: Color(0xFF1A237E),
                size: 22,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'خانة #$number',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                fontFamily: 'Almarai',
                color: Color(0xFF1A237E),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfoDialog(BuildContext context, int total) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Row(
          children: [
            Icon(Icons.verified_user_rounded, color: Color(0xFF1A237E)),
            SizedBox(width: 10),
            Text(
              'نظام الخانات المؤمن',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Almarai',
              ),
            ),
          ],
        ),
        content: const Text(
          'لحماية خصوصيتك، كل خانة تتطلب كلمة سر شخصية. لا يمكن لأي مستخدم آخر الوصول لصورك أو بياناتك المسجلة داخل خانتك.',
          style: TextStyle(height: 1.6, fontFamily: 'Almarai', fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'فهمت',
              style: TextStyle(
                color: Color(0xFF1A237E),
                fontWeight: FontWeight.bold,
                fontFamily: 'Almarai',
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _counterResetTimer?.cancel();
    super.dispose();
  }
}
