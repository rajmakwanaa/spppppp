import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/space_scaffold.dart';
import '../../blocker/ui/blocker_tab.dart';
import '../../focus/ui/modern_dashboard_tab.dart';
import '../../stats/ui/enhanced_stats_tab.dart';
import '../../study_together/ui/study_together_tab.dart';
import '../../settings/ui/settings_tab.dart';

class HomeShellPage extends StatefulWidget {
  const HomeShellPage({super.key});

  @override
  State<HomeShellPage> createState() => _HomeShellPageState();
}

class _HomeShellPageState extends State<HomeShellPage> {
  final _controller = PageController();
  int _index = 0;

  static const _titles = [
    'Dashboard',
    'Blocker',
    'Study Together',
    'Stats',
    'Settings'
  ];

  void _go(int index) {
    setState(() => _index = index);
    _controller.animateToPage(index,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SpaceScaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: () => context.go('/home/profile'),
            icon: const Icon(Icons.person_outline),
          ),
          IconButton(
            tooltip: 'Start focus session',
            onPressed: () => context.go('/home/focus'),
            icon: const Icon(Icons.timer_outlined),
          ),
        ],
      ),
      body: PageView(
        controller: _controller,
        physics: const BouncingScrollPhysics(),
        onPageChanged: (i) => setState(() => _index = i),
        children: const [
          ModernDashboardTab(),
          BlockerTab(),
          StudyTogetherTab(),
          EnhancedStatsTab(),
          SettingsTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _go,
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.space_dashboard_outlined), label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.shield_outlined), label: 'Block'),
          NavigationDestination(
              icon: Icon(Icons.groups_rounded), label: 'Together'),
          NavigationDestination(
              icon: Icon(Icons.insights_outlined), label: 'Stats'),
          NavigationDestination(
              icon: Icon(Icons.tune_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}
