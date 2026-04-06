import 'package:flutter/material.dart';
import '../category_one/personal_registration_screen.dart';
import '../category_one/personal_gallery_screen.dart'; // استيراد شاشة المعرض
import '../../widgets/slot_auth_dialog.dart'; 
import '../../../data/services/supabase_service.dart'; 

class NestedSlotsScreen extends StatefulWidget {
  final String categoryId; 
  final String categoryName;

  const NestedSlotsScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  @override
  State<NestedSlotsScreen> createState() => _NestedSlotsScreenState();
}

class _NestedSlotsScreenState extends State<NestedSlotsScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  int _expandedCategoryIndex = -1;

  final List<String> _mainCategories = [
    "المجموعة 1", "المجموعة 2", "المجموعة 3", "المجموعة 4", "المجموعة 5", 
    "المجموعة 6", "المجموعة 7", "المجموعة 8", "المجموعة 9", "المجموعة 10",
  ];

  /// دالة معالجة النقر على الخانة الصغيرة (بمنطق الحماية المحدث)
  Future<void> _handleSubSlotTap(BuildContext context, String slotId) async {
    // 1. إظهار مؤشر تحميل فوري
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Color(0xFF1A237E))),
    );

    try {
      // 2. فحص حالة الخانة من السيرفر
      final existingUser = await _supabaseService.getRegistrationBySlotKey(slotId);
      
      if (!mounted) return;
      Navigator.pop(context); // إغلاق التحميل

      // 3. فتح نافذة التأمين (البيانات لا تُحجز هنا بل تُمرر فقط)
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => SlotAuthDialog(
          slotKey: slotId,
          isReserved: existingUser != null,
          onConfirm: (data) async {
            if (existingUser != null) {
              // حالة محجوزة: نتحقق من كلمة السر للدخول للمعرض الخاص
              if (existingUser['password'] == data['password']) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PersonalGalleryScreen(registrationId: existingUser['id'].toString()),
                  ),
                );
              } else {
                _showError("كلمة السر خاطئة! هذه الخانة محمية.");
              }
            } else {
              // حالة خانة جديدة: ننتقل لصفحة التسجيل مع تمرير البيانات (الحجز الفعلي يتم هناك)
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PersonalRegistrationScreen(
                    registrationData: {
                      'slot_key': slotId,
                      'full_name': data['full_name']!,
                      'phone_number': data['phone_number']!,
                      'password': data['password']!,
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
      _showError("خطأ في الاتصال بالخادم");
    }
  }

  void _showError(String message) {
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
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A237E),
        title: Text(
          widget.categoryName, 
          style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai'),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        physics: const BouncingScrollPhysics(),
        itemCount: _mainCategories.length,
        itemBuilder: (context, index) {
          bool isExpanded = _expandedCategoryIndex == index;
          
          return Column(
            children: [
              GestureDetector(
                onTap: () {
                  setState(() {
                    _expandedCategoryIndex = isExpanded ? -1 : index;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: isExpanded ? const Color(0xFF1A237E) : Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isExpanded ? Icons.folder_open_rounded : Icons.folder_rounded,
                            color: isExpanded ? Colors.white : const Color(0xFF1A237E),
                          ),
                          const SizedBox(width: 15),
                          Text(
                            _mainCategories[index],
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Almarai',
                              fontWeight: FontWeight.bold,
                              color: isExpanded ? Colors.white : Colors.black87,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isExpanded ? Colors.white24 : Colors.grey[100],
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          "100 خانة مؤمنة",
                          style: TextStyle(
                            fontSize: 10,
                            color: isExpanded ? Colors.white : Colors.grey[600],
                            fontFamily: 'Almarai',
                          ),
                        ),
                      ),
                      Icon(
                        isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: isExpanded ? Colors.white : Colors.grey,
                      ),
                    ],
                  ),
                ),
              ),

              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: Container(
                  padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 5),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 5, 
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: 100, 
                    itemBuilder: (context, subIndex) {
                      int globalSlotNumber = (index * 100) + subIndex + 1;
                      String slotId = "NESTED_${widget.categoryId}_S$globalSlotNumber";
                      
                      return _buildSubSlotCircle(context, slotId, globalSlotNumber);
                    },
                  ),
                ),
                crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 400),
              ),
              const SizedBox(height: 8),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSubSlotCircle(BuildContext context, String slotId, int displayNumber) {
    return InkWell(
      onTap: () => _handleSubSlotTap(context, slotId),
      borderRadius: BorderRadius.circular(100),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: const Color(0xFF1A237E).withOpacity(0.15),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02), 
              blurRadius: 3,
              offset: const Offset(0, 1)
            ),
          ],
        ),
        child: Center(
          child: Text(
            '$displayNumber',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              fontFamily: 'Almarai',
              color: Color(0xFF1A237E),
            ),
          ),
        ),
      ),
    );
  }
}