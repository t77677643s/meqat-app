import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../core/time_utils.dart';
import '../models/deduction.dart';
import '../models/work_log.dart';
import '../providers/app_provider.dart';
import '../widgets/deduction_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/stat_card.dart';
import '../widgets/work_log_card.dart';
import '../widgets/worker_avatar.dart';
import 'deduction_sheet.dart';
import 'work_entry_screen.dart';

class WorkerProfileScreen extends StatelessWidget {
  final String workerId;
  const WorkerProfileScreen({super.key, required this.workerId});

  Future<void> _confirmDeleteLog(BuildContext context, WorkLog log) async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.delete),
        content: Text(s.deleteWorkConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: MeqatColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (ok == true) await provider.deleteWorkLog(log.id);
  }

  Future<void> _confirmDeleteDeduction(BuildContext context, Deduction ded) async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.delete),
        content: Text(s.deleteDeductionConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(s.cancel)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: MeqatColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (ok == true) await provider.deleteDeduction(ded.id);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final isAr = provider.isAr;
    final theme = Theme.of(context);
    final worker = provider.workerById(workerId);

    if (worker == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(s.tr('العامل غير موجود', 'Worker not found'))),
      );
    }

    final stats = provider.statsForWorker(worker);
    final currency = AppConstants.currencyByCode(provider.settings.currencyCode);
    final estPay = stats.estimatedEarnings(provider.settings.defaultHourlyRate);
    final openShift = stats.logs.where((l) => l.isActiveShift).toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(worker.name),
          actions: [
            IconButton(
              tooltip: s.workerReports,
              onPressed: () {
                provider.setTab(2, reportWorkerId: worker.id);
                Navigator.of(context).popUntil((r) => r.isFirst);
              },
              icon: const Icon(Icons.bar_chart_rounded),
            ),
          ],
        ),
        body: NestedScrollView(
          headerSliverBuilder: (context, innerScrolled) => [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Profile Header Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            WorkerAvatar(
                              name: worker.name,
                              photoPath: worker.photoPath,
                              radius: 34,
                              showActiveDot: stats.activeShiftsCount > 0,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    worker.name,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (worker.role != null && worker.role!.isNotEmpty)
                                    Text(
                                      worker.role!,
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: theme.colorScheme.onSurface
                                            .withValues(alpha: 0.7),
                                      ),
                                    ),
                                  if (worker.phone != null && worker.phone!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.phone_outlined, size: 14),
                                          const SizedBox(width: 4),
                                          Text(
                                            worker.phone!,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (estPay > 0)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        '${s.estimatedEarnings}: ${estPay.toStringAsFixed(0)} ${currency.symbol(isAr)}',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.primary,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Active shift warning banner
                    if (openShift.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: BoxDecoration(
                          color: MeqatColors.accent.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: MeqatColors.accent.withValues(alpha: 0.6),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.timelapse_rounded, color: MeqatColors.accent),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${s.activeShiftBanner}\n${TimeUtils.formatTimeWithPeriod(openShift.first.startDateTime, periodKey: openShift.first.startPeriod, isArabic: isAr)}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            FilledButton(
                              style: FilledButton.styleFrom(
                                backgroundColor: MeqatColors.accent,
                                foregroundColor: const Color(0xFF1F1602),
                                minimumSize: const Size(0, 36),
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                              ),
                              onPressed: () => provider.clockOutNow(openShift.first),
                              child: Text(s.tr('خروج الآن', 'Clock Out'),
                                  style: const TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),

                    // Stats Grid
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 1.52,
                      children: [
                        StatCard(
                          label: s.workDays,
                          value: '${stats.workDays}',
                          subtitle: isAr ? 'أيام عمل مسجلة' : 'Recorded days',
                          icon: Icons.calendar_month_rounded,
                          color: MeqatColors.info,
                        ),
                        StatCard(
                          label: s.totalHours,
                          value: TimeUtils.formatDuration(
                            stats.totalWorkMinutes,
                            isArabic: isAr,
                            compact: true,
                          ),
                          subtitle: '${stats.totalWorkMinutes} ${isAr ? "دقيقة" : "min"}',
                          icon: Icons.schedule_rounded,
                          color: MeqatColors.primary,
                        ),
                        StatCard(
                          label: s.totalDeductions,
                          value: TimeUtils.formatDuration(
                            stats.totalDeductionMinutes,
                            isArabic: isAr,
                            compact: true,
                          ),
                          subtitle: '${stats.deductions.length} ${isAr ? "خصم" : "items"}',
                          icon: Icons.remove_circle_outline_rounded,
                          color: MeqatColors.danger,
                        ),
                        StatCard(
                          label: s.netHours,
                          value: TimeUtils.formatDuration(
                            stats.netMinutes,
                            isArabic: isAr,
                            compact: true,
                          ),
                          subtitle: TimeUtils.formatDuration(
                            stats.netMinutes,
                            isArabic: isAr,
                          ),
                          icon: Icons.verified_outlined,
                          color: MeqatColors.success,
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // Action Buttons: Add Work & Add Deduction
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: FilledButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => WorkEntryScreen(workerId: worker.id),
                              ),
                            ),
                            icon: const Icon(Icons.add_alarm_rounded),
                            label: Text(s.addWork),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: MeqatColors.danger,
                              side: const BorderSide(color: MeqatColors.danger),
                            ),
                            onPressed: () => showDeductionSheet(
                              context,
                              workerId: worker.id,
                            ),
                            icon: const Icon(Icons.remove_circle_outline_rounded, size: 19),
                            label: Text(s.addDeduction,
                                overflow: TextOverflow.ellipsis),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabHeaderDelegate(
                TabBar(
                  labelColor: theme.colorScheme.primary,
                  indicatorColor: theme.colorScheme.primary,
                  tabs: [
                    Tab(text: '${s.workLogsTab} (${stats.logs.length})'),
                    Tab(text: '${s.deductionsTab} (${stats.deductions.length})'),
                  ],
                ),
                theme.scaffoldBackgroundColor,
              ),
            ),
          ],
          body: TabBarView(
            children: [
              // Work logs tab
              stats.logs.isEmpty
                  ? EmptyState(
                      icon: Icons.work_history_outlined,
                      title: s.noLogsYet,
                      actionLabel: s.addWork,
                      onAction: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => WorkEntryScreen(workerId: worker.id),
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                      itemCount: stats.logs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final log = stats.logs[i];
                        return WorkLogCard(
                          log: log,
                          isArabic: isAr,
                          dateFormat: provider.settings.dateFormat,
                          onClockOutNow: log.isActiveShift
                              ? () => provider.clockOutNow(log)
                              : null,
                          onEdit: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => WorkEntryScreen(
                                workerId: worker.id,
                                existingLog: log,
                              ),
                            ),
                          ),
                          onDelete: () => _confirmDeleteLog(context, log),
                        );
                      },
                    ),

              // Deductions tab
              stats.deductions.isEmpty
                  ? EmptyState(
                      icon: Icons.check_circle_outline_rounded,
                      title: s.noDeductionsYet,
                      actionLabel: s.addDeduction,
                      onAction: () => showDeductionSheet(
                        context,
                        workerId: worker.id,
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                      itemCount: stats.deductions.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, i) {
                        final d = stats.deductions[i];
                        return DeductionCard(
                          deduction: d,
                          isArabic: isAr,
                          dateFormat: provider.settings.dateFormat,
                          onEdit: () => showDeductionSheet(
                            context,
                            workerId: worker.id,
                            existing: d,
                          ),
                          onDelete: () => _confirmDeleteDeduction(context, d),
                        );
                      },
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabHeaderDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  final Color backgroundColor;

  _TabHeaderDelegate(this.tabBar, this.backgroundColor);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: backgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabHeaderDelegate oldDelegate) =>
      oldDelegate.tabBar != tabBar ||
      oldDelegate.backgroundColor != backgroundColor;
}
