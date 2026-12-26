import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../core/theme.dart';

/// Displays the custom Meqat app emblem & optional bilingual wordmark.
class MeqatLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final bool showSubtitle;
  final bool isArabic;
  final bool lightText;
  final double borderRadius;

  const MeqatLogo({
    super.key,
    this.size = 56,
    this.showText = false,
    this.showSubtitle = false,
    this.isArabic = true,
    this.lightText = false,
    this.borderRadius = 16,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = lightText
        ? Colors.white
        : (isDark ? MeqatColors.darkText : MeqatColors.primaryDark);
    final subColor = lightText
        ? Colors.white.withValues(alpha: 0.85)
        : (isDark ? MeqatColors.darkTextMuted : MeqatColors.lightTextMuted);

    final iconWidget = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: MeqatColors.primary.withValues(alpha: lightText ? 0.35 : 0.18),
            blurRadius: size * 0.25,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: Image.asset(
          'assets/images/meqat_icon.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
        ),
      ),
    );

    if (!showText) return iconWidget;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        iconWidget,
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  isArabic ? AppConstants.appNameAr : AppConstants.appNameEn,
                  style: TextStyle(
                    fontSize: size * 0.44,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                    height: 1.1,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  isArabic ? AppConstants.appNameEn : AppConstants.appNameAr,
                  style: TextStyle(
                    fontSize: size * 0.26,
                    fontWeight: FontWeight.w600,
                    color: MeqatColors.accent,
                    height: 1.1,
                  ),
                ),
              ],
            ),
            if (showSubtitle) ...[
              const SizedBox(height: 2),
              Text(
                isArabic ? AppConstants.appTaglineAr : AppConstants.appTaglineEn,
                style: TextStyle(
                  fontSize: 12,
                  color: subColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
