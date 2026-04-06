import 'package:flutter/material.dart';
import '../category_one/slots_grid_screen.dart'; // وجهة الانتقال بعد النجاح (محفوظ بصرامة)

class CodeVerificationScreen extends StatefulWidget {
  final String categoryId; // معرف الفئة للربط مع قاعدة البيانات
  final String categoryName;
  final String requiredCode; // الكود الصحيح القادم من السحاب

  const CodeVerificationScreen({
    super.key, 
    required this.categoryId, 
    required this.categoryName, 
    required this.requiredCode
  });

  @override
  State<CodeVerificationScreen> createState() => _CodeVerificationScreenState();
}

class _CodeVerificationScreenState extends State<CodeVerificationScreen> {
  // نحتاج لـ 4 متحكمات لـ 4 خانات من الكود (محفوظ بصرامة تامة)
  final List<TextEditingController> _controllers = List.generate(4, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(4, (index) => FocusNode());

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  // دالة التحقق من الكود بصرامة (محفوظة بالكامل كما هي)
  void _verifyCode() {
    String enteredCode = _controllers.map((e) => e.text).join();

    // التحقق الصارم مقابل الكود المطلوب
    if (enteredCode == widget.requiredCode) {
      // نجاح: الانتقال لصفحة الخانات مع تمرير البيانات اللازمة بصرامة
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => SlotsGridScreen(
            categoryId: widget.categoryId,
            categoryName: widget.categoryName,
          ),
        ),
      );
    } else {
      // فشل: إظهار رسالة خطأ (باللغة العربية كما هو مطلوب)
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('الكود غير صحيح، يرجى المحاولة مرة أخرى', textAlign: TextAlign.center),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      // مسح الخانات وإعادة التركيز للأولى بصرامة
      for (var controller in _controllers) {
        controller.clear();
      }
      if (_focusNodes.isNotEmpty) {
        FocusScope.of(context).requestFocus(_focusNodes[0]);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0, 
        backgroundColor: Colors.transparent, 
        foregroundColor: Colors.black
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Center( // تحسين التوسيط بصرامة
          child: SingleChildScrollView( 
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.lock_outline, size: 80, color: Color(0xFF1A237E)),
                const SizedBox(height: 20),
                Text(
                  'أدخل كود الوصول لـ ${widget.categoryName}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                const Text(
                  'يرجى إدخال الرمز المكون من 4 أرقام المخصص لهذه الفئة لضمان الخصوصية',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 40),
                
                // خانات إدخال الكود (OTP Style) - محفوظة بصرامة
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(4, (index) => _buildCodeBox(index)),
                ),
                
                const SizedBox(height: 50),
                
                // زر التحقق الاحترافي (محفوظ بصرامة)
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: _verifyCode,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A237E),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      elevation: 2,
                    ),
                    child: const Text(
                      'تحقق الآن', 
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // بناء صندوق الإدخال المنفرد مع خاصية الانتقال التلقائي بصرامة
  Widget _buildCodeBox(int index) {
    return SizedBox(
      width: 60,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          counterText: "",
          enabledBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Colors.grey),
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: const BorderSide(color: Color(0xFF1A237E), width: 2),
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        onChanged: (value) {
          // منطق التنقل التلقائي بصرامة تامة
          if (value.isNotEmpty && index < 3) {
            FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
          } else if (value.isEmpty && index > 0) {
            FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
          }
          
          // التحقق التلقائي عند ملء آخر خانة لزيادة سرعة تجربة المستخدم
          if (index == 3 && value.isNotEmpty) {
            _verifyCode();
          }
        },
      ),
    );
  }
}