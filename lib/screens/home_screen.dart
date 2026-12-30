import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../core/time_utils.dart';
import '../models/work_log.dart';
import '../providers/app_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/meqat_logo.dart';
import '../widgets/stat_card.dart';
import '../widgets/work_log_card.dart';
import '../widgets/worker_avatar.dart';
import 'work_entry_screen.dart';
import 'worker_profile_screen.dart';

enum DashboardPeriod { daily, weekly, monthly, yearly, all }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DashboardPeriod _period = DashboardPeriod.monthly;
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  (DateTime?, DateTime?) _dateRange(DashboardPeriod p) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (p) {
      case DashboardPeriod.daily:
        return (today, today);
      case DashboardPeriod.weekly:
        return (today.subtract(const Duration(days: 6)), today);
      case DashboardPeriod.monthly:
        return (DateTime(now.year, now.month, 1), today);
      case DashboardPeriod.yearly:
        return (DateTime(now.year, 1, 1), today);
      case DashboardPeriod.all:
        return (null, null);
    }
  }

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

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final isAr = provider.isAr;
    final theme = Theme.of(context);

    final (from, to) = _dateRange(_period);
    final summary = provider.buildReport(from: from, to: to);
    final activeShifts = provider.activeShifts;

    final query = _searchQuery.trim().toLowerCase();
    final matchingWorkers = query.isEmpty
        ? const []
        : provider.workers
            .where((w) => w.name.toLowerCase().contains(query))
            .toList();

    final recentLogs = summary.logs.take(8).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: GlassAppBar(
        title: MeqatLogo(
          size: 36,
          borderRadius: 11,
          showText: true,
          isArabic: isAr,
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 14),
            child: GlassPill(
              color: provider.isSignedInWithGoogle
                  ? (provider.isOnline ? MeqatColors.success : MeqatColors.accent)
                  : theme.colorScheme.primary,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    provider.isSignedInWithGoogle
                        ? (provider.isOnline
                            ? Icons.cloud_done_rounded
                            : Icons.cloud_off_rounded)
                        : Icons.smartphone_rounded,
                    size: 14,
                    color: provider.isSignedInWithGoogle
                        ? (provider.isOnline ? MeqatColors.success : MeqatColors.accent)
                        : theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    provider.isSignedInWithGoogle
                        ? (provider.isOnline ? s.cloudAccount : s.tr('غير متصل', 'Offline'))
                        : s.guestMode,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await provider.reloadAll();
          if (provider.isSignedInWithGoogle) {
            await provider.syncNow();
          }
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 108),
          children: [
            // Search worker glass input
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: s.searchWorkerHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      ),
              ),
            ),
            if (query.isNotEmpty) ...[
              const SizedBox(height: 10),
              if (matchingWorkers.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    s.tr('لا توجد نتائج مطابقة', 'No matching workers'),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                )
              else
                ...matchingWorkers.map((w) {
                  final stats = provider.statsForWorker(w);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: GlassCard(
                      borderRadius: 18,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => WorkerProfileScreen(workerId: w.id),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          WorkerAvatar(
                            name: w.name,
                            photoPath: w.photoPath,
                            showActiveDot: stats.activeShiftsCount > 0,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(w.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                Text(
                                  '${s.netHours}: ${TimeUtils.formatDuration(stats.netMinutes, isArabic: isAr, compact: true)}',
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  );
                }),
              const SizedBox(height: 6),
            ],

            const SizedBox(height: 14),

            // Period selector chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _periodChip(DashboardPeriod.daily, s.daily),
                  _periodChip(DashboardPeriod.weekly, s.weekly),
                  _periodChip(DashboardPeriod.monthly, s.monthly),
                  _periodChip(DashboardPeriod.yearly, s.yearly),
                  _periodChip(DashboardPeriod.all, s.allTime),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Net Hours Liquid-Glass Hero Banner
            GlassHeroCard(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.netHours,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          TimeUtils.formatDuration(summary.netMinutes, isArabic: isAr),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 4,
                          children: [
                            Text(
                              '${s.totalMinutes}: ${summary.totalWorkMinutes} ${isAr ? "د" : "m"}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.82),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              '${s.totalSites}: ${provider.sites.length}',
                              style: const TextStyle(
                                color: MeqatColors.accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${s.workDays}: ${summary.totalWorkDays}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Icon(
                      Icons.av_timer_rounded,
                      color: MeqatColors.accent,
                      size: 32,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // KPI Grid (Workers, Gross Hours, Deductions, Net Minutes)
            GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.48,
              children: [
                StatCard(
                  label: s.totalWorkers,
                  value: '${summary.totalWorkers}',
                  subtitle: activeShifts.isNotEmpty
                      ? '${activeShifts.length} ${s.activeNow}'
                      : '${provider.sites.length} ${s.sitesTab}',
                  icon: Icons.groups_rounded,
                  color: MeqatColors.primary,
                  onTap: () => provider.setTab(1),
                ),
                StatCard(
                  label: s.totalHours,
                  value: TimeUtils.formatDuration(
                    summary.totalWorkMinutes,
                    isArabic: isAr,
                    compact: true,
                  ),
                  subtitle: '${summary.totalHoursPart} ${isAr ? "ساعة" : "hrs"} • ${summary.totalMinutesRemainder} ${isAr ? "د" : "min"}',
                  icon: Icons.schedule_rounded,
                  color: MeqatColors.info,
                ),
                StatCard(
                  label: s.totalDeductions,
                  value: TimeUtils.formatDuration(
                    summary.totalDeductionMinutes,
                    isArabic: isAr,
                    compact: true,
                  ),
                  subtitle: '${summary.deductions.length} ${isAr ? "خصم" : "entries"}',
                  icon: Icons.remove_circle_outline_rounded,
                  color: MeqatColors.danger,
                ),
                StatCard(
                  label: s.totalMinutes,
                  value: '${summary.netMinutes < 0 ? 0 : summary.netMinutes}',
                  subtitle: isAr ? 'صافي الدقائق' : 'Net minutes',
                  icon: Icons.timer_outlined,
                  color: MeqatColors.accent,
                ),
              ],
            ),

            // Active shifts section
            if (activeShifts.isNotEmpty) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      color: MeqatColors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${s.activeNow} (${activeShifts.length})',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...activeShifts.map((log) {
                final w = provider.workerById(log.workerId);
                final site = provider.siteById(log.siteId);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: WorkLogCard(
                    log: log,
                    workerName: w?.name,
                    siteLabel: site?.name,
                    isArabic: isAr,
                    dateFormat: provider.settings.dateFormat,
                    onClockOutNow: () => provider.clockOutNow(log),
                    onEdit: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => WorkEntryScreen(
                          workerId: log.workerId,
                          siteId: log.siteId,
                          existingLog: log,
                        ),
                      ),
                    ),
                    onDelete: () => _confirmDeleteLog(context, log),
                  ),
                );
              }),
            ],

            // Recent work logs
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  s.latestLogs,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                if (summary.logs.isNotEmpty)
                  TextButton(
                    onPressed: () => provider.setTab(2),
                    child: Text(s.navReports),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            if (recentLogs.isEmpty)
              GlassCard(
                child: EmptyState(
                  icon: Icons.event_note_outlined,
                  title: provider.sites.isEmpty ? s.noSitesYet : s.noLogsYet,
                  subtitle: provider.sites.isEmpty
                      ? s.tr(
                          'انتقل إلى قسم السجل لإضافة موقع عمل وتسجيل العمال وفتراتهم.',
                          'Open Records to add a site, assign workers, and record shifts.',
                        )
                      : s.tr(
                          'افتح أي موقع في قسم السجل لإضافة عامل وفترة عمل.',
                          'Open any site in Records to add a worker and work period.',
                        ),
                  actionLabel: s.navRecords,
                  onAction: () => provider.setTab(1),
                ),
              )
            else
              ...recentLogs.map((log) {
                final w = provider.workerById(log.workerId);
                final site = provider.siteById(log.siteId);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: WorkLogCard(
                    log: log,
                    workerName: w?.name,
                    siteLabel: site?.name,
                    isArabic: isAr,
                    dateFormat: provider.settings.dateFormat,
                    onClockOutNow:
                        log.isActiveShift ? () => provider.clockOutNow(log) : null,
                    onEdit: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => WorkEntryScreen(
                          workerId: log.workerId,
                          siteId: log.siteId,
                          existingLog: log,
                        ),
                      ),
                    ),
                    onDelete: () => _confirmDeleteLog(context, log),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _periodChip(DashboardPeriod period, String label) {
    final selected = _period == period;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _period = period),
        selectedColor: theme.colorScheme.primary.withValues(alpha: 0.20),
        labelStyle: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? theme.colorScheme.primary : null,
        ),
      ),
    );
  }
}
