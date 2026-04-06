class SlotModel {
  final String? id;
  final int slotNumber;      // رقم الخانة (مثلاً من 1 إلى 100)
  final String categoryId;   // معرف الفئة التي تنتمي إليها هذه الخانة
  final bool isOccupied;     // هل الخانة محجوزة أم لا
  final String? occupantName; // اسم الشخص الذي حجز الخانة
  final String? status;      // حالة الخانة (active, pending, locked)
  final DateTime? lastUpdated;

  // إضافات بصرامة للتوافق مع نظام الوسائط المتعددة (محفوظة بدقة)
  final String? lastMediaUrl; // آخر صورة تم رفعها في هذه الخانة

  SlotModel({
    this.id,
    required this.slotNumber,
    required this.categoryId,
    this.isOccupied = false,
    this.occupantName,
    this.status = 'active',
    this.lastUpdated,
    this.lastMediaUrl,
  });

  // 1. تحويل JSON من Supabase إلى كائن (Object) بصرامة واحترافية (محفوظ بدقة تامة)
  factory SlotModel.fromJson(Map<String, dynamic> json) {
    return SlotModel(
      id: json['id']?.toString(),
      slotNumber: int.tryParse(json['slot_number']?.toString() ?? '0') ?? 0,
      categoryId: json['category_id']?.toString() ?? '',
      isOccupied: json['is_occupied'] ?? false,
      occupantName: json['occupant_name']?.toString(),
      status: json['status'] ?? 'active',
      lastMediaUrl: json['last_media_url']?.toString(),
      // تحسين بصرامة لمعالجة التاريخ لضمان عدم كسر التطبيق
      lastUpdated: json['last_updated'] != null 
          ? DateTime.tryParse(json['last_updated'].toString()) 
          : (json['updated_at'] != null ? DateTime.tryParse(json['updated_at'].toString()) : null),
    );
  }

  // 2. تحويل الكائن إلى JSON لتحديث حالة الخانة في السحاب (محفوظ بصرامة تامة)
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'slot_number': slotNumber,
      'category_id': categoryId,
      'is_occupied': isOccupied,
      'occupant_name': occupantName,
      'status': status,
      'last_media_url': lastMediaUrl,
    };

    if (id != null) data['id'] = id;
    if (lastUpdated != null) {
      data['last_updated'] = lastUpdated!.toIso8601String();
    }
    
    return data;
  }

  // 3. دوال التحقق من حالة الخانة في الواجهة (محفوظة بدقة للعمل مع الألوان)
  bool get isAvailable => !isOccupied && status == 'active';
  bool get isPending => status == 'pending';
  bool get isLocked => status == 'locked';

  // 4. ميزة النسخ (Copy-With) لتعديل حالة الخانة بصرامة (محفوظة بصرامة تامة)
  SlotModel copyWith({
    String? id,
    int? slotNumber,
    String? categoryId,
    bool? isOccupied,
    String? occupantName,
    String? status,
    DateTime? lastUpdated,
    String? lastMediaUrl,
  }) {
    return SlotModel(
      id: id ?? this.id,
      slotNumber: slotNumber ?? this.slotNumber,
      categoryId: categoryId ?? this.categoryId,
      isOccupied: isOccupied ?? this.isOccupied,
      occupantName: occupantName ?? this.occupantName,
      status: status ?? this.status,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      lastMediaUrl: lastMediaUrl ?? this.lastMediaUrl,
    );
  }
}