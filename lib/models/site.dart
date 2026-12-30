class Site {
  final String id;
  final String ownerId;
  final String name;
  final String siteNumber;
  final String? photoPath;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int syncStatus; // 0 = synced, 1 = pending upload
  final bool isDeleted;

  const Site({
    required this.id,
    required this.ownerId,
    required this.name,
    this.siteNumber = '',
    this.photoPath,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = 1,
    this.isDeleted = false,
  });

  Site copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? siteNumber,
    String? photoPath,
    bool clearPhotoPath = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? syncStatus,
    bool? isDeleted,
  }) {
    return Site(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      siteNumber: siteNumber ?? this.siteNumber,
      photoPath: clearPhotoPath ? null : (photoPath ?? this.photoPath),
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
      'site_number': siteNumber,
      'photo_path': photoPath,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'sync_status': syncStatus,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  factory Site.fromMap(Map<String, dynamic> map) {
    return Site(
      id: map['id'] as String,
      ownerId: map['owner_id'] as String,
      name: map['name'] as String,
      siteNumber: (map['site_number'] as String?) ?? '',
      photoPath: map['photo_path'] as String?,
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
      'siteNumber': siteNumber,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isDeleted': isDeleted,
    };
  }

  factory Site.fromCloudJson(Map<String, dynamic> json, {String? existingPhotoPath}) {
    return Site(
      id: json['id'] as String,
      ownerId: json['ownerId'] as String,
      name: json['name'] as String,
      siteNumber: (json['siteNumber'] as String?) ?? '',
      photoPath: existingPhotoPath,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      syncStatus: 0,
      isDeleted: json['isDeleted'] == true,
    );
  }
}
