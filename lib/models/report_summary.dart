import 'deduction.dart';
import 'site.dart';
import 'work_log.dart';
import 'worker.dart';

class WorkerStats {
  final Worker worker;
  final int workDays;
  final int totalWorkMinutes;
  final int totalDeductionMinutes;
  final int activeShiftsCount;
  final List<WorkLog> logs;
  final List<Deduction> deductions;

  const WorkerStats({
    required this.worker,
    required this.workDays,
    required this.totalWorkMinutes,
    required this.totalDeductionMinutes,
    required this.activeShiftsCount,
    required this.logs,
    required this.deductions,
  });

  int get netMinutes => totalWorkMinutes - totalDeductionMinutes;
  int get totalHoursPart => totalWorkMinutes ~/ 60;
  int get totalMinutesPart => totalWorkMinutes % 60;
  int get netHoursPart => netMinutes.abs() ~/ 60;
  int get netMinutesPart => netMinutes.abs() % 60;

  double estimatedEarnings(double fallbackHourlyRate) {
    final rate = worker.hourlyRate > 0 ? worker.hourlyRate : fallbackHourlyRate;
    if (rate <= 0 || netMinutes <= 0) return 0;
    return (netMinutes / 60.0) * rate;
  }

  static WorkerStats compute({
    required Worker worker,
    required List<WorkLog> logs,
    required List<Deduction> deductions,
  }) {
    final uniqueDays = <String>{};
    int gross = 0;
    int activeCount = 0;
    final seenLogIds = <String>{};

    for (final log in logs) {
      if (log.isDeleted || !seenLogIds.add(log.id)) continue;
      uniqueDays.add(log.workDate);
      if (log.isActiveShift) {
        activeCount++;
      } else {
        gross += log.durationMinutes;
      }
    }

    int deducted = 0;
    final seenDedIds = <String>{};
    for (final d in deductions) {
      if (d.isDeleted || !seenDedIds.add(d.id)) continue;
      deducted += d.durationMinutes;
    }

    return WorkerStats(
      worker: worker,
      workDays: uniqueDays.length,
      totalWorkMinutes: gross,
      totalDeductionMinutes: deducted,
      activeShiftsCount: activeCount,
      logs: logs,
      deductions: deductions,
    );
  }
}

class ReportSummary {
  final int totalWorkers;
  final int totalWorkDays;
  final int totalWorkMinutes;
  final int totalDeductionMinutes;
  final List<WorkerStats> workerSummaries;
  final List<WorkLog> logs;
  final List<Deduction> deductions;

  const ReportSummary({
    required this.totalWorkers,
    required this.totalWorkDays,
    required this.totalWorkMinutes,
    required this.totalDeductionMinutes,
    required this.workerSummaries,
    required this.logs,
    required this.deductions,
  });

  int get netMinutes => totalWorkMinutes - totalDeductionMinutes;
  int get totalHoursPart => totalWorkMinutes ~/ 60;
  int get totalMinutesRemainder => totalWorkMinutes % 60;
  int get netHoursPart => netMinutes.abs() ~/ 60;
  int get netMinutesRemainder => netMinutes.abs() % 60;

