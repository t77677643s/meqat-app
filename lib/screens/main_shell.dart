import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_provider.dart';
import '../widgets/glass_widgets.dart';
import 'home_screen.dart';
import 'reports_screen.dart';
import 'settings_screen.dart';
import 'workers_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final s = provider.s;
    final currentIndex = provider.currentTab;

    const pages = [
      HomeScreen(),
      WorkersScreen(), // السجل (المواقع + العمال المسجلون)
      ReportsScreen(),
      SettingsScreen(),
    ];

    return GlassScaffoldBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOutCubic,
          child: IndexedStack(
            key: const ValueKey('meqat_shell_stack'),
            index: currentIndex,
            children: pages,
          ),
        ),
        bottomNavigationBar: GlassNavBar(
          currentIndex: currentIndex,
          onTap: (idx) => provider.setTab(idx),
          items: [
            GlassNavItem(
              icon: Icons.dashboard_outlined,
              selectedIcon: Icons.dashboard_rounded,
              label: s.navHome,
            ),
            GlassNavItem(
              icon: Icons.folder_shared_outlined,
              selectedIcon: Icons.folder_shared_rounded,
              label: s.navRecords,
            ),
            GlassNavItem(
              icon: Icons.bar_chart_outlined,
              selectedIcon: Icons.bar_chart_rounded,
              label: s.navReports,
            ),
            GlassNavItem(
              icon: Icons.settings_outlined,
              selectedIcon: Icons.settings_rounded,
              label: s.navSettings,
            ),
          ],
        ),
      ),
    );
  }
}
