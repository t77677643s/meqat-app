import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../core/time_utils.dart';
import '../models/site.dart';
import '../models/worker.dart';
import '../providers/app_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/worker_avatar.dart';
import 'site_detail_screen.dart';
import 'site_form_sheet.dart';
import 'worker_profile_screen.dart';

/// Public helper so SiteDetailScreen can register a new worker inline if needed.
Future<Worker?> showWorkerFormSheet(BuildContext context, {Worker? existing}) {
  return showGlassModalSheet<Worker>(
    context: context,
    builder: (_) => _WorkerFormSheet(existing: existing),
  );
}

enum _RecordsSegment { sites, workers }

/// Main **السجل (Records)** screen.
///
/// Houses the Sites / Workplaces list (default) and the registered Workers directory.
/// The app's SINGLE floating (+) button lives ONLY on this screen and is strictly
/// dedicated to adding a new Site (`إضافة موقع جديد`).
class WorkersScreen extends StatefulWidget {
  const WorkersScreen({super.key});

  @override
  State<WorkersScreen> createState() => _WorkersScreenState();
}

class _WorkersScreenState extends State<WorkersScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  _RecordsSegment _segment = _RecordsSegment.sites;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _confirmDeleteSite(Site site) async {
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
    }
  }

  Future<void> _confirmDeleteWorker(Worker worker) async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    final ok = await showGlassDialog<bool>(
      context: context,
      title: Text(s.delete),
      content: Text('${worker.name}\n\n${s.deleteWorkerConfirm}'),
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
      await provider.deleteWorker(worker.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final isAr = provider.isAr;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final q = _query.trim().toLowerCase();
    final filteredSites = q.isEmpty
        ? provider.sites
        : provider.sites
            .where((site) =>
                site.name.toLowerCase().contains(q) ||
                site.siteNumber.toLowerCase().contains(q))
            .toList();

    final filteredWorkers = q.isEmpty
        ? provider.workers
        : provider.workers.where((w) => w.name.toLowerCase().contains(q)).toList();

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: GlassAppBar(
        title: Text(
          _segment == _RecordsSegment.sites
              ? '${s.recordsTitle} (${provider.sites.length})'
              : '${s.recordsTitle} • ${s.workersDirectoryTab} (${provider.workers.length})',
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Column(
              children: [
                // Frosted Glass segmented switcher: المواقع | العمال المسجلون
                GlassCard(
                  borderRadius: 18,
                  padding: const EdgeInsets.all(4),
                  child: Row(
                    children: [
                      _segmentButton(
                        active: _segment == _RecordsSegment.sites,
                        icon: Icons.home_work_outlined,
                        label: '${s.sitesTab} (${provider.sites.length})',
                        onTap: () => setState(() {
                          _segment = _RecordsSegment.sites;
                          _searchCtrl.clear();
                          _query = '';
                        }),
                        theme: theme,
                        isDark: isDark,
                      ),
                      const SizedBox(width: 4),
                      _segmentButton(
                        active: _segment == _RecordsSegment.workers,
                        icon: Icons.groups_outlined,
                        label: '${s.workersDirectoryTab} (${provider.workers.length})',
                        onTap: () => setState(() {
                          _segment = _RecordsSegment.workers;
                          _searchCtrl.clear();
                          _query = '';
                        }),
                        theme: theme,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Search input
                TextField(
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: _segment == _RecordsSegment.sites
                        ? s.searchSiteHint
                        : s.searchWorkerHint,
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

                // Inline (non-floating) Add Worker button when browsing Workers directory
                if (_segment == _RecordsSegment.workers) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => showWorkerFormSheet(context),
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
                      label: Text(s.addWorker),
                    ),
                  ),
                ],
              ],
            ),
          ),

          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: _segment == _RecordsSegment.sites
                  ? _buildSitesList(context, provider, filteredSites, q, isAr, theme)
                  : _buildWorkersList(context, provider, filteredWorkers, q, isAr, theme),
            ),
          ),
        ],
      ),
      // The ONLY floating (+) button in the entire app — dedicated solely to adding a new Site!
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: GlassFloatingButton(
          tooltip: s.addSite,
          onPressed: () => showSiteFormSheet(context),
        ),
      ),
    );
  }

  Widget _segmentButton({
    required bool active,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required ThemeData theme,
    required bool isDark,
  }) {
    final activeColor = theme.colorScheme.primary;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: active
                ? activeColor.withValues(alpha: isDark ? 0.24 : 0.16)
                : Colors.transparent,
            border: active
                ? Border.all(
                    color: activeColor.withValues(alpha: isDark ? 0.36 : 0.22),
                  )
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: active
                    ? activeColor
                    : theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    color: active
                        ? activeColor
                        : theme.colorScheme.onSurface.withValues(alpha: 0.72),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSitesList(
    BuildContext context,
    AppProvider provider,
    List<Site> sites,
    String q,
    bool isAr,
    ThemeData theme,
  ) {
    final s = provider.s;
    if (sites.isEmpty) {
      return EmptyState(
        key: const ValueKey('sites_empty'),
        icon: Icons.home_work_outlined,
        title: q.isEmpty
            ? s.noSitesYet
            : s.tr('لا يوجد موقع مطابق', 'No matching site'),
        subtitle: q.isEmpty ? s.noSitesSubtitle : null,
      );
    }

    return ListView.separated(
      key: const ValueKey('sites_list'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 170),
      itemCount: sites.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, idx) {
        final site = sites[idx];
        final stats = provider.statsForSite(site);
        final hasPhoto = site.photoPath != null &&
            site.photoPath!.isNotEmpty &&
            File(site.photoPath!).existsSync();

        return GlassCard(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => SiteDetailScreen(siteId: site.id)),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  // Site thumbnail or frosted building icon
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: theme.colorScheme.primary.withValues(alpha: 0.14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.35),
                        width: 1,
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
                        : Icon(
                            Icons.home_work_rounded,
                            color: theme.colorScheme.primary,
                            size: 28,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (site.siteNumber.isNotEmpty) ...[
                              GlassPill(
                                color: MeqatColors.accent,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                borderRadius: 10,
                                child: Text(
                                  '#${site.siteNumber}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: theme.brightness == Brightness.dark
                                        ? MeqatColors.accent
                                        : const Color(0xFF9C6908),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                            ],
                            if (stats.activeShiftsCount > 0)
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: MeqatColors.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          site.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${s.tr("العمال", "Workers")}: ${stats.workersCount}  •  ${stats.totalShiftsCount} ${s.shiftsCount}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                          ),
                        ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        showSiteFormSheet(context, existing: site);
                      } else if (value == 'delete') {
                        _confirmDeleteSite(site);
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit_outlined, size: 18),
                            const SizedBox(width: 8),
                            Text(s.edit),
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
                            Text(s.delete,
                                style: const TextStyle(color: MeqatColors.danger)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _miniStat(
                    theme,
                    s.tr('العمال', 'Workers'),
                    '${stats.workersCount}',
                    MeqatColors.info,
                  ),
                  const SizedBox(width: 8),
                  _miniStat(
                    theme,
                    s.totalHours,
                    TimeUtils.formatDuration(
                      stats.totalWorkMinutes,
                      isArabic: isAr,
                      compact: true,
                    ),
                    theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  _miniStat(
                    theme,
                    s.workDays,
                    '${stats.totalWorkDays}',
                    MeqatColors.accent,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildWorkersList(
    BuildContext context,
    AppProvider provider,
    List<Worker> workers,
    String q,
    bool isAr,
    ThemeData theme,
  ) {
    final s = provider.s;
    if (workers.isEmpty) {
      return EmptyState(
        key: const ValueKey('workers_empty'),
        icon: Icons.person_add_alt_1_rounded,
        title: q.isEmpty
            ? s.noWorkersYet
            : s.tr('لا يوجد عامل بهذا الاسم', 'No matching worker'),
        subtitle: q.isEmpty ? s.noWorkersSubtitle : null,
      );
    }

    return ListView.separated(
      key: const ValueKey('workers_list'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 170),
      itemCount: workers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (_, idx) {
        final worker = workers[idx];
        final stats = provider.statsForWorker(worker);

        return GlassCard(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => WorkerProfileScreen(workerId: worker.id),
            ),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                children: [
                  WorkerAvatar(
                    name: worker.name,
                    photoPath: worker.photoPath,
                    radius: 26,
                    showActiveDot: stats.activeShiftsCount > 0,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          worker.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        if (worker.role != null && worker.role!.isNotEmpty)
                          Text(
                            worker.role!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                            ),
                          )
                        else if (stats.activeShiftsCount > 0)
                          Text(
                            s.activeShiftBanner,
                            style: const TextStyle(
                              fontSize: 12,
                              color: MeqatColors.accent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'edit') {
                        showWorkerFormSheet(context, existing: worker);
                      } else if (value == 'delete') {
                        _confirmDeleteWorker(worker);
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit_outlined, size: 18),
                            const SizedBox(width: 8),
                            Text(s.edit),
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
                            Text(s.delete,
                                style: const TextStyle(color: MeqatColors.danger)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _miniStat(
                    theme,
                    s.totalHours,
                    TimeUtils.formatDuration(
                      stats.totalWorkMinutes,
                      isArabic: isAr,
                      compact: true,
                    ),
                    theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  _miniStat(
                    theme,
                    s.totalDeductions,
                    TimeUtils.formatDuration(
                      stats.totalDeductionMinutes,
                      isArabic: isAr,
                      compact: true,
                    ),
                    MeqatColors.danger,
                  ),
                  const SizedBox(width: 8),
                  _miniStat(
                    theme,
                    s.tr('الصافي', 'Net'),
                    TimeUtils.formatDuration(
                      stats.netMinutes,
                      isArabic: isAr,
                      compact: true,
                    ),
                    MeqatColors.success,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _miniStat(ThemeData theme, String label, String value, Color color) {
    final isDark = theme.brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: isDark ? 0.16 : 0.09),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: isDark ? 0.28 : 0.16),
            width: 0.8,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 10.5,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
              ),
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WorkerFormSheet extends StatefulWidget {
  final Worker? existing;
  const _WorkerFormSheet({this.existing});

  @override
  State<_WorkerFormSheet> createState() => _WorkerFormSheetState();
}

class _WorkerFormSheetState extends State<_WorkerFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _roleCtrl;
  late final TextEditingController _rateCtrl;
  String? _photoPath;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _phoneCtrl = TextEditingController(text: e?.phone ?? '');
    _roleCtrl = TextEditingController(text: e?.role ?? '');
    _rateCtrl = TextEditingController(
      text: (e != null && e.hourlyRate > 0) ? e.hourlyRate.toString() : '',
    );
    _photoPath = e?.photoPath;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _roleCtrl.dispose();
    _rateCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 85,
      );
      if (picked == null) return;

      final docs = await getApplicationDocumentsDirectory();
      final avatarDir = Directory(p.join(docs.path, 'worker_photos'));
      await avatarDir.create(recursive: true);
      final ext = p.extension(picked.path).isEmpty ? '.jpg' : p.extension(picked.path);
      final dest = p.join(
        avatarDir.path,
        'worker_${DateTime.now().millisecondsSinceEpoch}$ext',
      );
      await File(picked.path).copy(dest);

      if (mounted) setState(() => _photoPath = dest);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final provider = context.read<AppProvider>();
    setState(() => _saving = true);

    final rate = double.tryParse(_rateCtrl.text.trim()) ?? 0;

    if (widget.existing == null) {
      final created = await provider.addWorker(
        name: _nameCtrl.text,
        phone: _phoneCtrl.text,
        role: _roleCtrl.text,
        photoPath: _photoPath,
        hourlyRate: rate,
      );
      if (mounted) Navigator.pop(context, created);
    } else {
      final updated = widget.existing!.copyWith(
        name: _nameCtrl.text,
        phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
        clearPhone: _phoneCtrl.text.trim().isEmpty,
        role: _roleCtrl.text.trim().isEmpty ? null : _roleCtrl.text.trim(),
        clearRole: _roleCtrl.text.trim().isEmpty,
        photoPath: _photoPath,
        clearPhotoPath: _photoPath == null,
        hourlyRate: rate,
      );
      await provider.updateWorker(updated);
      if (mounted) Navigator.pop(context, updated);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 22 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
              Text(
                widget.existing == null ? s.addWorker : s.editWorker,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 16),

              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => _pickImage(ImageSource.gallery),
                      child: Stack(
                        children: [
                          WorkerAvatar(
                            name: _nameCtrl.text.isEmpty ? 'س' : _nameCtrl.text,
                            photoPath: _photoPath,
                            radius: 42,
                          ),
                          PositionedDirectional(
                            bottom: 0,
                            end: 0,
                            child: CircleAvatar(
                              radius: 15,
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              child: const Icon(Icons.camera_alt_rounded,
                                  size: 16, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library_outlined, size: 17),
                          label: Text(s.gallery),
                        ),
                        TextButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined, size: 17),
                          label: Text(s.camera),
                        ),
                        if (_photoPath != null)
                          TextButton.icon(
                            onPressed: () => setState(() => _photoPath = null),
                            icon: const Icon(Icons.close_rounded,
                                size: 17, color: MeqatColors.danger),
                            label: Text(s.removePhoto,
                                style: const TextStyle(color: MeqatColors.danger)),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: '${s.workerName} *',
                  hintText: s.workerNameHint,
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? s.workerNameRequired : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _roleCtrl,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: '${s.workerRole} (${s.optional})',
                  hintText: s.tr('مثال: كهربائي / فني طاقة شمسية', 'e.g. Electrician'),
                  prefixIcon: const Icon(Icons.work_outline_rounded),
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _phoneCtrl,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: '${s.workerPhone} (${s.optional})',
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _rateCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: '${s.hourlyRate} (${s.optional})',
                        prefixIcon: const Icon(Icons.payments_outlined),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      child: Text(s.cancel),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(s.save),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
