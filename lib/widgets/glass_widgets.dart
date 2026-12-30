import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Rich ambient liquid-glass backdrop with soft emerald, aqua, and warm amber
/// light orbs that refract gracefully through frosted glass cards and bars.
class GlassScaffoldBackground extends StatelessWidget {
  final Widget child;
  const GlassScaffoldBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: isDark
                      ? const [
                          Color(0xFF06161B),
                          Color(0xFF0A1E24),
                          Color(0xFF061216),
                        ]
                      : const [
                          Color(0xFFDCF0F1),
                          Color(0xFFEFF7F8),
                          Color(0xFFD6ECEB),
                        ],
                ),
              ),
              child: Stack(
                children: [
                  // Top-right luminous emerald orb
                  Positioned(
                    top: -90,
                    right: -70,
                    child: _GlowOrb(
                      size: 290,
                      color: isDark
                          ? const Color(0xFF14B8A6).withValues(alpha: 0.24)
                          : const Color(0xFF0D9488).withValues(alpha: 0.24),
                    ),
                  ),
                  // Mid-left warm amber highlight orb
                  Positioned(
                    top: 230,
                    left: -100,
                    child: _GlowOrb(
                      size: 260,
                      color: isDark
                          ? const Color(0xFFE0A22E).withValues(alpha: 0.14)
                          : const Color(0xFFE8B143).withValues(alpha: 0.20),
                    ),
                  ),
                  // Bottom-right soft cyan/aqua orb
                  Positioned(
                    bottom: -80,
                    right: -60,
                    child: _GlowOrb(
                      size: 310,
                      color: isDark
                          ? const Color(0xFF0E7490).withValues(alpha: 0.22)
                          : const Color(0xFF2DD4BF).withValues(alpha: 0.22),
                    ),
                  ),
                  // Subtle center mist orb
                  Positioned(
                    bottom: 180,
                    left: 60,
                    child: _GlowOrb(
                      size: 180,
                      color: isDark
                          ? const Color(0xFF14918B).withValues(alpha: 0.11)
                          : const Color(0xFF7DD3FC).withValues(alpha: 0.18),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

class _GlowOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _GlowOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color,
            color.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 1.0],
        ),
      ),
    );
  }
}

/// Core frosted liquid-glass surface with backdrop blur, specular top sheen,
/// soft rim border, and subtle elevation shadow.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blurSigma;
  final Color? tintColor;
  final Color? borderColor;
  final double borderWidth;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 22,
    this.blurSigma = 16,
    this.tintColor,
    this.borderColor,
    this.borderWidth = 1.15,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);

    final baseStart = tintColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.11)
            : Colors.white.withValues(alpha: 0.68));
    final baseEnd = tintColor != null
        ? tintColor!.withValues(alpha: (tintColor!.a * 0.55).clamp(0.0, 1.0))
        : (isDark
            ? const Color(0xFF0E2930).withValues(alpha: 0.48)
            : Colors.white.withValues(alpha: 0.38));

    final rimColor = borderColor ??
        (isDark
            ? Colors.white.withValues(alpha: 0.16)
            : Colors.white.withValues(alpha: 0.78));

    final innerContent = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [baseStart, baseEnd],
        ),
        border: Border.all(color: rimColor, width: borderWidth),
      ),
      child: child,
    );

    final blurred = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
        child: (onTap != null || onLongPress != null)
            ? Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: radius,
                  onTap: onTap,
                  onLongPress: onLongPress,
                  splashColor: (isDark ? MeqatColors.tealMint : MeqatColors.primary)
                      .withValues(alpha: 0.12),
                  highlightColor: Colors.white.withValues(alpha: isDark ? 0.05 : 0.18),
                  child: innerContent,
                ),
              )
            : innerContent,
      ),
    );

    return Container(
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: isDark
                ? Colors.black.withValues(alpha: 0.32)
                : const Color(0xFF0A4D4E).withValues(alpha: 0.08),
            blurRadius: 22,
            offset: const Offset(0, 8),
            spreadRadius: -2,
          ),
        ],
      ),
      child: blurred,
    );
  }
}

/// Deep emerald liquid-glass hero panel for totals, splash highlights, and login.
class GlassHeroCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const GlassHeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.borderRadius = 26,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: MeqatColors.primaryDark.withValues(alpha: isDark ? 0.45 : 0.25),
            blurRadius: 26,
            offset: const Offset(0, 12),
            spreadRadius: -4,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: radius,
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: isDark
                    ? [
                        const Color(0xFF105254).withValues(alpha: 0.85),
                        const Color(0xFF072A2E).withValues(alpha: 0.88),
                      ]
                    : [
                        const Color(0xFF0E7C7B).withValues(alpha: 0.90),
                        const Color(0xFF084B4D).withValues(alpha: 0.92),
                      ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.28),
                width: 1.2,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Frosted pill / badge for site numbers, statuses, durations, and tags.
