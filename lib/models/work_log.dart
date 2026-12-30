import '../core/time_utils.dart';

class WorkLog {
  final String id;
  final String ownerId;
  final String workerId;
  final String? siteId;
  final String workDate; // YYYY-MM-DD (start date)
  final DateTime startDateTime;
  final DateTime? endDateTime;
  final String startPeriod; // fajr, morning, noon, afternoon, maghrib, isha, night (or custom)
  final String? endPeriod;
  final String location;
  final String taskDescription;
  final String? notes;
  final int durationMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int syncStatus; // 0 = synced, 1 = pending
  final bool isDeleted;

  const WorkLog({
    required this.id,
    required this.ownerId,
    required this.workerId,
    this.siteId,
    required this.workDate,
    required this.startDateTime,
    this.endDateTime,
    required this.startPeriod,
    this.endPeriod,
    this.location = '',
    this.taskDescription = '',
    this.notes,
    required this.durationMinutes,
    required this.createdAt,
    required this.updatedAt,
    this.syncStatus = 1,
    this.isDeleted = false,
  });

  bool get isActiveShift => endDateTime == null;
  bool get crossesMidnight => TimeUtils.crossesMidnight(startDateTime, endDateTime);
  DateTime get workDateAsDateTime => TimeUtils.parseDateKey(workDate);

  WorkLog copyWith({
    String? id,
    String? ownerId,
    String? workerId,
    String? siteId,
    bool clearSiteId = false,
    String? workDate,
    DateTime? startDateTime,
    DateTime? endDateTime,
    bool clearEndDateTime = false,
    String? startPeriod,
    String? endPeriod,
    bool clearEndPeriod = false,
    String? location,
    String? taskDescription,
    String? notes,
    bool clearNotes = false,
    int? durationMinutes,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? syncStatus,
    bool? isDeleted,
  }) {
    final newStart = startDateTime ?? this.startDateTime;
    final newEnd = clearEndDateTime ? null : (endDateTime ?? this.endDateTime);
    final newDuration =
        durationMinutes ?? TimeUtils.calculateDurationMinutes(newStart, newEnd);

    return WorkLog(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      workerId: workerId ?? this.workerId,
      siteId: clearSiteId ? null : (siteId ?? this.siteId),
      workDate: workDate ?? this.workDate,
      startDateTime: newStart,
      endDateTime: newEnd,
      startPeriod: startPeriod ?? this.startPeriod,
      endPeriod: clearEndPeriod ? null : (endPeriod ?? this.endPeriod),
      location: location ?? this.location,
      taskDescription: taskDescription ?? this.taskDescription,
      notes: clearNotes ? null : (notes ?? this.notes),
      durationMinutes: newDuration,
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
      'site_id': siteId,
      'work_date': workDate,
      'start_datetime': startDateTime.toIso8601String(),
      'end_datetime': endDateTime?.toIso8601String(),
      'start_period': startPeriod,
      'end_period': endPeriod,
      'location': location,
      'task_description': taskDescription,
      'notes': notes,
      'duration_minutes': durationMinutes,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'sync_status': syncStatus,
      'is_deleted': isDeleted ? 1 : 0,
    };
  }

  factory WorkLog.fromMap(Map<String, dynamic> map) {
    final start = DateTime.parse(map['start_datetime'] as String);
    final endStr = map['end_datetime'] as String?;
    final end = endStr != null ? DateTime.parse(endStr) : null;
    final storedDuration = (map['duration_minutes'] as num?)?.toInt();

    return WorkLog(
      id: map['id'] as String,
      ownerId: map['owner_id'] as String,
      workerId: map['worker_id'] as String,
      siteId: map['site_id'] as String?,
      workDate: map['work_date'] as String,
      startDateTime: start,
      endDateTime: end,
      startPeriod: (map['start_period'] as String?) ??
          TimeUtils.detectPeriodKey(start.hour, start.minute),
      endPeriod: map['end_period'] as String?,
      location: (map['location'] as String?) ?? '',
      taskDescription: (map['task_description'] as String?) ?? '',
      notes: map['notes'] as String?,
      durationMinutes:
          storedDuration ?? TimeUtils.calculateDurationMinutes(start, end),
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
      'siteId': siteId,
      'workDate': workDate,
      'startDateTime': startDateTime.toIso8601String(),
      'endDateTime': endDateTime?.toIso8601String(),
      'startPeriod': startPeriod,
      'endPeriod': endPeriod,
      'location': location,
      'taskDescription': taskDescription,
      'notes': notes,
      'durationMinutes': durationMinutes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'isDeleted': isDeleted,
    };
  }

  factory WorkLog.fromCloudJson(Map<String, dynamic> json) {
    final start = DateTime.parse(json['startDateTime'] as String);
    final endStr = json['endDateTime'] as String?;
    final end = endStr != null ? DateTime.parse(endStr) : null;
    return WorkLog(
      id: json['id'] as String,
      ownerId: json['ownerId'] as String,
      workerId: json['workerId'] as String,
      siteId: json['siteId'] as String?,
      workDate: json['workDate'] as String,
      startDateTime: start,
      endDateTime: end,
      startPeriod: (json['startPeriod'] as String?) ??
          TimeUtils.detectPeriodKey(start.hour, start.minute),
      endPeriod: json['endPeriod'] as String?,
      location: (json['location'] as String?) ?? '',
      taskDescription: (json['taskDescription'] as String?) ?? '',
      notes: json['notes'] as String?,
      durationMinutes: (json['durationMinutes'] as num?)?.toInt() ??
          TimeUtils.calculateDurationMinutes(start, end),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      syncStatus: 0,
      isDeleted: json['isDeleted'] == true,
    );
  }
}
