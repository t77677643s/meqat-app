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
import '../widgets/glass_widgets.dart';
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
    final ok = await showGlassDialog<bool>(
      context: context,
      title: Text(s.delete),
      content: Text(s.deleteWorkConfirm),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: MeqatColors.danger),
          onPressed: () => Navigator.pop(context, true),
          child: Text(s.delete),
        ),
      ],
    );
    if (ok == true) await provider.deleteWorkLog(log.id);
  }

  Future<void> _confirmDeleteDeduction(BuildContext context, Deduction ded) async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    final ok = await showGlassDialog<bool>(
      context: context,
      title: Text(s.delete),
      content: Text(s.deleteDeductionConfirm),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: MeqatColors.danger),
          onPressed: () => Navigator.pop(context, true),
          child: Text(s.delete),
        ),
      ],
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
      return GlassScaffoldBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const GlassAppBar(title: SizedBox.shrink()),
          body: Center(child: Text(s.tr('العامل غير موجود', 'Worker not found'))),
        ),
      );
    }

    final stats = provider.statsForWorker(worker);
    final currency = AppConstants.currencyByCode(provider.settings.currencyCode);
    final estPay = stats.estimatedEarnings(provider.settings.defaultHourlyRate);
    final openShift = stats.logs.where((l) => l.isActiveShift).toList();

    return DefaultTabController(
      length: 2,
      child: GlassScaffoldBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: GlassAppBar(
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
                      // Profile Glass Hero Header
                      GlassHeroCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            WorkerAvatar(
                              name: worker.name,
                              photoPath: worker.photoPath,
                              radius: 32,
                              showActiveDot: stats.activeShiftsCount > 0,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    worker.name,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (worker.role != null && worker.role!.isNotEmpty)
                                    Text(
                                      worker.role!,
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.85),
                                        fontSize: 13,
                                      ),
                                    ),
                                  if (worker.phone != null && worker.phone!.isNotEmpty)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 2),
                                      child: Row(
                                        children: [
                                          Icon(Icons.phone_outlined,
                                              size: 14,
                                              color: Colors.white.withValues(alpha: 0.8)),
                                          const SizedBox(width: 4),
                                          Text(
                                            worker.phone!,
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.white.withValues(alpha: 0.85),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  if (estPay > 0)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        '${s.estimatedEarnings}: ${estPay.toStringAsFixed(0)} ${currency.symbol(isAr)}',
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: MeqatColors.accent,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      if (openShift.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        GlassCard(
                          borderRadius: 16,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          tintColor: MeqatColors.accent.withValues(alpha: 0.16),
                          borderColor: MeqatColors.accent.withValues(alpha: 0.6),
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
                delegate: _GlassTabHeaderDelegate(
                  TabBar(
                    labelColor: theme.colorScheme.primary,
                    indicatorColor: theme.colorScheme.primary,
                    dividerColor: Colors.transparent,
                    tabs: [
                      Tab(text: '${s.workLogsTab} (${stats.logs.length})'),
                      Tab(text: '${s.deductionsTab} (${stats.deductions.length})'),
                    ],
                  ),
                ),
              ),
            ],
            body: TabBarView(
              children: [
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
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                        itemCount: stats.logs.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (_, i) {
                          final log = stats.logs[i];
                          final site = provider.siteById(log.siteId);
                          return WorkLogCard(
                            log: log,
                            siteLabel: site?.name,
                            isArabic: isAr,
                            dateFormat: provider.settings.dateFormat,
                            onClockOutNow: log.isActiveShift
                                ? () => provider.clockOutNow(log)
                                : null,
                            onEdit: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => WorkEntryScreen(
                                  workerId: worker.id,
                                  siteId: log.siteId,
                                  existingLog: log,
                                ),
                              ),
                            ),
                            onDelete: () => _confirmDeleteLog(context, log),
                          );
                        },
                      ),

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
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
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
      ),
    );
  }
}

class _GlassTabHeaderDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _GlassTabHeaderDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height + 8;

  @override
  double get maxExtent => tabBar.preferredSize.height + 8;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: GlassCard(
        borderRadius: 16,
        padding: EdgeInsets.zero,
        child: tabBar,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _GlassTabHeaderDelegate oldDelegate) =>
      oldDelegate.tabBar != tabBar;
}
