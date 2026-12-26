import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../core/time_utils.dart';
import '../models/report_summary.dart';
import '../providers/app_provider.dart';
import '../services/export_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_card.dart';
import '../widgets/work_log_card.dart';
import '../widgets/worker_avatar.dart';

enum ReportRangeType { daily, weekly, monthly, yearly, custom }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  ReportRangeType _rangeType = ReportRangeType.monthly;
  String? _selectedWorkerId; // null = all workers
  late DateTime _customFrom;
  late DateTime _customTo;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _customFrom = DateTime(now.year, now.month, 1);
    _customTo = DateTime(now.year, now.month, now.day);
  }

  (DateTime, DateTime) _resolvedRange() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (_rangeType) {
      case ReportRangeType.daily:
        return (today, today);
      case ReportRangeType.weekly:
        return (today.subtract(const Duration(days: 6)), today);
      case ReportRangeType.monthly:
        return (DateTime(now.year, now.month, 1), today);
      case ReportRangeType.yearly:
        return (DateTime(now.year, 1, 1), today);
      case ReportRangeType.custom:
        return (_customFrom, _customTo);
    }
  }

  Future<void> _pickCustomDate({required bool isFrom}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _customFrom : _customTo,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _customFrom = picked;
        if (_customTo.isBefore(_customFrom)) _customTo = _customFrom;
      } else {
        _customTo = picked;
        if (_customFrom.isAfter(_customTo)) _customFrom = _customTo;
      }
    });
  }

  Future<void> _runExport(
    ReportSummary summary,
    String title,
    String rangeLabel,
    String action,
  ) async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    setState(() => _exporting = true);
    try {
      if (action == 'pdf') {
        await ExportService.instance.savePdfAndShare(
          summary: summary,
          title: title,
          dateRangeLabel: rangeLabel,
          isArabic: provider.isAr,
          dateFormat: provider.settings.dateFormat,
          currencyCode: provider.settings.currencyCode,
          fallbackHourlyRate: provider.settings.defaultHourlyRate,
          shareNow: true,
        );
      } else if (action == 'print') {
        await ExportService.instance.printPdf(
          summary: summary,
          title: title,
          dateRangeLabel: rangeLabel,
          isArabic: provider.isAr,
          dateFormat: provider.settings.dateFormat,
          currencyCode: provider.settings.currencyCode,
          fallbackHourlyRate: provider.settings.defaultHourlyRate,
        );
      } else if (action == 'excel') {
        await ExportService.instance.exportExcelAndShare(
          summary: summary,
          title: title,
          dateRangeLabel: rangeLabel,
          isArabic: provider.isAr,
          dateFormat: provider.settings.dateFormat,
          currencyCode: provider.settings.currencyCode,
          fallbackHourlyRate: provider.settings.defaultHourlyRate,
          shareNow: true,
        );
      }
      if (mounted && action != 'print') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(s.exportSuccess)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: MeqatColors.danger,
            content: Text(e.toString()),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final isAr = provider.isAr;
    final theme = Theme.of(context);
    final dateFmt = provider.settings.dateFormat;

    // Pick up navigation shortcut from WorkerProfileScreen
    if (provider.preselectedReportWorkerId != null) {
      _selectedWorkerId = provider.preselectedReportWorkerId;
      provider.clearPreselectedReportWorker();
    }

    // Ensure deleted worker resets cleanly to All Workers
    if (_selectedWorkerId != null && provider.workerById(_selectedWorkerId!) == null) {
      _selectedWorkerId = null;
    }

    final (from, to) = _resolvedRange();
    final rangeLabel =
        '${TimeUtils.formatDate(from, pattern: dateFmt)}  —  ${TimeUtils.formatDate(to, pattern: dateFmt)}';
    final selectedWorker =
        _selectedWorkerId != null ? provider.workerById(_selectedWorkerId!) : null;
    final reportTitle = selectedWorker != null
        ? '${s.workerReports}: ${selectedWorker.name}'
        : '${s.reportsTitle} (${s.allWorkersReport})';

    final summary = provider.buildReport(
      from: from,
      to: to,
      workerId: _selectedWorkerId,
    );
    final currency = AppConstants.currencyByCode(provider.settings.currencyCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(s.reportsTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          // Range chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _rangeChip(ReportRangeType.daily, s.daily),
                _rangeChip(ReportRangeType.weekly, s.weekly),
                _rangeChip(ReportRangeType.monthly, s.monthly),
                _rangeChip(ReportRangeType.yearly, s.yearly),
                _rangeChip(ReportRangeType.custom, s.customRange),
              ],
            ),
          ),

          if (_rangeType == ReportRangeType.custom) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickCustomDate(isFrom: true),
                    icon: const Icon(Icons.date_range_rounded, size: 18),
                    label: Text(
                      '${s.fromDate}: ${TimeUtils.formatDate(_customFrom, pattern: dateFmt)}',
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickCustomDate(isFrom: false),
                    icon: const Icon(Icons.date_range_rounded, size: 18),
                    label: Text(
                      '${s.toDate}: ${TimeUtils.formatDate(_customTo, pattern: dateFmt)}',
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 12),

          // Worker filter dropdown
          DropdownButtonFormField<String?>(
            initialValue: _selectedWorkerId,
            decoration: InputDecoration(
              labelText: s.selectWorker,
              prefixIcon: const Icon(Icons.person_search_rounded),
            ),
            items: [
              DropdownMenuItem<String?>(
                value: null,
                child: Text(s.allWorkersReport),
              ),
              ...provider.workers.map(
                (w) => DropdownMenuItem<String?>(
                  value: w.id,
                  child: Text(w.name),
                ),
              ),
            ],
            onChanged: (val) => setState(() => _selectedWorkerId = val),
          ),
          const SizedBox(height: 10),

          Text(
            rangeLabel,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          // Export Action Bar: PDF, Excel, Print
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _exporting
                      ? null
                      : () => _runExport(summary, reportTitle, rangeLabel, 'pdf'),
                  icon: const Icon(Icons.picture_as_pdf_rounded, size: 18),
                  label: Text(s.exportPdf, style: const TextStyle(fontSize: 12.5)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: MeqatColors.success,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _exporting
                      ? null
                      : () => _runExport(summary, reportTitle, rangeLabel, 'excel'),
                  icon: const Icon(Icons.table_view_rounded, size: 18),
                  label: Text(s.exportExcel, style: const TextStyle(fontSize: 12.5)),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: s.printReport,
                onPressed: _exporting
                    ? null
                    : () => _runExport(summary, reportTitle, rangeLabel, 'print'),
                icon: const Icon(Icons.print_rounded),
              ),
            ],
          ),

          if (_exporting)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: LinearProgressIndicator(),
            ),

          const SizedBox(height: 16),

          // Report KPI Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.5,
            children: [
              StatCard(
                label: s.workDays,
                value: '${summary.totalWorkDays}',
                subtitle: '${summary.totalWorkers} ${isAr ? "عامل" : "workers"}',
                icon: Icons.calendar_today_rounded,
                color: MeqatColors.info,
              ),
              StatCard(
                label: s.totalHours,
                value: TimeUtils.formatDuration(summary.totalWorkMinutes,
                    isArabic: isAr, compact: true),
                subtitle: '${summary.totalWorkMinutes} ${isAr ? "دقيقة" : "min"}',
                icon: Icons.schedule_rounded,
                color: MeqatColors.primary,
              ),
              StatCard(
                label: s.totalDeductions,
                value: TimeUtils.formatDuration(summary.totalDeductionMinutes,
                    isArabic: isAr, compact: true),
                subtitle: '${summary.deductions.length} ${isAr ? "خصم" : "items"}',
                icon: Icons.remove_circle_outline_rounded,
                color: MeqatColors.danger,
              ),
              StatCard(
                label: s.netHours,
                value: TimeUtils.formatDuration(summary.netMinutes,
                    isArabic: isAr, compact: true),
                subtitle: TimeUtils.formatDuration(summary.netMinutes, isArabic: isAr),
                icon: Icons.verified_outlined,
                color: MeqatColors.success,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Per-Worker Summary Section
          Text(
            s.workerSummary,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          if (summary.workerSummaries.isEmpty)
            Card(
              child: EmptyState(
                icon: Icons.assessment_outlined,
                title: s.tr('لا توجد بيانات ضمن هذه الفترة', 'No data in this range'),
              ),
            )
          else
            ...summary.workerSummaries.map((ws) {
              final pay = ws.estimatedEarnings(provider.settings.defaultHourlyRate);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            WorkerAvatar(
                              name: ws.worker.name,
                              photoPath: ws.worker.photoPath,
                              radius: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ws.worker.name,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    '${s.workDays}: ${ws.workDays}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (pay > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 9, vertical: 4),
                                decoration: BoxDecoration(
                                  color: MeqatColors.accent.withValues(alpha: 0.16),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  '${pay.toStringAsFixed(0)} ${currency.symbol(isAr)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF9C6908),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Divider(),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _pair(s.tr('الإجمالي', 'Gross'),
                                TimeUtils.formatDuration(ws.totalWorkMinutes, isArabic: isAr, compact: true),
                                theme.colorScheme.primary),
                            _pair(s.tr('الخصم', 'Ded.'),
                                TimeUtils.formatDuration(ws.totalDeductionMinutes, isArabic: isAr, compact: true),
                                MeqatColors.danger),
                            _pair(s.tr('الصافي', 'Net'),
                                TimeUtils.formatDuration(ws.netMinutes, isArabic: isAr, compact: true),
                                MeqatColors.success),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

          // Detailed Logs in Range
          if (summary.logs.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              '${s.detailedRecords} (${summary.logs.length})',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ...summary.logs.map((log) {
              final w = provider.workerById(log.workerId);
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: WorkLogCard(
                  log: log,
                  workerName: w?.name,
                  isArabic: isAr,
                  dateFormat: dateFmt,
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  Widget _pair(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(value,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
      ],
    );
  }

  Widget _rangeChip(ReportRangeType type, String label) {
    final selected = _rangeType == type;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _rangeType = type),
        selectedColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.16),
        labelStyle: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? Theme.of(context).colorScheme.primary : null,
        ),
      ),
    );
  }
}
