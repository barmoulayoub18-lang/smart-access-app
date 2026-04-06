import 'package:flutter/material.dart';
import 'dart:async'; // لإعادة ضبط العداد بعد فترة زمنية

// استيراد الصفحات بصرامة
import '../category_one/slots_grid_screen.dart';
import '../category_two/global_gallery_screen.dart';
import '../category_three/nested_slots_screen.dart';
import '../store/store_screen.dart';
import '../admin/admin_login_screen.dart'; // استيراد صفحة دخول الإدارة

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;
  
  // متغيرات المدخل السري (10 نقرات)
  int _adminClickCount = 0;
  Timer? _adminClickTimer;

  // تحويل القائمة إلى دالة Getter لضمان تحديث محتوى الصفحات عند التنقل بصرامة
  List<Widget> get _pages => [
    const SlotsGridScreen(categoryId: '1', categoryName: 'الخانات الذكية'),
    const GlobalGalleryScreen(),
    const NestedSlotsScreen(categoryId: '3', categoryName: 'النظام الهرمي'),
    const StoreScreen(), // استدعاء شاشة المتجر
  ];

  @override
  void initState() {
    super.initState();
  }

  // وظيفة معالجة النقرات السرية (10 نقرات لفتح الإدارة)
  void _handleAdminSecretAccess() {
    _adminClickCount++;
    
    // إذا توقف المستخدم عن النقر لمدة 2 ثانية، نصفر العداد بصرامة
    _adminClickTimer?.cancel();
    _adminClickTimer = Timer(const Duration(seconds: 2), () {
      _adminClickCount = 0;
    });

    if (_adminClickCount >= 10) {
      _adminClickCount = 0; // تصفير العداد بعد النجاح
      _adminClickTimer?.cancel();
      
      // الانتقال لصفحة دخول الإدارة بصرامة
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AdminLoginScreen()),
      );
    }
  }

  void _onItemTapped(int index) {
    if (_selectedIndex == index) return;
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // استخدام IndexedStack لضمان عدم فقدان حالة الصفحات مع تمرير القائمة المحدثة
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // الأيقونة الأولى هي التي تحمل سر الـ 10 نقرات
                GestureDetector(
                  onTap: () {
                    _onItemTapped(0);
                    _handleAdminSecretAccess();
                  },
                  child: _buildNavItem(0, Icons.grid_view_rounded, Icons.grid_view_outlined, 'الخانات'),
                ),
                
                GestureDetector(
                  onTap: () => _onItemTapped(1),
                  child: _buildNavItem(1, Icons.collections_rounded, Icons.collections_outlined, 'المعرض'),
                ),
                
                GestureDetector(
                  onTap: () => _onItemTapped(2),
                  child: _buildNavItem(2, Icons.account_tree_rounded, Icons.account_tree_outlined, 'الهرمي'),
                ),
                
                GestureDetector(
                  onTap: () => _onItemTapped(3),
                  child: _buildNavItem(3, Icons.shopping_bag_rounded, Icons.shopping_bag_outlined, 'المتجر'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData activeIcon, IconData inactiveIcon, String label) {
    bool isSelected = _selectedIndex == index;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isSelected ? activeIcon : inactiveIcon,
          color: isSelected ? const Color(0xFF1A237E) : Colors.grey[500],
          size: 26,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontFamily: 'Almarai',
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? const Color(0xFF1A237E) : Colors.grey[500],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _adminClickTimer?.cancel();
    super.dispose();
  }
}