class Worker {
  final String id;
  final String ownerId;
  final String name;
  final String? phone;
  final String? role;
  final String? photoPath;
  final double hourlyRate;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int syncStatus; // 0 = synced, 1 = pending upload
  final bool isDeleted;

  const Worker({
    required this.id,
    required this.ownerId,
    required this.name,
    this.phone,
    this.role,
    this.photoPath,
    this.hourlyRate = 0,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = 1,
    this.isDeleted = false,
  });

  Worker copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? phone,
    bool clearPhone = false,
    String? role,
    bool clearRole = false,
    String? photoPath,
    bool clearPhotoPath = false,
    double? hourlyRate,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? syncStatus,
    bool? isDeleted,
  }) {
    return Worker(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      phone: clearPhone ? null : (phone ?? this.phone),
      role: clearRole ? null : (role ?? this.role),
      photoPath: clearPhotoPath ? null : (photoPath ?? this.photoPath),
      hourlyRate: hourlyRate ?? this.hourlyRate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      isDeleted: isDeleted ?? this.isDeleted,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'phone': phone,
      'role': role,
      'photo_path': photoPath,
      'hourly_rate': hourlyRate,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'sync_status': syncStatus,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  factory Worker.fromMap(Map<String, dynamic> map) {
    return Worker(
      id: map['id'] as String,
      ownerId: map['owner_id'] as String,
      name: map['name'] as String,
      phone: map['phone'] as String?,
      role: map['role'] as String?,
      photoPath: map['photo_path'] as String?,
      hourlyRate: (map['hourly_rate'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      syncStatus: (map['sync_status'] as num?)?.toInt() ?? 0,
      isDeleted: (map['is_deleted'] as num?)?.toInt() == 1,
    );
  }

  Map<String, dynamic> toCloudJson() {
    return {
      'id': id,
      'ownerId': ownerId,
      'name': name,
      'phone': phone,
      'role': role,
      'hourlyRate': hourlyRate,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isDeleted': isDeleted,
    };
  }

  factory Worker.fromCloudJson(Map<String, dynamic> json, {String? existingPhotoPath}) {
    return Worker(
      id: json['id'] as String,
      ownerId: json['ownerId'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      role: json['role'] as String?,
      photoPath: existingPhotoPath,
      hourlyRate: (json['hourlyRate'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      syncStatus: 0,
      isDeleted: json['isDeleted'] == true,
    );
  }
}
