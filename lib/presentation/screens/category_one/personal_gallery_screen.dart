import 'package:flutter/material.dart';
import '../../../data/services/supabase_service.dart';

class PersonalGalleryScreen extends StatefulWidget {
  // التعديل: استقبال المعرف الفريد للتسجيل لضمان الربط الصحيح
  final String registrationId;

  const PersonalGalleryScreen({
    super.key,
    required this.registrationId,
  });

  @override
  State<PersonalGalleryScreen> createState() => _PersonalGalleryScreenState();
}

class _PersonalGalleryScreenState extends State<PersonalGalleryScreen> {
  final SupabaseService _supabase = SupabaseService();
  List<Map<String, dynamic>> _mediaList = [];
  bool _isLoading = true;
  String _ownerName = "خزانتك الخاصة"; // سيتم تحديثها من البيانات

  @override
  void initState() {
    super.initState();
    _fetchPrivateContent();
  }

  // جلب المحتوى الخاص بهذه الخانة فقط بصرامة تامة عبر الجدول المخصص الجديد
  Future<void> _fetchPrivateContent() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      // 1. استخدام الدالة الجديدة التي أنشأناها في supabase_service لجلب صور هذه الخانة فقط
      // هذا التعديل يضمن توافقاً تاماً مع هيكل البيانات الجديد SQL
      final List<Map<String, dynamic>> images = await _supabase.getSlotImages(widget.registrationId);
      
      // 2. تحديث الاسم بناءً على البيانات (بكل صرامة وبدون حذف الميزة)
      String detectedName = "خزانتك الخاصة";
      if (images.isNotEmpty) {
        detectedName = "محتويات الخانة"; 
      }

      if (mounted) {
        setState(() {
          _mediaList = images; // استخدام البيانات القادمة من جدول slot_images
          _ownerName = detectedName; 
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading gallery: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          _ownerName, 
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, fontFamily: 'Almarai'),
        ),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A237E),
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: _fetchPrivateContent,
          )
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1A237E)))
          : _mediaList.isEmpty
              ? _buildEmptyState()
              : _buildGalleryGrid(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_library_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 15),
          const Text(
            'لا توجد صور في هذه الخانة بعد',
            style: TextStyle(color: Colors.grey, fontSize: 16, fontFamily: 'Almarai'),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, size: 16),
            label: const Text('العودة للخلف', style: TextStyle(fontFamily: 'Almarai')),
          )
        ],
      ),
    );
  }

  Widget _buildGalleryGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: _mediaList.length,
      itemBuilder: (context, index) {
        final item = _mediaList[index];
        // التعديل: استخدام image_url بدلاً من media_url ليتوافق مع الجدول الجديد slot_images
        final imageUrl = item['image_url'] ?? item['media_url'] ?? ''; 
        
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05), 
                blurRadius: 15, 
                offset: const Offset(0, 8),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _showFullImage(imageUrl),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          color: Colors.grey[100],
                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) => 
                        Container(
                          color: Colors.grey[100],
                          child: const Icon(Icons.broken_image, color: Colors.grey),
                        ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  item['content_description'] ?? 'صورة خاصة',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12, 
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Almarai',
                    color: Color(0xFF2C3E50),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFullImage(String? url) {
    if (url == null || url.isEmpty) return;
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(10),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer( 
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.network(url, fit: BoxFit.contain),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.5),
                child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}