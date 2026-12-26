import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../core/time_utils.dart';
import '../models/worker.dart';
import '../providers/app_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/worker_avatar.dart';
import 'worker_profile_screen.dart';

class WorkersScreen extends StatefulWidget {
  const WorkersScreen({super.key});

  @override
  State<WorkersScreen> createState() => _WorkersScreenState();
}

class _WorkersScreenState extends State<WorkersScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _showWorkerForm({Worker? existing}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _WorkerFormSheet(existing: existing),
    );
  }

  Future<void> _confirmDelete(Worker worker) async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.delete),
        content: Text('${worker.name}\n\n${s.deleteWorkerConfirm}'),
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

    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? provider.workers
        : provider.workers.where((w) => w.name.toLowerCase().contains(q)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('${s.workersTitle} (${provider.workers.length})'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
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
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyState(
                    icon: Icons.person_add_alt_1_rounded,
                    title: q.isEmpty
                        ? s.noWorkersYet
                        : s.tr('لا يوجد عامل بهذا الاسم', 'No matching worker'),
                    subtitle: q.isEmpty ? s.noWorkersSubtitle : null,
                    actionLabel: q.isEmpty ? s.addWorker : null,
                    onAction: q.isEmpty ? () => _showWorkerForm() : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, idx) {
                      final worker = filtered[idx];
                      final stats = provider.statsForWorker(worker);

                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  WorkerProfileScreen(workerId: worker.id),
                            ),
                          ),
                          child: Padding(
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
                                          if (worker.role != null &&
                                              worker.role!.isNotEmpty)
                                            Text(
                                              worker.role!,
                                              style: theme.textTheme.bodySmall?.copyWith(
                                                color: theme.colorScheme.onSurface
                                                    .withValues(alpha: 0.65),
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
                                          _showWorkerForm(existing: worker);
                                        } else if (value == 'delete') {
                                          _confirmDelete(worker);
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
                                                  style: const TextStyle(
                                                      color: MeqatColors.danger)),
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
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      // Prominent circular floating (+) button as requested
      floatingActionButton: SizedBox(
        width: 60,
        height: 60,
        child: FloatingActionButton(
          heroTag: 'add_worker_fab',
          tooltip: s.addWorker,
          onPressed: () => _showWorkerForm(),
          child: const Icon(Icons.add_rounded, size: 32),
        ),
      ),
    );
  }

  Widget _miniStat(ThemeData theme, String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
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
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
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

      // Copy into permanent app documents dir so it persists across cache clears.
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
      await provider.addWorker(
        name: _nameCtrl.text,
        phone: _phoneCtrl.text,
        role: _roleCtrl.text,
        photoPath: _photoPath,
        hourlyRate: rate,
      );
    } else {
      await provider.updateWorker(
        widget.existing!.copyWith(
          name: _nameCtrl.text,
          phone: _phoneCtrl.text.trim().isEmpty ? null : _phoneCtrl.text.trim(),
          clearPhone: _phoneCtrl.text.trim().isEmpty,
          role: _roleCtrl.text.trim().isEmpty ? null : _roleCtrl.text.trim(),
          clearRole: _roleCtrl.text.trim().isEmpty,
          photoPath: _photoPath,
          clearPhotoPath: _photoPath == null,
          hourlyRate: rate,
        ),
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.4),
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
              const SizedBox(height: 18),

              // Avatar picker
              Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => _pickImage(ImageSource.gallery),
                      child: Stack(
                        children: [
                          WorkerAvatar(
                            name: _nameCtrl.text.isEmpty ? 'ع' : _nameCtrl.text,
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