class GlassPill extends StatelessWidget {
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const GlassPill({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    this.borderRadius = 20,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = color ?? (isDark ? MeqatColors.tealMint : MeqatColors.primary);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: isDark ? 0.20 : 0.12),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: tint.withValues(alpha: isDark ? 0.35 : 0.24),
          width: 0.9,
        ),
      ),
      child: child,
    );
  }
}

/// Frosted translucent modal bottom sheet wrapper for consistent Glassmorphism.
Future<T?> showGlassModalSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.36),
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [
                        const Color(0xFF10282E).withValues(alpha: 0.88),
                        const Color(0xFF0A1B20).withValues(alpha: 0.94),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.88),
                        const Color(0xFFEAF5F5).withValues(alpha: 0.92),
                      ],
              ),
              border: Border(
                top: BorderSide(
                  color: Colors.white.withValues(alpha: isDark ? 0.22 : 0.85),
                  width: 1.2,
                ),
              ),
            ),
            child: builder(ctx),
          ),
        ),
      );
    },
  );
}

/// Frosted glass dialog helper matching the app-wide liquid-glass design.
Future<T?> showGlassDialog<T>({
  required BuildContext context,
  required Widget title,
  required Widget content,
  required List<Widget> actions,
}) {
  return showDialog<T>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (ctx) {
      final isDark = Theme.of(ctx).brightness == Brightness.dark;
      return Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(26),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: isDark
                      ? [
                          const Color(0xFF132E34).withValues(alpha: 0.88),
                          const Color(0xFF0B1C20).withValues(alpha: 0.94),
                        ]
                      : [
                          Colors.white.withValues(alpha: 0.90),
                          const Color(0xFFEAF4F5).withValues(alpha: 0.88),
                        ],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: isDark ? 0.20 : 0.85),
                  width: 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 28,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DefaultTextStyle(
                    style: Theme.of(ctx).textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                    child: title,
                  ),
                  const SizedBox(height: 12),
                  DefaultTextStyle(
                    style: Theme.of(ctx).textTheme.bodyMedium!.copyWith(
                          height: 1.5,
                        ),
                    child: content,
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    alignment: WrapAlignment.end,
                    spacing: 8,
                    runSpacing: 8,
                    children: actions,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// Floating circular frosted-glass FAB with luminous specular gradient rim.
class GlassFloatingButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String tooltip;
  final IconData icon;

  const GlassFloatingButton({
    super.key,
    required this.onPressed,
    required this.tooltip,
    this.icon = Icons.add_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Tooltip(
      message: tooltip,
      child: Container(
        width: 62,
        height: 62,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: (isDark ? MeqatColors.tealMint : MeqatColors.primary)
                  .withValues(alpha: 0.42),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPressed,
                child: Ink(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: isDark
                          ? [
                              MeqatColors.tealMint.withValues(alpha: 0.92),
                              MeqatColors.primary.withValues(alpha: 0.95),
                            ]
                          : [
                              MeqatColors.primaryLight.withValues(alpha: 0.94),
                              MeqatColors.primaryDark.withValues(alpha: 0.96),
                            ],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    icon,
                    color: isDark ? const Color(0xFF04201E) : Colors.white,
                    size: 32,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Floating frosted-glass bottom navigation dock for the 4 main sections.
class GlassNavItem {
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  const GlassNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

class GlassNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<GlassNavItem> items;

  const GlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? MeqatColors.tealMint : MeqatColors.primary;
    final inactiveColor = isDark ? MeqatColors.darkTextMuted : MeqatColors.lightTextMuted;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withValues(alpha: 0.45)
                    : const Color(0xFF0A4D4E).withValues(alpha: 0.14),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: LinearGradient(
                    begin: Alignment.topRight,
                    end: Alignment.bottomLeft,
                    colors: isDark
                        ? [
                            const Color(0xFF132E34).withValues(alpha: 0.72),
                            const Color(0xFF0B1E23).withValues(alpha: 0.80),
                          ]
                        : [
                            Colors.white.withValues(alpha: 0.76),
                            Colors.white.withValues(alpha: 0.56),
                          ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: isDark ? 0.20 : 0.84),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  children: List.generate(items.length, (idx) {
                    final item = items[idx];
                    final selected = idx == currentIndex;
                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTap(idx),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          margin: const EdgeInsets.symmetric(horizontal: 2),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: selected
                                ? activeColor.withValues(alpha: isDark ? 0.20 : 0.14)
                                : Colors.transparent,
                            border: selected
                                ? Border.all(
                                    color: activeColor.withValues(alpha: isDark ? 0.34 : 0.20),
                                    width: 1,
                                  )
                                : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                selected ? item.selectedIcon : item.icon,
                                size: 22,
                                color: selected ? activeColor : inactiveColor,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: MeqatTheme.fontFamily,
                                  fontSize: 11.5,
                                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                  color: selected ? activeColor : inactiveColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Translucent glass top AppBar that integrates seamlessly with GlassScaffoldBackground.
class GlassAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Widget title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool centerTitle;

  const GlassAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
    this.centerTitle = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: centerTitle,
      leading: leading,
      title: title,
      actions: actions,
    );
  }
}
