class CategoryModel {
  final String? id;
  final String name;
  final String accessCode; // الكود العام للدخول للفئة (1، 2، 3)
  final int totalSlots;    // عدد الخانات (مثلاً 10 أو 70 أو 100)
  final String? description;
  final DateTime? createdAt;

  CategoryModel({
    this.id,
    required this.name,
    required this.accessCode,
    required this.totalSlots,
    this.description,
    this.createdAt,
  });

  // 1. تحويل JSON القادم من Supabase إلى كائن (Object) بصرامة تامة
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      accessCode: json['access_code']?.toString() ?? '',
      // ضمان تحويل القيمة إلى int مهما كان نوعها القادم من قاعدة البيانات
      totalSlots: int.tryParse(json['total_slots']?.toString() ?? '0') ?? 0,
      description: json['description'],
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  // 2. تحويل الكائن (Object) إلى JSON لإرساله لقاعدة البيانات (محفوظ بدقة)
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'name': name,
      'access_code': accessCode,
      'total_slots': totalSlots,
      'description': description,
    };
    
    if (id != null) data['id'] = id;
    if (createdAt != null) data['created_at'] = createdAt!.toIso8601String();
    
    return data;
  }

  // 3. ميزة "النسخ مع التعديل" (Copy-With) لإدارة الحالة بصرامة (محفوظة كما هي)
  CategoryModel copyWith({
    String? id,
    String? name,
    String? accessCode,
    int? totalSlots,
    String? description,
    DateTime? createdAt,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      accessCode: accessCode ?? this.accessCode,
      totalSlots: totalSlots ?? this.totalSlots,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}