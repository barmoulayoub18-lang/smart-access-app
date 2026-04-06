import 'package:flutter/material.dart';
import '../../../data/services/supabase_service.dart';

class GlobalGalleryScreen extends StatefulWidget {
  const GlobalGalleryScreen({super.key});

  @override
  State<GlobalGalleryScreen> createState() => _GlobalGalleryScreenState();
}

class _GlobalGalleryScreenState extends State<GlobalGalleryScreen> {
  final SupabaseService _supabase = SupabaseService();
  
  // التحكم في الحالة بصرامة
  bool _isLoading = true;
  bool _isMoreLoading = false;
  bool _hasMore = true;
  List<Map<String, dynamic>> _galleryItems = [];
  final Set<String> _selectedItems = {};
  
  // إعدادات التحميل السريع بصرامة
  int _currentOffset = 0;
  final int _limit = 12; // تحميل 12 صورة في كل مرة للسرعة المثالية

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  /// جلب البيانات لأول مرة بصرامة تامة
  Future<void> _fetchInitialData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _currentOffset = 0;
      _hasMore = true;
      _galleryItems.clear();
    });
    
    try {
      // استخدام الدالة المطورة بصرامة لضمان التوافق مع SupabaseService
      final data = await _supabase.getPublicMediaLazy(0, _limit - 1);
      
      if (mounted) {
        setState(() {
          _galleryItems = data;
          _isLoading = false;
          _currentOffset = data.length;
          if (data.length < _limit) _hasMore = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
      debugPrint("❌ خطأ في جلب بيانات المعرض: $e");
    }
  }

  /// جلب المزيد من البيانات عند التمرير (Lazy Loading) بصرامة
  Future<void> _fetchMoreData() async {
    if (_isMoreLoading || !_hasMore) return;

    setState(() => _isMoreLoading = true);

    try {
      final newData = await _supabase.getPublicMediaLazy(
        _currentOffset, 
        _currentOffset + _limit - 1
      );

      if (mounted) {
        setState(() {
          if (newData.isEmpty) {
            _hasMore = false;
          } else {
            _galleryItems.addAll(newData);
            _currentOffset += newData.length;
            // إذا كان عدد العناصر المجلوبة أقل من الليميت، فهذا يعني وصلنا للنهاية
            if (newData.length < _limit) _hasMore = false;
          }
          _isMoreLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isMoreLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A237E),
        title: const Text(
          'معرض المحتوى العام',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // ميزة اختيارية: عداد للعناصر المختارة إذا وجد منطق حذف/مشاركة مستقبلي
          if (_selectedItems.isNotEmpty)
             Center(
               child: Padding(
                 padding: const EdgeInsets.symmetric(horizontal: 10),
                 child: Text("${_selectedItems.length}", 
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
               ),
             ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _fetchInitialData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1A237E)))
          : _galleryItems.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _fetchInitialData,
                  color: const Color(0xFF1A237E),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(12),
                    physics: const BouncingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.75,
                    ),
                    itemCount: _galleryItems.length + (_hasMore ? 1 : 0),
                    itemBuilder: (context, index) {
                      // منطق التحميل الكسول (Lazy Loading) عند الوصول للحافة بصرامة
                      if (index == _galleryItems.length) {
                        _fetchMoreData();
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(12.0),
                            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1A237E)),
                          ),
                        );
                      }
                      
                      final item = _galleryItems[index];
                      return _buildGalleryCard(item);
                    },
                  ),
                ),
    );
  }

  Widget _buildGalleryCard(Map<String, dynamic> item) {
    final String imageUrl = item['media_url'] ?? '';
    final String description = item['content_description'] ?? 'بدون وصف';
    
    // ميزة الربط الجديدة: محاولة جلب اسم صاحب الخانة من البيانات المنضمة (Joined Data)
    final String ownerName = item['owner_full_name'] ?? item['user_registrations']?['full_name'] ?? "صاحب الخانة"; 
    
    final String mediaType = item['media_type'] ?? 'image';
    final String id = item['id']?.toString() ?? '';

    return GestureDetector(
      onTap: () {
        if (id.isEmpty) return;
        setState(() {
          if (_selectedItems.contains(id)) {
            _selectedItems.remove(id);
          } else {
            _selectedItems.add(id);
          }
        });
      },
      onLongPress: () => _showImagePreview(imageUrl, description, ownerName),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                    child: Image.network(
                      imageUrl,
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          color: Colors.grey[100],
                          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          Container(
                            color: Colors.grey[200],
                            child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                          ),
                    ),
                  ),
                  if (mediaType == 'video')
                    const Positioned.fill(
                      child: Center(
                        child: Icon(Icons.play_circle_fill, color: Colors.white70, size: 40),
                      ),
                    ),
                  if (_selectedItems.contains(id))
                    const Positioned(
                      top: 8,
                      right: 8,
                      child: Icon(Icons.check_circle, color: Colors.green, size: 28),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ownerName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1A237E)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Colors.black87, height: 1.2),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showImagePreview(String url, String desc, String owner) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              alignment: Alignment.topRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.network(url, fit: BoxFit.contain),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              margin: const EdgeInsets.only(top: 10),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  Text(owner, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A237E))),
                  const SizedBox(height: 5),
                  Text(desc, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.photo_library_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'لا توجد مشاركات في المعرض حالياً',
            style: TextStyle(fontSize: 16, color: Colors.grey, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _fetchInitialData,
            child: const Text('إعادة المحاولة', style: TextStyle(color: Color(0xFF1A237E))),
          )
        ],
      ),
    );
  }
}