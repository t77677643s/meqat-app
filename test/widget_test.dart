import 'package:flutter_test/flutter_test.dart';
import 'package:meqat_app/core/localization.dart';
import 'package:meqat_app/core/time_utils.dart';
import 'package:meqat_app/models/deduction.dart';
import 'package:meqat_app/models/report_summary.dart';
import 'package:meqat_app/models/site.dart';
import 'package:meqat_app/models/work_log.dart';
import 'package:meqat_app/models/worker.dart';

void main() {
  group('Localization & Branding Rules', () {
    test('Section renamed from العمال to السجل and default example worker is سعيد عوض', () {
      const ar = AppStrings('ar');
      expect(ar.navRecords, 'السجل');
      expect(ar.recordsTitle, 'السجل');
      expect(ar.workerNameHint, contains('سعيد عوض'));
      expect(ar.workerNameHint, isNot(contains('عبدالله')));
      expect(ar.workerNameHint, isNot(contains('مسونوق')));
    });
  });

  group('TimeUtils — Exact Duration & Midnight Crossing', () {
    test('Exact duration example: 4:15 PM to 12:30 AM = 8h 15m (495 min)', () {
      final workDate = DateTime(2026, 12, 7);
      final start = DateTime(2026, 12, 7, 16, 15);
      final end = TimeUtils.buildEndDateTime(
        workDate: workDate,
        startDateTime: start,
        endHour: 0,
        endMinute: 30,
      );

      expect(end, DateTime(2026, 12, 8, 0, 30));
      expect(TimeUtils.crossesMidnight(start, end), isTrue);

      final minutes = TimeUtils.calculateDurationMinutes(start, end);
      expect(minutes, 495);
      expect(TimeUtils.formatDuration(minutes, isArabic: true), '8 ساعات و15 دقيقة');
      expect(TimeUtils.formatDuration(minutes - 30, isArabic: true), '7 ساعات و45 دقيقة');
    });

    test('Same-day shift does not cross midnight', () {
      final workDate = DateTime(2026, 12, 7);
      final start = DateTime(2026, 12, 7, 8, 0);
      final end = TimeUtils.buildEndDateTime(
        workDate: workDate,
        startDateTime: start,
        endHour: 14,
        endMinute: 45,
      );
      expect(TimeUtils.crossesMidnight(start, end), isFalse);
      expect(TimeUtils.calculateDurationMinutes(start, end), 405);
    });

    test('Open shift returns 0 duration', () {
      final start = DateTime(2026, 12, 7, 16, 15);
      expect(TimeUtils.calculateDurationMinutes(start, null), 0);
      expect(TimeUtils.crossesMidnight(start, null), isFalse);
    });

    test('Seconds are truncated so displayed HH:MM matches exact math', () {
      final s = DateTime(2026, 12, 7, 16, 15, 59);
      final e = DateTime(2026, 12, 7, 17, 15, 01);
      expect(TimeUtils.calculateDurationMinutes(s, e), 60);
    });
  });

  group('TimeUtils — Arabic Day Periods', () {
    test('Auto-detects all 7 Arabic day periods accurately', () {
      expect(TimeUtils.detectPeriodKey(4, 30), 'fajr');
      expect(TimeUtils.detectPeriodKey(8, 0), 'morning');
      expect(TimeUtils.detectPeriodKey(12, 30), 'noon');
      expect(TimeUtils.detectPeriodKey(16, 15), 'afternoon');
      expect(TimeUtils.detectPeriodKey(18, 30), 'maghrib');
      expect(TimeUtils.detectPeriodKey(20, 45), 'isha');
      expect(TimeUtils.detectPeriodKey(0, 30), 'night');
    });

    test('Formats times with Arabic period labels correctly', () {
      expect(
        TimeUtils.formatTimeWithPeriod(DateTime(2026, 12, 7, 16, 15), isArabic: true),
        '4:15 العصر',
      );
      expect(
        TimeUtils.formatTimeWithPeriod(DateTime(2026, 12, 7, 18, 30), isArabic: true),
        '6:30 المغرب',
      );
      expect(
        TimeUtils.formatTimeWithPeriod(DateTime(2026, 12, 7, 21, 0), isArabic: true),
        '9:00 العشاء',
      );
      expect(
        TimeUtils.formatTimeWithPeriod(DateTime(2026, 12, 8, 0, 30), isArabic: true),
        '12:30 ليلاً',
      );
    });

    test('Formats Arabic weekday labels correctly', () {
      expect(TimeUtils.weekdayLabel(DateTime(2026, 12, 7), isArabic: true), 'يوم الاثنين');
      expect(TimeUtils.weekdayLabel(DateTime(2026, 12, 8), isArabic: true), 'يوم الثلاثاء');
      expect(TimeUtils.weekdayLabel(DateTime(2026, 12, 9), isArabic: true), 'يوم الأربعاء');
    });
  });

  group('Sites Model & Multi-Worker SiteStats Isolation', () {
    test('Site SQLite & Cloud serialization round-trips cleanly', () {
      final now = DateTime(2026, 12, 20, 9, 30);
      final site = Site(
        id: 's1',
        ownerId: 'local_guest',
        name: 'بيت عمي محمد',
        siteNumber: '101',
        photoPath: '/data/site_101.jpg',
        createdAt: now,
        updatedAt: now,
        syncStatus: 1,
      );

      final fromMap = Site.fromMap(site.toMap());
      expect(fromMap.id, 's1');
      expect(fromMap.name, 'بيت عمي محمد');
      expect(fromMap.siteNumber, '101');
      expect(fromMap.photoPath, '/data/site_101.jpg');
      expect(fromMap.isDeleted, isFalse);

      final fromCloud = Site.fromCloudJson(
        site.toCloudJson(),
        existingPhotoPath: '/local/kept.jpg',
      );
      expect(fromCloud.photoPath, '/local/kept.jpg');
      expect(fromCloud.syncStatus, 0);
    });

    test('SiteStats groups multiple workers & shifts strictly within their site', () {
      final now = DateTime(2026, 12, 20);
      final siteA = Site(
        id: 'siteA',
        ownerId: 'local_guest',
        name: 'بيت عمي محمد',
        siteNumber: '101',
        createdAt: now,
        updatedAt: now,
      );
      final w1 = Worker(
        id: 'w1',
        ownerId: 'local_guest',
        name: 'سعيد عوض',
        hourlyRate: 1000,
        createdAt: now,
        updatedAt: now,
      );
      final w2 = Worker(
        id: 'w2',
        ownerId: 'local_guest',
        name: 'خالد صالح',
        hourlyRate: 1200,
        createdAt: now,
        updatedAt: now,
      );

      final logs = [
        // Two shifts for Saeed at siteA
        WorkLog(
          id: 'l1',
          ownerId: 'local_guest',
          workerId: 'w1',
          siteId: 'siteA',
          workDate: '2026-12-07',
          startDateTime: DateTime(2026, 12, 7, 16, 15),
          endDateTime: DateTime(2026, 12, 8, 0, 30),
          startPeriod: 'afternoon',
          endPeriod: 'night',
          durationMinutes: 495,
          createdAt: now,
          updatedAt: now,
        ),
        WorkLog(
          id: 'l2',
          ownerId: 'local_guest',
          workerId: 'w1',
          siteId: 'siteA',
          workDate: '2026-12-08',
          startDateTime: DateTime(2026, 12, 8, 16, 0),
          endDateTime: DateTime(2026, 12, 8, 22, 0),
          startPeriod: 'afternoon',
          endPeriod: 'night',
          durationMinutes: 360,
          createdAt: now,
          updatedAt: now,
        ),
        // One shift for Khalid at siteA (open shift)
        WorkLog(
          id: 'l3',
          ownerId: 'local_guest',
          workerId: 'w2',
          siteId: 'siteA',
          workDate: '2026-12-08',
          startDateTime: DateTime(2026, 12, 8, 16, 0),
          startPeriod: 'afternoon',
          durationMinutes: 0,
          createdAt: now,
          updatedAt: now,
        ),
        // Shift at a different site (must NOT leak into siteA)
        WorkLog(
          id: 'l4',
          ownerId: 'local_guest',
          workerId: 'w1',
          siteId: 'siteB',
          workDate: '2026-12-09',
          startDateTime: DateTime(2026, 12, 9, 8, 0),
          endDateTime: DateTime(2026, 12, 9, 12, 0),
          startPeriod: 'morning',
          endPeriod: 'noon',
          durationMinutes: 240,
          createdAt: now,
          updatedAt: now,
        ),
        // Legacy v1 shift with null siteId (must NOT leak into siteA)
        WorkLog(
          id: 'l5',
          ownerId: 'local_guest',
          workerId: 'w1',
          workDate: '2026-12-06',
          startDateTime: DateTime(2026, 12, 6, 8, 0),
          endDateTime: DateTime(2026, 12, 6, 10, 0),
          startPeriod: 'morning',
          endPeriod: 'morning',
          durationMinutes: 120,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      // Include duplicate log l1 to verify deduplication
      final stats = SiteStats.compute(
        site: siteA,
        workers: [w1, w2],
        allLogs: [...logs, logs.first],
      );

      expect(stats.workersCount, 2);
      expect(stats.totalShiftsCount, 3);
      expect(stats.activeShiftsCount, 1);
      expect(stats.totalWorkDays, 2);
      expect(stats.totalWorkMinutes, 495 + 360);

      final w1Group = stats.workerGroups.firstWhere((g) => g.worker.id == 'w1');
      expect(w1Group.logs.length, 2);
      expect(w1Group.totalWorkMinutes, 855);
      final w2Group = stats.workerGroups.firstWhere((g) => g.worker.id == 'w2');
      expect(w2Group.activeShiftsCount, 1);
      expect(w2Group.totalWorkMinutes, 0);
    });
  });

  group('ReportSummary & WorkerStats — Multi-day & Deduplication', () {
    test('Aggregates 3 sample days + deductions and prevents duplicates', () {
      final now = DateTime(2026, 12, 10);
      final worker = Worker(
        id: 'w1',
        ownerId: 'local_guest',
        name: 'سعيد عوض',
        hourlyRate: 1000,
        createdAt: now,
        updatedAt: now,
      );

      final log1 = WorkLog(
        id: 'l1',
        ownerId: 'local_guest',
        workerId: 'w1',
        workDate: '2026-12-07',
        startDateTime: DateTime(2026, 12, 7, 16, 15),
        endDateTime: DateTime(2026, 12, 8, 0, 30),
        startPeriod: 'afternoon',
        endPeriod: 'night',
        location: 'غرفة الكهرباء',
        durationMinutes: 495,
        createdAt: now,
        updatedAt: now,
      );
      final log2 = WorkLog(
        id: 'l2',
        ownerId: 'local_guest',
        workerId: 'w1',
        workDate: '2026-12-08',
        startDateTime: DateTime(2026, 12, 8, 16, 0),
        endDateTime: DateTime(2026, 12, 8, 23, 30),
        startPeriod: 'afternoon',
        endPeriod: 'night',
        location: 'بيت عمي محمد – تمديد الألواح',
        durationMinutes: 450,
        createdAt: now,
        updatedAt: now,
      );
      final log3 = WorkLog(
        id: 'l3',
        ownerId: 'local_guest',
        workerId: 'w1',
        workDate: '2026-12-09',
        startDateTime: DateTime(2026, 12, 9, 16, 15),
        endDateTime: DateTime(2026, 12, 10, 0, 45),
        startPeriod: 'afternoon',
        endPeriod: 'night',
        location: 'بيت عمي محمد – تمديد الألواح',
        durationMinutes: 510,
        createdAt: now,
        updatedAt: now,
      );
      final openShift = WorkLog(
        id: 'l4',
        ownerId: 'local_guest',
        workerId: 'w1',
        workDate: '2026-12-10',
        startDateTime: DateTime(2026, 12, 10, 16, 0),
        startPeriod: 'afternoon',
        durationMinutes: 0,
        createdAt: now,
        updatedAt: now,
      );

      final ded1 = Deduction(
        id: 'd1',
        ownerId: 'local_guest',
        workerId: 'w1',
        deductionDate: '2026-12-07',
        durationMinutes: 30,
        reason: 'استراحة',
        createdAt: now,
        updatedAt: now,
      );
      final ded2 = Deduction(
        id: 'd2',
        ownerId: 'local_guest',
        workerId: 'w1',
        deductionDate: '2026-12-09',
        durationMinutes: 90,
        reason: 'تأخير',
        createdAt: now,
        updatedAt: now,
      );

      final summary = ReportSummary.build(
        workers: [worker],
        logs: [log1, log1, log2, log3, openShift],
        deductions: [ded1, ded1, ded2],
      );

      expect(summary.totalWorkers, 1);
      expect(summary.totalWorkDays, 4);
      expect(summary.totalWorkMinutes, 495 + 450 + 510);
      expect(summary.totalDeductionMinutes, 120);
      expect(summary.netMinutes, 1335);
      expect(
        TimeUtils.formatDuration(summary.netMinutes, isArabic: true),
        '22 ساعة و15 دقيقة',
      );
      expect(summary.workerSummaries.first.activeShiftsCount, 1);
    });
  });
}
