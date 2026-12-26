import 'deduction.dart';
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
