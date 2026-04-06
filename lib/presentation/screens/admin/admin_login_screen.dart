import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../logic/providers/auth_provider.dart';
import 'admin_dashboard_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;

  /// تنفيذ عملية الدخول للإدارة بصرامة
  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = context.read<AuthProvider>();
    
    // محاولة تسجيل الدخول بصرامة
    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (success) {
      if (mounted) {
        // الانتقال للوحة التحكم وحذف شاشة الدخول من الذاكرة
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const AdminDashboardScreen()),
          (route) => false, // منع العودة لشاشة الدخول بعد النجاح
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              authProvider.errorMessage, 
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'Almarai'),
            ),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            margin: const EdgeInsets.all(20),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      // إضافة زر عودة صريح في حال دخل المستخدم لهذه الصفحة بالخطأ
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF263238)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // أيقونة قفل الإدارة الاحترافية
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.blueGrey[50],
                    shape: BoxShape.circle,
                  ),
                  child: Hero(
                    tag: 'admin_icon',
                    child: Icon(Icons.lock_person_rounded, size: 80, color: Colors.blueGrey[800]),
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'بوابة المسؤولين',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF263238),
                    fontFamily: 'Almarai',
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'الرجاء إدخال بيانات الوصول المشفرة',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Almarai', color: Colors.blueGrey, fontSize: 14),
                ),
                const SizedBox(height: 40),

                // حقل البريد الإلكتروني
                _buildTextField(
                  controller: _emailController,
                  label: 'البريد الإلكتروني',
                  icon: Icons.admin_panel_settings_outlined,
                  validator: (value) => (value == null || !value.contains('@')) ? 'البريد غير صحيح' : null,
                ),
                const SizedBox(height: 20),

                // حقل كلمة السر
                _buildTextField(
                  controller: _passwordController,
                  label: 'كلمة المرور',
                  icon: Icons.password_rounded,
                  isPassword: true,
                  validator: (value) => (value == null || value.length < 6) ? 'كلمة السر قصيرة' : null,
                ),
                const SizedBox(height: 35),

                // زر تسجيل الدخول
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF263238),
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'تأكيد الدخول', 
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Almarai')
                          ),
                  ),
                ),
                const SizedBox(height: 30),
                // تم إخفاء خيار "إنشاء حساب" بصرامة كما طلبت
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? !_isPasswordVisible : false,
      textAlign: TextAlign.right,
      style: const TextStyle(fontFamily: 'Almarai', fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: isPassword 
          ? IconButton(
              icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, size: 20),
              onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
            )
          : null,
        suffixIcon: Icon(icon, color: Colors.blueGrey[400]),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.blueGrey.withOpacity(0.1)),
        ),
        labelStyle: const TextStyle(fontFamily: 'Almarai', color: Colors.blueGrey),
      ),
      validator: validator,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}