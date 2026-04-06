import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../data/services/supabase_service.dart';
import '../../../data/services/cloudinary_service.dart';
import '../../../logic/providers/cart_provider.dart';

class PaymentScreen extends StatefulWidget {
  final double latitude;
  final double longitude;

  const PaymentScreen({
    super.key,
    required this.latitude,
    required this.longitude,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final SupabaseService _supabase = SupabaseService();
  final CloudinaryService _cloudinary = CloudinaryService();
  final ImagePicker _picker = ImagePicker();

  File? _receiptImage;
  bool _isSubmitting = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();

  Future<void> _pickReceipt() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) {
        setState(() {
          _receiptImage = File(image.path);
        });
      }
    } catch (e) {
      debugPrint("خطأ في اختيار الصورة: $e");
    }
  }

  Future<void> _confirmPayment() async {
    final cart = context.read<CartProvider>();

    if (_nameController.text.isEmpty ||
        _phoneController.text.isEmpty ||
        _addressController.text.isEmpty) {
      _showStatusSnackBar('يرجى ملء بيانات الاسم، الهاتف، والعنوان', Colors.orange);
      return;
    }

    if (_receiptImage == null) {
      _showStatusSnackBar('يرجى إرفاق صورة وصل الدفع (Baridimob)', Colors.orange);
      return;
    }

    if (cart.items.isEmpty) {
      _showStatusSnackBar('السلة فارغة، لا يمكن إتمام الطلب', Colors.red);
      return;
    }

    // ميزة جديدة بصرامة: التحقق من المخزون قبل البدء في الرفع والدفع
    if (!cart.validateStock()) {
      _showStatusSnackBar('عذراً، بعض المنتجات في سلتك تجاوزت الكمية المتاحة حالياً', Colors.red);
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      // 1. رفع الصورة إلى Cloudinary بصرامة
      final String? receiptUrl = await _cloudinary.uploadImage(
        filePath: _receiptImage!.path,
        folderName: "payments/receipts",
      );

      if (receiptUrl == null) throw "فشل رفع صورة الوصل. يرجى التحقق من الاتصال.";

      // 2. استخدام الميزة الجديدة في CartProvider لجلب القائمة المنسقة
      final List<Map<String, dynamic>> orderItems = cart.cartAsList;

      // 3. إرسال الطلب المتقدم إلى Supabase (سيتكفل الـ Service بإنشاء الطلب والعناصر)
      final String? orderId = await _supabase.createAdvancedOrder(
        customerName: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        totalAmount: cart.totalAmount,
        receiptUrl: receiptUrl,
        items: orderItems,
        lat: widget.latitude,
        lng: widget.longitude,
        notes: _noteController.text.trim(),
      );

      if (orderId != null) {
        // 4. تحديث المخزن بصرامة لكل منتج
        for (var item in cart.items.values) {
          await _supabase.updateProductStock(item.product.id, item.quantity);
        }
        
        // 5. تفريغ السلة والنجاح
        cart.clearCart();
        _showSuccessDialog();
      } else {
        throw "فشل تسجيل الطلب في قاعدة البيانات";
      }
    } catch (e) {
      if (mounted) {
        _showStatusSnackBar('خطأ أثناء إرسال الطلب: $e', Colors.red);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('تأكيد الدفع والطلب', 
          style: TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 0, 0, 0),
        foregroundColor: const Color(0xFF1A237E),
        elevation: 0,
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildCCPInfoCard(),
                const SizedBox(height: 25),

                _buildInputField(_nameController, "الاسم الكامل", Icons.person),
                const SizedBox(height: 12),
                _buildInputField(_phoneController, "رقم الهاتف", Icons.phone, isNumber: true),
                const SizedBox(height: 12),
                _buildInputField(_addressController, "عنوان التوصيل التفصيلي", Icons.location_on),
                const SizedBox(height: 25),

                // ملخص الطلب المطور بصرامة
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.grey.withOpacity(0.1)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("ملخص السلة (${cart.itemCount} أنواع)",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai')),
                          Text("إجمالي القطع: ${cart.totalUnitsCount}", style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ...cart.items.values.map((item) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text("${item.product.title} x${item.quantity}", 
                                style: const TextStyle(fontSize: 13, color: Colors.black87), overflow: TextOverflow.ellipsis),
                            ),
                            Text("${(item.total).toStringAsFixed(0)} د.ج", style: const TextStyle(fontFamily: 'Courier')),
                          ],
                        ),
                      )),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("الإجمالي النهائي:", 
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          Text("${cart.totalAmount.toStringAsFixed(0)} د.ج",
                              style: const TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 22)),
                        ],
                      ),
                    ],
                  ),
                ),

                const Divider(height: 40),
                const Text("وصل تحويل بريدي موب:", 
                  style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai')),
                const SizedBox(height: 12),

                GestureDetector(
                  onTap: _pickReceipt,
                  child: Container(
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: const Color(0xFF1A237E).withOpacity(0.2)),
                    ),
                    child: _receiptImage == null
                        ? const Center(child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.cloud_upload_outlined, size: 40, color: Color(0xFF1A237E)),
                              SizedBox(height: 8),
                              Text("اضغط لرفع صورة الوصل"),
                            ],
                          ))
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.file(_receiptImage!, fit: BoxFit.cover),
                          ),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: _noteController,
                  maxLines: 2,
                  decoration: InputDecoration(
                    hintText: "ملاحظات إضافية عن التوصيل...",
                    filled: true,
                    fillColor: Colors.grey[50],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                ElevatedButton(
                  onPressed: _isSubmitting ? null : _confirmPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1A237E),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    elevation: 2,
                  ),
                  child: _isSubmitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('تأكيد وإرسال الطلب النهائي', 
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInputField(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    bool isNumber = false,
  }) {
    return TextField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.phone : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF1A237E)),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
      ),
    );
  }

  Widget _buildCCPInfoCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE91E63), Color(0xFF880E4F)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE91E63).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: const Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.account_balance_wallet, color: Colors.white, size: 24),
              SizedBox(width: 10),
              Text("بيانات تحويل بريدي موب",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          SizedBox(height: 15),
          SelectableText("RIP: 00799999000012345678",
              style: TextStyle(color: Colors.white, fontSize: 15, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text("AHMAD AHMAD",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  void _showStatusSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message, style: const TextStyle(fontFamily: 'Almarai')), backgroundColor: color, behavior: SnackBarBehavior.floating),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(Icons.check_circle, color: Colors.green, size: 60),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("تم الطلب بنجاح", 
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Almarai')),
            SizedBox(height: 10),
            Text("شكراً لثقتك بنا. سيتم مراجعة وصل الدفع ومعالجة طلبك في أقرب وقت.",
              textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
          ],
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A237E), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text("العودة للرئيسية", style: TextStyle(color: Colors.white)),
            ),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }
}