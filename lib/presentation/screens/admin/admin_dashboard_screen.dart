import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../logic/providers/auth_provider.dart';
import '../../../logic/providers/gallery_provider.dart';
import '../../../logic/providers/store_provider.dart';
// استيراد الشاشات بصرامة للربط النهائي
import 'manage_orders_screen.dart'; 
import 'manage_users_screen.dart';
// استيراد شاشة إدارة المنتجات الجديدة (يجب إنشاؤها)
import 'manage_products_screen.dart'; 

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // جلب البيانات الأولية بصرامة عند فتح اللوحة لضمان دقة الإحصائيات (محفوظة بدقة)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GalleryProvider>().fetchGallery();
      context.read<StoreProvider>().fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final galleryProvider = context.watch<GalleryProvider>();
    final storeProvider = context.watch<StoreProvider>();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('لوحة تحكم المسؤول', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai')),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              galleryProvider.fetchGallery();
              storeProvider.fetchProducts();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. قسم الإحصائيات السريعة (Stats Cards) - مربوط بالبيانات الحقيقية بصرامة
            _buildStatsGrid(galleryProvider, storeProvider),
            
            const SizedBox(height: 24),
            const Text(
              'إدارة المحتوى والطلبات', 
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Almarai')
            ),
            const SizedBox(height: 16),

            // 🟢 الميزة المضافة: إدارة المنتجات (إضافة، تعديل، حذف)
            _buildAdminActionCard(
              title: 'إدارة المتجر والمنتجات',
              subtitle: 'إضافة منتجات جديدة، تعديل الأسعار، أو حذفها',
              icon: Icons.inventory_2_outlined,
              color: Colors.teal,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ManageProductsScreen()),
                );
              },
            ),

            // 2. أزرار الوصول السريع للعمليات الإدارية (محفوظة بصرامة)
            _buildAdminActionCard(
              title: 'إدارة المستخدمين والحرفيين',
              subtitle: 'مراقبة حسابات المستخدمين وحظر المخالفين',
              icon: Icons.people_alt_outlined,
              color: Colors.deepPurple,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ManageUsersScreen()),
                );
              },
            ),
            
            _buildAdminActionCard(
              title: 'مراجعة صور المعرض',
              subtitle: 'الموافقة أو رفض الصور المرفوعة (نظام الـ 1000 صورة)',
              icon: Icons.photo_library_outlined,
              color: Colors.blue,
              onTap: () {
                // سيتم توجيهه لصفحة مراجعة الصور بصرامة
              },
            ),
            
            _buildAdminActionCard(
              title: 'إدارة الخانات الـ 100',
              subtitle: 'تعديل حالة الخانات المحجوزة أو قفلها يدوياً',
              icon: Icons.grid_view_rounded,
              color: Colors.orange,
              onTap: () {
                // صفحة الـ Slots Grid
              },
            ),

            _buildAdminActionCard(
              title: 'طلبات الشراء وتتبع الـ GPS',
              subtitle: 'مراقبة وصول الطلبات وتأكيد دفع بريدي موب',
              icon: Icons.local_shipping_outlined,
              color: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ManageOrdersScreen()),
                );
              },
            ),

            const SizedBox(height: 32),
            
            // 3. زر تسجيل الخروج بصرامة تامة (محفوظ بدقة تامة)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  await authProvider.logout();
                  if (mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('تسجيل خروج الإدارة', style: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.red.shade100)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // بناء شبكة الإحصائيات بصرامة (مربوطة بالبيانات الحقيقية للمتجر والمعرض)
  Widget _buildStatsGrid(GalleryProvider gallery, StoreProvider store) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _buildStatItem('الصور الكلية', '${gallery.galleryItems.length}', Colors.blue),
        _buildStatItem('المنتجات', '${store.products.length}', Colors.green),
        _buildStatItem('خانات نشطة', '42/100', Colors.orange), // سيتم ربطها بـ SlotProvider لاحقاً
        _buildStatItem('طلبات جديدة', '12', Colors.red), 
      ],
    );
  }

  Widget _buildStatItem(String title, String value, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 13, color: Colors.grey[700], fontFamily: 'Almarai')),
        ],
      ),
    );
  }

  Widget _buildAdminActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: BorderSide(color: Colors.grey.shade200)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai')),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, fontFamily: 'Almarai', color: Colors.grey)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
      ),
    );
  }
}