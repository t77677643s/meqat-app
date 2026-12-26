import '../core/time_utils.dart';

class Deduction {
  final String id;
  final String ownerId;
  final String workerId;
  final String deductionDate; // YYYY-MM-DD
  final int durationMinutes;
  final String reason;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int syncStatus; // 0 = synced, 1 = pending
  final bool isDeleted;

  const Deduction({
    required this.id,
    required this.ownerId,
    required this.workerId,
    required this.deductionDate,
    required this.durationMinutes,
    this.reason = '',
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = 1,
    this.isDeleted = false,
  });

  DateTime get dateAsDateTime => TimeUtils.parseDateKey(deductionDate);
  int get hoursPart => durationMinutes ~/ 60;
  int get minutesPart => durationMinutes % 60;

  Deduction copyWith({
    String? id,
    String? ownerId,
    String? workerId,
    String? deductionDate,
    int? durationMinutes,
    String? reason,
    String? notes,
    bool clearNotes = false,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? syncStatus,
    bool? isDeleted,
  }) {
    return Deduction(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      workerId: workerId ?? this.workerId,
      deductionDate: deductionDate ?? this.deductionDate,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      reason: reason ?? this.reason,
      notes: clearNotes ? null : (notes ?? this.notes),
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
      'worker_id': workerId,
      'deduction_date': deductionDate,
      'duration_minutes': durationMinutes,
      'reason': reason,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'sync_status': syncStatus,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  factory Deduction.fromMap(Map<String, dynamic> map) {
    return Deduction(
      id: map['id'] as String,
      ownerId: map['owner_id'] as String,
      workerId: map['worker_id'] as String,
      deductionDate: map['deduction_date'] as String,
      durationMinutes: (map['duration_minutes'] as num).toInt(),
      reason: (map['reason'] as String?) ?? '',
      notes: map['notes'] as String?,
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
      'workerId': workerId,
      'deductionDate': deductionDate,
      'durationMinutes': durationMinutes,
      'reason': reason,
      'notes': notes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isDeleted': isDeleted,
    };
  }

  factory Deduction.fromCloudJson(Map<String, dynamic> json) {
    return Deduction(
      id: json['id'] as String,
      ownerId: json['ownerId'] as String,
      workerId: json['workerId'] as String,
      deductionDate: json['deductionDate'] as String,
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      reason: (json['reason'] as String?) ?? '',
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      syncStatus: 0,
      isDeleted: json['isDeleted'] == true,
    );
  }
}
