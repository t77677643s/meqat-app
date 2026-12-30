import 'package:flutter/material.dart';

import '../core/localization.dart';
import '../core/theme.dart';
import '../core/time_utils.dart';
import '../models/work_log.dart';
import 'glass_widgets.dart';

/// Displays a frosted glass work log / period card:
/// Optional site badge & worker name
/// Day | Date
/// From 4:15 العصر to 12:30 ليلاً
/// Location & task details + calculated duration badge + edit/delete/clock-out.
class WorkLogCard extends StatelessWidget {
  final WorkLog log;
  final String? workerName;
  final String? siteLabel;
  final bool isArabic;
  final String dateFormat;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onClockOutNow;

  const WorkLogCard({
    super.key,
    required this.log,
    this.workerName,
    this.siteLabel,
    required this.isArabic,
    required this.dateFormat,
    this.onEdit,
    this.onDelete,
    this.onClockOutNow,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(isArabic ? 'ar' : 'en');
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dateObj = log.workDateAsDateTime;
    final weekday = TimeUtils.weekdayLabel(dateObj, isArabic: isArabic);
    final dateText = TimeUtils.formatDate(dateObj, pattern: dateFormat);

    final startText = TimeUtils.formatTimeWithPeriod(
      log.startDateTime,
      periodKey: log.startPeriod,
      isArabic: isArabic,
    );
    final endText = log.endDateTime != null
        ? TimeUtils.formatTimeWithPeriod(
            log.endDateTime!,
            periodKey: log.endPeriod,
            isArabic: isArabic,
          )
        : s.notClockedOutYet;

    final timeLine = isArabic
        ? 'من الساعة $startText إلى الساعة $endText'
        : 'From $startText to $endText';

    final placeLine = [log.location, log.taskDescription]
        .where((e) => e.trim().isNotEmpty)
        .join(' – ');

    final activeColor = MeqatColors.accent;
    final badgeColor = log.isActiveShift ? activeColor : theme.colorScheme.primary;
    final badgeFg = log.isActiveShift
        ? (isDark ? MeqatColors.accent : const Color(0xFF9C6908))
        : theme.colorScheme.primary;

    return GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(14),
      borderColor: log.isActiveShift
          ? activeColor.withValues(alpha: 0.65)
          : null,
      borderWidth: log.isActiveShift ? 1.4 : 1.15,
      tintColor: log.isActiveShift
          ? activeColor.withValues(alpha: isDark ? 0.14 : 0.08)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row: Day | Date + Duration badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (workerName != null || siteLabel != null) ...[
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (workerName != null)
                            Text(
                              workerName!,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                          if (siteLabel != null && siteLabel!.isNotEmpty)
                            GlassPill(
                              color: MeqatColors.info,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.home_work_outlined,
                                      size: 12, color: MeqatColors.info),
                                  const SizedBox(width: 4),
                                  Text(
                                    siteLabel!,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: MeqatColors.info,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                    ],
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 13.5,
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.58),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '$weekday  |  ${isArabic ? "تاريخ" : ""} $dateText'.trim(),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              GlassPill(
                color: badgeColor,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (log.isActiveShift) ...[
                      Icon(Icons.timelapse_rounded, size: 13, color: badgeFg),
                      const SizedBox(width: 4),
                    ],
                    Text(
                      log.isActiveShift
                          ? s.activeNow
                          : TimeUtils.formatDuration(
                              log.durationMinutes,
                              isArabic: isArabic,
                              compact: true,
                            ),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: badgeFg,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Time line
          Row(
            children: [
              Icon(
                Icons.schedule_rounded,
                size: 16,
                color: log.isActiveShift ? activeColor : theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  timeLine,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),

          // Full readable duration & midnight note
          if (!log.isActiveShift) ...[
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 24),
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    TimeUtils.formatDuration(log.durationMinutes, isArabic: isArabic),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (log.crossesMidnight)
                    GlassPill(
                      color: MeqatColors.info,
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      borderRadius: 10,
                      child: Text(
                        isArabic ? 'بعد منتصف الليل' : '+1 day',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: MeqatColors.info,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],

          // Location / task
          if (placeLine.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isArabic ? 'التفاصيل: $placeLine' : placeLine,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.86),
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Notes
          if (log.notes != null && log.notes!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.notes_rounded,
                  size: 15,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.54),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    log.notes!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Actions row
          if (onEdit != null || onDelete != null || (log.isActiveShift && onClockOutNow != null)) ...[
            const SizedBox(height: 10),
            const Divider(),
            const SizedBox(height: 6),
            Row(
              children: [
                if (log.isActiveShift && onClockOutNow != null)
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: MeqatColors.accent,
                        foregroundColor: const Color(0xFF1F1602),
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        textStyle: const TextStyle(
                          fontFamily: MeqatTheme.fontFamily,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: onClockOutNow,
                      icon: const Icon(Icons.logout_rounded, size: 16),
                      label: Text(s.quickClockOut),
                    ),
                  )
                else
                  const Spacer(),
                if (onEdit != null)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: s.edit,
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 20),
                  ),
                if (onDelete != null)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: s.delete,
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 20,
                      color: MeqatColors.danger,
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
