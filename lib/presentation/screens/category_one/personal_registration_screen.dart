import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/services/supabase_service.dart';
import '../../../data/services/cloudinary_service.dart';

class PersonalRegistrationScreen extends StatefulWidget {
  // استقبال البيانات القادمة من الحوار (Dialog) بصرامة للربط
  final Map<String, String> registrationData; 

  const PersonalRegistrationScreen({super.key, required this.registrationData});

  @override
  State<PersonalRegistrationScreen> createState() => _PersonalRegistrationScreenState();
}

class _PersonalRegistrationScreenState extends State<PersonalRegistrationScreen> {
  // المحركات والخدمات (محفوظة بصرامة تامة كما هي)
  final SupabaseService _supabase = SupabaseService();
  final CloudinaryService _cloudinary = CloudinaryService();
  final ImagePicker _picker = ImagePicker();

  // تم الاستغناء عن المحركات النصية لأن البيانات تأتي جاهزة من الـ Dialog
  final List<TextEditingController> _descriptionControllers = [];

  // قائمة الصور المختارة محلياً (محفوظة بصرامة)
  List<File> _selectedImages = [];
  bool _isLoading = false;
  double _uploadProgress = 0.0;

  // اختيار الصور من المعرض (ميزة الـ 100 صورة - محفوظة بصرامة)
  Future<void> _pickImages() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages = images.map((e) => File(e.path)).toList();
        _descriptionControllers.clear();
        for (var _ in _selectedImages) {
          _descriptionControllers.add(TextEditingController());
        }
      });
    }
  }

  // العملية الكبرى: الرفع والحفظ بصرامة تامة (محدثة للتوافق مع جدول slot_images)
  Future<void> _submitData() async {
    // التحقق من وجود صور على الأقل
    if (_selectedImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('يرجى اختيار الصور أولاً لإتمام الحجز'), backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _uploadProgress = 0.05; 
    });

    try {
      // 1. استخدام البيانات القادمة من الـ Dialog لحجز الخانة في Supabase
      final bool isRegistered = await _supabase.registerNewSlot(
        slotKey: widget.registrationData['slot_key']!, 
        fullName: widget.registrationData['full_name']!,
        phone: widget.registrationData['phone_number']!,
        password: widget.registrationData['password']!,
      );

      if (!isRegistered) throw "فشل حجز الخانة. قد تكون محجوزة أو هناك مشكلة في الاتصال.";

      // جلب معرف التسجيل (ID) لربط الصور
      final regInfo = await _supabase.getRegistrationBySlotKey(widget.registrationData['slot_key']!);
      final String? registrationId = regInfo?['id']?.toString();

      if (registrationId == null) throw "تعذر الوصول لمعرف التسجيل.";

      // 2. رفع الصور وتسلسل الحفظ بصرامة (محدث لاستخدام saveSlotImage)
      for (int i = 0; i < _selectedImages.length; i++) {
        double step = 0.9 / _selectedImages.length;
        
        // الرفع لـ Cloudinary
        final String? imageUrl = await _cloudinary.uploadImage(
          filePath: _selectedImages[i].path,
          folderName: "registrations/$registrationId",
        );

        if (imageUrl != null) {
          // التعديل الجوهري: الحفظ في الجدول المخصص للصور لضمان التوافق مع ملف Gallery
          await _supabase.saveSlotImage(
            registrationId: registrationId,
            imageUrl: imageUrl,
            description: _descriptionControllers[i].text.isEmpty 
                ? "صورة مرفوعة بواسطة ${widget.registrationData['full_name']}" 
                : _descriptionControllers[i].text,
          );
        }
        
        setState(() {
          _uploadProgress += step;
        });
      }

      setState(() => _uploadProgress = 1.0);
      _showSuccessDialog();
    } catch (e) {
      debugPrint("Upload Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء الحفظ: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text('رفع صور: ${widget.registrationData['full_name']}', 
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'Almarai')),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A237E),
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading 
        ? _buildLoadingUI() 
        : Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
                color: const Color(0xFF1A237E).withOpacity(0.05),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 18, color: Color(0xFF1A237E)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "سيتم حجز الخانة (${widget.registrationData['slot_key']}) باسمك الآن.",
                        style: const TextStyle(fontSize: 12, color: Color(0xFF1A237E), fontFamily: 'Almarai'),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: _pickImages,
                        icon: const Icon(Icons.add_photo_alternate),
                        label: Text(_selectedImages.isEmpty 
                            ? 'اضغط هنا لاختيار الصور' 
                            : 'تم اختيار ${_selectedImages.length} صورة',
                            style: const TextStyle(fontFamily: 'Almarai')),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A237E), 
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 2,
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (_selectedImages.isNotEmpty)
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _selectedImages.length,
                          itemBuilder: (context, index) {
                            return Card(
                              elevation: 2,
                              margin: const EdgeInsets.only(bottom: 15),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.file(_selectedImages[index], width: 75, height: 75, fit: BoxFit.cover),
                                    ),
                                    const SizedBox(width: 15),
                                    Expanded(
                                      child: TextField(
                                        controller: _descriptionControllers[index],
                                        textAlign: TextAlign.right,
                                        decoration: const InputDecoration(
                                          hintText: 'أضف وصفاً لهذه الصورة...',
                                          border: InputBorder.none,
                                          hintStyle: TextStyle(fontSize: 13, color: Colors.grey, fontFamily: 'Almarai'),
                                        ),
                                        style: const TextStyle(fontFamily: 'Almarai', fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
              if (_selectedImages.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _submitData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 5,
                      ),
                      child: const Text('إتمام الحجز ورفع الصور', 
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white, fontFamily: 'Almarai')),
                    ),
                  ),
                ),
            ],
          ),
    );
  }

  Widget _buildLoadingUI() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF1A237E)),
          const SizedBox(height: 25),
          Text(
            'جاري الحفظ والرفع: ${(_uploadProgress * 100).toInt()}%',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Almarai'),
          ),
          const SizedBox(height: 15),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 50),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: _uploadProgress,
                minHeight: 12,
                backgroundColor: Colors.grey[200],
                color: Colors.green,
              ),
            ),
          ),
          const SizedBox(height: 15),
          const Text('يرجى عدم مغادرة الشاشة حتى اكتمال الرفع...', 
              style: TextStyle(color: Colors.grey, fontSize: 13, fontFamily: 'Almarai')),
        ],
      ),
    );
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Icon(Icons.check_circle, color: Colors.green, size: 80),
        content: const Text(
          'تم حجز الخانة ورفع الصور بنجاح!',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Almarai'),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ElevatedButton(
                onPressed: () { 
                  Navigator.pop(context); // غلق الحوار
                  Navigator.pop(context); // العودة للشاشة السابقة
                }, 
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A237E),
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('حسناً', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontFamily: 'Almarai')),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    for (var controller in _descriptionControllers) {
      controller.dispose();
    }
    super.dispose();
  }
}