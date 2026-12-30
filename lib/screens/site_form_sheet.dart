import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../models/site.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_widgets.dart';

Future<void> showSiteFormSheet(BuildContext context, {Site? existing}) {
  return showGlassModalSheet<void>(
    context: context,
    builder: (_) => _SiteFormSheet(existing: existing),
  );
}

class _SiteFormSheet extends StatefulWidget {
  final Site? existing;
  const _SiteFormSheet({this.existing});

  @override
  State<_SiteFormSheet> createState() => _SiteFormSheetState();
}

class _SiteFormSheetState extends State<_SiteFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _numberCtrl;
  String? _photoPath;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _numberCtrl = TextEditingController(text: e?.siteNumber ?? '');
    _photoPath = e?.photoPath;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _numberCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;

      final docs = await getApplicationDocumentsDirectory();
      final dir = Directory(p.join(docs.path, 'site_photos'));
      await dir.create(recursive: true);
      final ext = p.extension(picked.path).isEmpty ? '.jpg' : p.extension(picked.path);
      final dest = p.join(
        dir.path,
        'site_${DateTime.now().millisecondsSinceEpoch}$ext',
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

    if (widget.existing == null) {
      await provider.addSite(
        name: _nameCtrl.text,
        siteNumber: _numberCtrl.text,
        photoPath: _photoPath,
      );
    } else {
      await provider.updateSite(
        widget.existing!.copyWith(
          name: _nameCtrl.text,
          siteNumber: _numberCtrl.text,
          photoPath: _photoPath,
          clearPhotoPath: _photoPath == null,
        ),
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final hasFile = _photoPath != null &&
        _photoPath!.isNotEmpty &&
        File(_photoPath!).existsSync();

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
                widget.existing == null ? s.addSite : s.editSite,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),

              // Site Photo Picker
              GestureDetector(
                onTap: () => _pickImage(ImageSource.gallery),
                child: Container(
                  height: 140,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: theme.colorScheme.primary.withValues(alpha: isDark ? 0.14 : 0.08),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: isDark ? 0.20 : 0.78),
                      width: 1.2,
                    ),
                    image: hasFile
                        ? DecorationImage(
                            image: FileImage(File(_photoPath!)),
                            fit: BoxFit.cover,
                          )
                        : null,
                  ),
                  child: hasFile
                      ? Align(
                          alignment: AlignmentDirectional.topEnd,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: GlassPill(
                              color: Colors.black,
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              child: Text(
                                s.edit,
                                style: const TextStyle(color: Colors.white, fontSize: 11.5),
                              ),
                            ),
                          ),
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 38,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${s.sitePhoto} (${s.optional})',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                alignment: WrapAlignment.center,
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
                      label: Text(
                        s.removePhoto,
                        style: const TextStyle(color: MeqatColors.danger),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _nameCtrl,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: '${s.siteName} *',
                  hintText: s.siteNameHint,
                  prefixIcon: const Icon(Icons.home_work_outlined),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? s.siteNameRequired : null,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _numberCtrl,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: '${s.siteNumber} (${s.optional})',
                  hintText: s.siteNumberHint,
                  prefixIcon: const Icon(Icons.tag_rounded),
                ),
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
