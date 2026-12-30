import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../core/time_utils.dart';
import '../models/work_log.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_widgets.dart';

class WorkEntryScreen extends StatefulWidget {
  final String workerId;
  final String? siteId;
  final WorkLog? existingLog;

  const WorkEntryScreen({
    super.key,
    required this.workerId,
    this.siteId,
    this.existingLog,
  });

  @override
  State<WorkEntryScreen> createState() => _WorkEntryScreenState();
}

class _WorkEntryScreenState extends State<WorkEntryScreen> {
  late DateTime _workDate;
  DateTime? _startDateTime;
  DateTime? _endDateTime;
  String? _startPeriod;
  String? _endPeriod;
  String? _siteId;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _taskCtrl;
  late final TextEditingController _notesCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existingLog;
    _siteId = widget.siteId ?? e?.siteId;
    if (e != null) {
      _workDate = e.workDateAsDateTime;
      _startDateTime = e.startDateTime;
      _endDateTime = e.endDateTime;
      _startPeriod = e.startPeriod;
      _endPeriod = e.endPeriod;
      _locationCtrl = TextEditingController(text: e.location);
      _taskCtrl = TextEditingController(text: e.taskDescription);
      _notesCtrl = TextEditingController(text: e.notes ?? '');
    } else {
      final now = DateTime.now();
      _workDate = DateTime(now.year, now.month, now.day);
      _locationCtrl = TextEditingController();
      _taskCtrl = TextEditingController();
      _notesCtrl = TextEditingController();
    }
  }

  @override
  void dispose() {
    _locationCtrl.dispose();
    _taskCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _clockInNow() {
    final now = TimeUtils.truncateToMinute(DateTime.now());
    setState(() {
      _workDate = DateTime(now.year, now.month, now.day);
      _startDateTime = now;
      _startPeriod = TimeUtils.detectPeriodKey(now.hour, now.minute);
      if (_endDateTime != null && _endDateTime!.isBefore(now)) {
        _endDateTime = _endDateTime!.add(const Duration(days: 1));
      }
    });
  }

  void _clockOutNow() {
    final now = TimeUtils.truncateToMinute(DateTime.now());
    setState(() {
      if (_startDateTime == null) {
        _workDate = DateTime(now.year, now.month, now.day);
      }
      _endDateTime = now;
      _endPeriod = TimeUtils.detectPeriodKey(now.hour, now.minute);
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _workDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      _workDate = picked;
      if (_startDateTime != null) {
        _startDateTime = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _startDateTime!.hour,
          _startDateTime!.minute,
        );
      }
      if (_endDateTime != null && _startDateTime != null) {
        _endDateTime = TimeUtils.buildEndDateTime(
          workDate: picked,
          startDateTime: _startDateTime!,
          endHour: _endDateTime!.hour,
          endMinute: _endDateTime!.minute,
        );
      }
    });
  }

  Future<void> _pickStartTime() async {
    final initial = _startDateTime != null
        ? TimeOfDay(hour: _startDateTime!.hour, minute: _startDateTime!.minute)
        : TimeOfDay.now();
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    setState(() {
      final start = DateTime(
        _workDate.year,
        _workDate.month,
        _workDate.day,
        picked.hour,
        picked.minute,
      );
      _startDateTime = start;
      _startPeriod = TimeUtils.detectPeriodKey(picked.hour, picked.minute);
      if (_endDateTime != null) {
        _endDateTime = TimeUtils.buildEndDateTime(
          workDate: _workDate,
          startDateTime: start,
          endHour: _endDateTime!.hour,
          endMinute: _endDateTime!.minute,
        );
      }
    });
  }

  Future<void> _pickEndTime() async {
    final initial = _endDateTime != null
        ? TimeOfDay(hour: _endDateTime!.hour, minute: _endDateTime!.minute)
        : TimeOfDay.now();
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    setState(() {
      if (_startDateTime != null) {
        _endDateTime = TimeUtils.buildEndDateTime(
          workDate: _workDate,
          startDateTime: _startDateTime!,
          endHour: picked.hour,
          endMinute: picked.minute,
        );
      } else {
        _endDateTime = DateTime(
          _workDate.year,
          _workDate.month,
          _workDate.day,
          picked.hour,
          picked.minute,
        );
      }
      _endPeriod = TimeUtils.detectPeriodKey(picked.hour, picked.minute);
    });
  }

  Future<void> _save() async {
    final provider = context.read<AppProvider>();
    final s = provider.s;

    if (_startDateTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: MeqatColors.danger,
          content: Text(s.startRequired),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    await provider.saveWorkLog(
      id: widget.existingLog?.id,
      workerId: widget.workerId,
      siteId: _siteId,
      workDate: _workDate,
      startDateTime: _startDateTime!,
      endDateTime: _endDateTime,
      startPeriod: _startPeriod ??
          TimeUtils.detectPeriodKey(_startDateTime!.hour, _startDateTime!.minute),
      endPeriod: _endDateTime != null
          ? (_endPeriod ??
              TimeUtils.detectPeriodKey(_endDateTime!.hour, _endDateTime!.minute))
          : null,
      location: _locationCtrl.text,
      taskDescription: _taskCtrl.text,
      notes: _notesCtrl.text,
      createdAt: widget.existingLog?.createdAt,
    );

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final isAr = provider.isAr;
    final theme = Theme.of(context);
    final worker = provider.workerById(widget.workerId);
    final site = provider.siteById(_siteId);

    final durationMinutes = (_startDateTime != null && _endDateTime != null)
        ? TimeUtils.calculateDurationMinutes(_startDateTime!, _endDateTime)
        : 0;
    final midnight = (_startDateTime != null && _endDateTime != null)
        ? TimeUtils.crossesMidnight(_startDateTime!, _endDateTime)
        : false;

    return GlassScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: GlassAppBar(
          title: Text(
            widget.existingLog == null ? s.newWorkTitle : s.editWorkTitle,
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
          children: [
            // Clean independent context chips: Site -> Worker
            if (site != null || worker != null) ...[
              GlassCard(
                padding: const EdgeInsets.all(14),
                borderRadius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (site != null)
                      Row(
                        children: [
                          const Icon(Icons.home_work_outlined,
                              size: 18, color: MeqatColors.info),
                          const SizedBox(width: 8),
                          Text(
                            '${s.siteBadgeLabel}: ',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              site.siteNumber.isNotEmpty
                                  ? '${site.name} (#${site.siteNumber})'
                                  : site.name,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: MeqatColors.info,
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (site != null && worker != null) const SizedBox(height: 8),
                    if (worker != null)
                      Row(
                        children: [
                          Icon(Icons.person_rounded,
                              size: 18, color: theme.colorScheme.primary),
                          const SizedBox(width: 8),
                          Text(
                            '${s.workerBadgeLabel}: ',
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              worker.name,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // Date picker card
            GlassCard(
              borderRadius: 18,
              onTap: _pickDate,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.calendar_today_rounded,
                        color: theme.colorScheme.primary, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.workDate,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                        Text(
                          '${TimeUtils.weekdayLabel(_workDate, isArabic: isAr)}  |  ${TimeUtils.formatDate(_workDate, pattern: provider.settings.dateFormat)}',
                          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.edit_calendar_rounded),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // START TIME CARD with circular real-time clock button
            _TimeStampCard(
              title: s.startTime,
              hint: s.tr('اضغط على زر الساعة لتسجيل وقت البداية الفعلي الآن',
                  'Tap the clock icon to stamp current start time'),
              dateTime: _startDateTime,
              periodKey: _startPeriod,
              isArabic: isAr,
              accentColor: MeqatColors.primary,
              clockTooltip: s.clockInNow,
              onClockNow: _clockInNow,
              onPickManual: _pickStartTime,
              onPeriodChanged: (val) => setState(() => _startPeriod = val),
              periodLabelTitle: '${s.timePeriod} (${s.autoDetected})',
            ),
            const SizedBox(height: 14),

            // END TIME CARD with circular real-time clock button
            _TimeStampCard(
              title: '${s.endTime} (${s.optional})',
              hint: s.openShiftNote,
              dateTime: _endDateTime,
              periodKey: _endPeriod,
              isArabic: isAr,
              accentColor: MeqatColors.accent,
              clockTooltip: s.clockOutNow,
              onClockNow: _clockOutNow,
              onPickManual: _pickEndTime,
              onClear: _endDateTime != null
                  ? () => setState(() {
                        _endDateTime = null;
                        _endPeriod = null;
                      })
                  : null,
              onPeriodChanged: (val) => setState(() => _endPeriod = val),
              periodLabelTitle: '${s.timePeriod} (${s.autoDetected})',
            ),
            const SizedBox(height: 14),

            // Live Calculated Duration Glass Banner
            GlassCard(
              borderRadius: 18,
              padding: const EdgeInsets.all(14),
              tintColor: (_endDateTime == null ? MeqatColors.accent : MeqatColors.success)
                  .withValues(alpha: theme.brightness == Brightness.dark ? 0.16 : 0.12),
              borderColor: (_endDateTime == null ? MeqatColors.accent : MeqatColors.success)
                  .withValues(alpha: 0.45),
              child: Row(
                children: [
                  Icon(
                    _endDateTime == null
                        ? Icons.timelapse_rounded
                        : Icons.calculate_rounded,
                    color: _endDateTime == null
                        ? MeqatColors.accent
                        : MeqatColors.success,
                    size: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _endDateTime == null ? s.activeNow : s.calculatedDuration,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          _endDateTime == null
                              ? (_startDateTime == null
                                  ? s.tr('لم يتم تسجيل وقت البداية بعد', 'Start time not set yet')
                                  : s.activeShiftBanner)
                              : TimeUtils.formatDuration(durationMinutes, isArabic: isAr),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: _endDateTime == null
                                ? (theme.brightness == Brightness.dark
                                    ? MeqatColors.accent
                                    : const Color(0xFF9C6908))
                                : MeqatColors.success,
                          ),
                        ),
                        if (midnight)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: Text(
                              s.crossesMidnightNote,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: MeqatColors.info,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _locationCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: '${s.workLocation} (${s.optional})',
                hintText: s.workLocationHint,
                prefixIcon: const Icon(Icons.location_on_outlined),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _taskCtrl,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: s.taskDescription,
                hintText: s.taskDescriptionHint,
                prefixIcon: const Icon(Icons.assignment_outlined),
              ),
            ),
            const SizedBox(height: 12),

            TextField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: '${s.notes} (${s.optional})',
                prefixIcon: const Icon(Icons.notes_rounded),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 22),

            FilledButton.icon(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(54)),
              icon: const Icon(Icons.save_rounded),
              label: Text(s.save),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeStampCard extends StatelessWidget {
  final String title;
  final String hint;
  final DateTime? dateTime;
  final String? periodKey;
  final bool isArabic;
  final Color accentColor;
  final String clockTooltip;
  final String periodLabelTitle;
  final VoidCallback onClockNow;
  final VoidCallback onPickManual;
  final VoidCallback? onClear;
  final ValueChanged<String> onPeriodChanged;

  const _TimeStampCard({
    required this.title,
    required this.hint,
    required this.dateTime,
    required this.periodKey,
    required this.isArabic,
    required this.accentColor,
    required this.clockTooltip,
    required this.periodLabelTitle,
    required this.onClockNow,
    required this.onPickManual,
    this.onClear,
    required this.onPeriodChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selectedPeriod = periodKey ??
        (dateTime != null
            ? TimeUtils.detectPeriodKey(dateTime!.hour, dateTime!.minute)
            : 'afternoon');

    return GlassCard(
      padding: const EdgeInsets.all(14),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: onPickManual,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white.withValues(alpha: 0.08)
                              : Colors.white.withValues(alpha: 0.65),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: dateTime != null
                                ? accentColor.withValues(alpha: 0.65)
                                : Colors.white.withValues(alpha: isDark ? 0.16 : 0.78),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                dateTime != null
                                    ? TimeUtils.formatTimeWithPeriod(
                                        dateTime!,
                                        periodKey: selectedPeriod,
                                        isArabic: isArabic,
                                      )
                                    : (isArabic
                                        ? 'اضغط للتحديد أو استخدم زر الساعة'
                                        : 'Tap to pick or press clock'),
                                style: TextStyle(
                                  fontSize: dateTime != null ? 17 : 13,
                                  fontWeight: dateTime != null
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: dateTime != null
                                      ? theme.colorScheme.onSurface
                                      : theme.colorScheme.onSurface
                                          .withValues(alpha: 0.58),
                                ),
                              ),
                            ),
                            if (onClear != null)
                              GestureDetector(
                                onTap: onClear,
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 19,
                                  color: MeqatColors.danger,
                                ),
                              )
                            else
                              const Icon(Icons.edit_outlined, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Prominent Circular Glass Real-Time Clock Button
              Tooltip(
                message: clockTooltip,
                child: Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        accentColor,
                        Color.lerp(accentColor, Colors.black, 0.22)!,
                      ],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.45),
                      width: 1.4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onClockNow,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.access_time_filled_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                          Text(
                            isArabic ? 'الآن' : 'NOW',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              height: 1.1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hint,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11.5,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
            ),
          ),
          if (dateTime != null) ...[
            const SizedBox(height: 10),
            Text(
              periodLabelTitle,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: AppConstants.timePeriodKeys.map((key) {
                final active = selectedPeriod == key;
                return ChoiceChip(
                  visualDensity: VisualDensity.compact,
                  label: Text(
                    TimeUtils.periodLabel(key, isArabic: isArabic),
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                  selected: active,
                  selectedColor: accentColor.withValues(alpha: 0.22),
                  onSelected: (_) => onPeriodChanged(key),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
