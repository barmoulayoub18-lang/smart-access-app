class MediaModel {
  final String? id;
  final String registrationId; // الربط مع معرف المستخدم الذي سجل في الخانة
  final String mediaUrl;       // رابط الصورة القادم من Cloudinary
  final String description;    // الوصف النصي (الـ 100 نص المطلوبة)
  final bool isPublic;         // هل تظهر في المعرض العام أم لا
  final DateTime? createdAt;

  // إضافات بصرامة للتوافق مع شاشات المعرض (UI Compatibility)
  final String ownerName;      // اسم صاحب الصورة (يُجلب عبر Join من جدول المستخدمين)
  final String mediaType;      // نوع الوسائط: 'image' أو 'video'

  MediaModel({
    this.id,
    required this.registrationId,
    required this.mediaUrl,
    required this.description,
    this.isPublic = true,
    this.createdAt,
    this.ownerName = 'مستخدم غير معروف',
    this.mediaType = 'image',
  });

  // 1. تحويل JSON من Supabase إلى كائن (Object) بذكاء وصرامة تامة
  factory MediaModel.fromJson(Map<String, dynamic> json) {
    // استخراج اسم المالك إذا كان مدمجاً في الاستعلام (Nested JSON)
    String name = 'مستخدم غير معروف';
    if (json['user_registrations'] != null) {
      name = json['user_registrations']['full_name'] ?? 'مستخدم غير معروف';
    } else if (json['owner_name'] != null) {
      name = json['owner_name'];
    }

    return MediaModel(
      id: json['id']?.toString(),
      registrationId: json['registration_id']?.toString() ?? '',
      mediaUrl: json['media_url'] ?? '',
      description: json['content_description'] ?? '',
      isPublic: json['is_public'] ?? true,
      ownerName: name,
      mediaType: json['media_type'] ?? 'image',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : null,
    );
  }

  // 2. تحويل الكائن إلى JSON للإرسال إلى السحاب (Insert Operation) - محفوظ بدقة
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'registration_id': registrationId,
      'media_url': mediaUrl,
      'content_description': description,
      'is_public': isPublic,
      'media_type': mediaType,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }

  // 3. دالة التحقق من صحة الرابط (محفوظة بصرامة لضمان سلامة العرض)
  bool get isValidMedia => mediaUrl.isNotEmpty && mediaUrl.startsWith('http');

  // 4. ميزة النسخ (Copy-With) لتحديث الحالة بصرامة تامة
  MediaModel copyWith({
    String? id,
    String? registrationId,
    String? mediaUrl,
    String? description,
    bool? isPublic,
    DateTime? createdAt,
    String? ownerName,
    String? mediaType,
  }) {
    return MediaModel(
      id: id ?? this.id,
      registrationId: registrationId ?? this.registrationId,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      description: description ?? this.description,
      isPublic: isPublic ?? this.isPublic,
      createdAt: createdAt ?? this.createdAt,
      ownerName: ownerName ?? this.ownerName,
      mediaType: mediaType ?? this.mediaType,
    );
  }
}