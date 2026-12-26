import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants.dart';
import '../core/theme.dart';
import '../core/time_utils.dart';
import '../providers/app_provider.dart';
import '../widgets/meqat_logo.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;

  Future<void> _linkGoogle() async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    setState(() => _busy = true);
    final res = await provider.signInWithGoogle(migrateGuestData: true);
    if (!mounted) return;
    setState(() => _busy = false);

    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: MeqatColors.success,
          content: Text(s.tr(
            'تم ربط حساب Google ونقل بياناتك المحلية بنجاح!',
            'Google account linked and local data transferred!',
          )),
        ),
      );
      return;
    }
    if (res.cancelled) return;
    if (res.firebaseNotConfigured) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(s.firebaseMissingTitle),
          content: Text(s.firebaseMissingBody),
          actions: [
            FilledButton(onPressed: () => Navigator.pop(ctx), child: Text(s.ok)),
          ],
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(res.errorMessage ?? 'Error')),
    );
  }

  Future<void> _syncNow() async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    final res = await provider.syncNow();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: res.success ? MeqatColors.success : MeqatColors.accent,
        content: Text(
          res.success
              ? s.tr(
                  'تمت المزامنة: رفع ${res.uploaded} • تحميل ${res.downloaded}',
                  'Synced: ↑${res.uploaded} • ↓${res.downloaded}',
                )
              : (res.message ?? s.offline),
        ),
      ),
    );
  }

  Future<void> _backupJson() async {
    final provider = context.read<AppProvider>();
    setState(() => _busy = true);
    try {
      await provider.exportBackupJson();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(provider.s.exportSuccess)),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: MeqatColors.danger, content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreJson() async {
    final provider = context.read<AppProvider>();
    setState(() => _busy = true);
    try {
      final count = await provider.importBackupJson();
      if (mounted && count != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: MeqatColors.success,
            content: Text('${provider.s.importSuccess} ($count)'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: MeqatColors.danger, content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _editDefaultHourlyRate() async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    final ctrl = TextEditingController(
      text: provider.settings.defaultHourlyRate > 0
          ? provider.settings.defaultHourlyRate.toString()
          : '',
    );
    final result = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.defaultHourlyRate),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: AppConstants.currencyByCode(provider.settings.currencyCode)
                .symbol(provider.isAr),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, double.tryParse(ctrl.text.trim()) ?? 0),
            child: Text(s.save),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (result != null) await provider.setDefaultHourlyRate(result);
  }

  Future<void> _confirmClearLocalData() async {
    final provider = context.read<AppProvider>();
    final s = provider.s;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.deleteAllData),
        content: Text(s.tr(
          'سيتم حذف جميع العمال والسجلات والخصومات المحفوظة محلياً نهائياً. يُنصح بأخذ نسخة احتياطية أولاً.',
          'This permanently deletes all local workers, work logs, and deductions. Consider exporting a backup first.',
        )),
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
    if (ok == true) await provider.clearAllLocalData();
  }

  Future<void> _signOut() async {
    await context.read<AppProvider>().signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final isAr = provider.isAr;
    final settings = provider.settings;
    final theme = Theme.of(context);
    final currency = AppConstants.currencyByCode(settings.currencyCode);

    return Scaffold(
      appBar: AppBar(title: Text(s.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 32),
        children: [
          if (_busy)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: LinearProgressIndicator(),
            ),

          // ACCOUNT & SYNC
          _SectionTitle(s.accountSection),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: provider.isSignedInWithGoogle
                        ? MeqatColors.success.withValues(alpha: 0.14)
                        : theme.colorScheme.primary.withValues(alpha: 0.12),
                    child: Icon(
                      provider.isSignedInWithGoogle
                          ? Icons.verified_user_rounded
                          : Icons.person_outline_rounded,
                      color: provider.isSignedInWithGoogle
                          ? MeqatColors.success
                          : theme.colorScheme.primary,
                    ),
                  ),
                  title: Text(
                    provider.isSignedInWithGoogle
                        ? (provider.userDisplayName ?? provider.userEmail ?? s.cloudAccount)
                        : s.guestMode,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    provider.isSignedInWithGoogle
                        ? (provider.userEmail ?? s.cloudAccount)
                        : s.tr('البيانات محفوظة محلياً على هذا الهاتف', 'Stored locally on this device'),
                  ),
                ),
                const Divider(),
                if (!provider.isSignedInWithGoogle)
                  ListTile(
                    leading: const Icon(Icons.link_rounded, color: MeqatColors.primary),
                    title: Text(s.linkGoogle),
                    subtitle: !provider.isFirebaseConfigured
                        ? Text(
                            s.tr('يتطلب إعداد google-services.json', 'Requires Firebase setup'),
                            style: const TextStyle(color: MeqatColors.accent, fontSize: 12),
                          )
                        : null,
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: _busy ? null : _linkGoogle,
                  )
                else ...[
                  ListTile(
                    leading: Icon(
                      provider.isSyncing ? Icons.sync_rounded : Icons.cloud_sync_outlined,
                      color: MeqatColors.primary,
                    ),
                    title: Text(s.syncNow),
                    subtitle: Text(
                      settings.lastSyncAt != null
                          ? '${s.lastSync}: ${TimeUtils.formatDate(settings.lastSyncAt!, pattern: settings.dateFormat)} ${TimeUtils.formatClockOnly(settings.lastSyncAt!)}'
                          : s.neverSynced,
                    ),
                    trailing: provider.pendingSyncCount > 0
                        ? Badge(
                            label: Text('${provider.pendingSyncCount}'),
                            child: const Icon(Icons.upload_outlined),
                          )
                        : const Icon(Icons.check_circle_outline_rounded,
                            color: MeqatColors.success),
                    onTap: provider.isSyncing ? null : _syncNow,
                  ),
                  const Divider(),
                ],
                ListTile(
                  leading: Icon(
                    provider.isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                    color: provider.isOnline ? MeqatColors.success : MeqatColors.accent,
                  ),
                  title: Text(provider.isOnline ? s.online : s.offline),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          _SectionTitle(s.backupSection),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.backup_outlined, color: MeqatColors.primary),
                  title: Text(s.backupJson),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _busy ? null : _backupJson,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.restore_rounded, color: MeqatColors.info),
                  title: Text(s.restoreJson),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _busy ? null : _restoreJson,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete_sweep_outlined, color: MeqatColors.danger),
                  title: Text(s.deleteAllData,
                      style: const TextStyle(color: MeqatColors.danger)),
                  onTap: _confirmClearLocalData,
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          _SectionTitle(s.appearanceSection),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.language, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'ar', label: Text('العربية')),
                      ButtonSegment(value: 'en', label: Text('English')),
                    ],
                    selected: {settings.languageCode},
                    onSelectionChanged: (set) => provider.setLanguage(set.first),
                  ),
                  const SizedBox(height: 16),
                  Text(s.theme, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  SegmentedButton<ThemeMode>(
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: const Icon(Icons.light_mode_outlined, size: 17),
                        label: Text(s.lightMode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: const Icon(Icons.dark_mode_outlined, size: 17),
                        label: Text(s.darkMode),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: const Icon(Icons.brightness_auto_outlined, size: 17),
                        label: Text(s.systemMode),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (set) => provider.setThemeMode(set.first),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),
          _SectionTitle(s.regionalSection),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.currency_exchange_rounded),
                  title: Text(s.currency),
                  subtitle: Text('${currency.name(isAr)} (${currency.symbol(isAr)})'),
                  trailing: DropdownButton<String>(
                    value: settings.currencyCode,
                    underline: const SizedBox.shrink(),
                    items: AppConstants.currencies
                        .map(
                          (c) => DropdownMenuItem(
                            value: c.code,
                            child: Text('${c.code} (${c.symbol(isAr)})'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) provider.setCurrency(v);
                    },
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: Text(s.dateFormat),
                  trailing: DropdownButton<String>(
                    value: settings.dateFormat,
                    underline: const SizedBox.shrink(),
                    items: AppConstants.dateFormats
                        .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) provider.setDateFormat(v);
                    },
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.payments_outlined),
                  title: Text(s.defaultHourlyRate),
                  subtitle: Text(
                    settings.defaultHourlyRate > 0
                        ? '${settings.defaultHourlyRate} ${currency.symbol(isAr)} / ${isAr ? "ساعة" : "hr"}'
                        : s.tr('غير محدد (اختياري)', 'Not set (optional)'),
                  ),
                  trailing: const Icon(Icons.edit_outlined, size: 19),
                  onTap: _editDefaultHourlyRate,
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),
          _SectionTitle(s.aboutSection),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  MeqatLogo(
                    size: 52,
                    borderRadius: 14,
                    showText: true,
                    showSubtitle: true,
                    isArabic: isAr,
                  ),
                  const Spacer(),
                  Text(
                    'v${AppConstants.appVersion}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 18),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: MeqatColors.danger,
              side: const BorderSide(color: MeqatColors.danger),
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: _signOut,
            icon: const Icon(Icons.logout_rounded),
            label: Text(provider.isSignedInWithGoogle ? s.signOut : s.switchAccount),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 6, bottom: 8),
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
