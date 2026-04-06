import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../logic/providers/store_provider.dart';
import 'package:url_launcher/url_launcher.dart'; 

class ManageOrdersScreen extends StatefulWidget {
  const ManageOrdersScreen({super.key});

  @override
  State<ManageOrdersScreen> createState() => _ManageOrdersScreenState();
}

class _ManageOrdersScreenState extends State<ManageOrdersScreen> {
  @override
  void initState() {
    super.initState();
    // جلب الطلبات الفعلية فور الدخول بصرامة تامة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StoreProvider>().fetchOrders();
    });
  }

  /// دالة لفتح موقع الزبون باستخدام الإحداثيات بدقة تامة وبكل صرامة
  Future<void> _openMap(double lat, double lng) async {
    if (lat == 0 && lng == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('موقع الزبون غير متوفر لهذا الطلب', style: TextStyle(fontFamily: 'Almarai')))
      );
      return;
    }

    // استخدام تنسيق geo لفتح تطبيق الخرائط مباشرة بالإحداثيات
    final Uri googleMapsUri = Uri.parse("https://www.google.com/maps/search/?api=1&query=$lat,$lng");
    
    try {
      if (await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication)) {
        // تم الفتح بنجاح
      } else {
        throw 'تعذر فتح الرابط';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تعذر فتح تطبيق الخرائط، تأكد من تثبيت خرائط جوجل', style: TextStyle(fontFamily: 'Almarai')),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  /// دالة للاتصال الهاتفي السريع بالزبون بصرامة
  Future<void> _makeCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final storeProvider = context.watch<StoreProvider>();

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 241, 240, 240),
      appBar: AppBar(
        title: const Text('إدارة طلبات المتجر', style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai')),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        foregroundColor: Colors.black,
        actions: [
          IconButton(
            onPressed: () => storeProvider.fetchOrders(),
            icon: const Icon(Icons.refresh),
          )
        ],
      ),
      body: storeProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : storeProvider.orders.isEmpty 
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: () => storeProvider.fetchOrders(),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: storeProvider.orders.length, 
                    itemBuilder: (context, index) {
                      final order = storeProvider.orders[index];
                      return _buildOrderCard(context, order);
                    },
                  ),
                ),
    );
  }

  Widget _buildOrderCard(BuildContext context, Map<String, dynamic> order) {
    // --- استخراج البيانات بصرامة تامة لضمان مطابقتها لجدول orders في Supabase ---
    final String orderId = order['id'].toString();
    final String customerName = order['customer_name'] ?? 'زبون مجهول';
    final String status = order['order_status'] ?? 'processing';
    
    // التعديل الجوهري: قراءة الحقول الصحيحة من قاعدة البيانات
    final String phone = order['customer_phone'] ?? 'غير متوفر'; // تم التغيير لـ customer_phone
    final String? receiptUrl = order['payment_receipt_url'];     // تم التغيير لـ payment_receipt_url
    
    final double price = (order['total_amount'] ?? 0).toDouble();
    final double lat = (order['lat'] ?? 0).toDouble();
    final double lng = (order['lng'] ?? 0).toDouble();

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ExpansionTile(
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        leading: CircleAvatar(
          backgroundColor: status == 'completed' ? Colors.green[50] : Colors.orange[50],
          child: Icon(
            status == 'completed' ? Icons.check_circle : Icons.shopping_bag_outlined, 
            color: status == 'completed' ? Colors.green : Colors.orange
          ),
        ),
        title: Text(
          'طلب من: $customerName', 
          style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai')
        ),
        subtitle: Text(
          'الحالة: ${status == 'processing' ? 'قيد المعالجة' : (status == 'completed' ? 'مكتمل' : status)}', 
          style: TextStyle(
            color: status == 'completed' ? Colors.green : Colors.orange, 
            fontFamily: 'Almarai', 
            fontSize: 12
          )
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                // عرض رقم الهاتف مع ميزة النقر للاتصال
                InkWell(
                  onTap: () => phone != 'غير متوفر' ? _makeCall(phone) : null,
                  child: _buildInfoRow(Icons.phone, 'رقم الهاتف:', phone),
                ),
                _buildInfoRow(Icons.money, 'المبلغ الإجمالي:', '$price د.ج'),
                _buildInfoRow(Icons.calendar_today, 'التاريخ:', order['created_at'].toString().split('T')[0]),
                const SizedBox(height: 15),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (receiptUrl != null && receiptUrl.isNotEmpty) {
                            launchUrl(Uri.parse(receiptUrl), mode: LaunchMode.externalApplication);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("لا يوجد وصل دفع مرفق لهذا الطلب", style: TextStyle(fontFamily: 'Almarai')))
                            );
                          }
                        },
                        icon: const Icon(Icons.receipt_long, size: 18),
                        label: const Text('وصل الدفع', style: TextStyle(fontFamily: 'Almarai')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueGrey[700],
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _openMap(lat, lng), 
                        icon: const Icon(Icons.location_on, size: 18),
                        label: const Text('موقع الزبون', style: TextStyle(fontFamily: 'Almarai')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (status != 'completed' && status != 'cancelled')
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          context.read<StoreProvider>().updateOrderStatus(orderId, 'completed');
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.green,
                          side: const BorderSide(color: Colors.green),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('تأكيد الطلب', style: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          context.read<StoreProvider>().updateOrderStatus(orderId, 'cancelled');
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('إلغاء الطلب', style: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Almarai', fontSize: 13)),
          const SizedBox(width: 5),
          Expanded(child: Text(value, style: const TextStyle(fontFamily: 'Almarai', fontSize: 13), overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'لا توجد طلبات معالجة حالياً', 
            style: TextStyle(fontSize: 16, color: Colors.grey, fontFamily: 'Almarai')
          ),
        ],
      ),
    );
  }
}