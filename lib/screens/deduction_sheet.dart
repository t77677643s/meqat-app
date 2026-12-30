import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../core/time_utils.dart';
import '../models/deduction.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_widgets.dart';

enum _DeductionMode { minutes, hours, both }

Future<void> showDeductionSheet(
  BuildContext context, {
  required String workerId,
  Deduction? existing,
}) {
  return showGlassModalSheet<void>(
    context: context,
    builder: (_) => _DeductionSheet(workerId: workerId, existing: existing),
  );
}

class _DeductionSheet extends StatefulWidget {
  final String workerId;
  final Deduction? existing;

  const _DeductionSheet({required this.workerId, this.existing});

  @override
  State<_DeductionSheet> createState() => _DeductionSheetState();
}

class _DeductionSheetState extends State<_DeductionSheet> {
  _DeductionMode _mode = _DeductionMode.both;
  late DateTime _date;
  late final TextEditingController _hoursCtrl;
  late final TextEditingController _minutesCtrl;
  late final TextEditingController _reasonCtrl;
  late final TextEditingController _notesCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _date = e.dateAsDateTime;
      final h = e.hoursPart;
      final m = e.minutesPart;
      if (h == 0) {
        _mode = _DeductionMode.minutes;
      } else if (m == 0) {
        _mode = _DeductionMode.hours;
      } else {
        _mode = _DeductionMode.both;
      }
      _hoursCtrl = TextEditingController(text: h > 0 ? '$h' : '');
      _minutesCtrl = TextEditingController(text: m > 0 ? '$m' : '');
      _reasonCtrl = TextEditingController(text: e.reason);
      _notesCtrl = TextEditingController(text: e.notes ?? '');
    } else {
      final now = DateTime.now();
      _date = DateTime(now.year, now.month, now.day);
      _hoursCtrl = TextEditingController();
      _minutesCtrl = TextEditingController(text: '30');
      _mode = _DeductionMode.minutes;
      _reasonCtrl = TextEditingController();
      _notesCtrl = TextEditingController();
    }
  }

  @override
  void dispose() {
    _hoursCtrl.dispose();
    _minutesCtrl.dispose();
    _reasonCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  int get _computedMinutes {
    final h = int.tryParse(_hoursCtrl.text.trim()) ?? 0;
    final m = int.tryParse(_minutesCtrl.text.trim()) ?? 0;
    switch (_mode) {
      case _DeductionMode.minutes:
        return m;
      case _DeductionMode.hours:
        return h * 60;
      case _DeductionMode.both:
        return (h * 60) + m;
    }
  }

  void _applyPreset(int totalMinutes) {
    final h = totalMinutes ~/ 60;
    final m = totalMinutes % 60;
    setState(() {
      if (h == 0) {
        _mode = _DeductionMode.minutes;
      } else if (m == 0) {
        _mode = _DeductionMode.hours;
      } else {
        _mode = _DeductionMode.both;
      }
      _hoursCtrl.text = h > 0 ? '$h' : '';
      _minutesCtrl.text = m > 0 ? '$m' : '';
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    final total = _computedMinutes;

    if (total <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: MeqatColors.danger,
          content: Text(s.deductionInvalidDuration),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    await provider.saveDeduction(
      id: widget.existing?.id,
      workerId: widget.workerId,
      deductionDate: _date,
      durationMinutes: total,
      reason: _reasonCtrl.text,
      notes: _notesCtrl.text,
      createdAt: widget.existing?.createdAt,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final isAr = provider.isAr;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final totalMin = _computedMinutes;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, 22 + bottomInset),
      child: SingleChildScrollView(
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
              widget.existing == null ? s.newDeductionTitle : s.editDeductionTitle,
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),

            SegmentedButton<_DeductionMode>(
              segments: [
                ButtonSegment(value: _DeductionMode.minutes, label: Text(s.minutesOnly)),
                ButtonSegment(value: _DeductionMode.hours, label: Text(s.hoursOnly)),
                ButtonSegment(value: _DeductionMode.both, label: Text(s.hoursAndMinutes)),
              ],
              selected: {_mode},
              onSelectionChanged: (set) => setState(() => _mode = set.first),
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                ActionChip(label: Text(isAr ? '15 د' : '15m'), onPressed: () => _applyPreset(15)),
                ActionChip(label: Text(isAr ? '30 د' : '30m'), onPressed: () => _applyPreset(30)),
                ActionChip(label: Text(isAr ? 'ساعة' : '1h'), onPressed: () => _applyPreset(60)),
                ActionChip(label: Text(isAr ? 'ساعة و30 د' : '1h 30m'), onPressed: () => _applyPreset(90)),
                ActionChip(label: Text(isAr ? 'ساعتان و15 د' : '2h 15m'), onPressed: () => _applyPreset(135)),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              children: [
                if (_mode == _DeductionMode.hours || _mode == _DeductionMode.both)
                  Expanded(
                    child: TextField(
                      controller: _hoursCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: s.hoursLabel,
                        prefixIcon: const Icon(Icons.hourglass_bottom_rounded),
                      ),
                    ),
                  ),
                if (_mode == _DeductionMode.both) const SizedBox(width: 10),
                if (_mode == _DeductionMode.minutes || _mode == _DeductionMode.both)
                  Expanded(
                    child: TextField(
                      controller: _minutesCtrl,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        labelText: s.minutesLabel,
                        prefixIcon: const Icon(Icons.timer_outlined),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),

            GlassPill(
              color: MeqatColors.danger,
              borderRadius: 14,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Text(
                '${s.deductionDuration}: ${TimeUtils.formatDuration(totalMin, isArabic: isAr)} ($totalMin ${isAr ? "دقيقة" : "min"})',
                style: const TextStyle(
                  color: MeqatColors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 12),

            GlassCard(
              borderRadius: 16,
              onTap: _pickDate,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today_rounded, color: MeqatColors.danger),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.deductionDate, style: theme.textTheme.bodySmall),
                      Text(
                        TimeUtils.formatDate(_date, pattern: provider.settings.dateFormat),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _reasonCtrl,
              decoration: InputDecoration(
                labelText: s.deductionReason,
                hintText: s.deductionReasonHint,
                prefixIcon: const Icon(Icons.comment_outlined),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _notesCtrl,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: '${s.notes} (${s.optional})',
                prefixIcon: const Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 18),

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
                    style: FilledButton.styleFrom(backgroundColor: MeqatColors.danger),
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
    );
  }
}
