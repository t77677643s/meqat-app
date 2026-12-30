import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../core/time_utils.dart';
import '../models/site.dart';
import '../models/work_log.dart';
import '../models/worker.dart';
import '../providers/app_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/stat_card.dart';
import '../widgets/work_log_card.dart';
import '../widgets/worker_avatar.dart';
import 'site_form_sheet.dart';
import 'work_entry_screen.dart';
import 'worker_profile_screen.dart';
import 'workers_screen.dart';

/// Independent Site detail screen following the exact hierarchy:
/// السجل -> الموقع -> إضافة عامل -> اختيار العامل -> إدخال فترة العمل -> حفظ.
class SiteDetailScreen extends StatelessWidget {
  final String siteId;
  const SiteDetailScreen({super.key, required this.siteId});

  Future<void> _confirmDeleteSite(BuildContext context, Site site) async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    final ok = await showGlassDialog<bool>(
      context: context,
      title: Text(s.delete),
      content: Text('${site.name}\n\n${s.deleteSiteConfirm}'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(s.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: MeqatColors.danger),
          onPressed: () => Navigator.pop(context, true),
          child: Text(s.delete),
        ),
      ],
    );
    if (ok == true) {
      await provider.deleteSite(site.id);
      if (context.mounted) Navigator.pop(context);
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

  /// Step 4 -> 5 -> 6 of required flow: pick worker, then enter work period.
  Future<void> _openAddWorkerFlow(BuildContext context, Site site) async {
    final chosenWorker = await showGlassModalSheet<Worker>(
      context: context,
      builder: (_) => const _SelectWorkerSheet(),
    );
    if (chosenWorker == null || !context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkEntryScreen(
          workerId: chosenWorker.id,
          siteId: site.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final isAr = provider.isAr;
    final theme = Theme.of(context);
    final site = provider.siteById(siteId);

    if (site == null) {
      return GlassScaffoldBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: const GlassAppBar(title: SizedBox.shrink()),
          body: Center(
            child: Text(s.tr('الموقع غير موجود', 'Site not found')),
          ),
        ),
      );
    }

    final stats = provider.statsForSite(site);
    final hasPhoto = site.photoPath != null &&
        site.photoPath!.isNotEmpty &&
        File(site.photoPath!).existsSync();

    return GlassScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GlassAppBar(
          title: Text(site.name, overflow: TextOverflow.ellipsis),
          actions: [
            PopupMenuButton<String>(
              onSelected: (val) {
                if (val == 'edit') {
                  showSiteFormSheet(context, existing: site);
                } else if (val == 'delete') {
                  _confirmDeleteSite(context, site);
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(Icons.edit_outlined, size: 18),
                      const SizedBox(width: 8),
                      Text(s.editSite),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(
                    children: [
                      const Icon(Icons.delete_outline_rounded,
                          size: 18, color: MeqatColors.danger),
                      const SizedBox(width: 8),
                      Text(s.delete, style: const TextStyle(color: MeqatColors.danger)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 36),
          children: [
            // Independent Site Hero Card
            GlassHeroCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: Colors.white.withValues(alpha: 0.16),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1.2,
                      ),
                      image: hasPhoto
                          ? DecorationImage(
                              image: FileImage(File(site.photoPath!)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: hasPhoto
                        ? null
                        : const Icon(
                            Icons.home_work_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (site.siteNumber.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: MeqatColors.accent.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: MeqatColors.accent.withValues(alpha: 0.55),
                              ),
                            ),
                            child: Text(
                              '#${site.siteNumber}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                        ],
                        Text(
                          site.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${s.totalHours}: ${TimeUtils.formatDuration(stats.totalWorkMinutes, isArabic: isAr)}',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.86),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Site KPI Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.56,
              children: [
                StatCard(
                  label: s.tr('العمال بالموقع', 'Workers'),
                  value: '${stats.workersCount}',
                  subtitle: stats.activeShiftsCount > 0
                      ? '${stats.activeShiftsCount} ${s.activeNow}'
                      : null,
                  icon: Icons.groups_rounded,
                  color: MeqatColors.primary,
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
                  color: MeqatColors.info,
                ),
                StatCard(
                  label: s.workDays,
                  value: '${stats.totalWorkDays}',
                  subtitle: isAr ? 'أيام مسجلة' : 'Recorded days',
                  icon: Icons.calendar_today_rounded,
                  color: MeqatColors.accent,
                ),
                StatCard(
                  label: s.tr('فترات العمل', 'Work Periods'),
                  value: '${stats.totalShiftsCount}',
                  subtitle: isAr ? 'مرتبطة بالموقع' : 'Linked shifts',
                  icon: Icons.timelapse_rounded,
                  color: MeqatColors.success,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Primary Action: Add Worker to this Site (opens picker -> Work Period entry)
            FilledButton.icon(
              onPressed: () => _openAddWorkerFlow(context, site),
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(s.addWorkerToSite),
            ),
            const SizedBox(height: 20),

            // Workers in this site header
            Row(
              children: [
                Icon(Icons.badge_outlined, size: 19, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '${s.workersInSite} (${stats.workersCount})',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 10),

            if (stats.workerGroups.isEmpty)
              GlassCard(
                child: EmptyState(
                  icon: Icons.person_add_alt_1_outlined,
                  title: s.noWorkersInSiteYet,
                  subtitle: s.noWorkersInSiteSubtitle,
                ),
              )
            else
              ...stats.workerGroups.map((group) {
                final worker = group.worker;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: GlassCard(
                    padding: const EdgeInsets.all(14),
                    borderRadius: 22,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Worker Header Row inside the Site
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      WorkerProfileScreen(workerId: worker.id),
                                ),
                              ),
                              child: WorkerAvatar(
                                name: worker.name,
                                photoPath: worker.photoPath,
                                radius: 24,
                                showActiveDot: group.activeShiftsCount > 0,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        WorkerProfileScreen(workerId: worker.id),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      worker.name,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: [
                                        GlassPill(
                                          color: theme.colorScheme.primary,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          child: Text(
                                            TimeUtils.formatDuration(
                                              group.totalWorkMinutes,
                                              isArabic: isAr,
                                              compact: true,
                                            ),
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: theme.colorScheme.primary,
                                            ),
                                          ),
                                        ),
                                        GlassPill(
                                          color: MeqatColors.info,
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          child: Text(
                                            '${group.logs.length} ${s.shiftsCount}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: MeqatColors.info,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            // Add another work period for this worker at this site
                            FilledButton.tonalIcon(
                              style: FilledButton.styleFrom(
                                minimumSize: const Size(0, 38),
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                textStyle: const TextStyle(
                                  fontFamily: MeqatTheme.fontFamily,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => WorkEntryScreen(
                                    workerId: worker.id,
                                    siteId: site.id,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.add_alarm_rounded, size: 16),
                              label: Text(s.tr('فترة عمل', 'Shift')),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        const SizedBox(height: 10),

                        // This worker's work periods inside THIS site
                        ...group.logs.map((log) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: WorkLogCard(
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
                                    siteId: site.id,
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
              }),
          ],
        ),
      ),
    );
  }
}

/// Modal sheet to select an existing registered worker (or quickly create one)
/// before proceeding directly to recording their work period at the site.
class _SelectWorkerSheet extends StatefulWidget {
  const _SelectWorkerSheet();

  @override
  State<_SelectWorkerSheet> createState() => _SelectWorkerSheetState();
}

class _SelectWorkerSheetState extends State<_SelectWorkerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _createWorkerAndSelect() async {
    final created = await showWorkerFormSheet(context);
    if (created != null && mounted) {
      Navigator.pop(context, created);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final q = _query.trim().toLowerCase();
    final workers = q.isEmpty
        ? provider.workers
        : provider.workers.where((w) => w.name.toLowerCase().contains(q)).toList();

    final maxHeight = MediaQuery.of(context).size.height * 0.78;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          14,
          20,
          18 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    s.chooseWorkerTitle,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: _createWorkerAndSelect,
                  icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
                  label: Text(s.createNewWorkerInline),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: s.searchWorkerHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: q.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
            const SizedBox(height: 12),
            if (workers.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Column(
                  children: [
                    Text(
                      s.noWorkersYet,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    FilledButton.icon(
                      onPressed: _createWorkerAndSelect,
                      icon: const Icon(Icons.add_rounded),
                      label: Text(s.createNewWorkerInline),
                    ),
                  ],
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: workers.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) {
                    final w = workers[i];
                    final stats = provider.statsForWorker(w);
                    return GlassCard(
                      borderRadius: 18,
                      onTap: () => Navigator.pop(context, w),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          WorkerAvatar(
                            name: w.name,
                            photoPath: w.photoPath,
                            radius: 22,
                            showActiveDot: stats.activeShiftsCount > 0,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  w.name,
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if (w.role != null && w.role!.isNotEmpty)
                                  Text(
                                    w.role!,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurface
                                          .withValues(alpha: 0.65),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: theme.colorScheme.primary,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
