import 'package:flutter/material.dart';

class SlotAuthDialog extends StatefulWidget {
  final String slotKey;
  final bool isReserved;
  final Function(Map<String, String?> data) onConfirm;

  const SlotAuthDialog({
    super.key,
    required this.slotKey,
    required this.isReserved,
    required this.onConfirm,
  });

  @override
  State<SlotAuthDialog> createState() => _SlotAuthDialogState();
}

class _SlotAuthDialogState extends State<SlotAuthDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_validateForm);
    _nameController.addListener(_validateForm);
    _phoneController.addListener(_validateForm);
  }

  void _validateForm() {
    if (!mounted) return;
    setState(() {
      if (widget.isReserved) {
        _isFormValid = _passwordController.text.trim().isNotEmpty;
      } else {
        _isFormValid = _passwordController.text.trim().isNotEmpty &&
            _nameController.text.trim().isNotEmpty &&
            _phoneController.text.trim().isNotEmpty;
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      contentPadding: const EdgeInsets.all(20),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              widget.isReserved ? Icons.lock_outline_rounded : Icons.app_registration_rounded,
              size: 60,
              color: const Color(0xFF1A237E),
            ),
            const SizedBox(height: 15),
            Text(
              widget.isReserved ? "الخانة محمية" : "حجز خانة جديدة",
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
                fontFamily: 'Almarai',
                color: Color(0xFF1A237E),
              ),
            ),
            Text(
              widget.isReserved 
                  ? "أدخل كلمة السر للدخول ومعاينة المحتوى" 
                  : "يرجى ملء البيانات لتأمين هذه الخانة",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: Colors.grey, fontFamily: 'Almarai'),
            ),
            const SizedBox(height: 20),
            
            if (!widget.isReserved) ...[
              _buildTextField(_nameController, "الاسم الكامل", Icons.person_outline),
              const SizedBox(height: 12),
              _buildTextField(_phoneController, "رقم الهاتف", Icons.phone_android_outlined, isPhone: true),
              const SizedBox(height: 12),
            ],
            
            _buildPasswordField(),
            
            const SizedBox(height: 25),
            Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("إلغاء", style: TextStyle(color: Colors.grey, fontFamily: 'Almarai')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isFormValid 
                      ? () {
                          // نقوم بجمع البيانات أولاً
                          final Map<String, String?> data = {
                            'full_name': _nameController.text.trim(),
                            'phone_number': _phoneController.text.trim(),
                            'password': _passwordController.text.trim(),
                          };
                          
                          // نغلق النافذة أولاً
                          Navigator.pop(context);
                          
                          // نرسل البيانات لتنفيذ التوجيه (Navigation) في الشاشة الأساسية
                          widget.onConfirm(data);
                        }
                      : null, 
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A237E),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey[300],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: Text(
                      widget.isReserved ? "دخول" : "تأكيد الحجز",
                      style: const TextStyle(fontFamily: 'Almarai', fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool isPhone = false}) {
    return TextField(
      controller: controller,
      keyboardType: isPhone ? TextInputType.phone : TextInputType.text,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF1A237E), size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      ),
    );
  }

  Widget _buildPasswordField() {
    return TextField(
      controller: _passwordController,
      obscureText: !_isPasswordVisible,
      textAlign: TextAlign.right,
      decoration: InputDecoration(
        labelText: "كلمة سر الخانة",
        prefixIcon: IconButton(
          icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, size: 20),
          onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
        ),
        suffixIcon: const Icon(Icons.lock_open_rounded, color: Color(0xFF1A237E), size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      ),
    );
  }
}