import 'package:flutter/material.dart';

import '../core/localization.dart';
import '../core/theme.dart';
import '../core/time_utils.dart';
import '../models/deduction.dart';
import 'glass_widgets.dart';

class DeductionCard extends StatelessWidget {
  final Deduction deduction;
  final String? workerName;
  final bool isArabic;
  final String dateFormat;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const DeductionCard({
    super.key,
    required this.deduction,
    this.workerName,
    required this.isArabic,
    required this.dateFormat,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final s = AppStrings(isArabic ? 'ar' : 'en');
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dateText = TimeUtils.formatDate(deduction.dateAsDateTime, pattern: dateFormat);

    return GlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(14),
      borderColor: MeqatColors.danger.withValues(alpha: isDark ? 0.34 : 0.24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: MeqatColors.danger.withValues(alpha: isDark ? 0.22 : 0.12),
              borderRadius: BorderRadius.circular(13),
              border: Border.all(
                color: MeqatColors.danger.withValues(alpha: 0.28),
                width: 0.9,
              ),
            ),
            child: const Icon(
              Icons.remove_circle_outline_rounded,
              color: MeqatColors.danger,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '- ${TimeUtils.formatDuration(deduction.durationMinutes, isArabic: isArabic)}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: MeqatColors.danger,
                        ),
                      ),
                    ),
                    Text(
                      dateText,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.62),
                      ),
                    ),
                  ],
                ),
                if (workerName != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    workerName!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
                if (deduction.reason.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    deduction.reason,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
                if (deduction.notes != null && deduction.notes!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    deduction.notes!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.66),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (onEdit != null || onDelete != null)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onEdit != null)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: s.edit,
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 19),
                  ),
                if (onDelete != null)
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: s.delete,
                    onPressed: onDelete,
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      size: 19,
                      color: MeqatColors.danger,
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
