import 'package:flutter/material.dart';
import '../../../data/services/supabase_service.dart';

class ManageUsersScreen extends StatefulWidget {
  const ManageUsersScreen({super.key});

  @override
  State<ManageUsersScreen> createState() => _ManageUsersScreenState();
}

class _ManageUsersScreenState extends State<ManageUsersScreen> {
  final SupabaseService _supabaseService = SupabaseService();
  List<Map<String, dynamic>> _users = [];
  List<Map<String, dynamic>> _filteredUsers = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  /// جلب قائمة المستخدمين بصرامة من السحاب (محفوظة بالكامل وبدقة)
  Future<void> _loadUsers() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      // جلب البيانات مباشرة من جدول التسجيلات بصرامة تامة
      // التوافق مع الدالة المعرفة في SupabaseService
      final List<Map<String, dynamic>> response = await _supabaseService.getAllUsers();
      
      if (mounted) {
        setState(() {
          _users = response;
          _filteredUsers = _users;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("خطأ في جلب المستخدمين: $e");
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('فشل تحديث قائمة المستخدمين')),
        );
      }
    }
  }

  /// البحث السريع بصرامة داخل القائمة (محفوظ بدقة تامة)
  void _filterUsers(String query) {
    setState(() {
      _filteredUsers = _users
          .where((user) =>
              (user['full_name'] ?? '').toString().toLowerCase().contains(query.toLowerCase()) ||
              (user['phone_number'] ?? '').toString().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'إدارة المستخدمين والحرفيين', 
          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai'),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          // شريط البحث بصرامة واحترافية (محفوظ بتصميمه)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              onChanged: _filterUsers,
              textAlign: TextAlign.right,
              decoration: InputDecoration(
                hintText: 'ابحث بالاسم أو رقم الهاتف...',
                hintStyle: const TextStyle(fontFamily: 'Almarai', fontSize: 14),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              ),
            ),
          ),
          
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredUsers.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadUsers,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredUsers.length,
                          itemBuilder: (context, index) {
                            final user = _filteredUsers[index];
                            return _buildUserCard(user);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final String name = user['full_name'] ?? 'مستخدم غير معروف';
    final String firstLetter = name.isNotEmpty ? name[0].toUpperCase() : '?';

    return Card(
      elevation: 0.5,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF263238), // BlueGrey 900
          child: Text(
            firstLetter,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(
          name, 
          style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai')
        ),
        subtitle: Text(
          'هاتف: ${user['phone_number'] ?? "غير مسجل"}',
          style: const TextStyle(fontFamily: 'Almarai', color: Colors.grey),
        ),
        trailing: PopupMenuButton(
          icon: const Icon(Icons.more_vert),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit', 
              child: Text('تعديل البيانات', style: TextStyle(fontFamily: 'Almarai')),
            ),
            const PopupMenuItem(
              value: 'block', 
              child: Text('حظر المستخدم', style: TextStyle(color: Colors.red, fontFamily: 'Almarai')),
            ),
          ],
          onSelected: (value) {
            // يمكن إضافة منطق الحذف أو التعديل هنا بصرامة
            if (value == 'block') {
              debugPrint("طلب حظر المستخدم: ${user['id']}");
            }
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.person_off_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'لا يوجد مستخدمون حالياً', 
            style: TextStyle(color: Colors.grey, fontFamily: 'Almarai'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}