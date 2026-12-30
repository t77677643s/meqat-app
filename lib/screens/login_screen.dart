import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../providers/app_provider.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/meqat_logo.dart';
import 'main_shell.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _busy = false;

  Future<void> _handleGoogleSignIn() async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    setState(() => _busy = true);
    final result = await provider.signInWithGoogle(migrateGuestData: true);
    if (!mounted) return;
    setState(() => _busy = false);

    if (result.success) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const MainShell()),
      );
      return;
    }

    if (result.cancelled) return;

    if (result.firebaseNotConfigured) {
      await showGlassDialog<void>(
        context: context,
        title: Row(
          children: [
            const Icon(Icons.cloud_off_rounded, color: MeqatColors.accent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(s.firebaseMissingTitle, style: const TextStyle(fontSize: 16)),
            ),
          ],
        ),
        content: Text(s.firebaseMissingBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.close),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _handleGuestLogin();
            },
            child: Text(s.guestMode),
          ),
        ],
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.errorMessage ?? 'Sign-in error')),
    );
  }

  Future<void> _handleGuestLogin() async {
    setState(() => _busy = true);
    await context.read<AppProvider>().continueAsGuest();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return GlassScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: GlassCard(
                    borderRadius: 20,
                    padding: EdgeInsets.zero,
                    child: TextButton.icon(
                      onPressed: () =>
                          provider.setLanguage(provider.isAr ? 'en' : 'ar'),
                      icon: const Icon(Icons.language_rounded, size: 18),
                      label: Text(provider.isAr ? 'English' : 'العربية'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                GlassHeroCard(
                  padding: const EdgeInsets.symmetric(vertical: 34, horizontal: 20),
                  borderRadius: 30,
                  child: Column(
                    children: [
                      const MeqatLogo(size: 86, borderRadius: 22, lightText: true),
                      const SizedBox(height: 18),
                      Text(
                        s.welcomeTitle,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.welcomeSubtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Colors.white.withValues(alpha: 0.88),
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _FeatureTile(
                        icon: Icons.home_work_outlined,
                        color: MeqatColors.info,
                        title: s.tr('تنظيم المواقع والعمال', 'Sites & Workers Organization'),
                        subtitle: s.tr(
                          'أنشئ مواقع العمل وأضف العمال وفتراتهم بسهولة داخل السجل',
                          'Create work sites, assign workers, and manage shifts inside Records',
                        ),
                      ),
                      const Divider(height: 22),
                      _FeatureTile(
                        icon: Icons.touch_app_rounded,
                        color: MeqatColors.primary,
                        title: s.tr('تسجيل وقت بضغطة زر', 'One-Tap Clock In / Out'),
                        subtitle: s.tr(
                          'تسجيل الوقت الفعلي مع تحديد الفترة تلقائياً (العصر، المغرب، الليل...)',
                          'Real-time phone clock with automatic time-of-day periods',
                        ),
                      ),
                      const Divider(height: 22),
                      _FeatureTile(
                        icon: Icons.calculate_rounded,
                        color: MeqatColors.accent,
                        title: s.tr('حساب دقيق بالساعة والدقيقة', 'Exact Hour & Minute Math'),
                        subtitle: s.tr(
                          'دعم العمل بعد منتصف الليل وطرح الخصومات وتصدير PDF وExcel',
                          'Cross-midnight shift support, deductions, and PDF/Excel export',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                FilledButton.icon(
                  onPressed: _busy ? null : _handleGoogleSignIn,
                  style: FilledButton.styleFrom(
                    backgroundColor: isDark ? Colors.white : MeqatColors.lightText,
                    foregroundColor: isDark ? MeqatColors.lightText : Colors.white,
                    minimumSize: const Size.fromHeight(54),
                  ),
                  icon: const Icon(Icons.g_mobiledata_rounded, size: 28),
                  label: Text(s.signInGoogle),
                ),
                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: _busy ? null : _handleGuestLogin,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(54),
                  ),
                  icon: const Icon(Icons.person_outline_rounded),
                  label: Text(s.continueGuest),
                ),
                const SizedBox(height: 14),

                Text(
                  s.guestNotice,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                    height: 1.45,
                  ),
                ),
                if (!provider.isFirebaseConfigured) ...[
                  const SizedBox(height: 14),
                  GlassCard(
                    borderRadius: 16,
                    padding: const EdgeInsets.all(12),
                    tintColor: MeqatColors.accent.withValues(alpha: 0.14),
                    borderColor: MeqatColors.accent.withValues(alpha: 0.45),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.info_outline_rounded,
                            color: MeqatColors.accent, size: 19),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.tr(
                              'ملاحظة: تسجيل الدخول بـ Google جاهز برمجياً وينتظر إضافة ملف google-services.json من Firebase لتفعيله سحابياً. وضع الزائر يعمل بالكامل الآن.',
                              'Note: Google Sign-In is wired and ready; add Firebase google-services.json to enable cloud login. Guest mode works fully now.',
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _FeatureTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: color.withValues(alpha: 0.25),
            ),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