  static ReportSummary build({
    required List<Worker> workers,
    required List<WorkLog> logs,
    required List<Deduction> deductions,
  }) {
    final logsByWorker = <String, List<WorkLog>>{};
    final dedsByWorker = <String, List<Deduction>>{};
    final allDays = <String>{};
    int gross = 0;
    int deducted = 0;
    final seenLogIds = <String>{};
    final seenDedIds = <String>{};

    for (final l in logs) {
      if (l.isDeleted || !seenLogIds.add(l.id)) continue;
      logsByWorker.putIfAbsent(l.workerId, () => []).add(l);
      allDays.add('${l.workerId}_${l.workDate}');
      if (!l.isActiveShift) gross += l.durationMinutes;
    }

    for (final d in deductions) {
      if (d.isDeleted || !seenDedIds.add(d.id)) continue;
      dedsByWorker.putIfAbsent(d.workerId, () => []).add(d);
      deducted += d.durationMinutes;
    }

    final summaries = workers
        .where((w) => !w.isDeleted)
        .map(
          (w) => WorkerStats.compute(
            worker: w,
            logs: logsByWorker[w.id] ?? const [],
            deductions: dedsByWorker[w.id] ?? const [],
          ),
        )
        .toList();

    return ReportSummary(
      totalWorkers: workers.where((w) => !w.isDeleted).length,
      totalWorkDays: allDays.length,
      totalWorkMinutes: gross,
      totalDeductionMinutes: deducted,
      workerSummaries: summaries,
      logs: logs.where((l) => !l.isDeleted).toList(),
      deductions: deductions.where((d) => !d.isDeleted).toList(),
    );
  }
}

class SiteWorkerGroup {
  final Worker worker;
  final List<WorkLog> logs;
  final int totalWorkMinutes;
  final int activeShiftsCount;
  final int workDays;

  const SiteWorkerGroup({
    required this.worker,
    required this.logs,
    required this.totalWorkMinutes,
    required this.activeShiftsCount,
    required this.workDays,
  });

  double estimatedEarnings(double fallbackHourlyRate) {
    final rate = worker.hourlyRate > 0 ? worker.hourlyRate : fallbackHourlyRate;
    if (rate <= 0 || totalWorkMinutes <= 0) return 0;
    return (totalWorkMinutes / 60.0) * rate;
  }
}

class SiteStats {
  final Site site;
  final int workersCount;
  final int totalWorkDays;
  final int totalWorkMinutes;
  final int totalShiftsCount;
  final int activeShiftsCount;
  final List<SiteWorkerGroup> workerGroups;

  const SiteStats({
    required this.site,
    required this.workersCount,
    required this.totalWorkDays,
    required this.totalWorkMinutes,
    required this.totalShiftsCount,
    required this.activeShiftsCount,
    required this.workerGroups,
  });

  static SiteStats compute({
    required Site site,
    required List<Worker> workers,
    required List<WorkLog> allLogs,
  }) {
    final workerById = <String, Worker>{
      for (final w in workers)
        if (!w.isDeleted) w.id: w,
    };

    final grouped = <String, List<WorkLog>>{};
    final siteDays = <String>{};
    final seenLogIds = <String>{};
    int totalMinutes = 0;
    int totalShifts = 0;
    int activeShifts = 0;

    for (final log in allLogs) {
      if (log.isDeleted || log.siteId != site.id) continue;
      if (!seenLogIds.add(log.id)) continue;
      if (!workerById.containsKey(log.workerId)) continue;

      grouped.putIfAbsent(log.workerId, () => []).add(log);
      siteDays.add(log.workDate);
      totalShifts++;
      if (log.isActiveShift) {
        activeShifts++;
      } else {
        totalMinutes += log.durationMinutes;
      }
    }

    final workerGroups = grouped.entries.map((entry) {
      final wLogs = entry.value;
      final wDays = <String>{};
      int wMin = 0;
      int wActive = 0;
      for (final l in wLogs) {
        wDays.add(l.workDate);
        if (l.isActiveShift) {
          wActive++;
        } else {
          wMin += l.durationMinutes;
        }
      }
      return SiteWorkerGroup(
        worker: workerById[entry.key]!,
        logs: wLogs,
        totalWorkMinutes: wMin,
        activeShiftsCount: wActive,
        workDays: wDays.length,
      );
    }).toList();

    return SiteStats(
      site: site,
      workersCount: workerGroups.length,
      totalWorkDays: siteDays.length,
      totalWorkMinutes: totalMinutes,
      totalShiftsCount: totalShifts,
      activeShiftsCount: activeShifts,
      workerGroups: workerGroups,
    );
  }
}
