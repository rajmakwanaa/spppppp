import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/glass_card.dart';
import '../../blocker/data/blocker_providers.dart';
import '../../usage/data/usage_models.dart';
import '../../usage/data/usage_providers.dart';
import 'app_detail_page.dart';

class StatsTabRedesigned extends ConsumerStatefulWidget {
  const StatsTabRedesigned({super.key});

  @override
  ConsumerState<StatsTabRedesigned> createState() => _StatsTabRedesignedState();
}

class _StatsTabRedesignedState extends ConsumerState<StatsTabRedesigned> {
  DateTime _selectedDate = DateTime.now();
  int _selectedTab = 0;

  void _previousDay() {
    setState(
        () => _selectedDate = _selectedDate.subtract(const Duration(days: 1)));
    ref.invalidate(todayUsageProvider);
  }

  void _nextDay() {
    final tomorrow = _selectedDate.add(const Duration(days: 1));
    if (tomorrow.isAfter(DateTime.now())) return;
    setState(() => _selectedDate = tomorrow);
    ref.invalidate(todayUsageProvider);
  }

  bool get _isToday {
    final now = DateTime.now();
    return _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
  }

  String get _dateLabel {
    if (_isToday) return 'Today';
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    if (_selectedDate.year == yesterday.year &&
        _selectedDate.month == yesterday.month &&
        _selectedDate.day == yesterday.day) {
      return 'Yesterday';
    }
    return DateFormat('MMM dd').format(_selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    final usageAccess = ref.watch(hasUsageAccessProvider);
    final todayUsage = ref.watch(todayUsageProvider);
    final blockerState = ref.watch(blockerControllerProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: GlassCard(
            child: Row(
              children: [
                IconButton(
                    onPressed: _previousDay,
                    icon: const Icon(Icons.chevron_left)),
                Expanded(
                  child: Text(
                    _dateLabel,
                    textAlign: TextAlign.center,
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                    onPressed: _isToday ? null : _nextDay,
                    icon: const Icon(Icons.chevron_right)),
                IconButton(
                  onPressed: () {
                    ref.invalidate(hasUsageAccessProvider);
                    ref.invalidate(todayUsageProvider);
                  },
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: usageAccess.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (hasAccess) {
              if (!hasAccess && Platform.isAndroid) {
                return _buildNoAccessView();
              }
              return todayUsage.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('Error: $e')),
                data: (usage) {
                  if (usage == null) {
                    return const Center(child: Text('No usage data'));
                  }
                  return _buildUsageView(usage, blockerState);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildNoAccessView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.phone_android,
                size: 80,
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.5)),
            const SizedBox(height: 24),
            Text('Usage Access Required',
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              'Enable Usage Access to view your app usage statistics',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () =>
                  ref.read(usagePlatformProvider).openUsageAccessSettings(),
              icon: const Icon(Icons.settings),
              label: const Text('Open Settings'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUsageView(TodayUsage usage, BlockerState blockerState) {
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(todayUsageProvider),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          GlassCard(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _TabButton(
                      label: 'App Launches',
                      selected: _selectedTab == 0,
                      onTap: () => setState(() => _selectedTab = 0)),
                  _TabButton(
                      label: 'Browsing Time',
                      selected: _selectedTab == 1,
                      onTap: () => setState(() => _selectedTab = 1)),
                  _TabButton(
                      label: 'Screen Unlocks',
                      selected: _selectedTab == 2,
                      onTap: () => setState(() => _selectedTab = 2)),
                  _TabButton(
                      label: 'Usage Timeline',
                      selected: _selectedTab == 3,
                      onTap: () => setState(() => _selectedTab = 3)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (_selectedTab == 0) ..._buildAppLaunchesTab(usage),
          if (_selectedTab == 1)
            ..._buildBrowsingTimeTab(
                usage, AsyncValue.data(blockerState.accessibilityEnabled)),
          if (_selectedTab == 2) ..._buildScreenUnlocksTab(usage),
          if (_selectedTab == 3) _buildTimelineTab(usage),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  List<Widget> _buildAppLaunchesTab(TodayUsage usage) {
    return [
      _buildSummaryCard(
        icon: Icons.rocket_launch,
        count: '${usage.totalLaunches}',
        label: 'App Launch Count',
        values: usage.apps.take(10).map((a) => a.launches.toDouble()).toList(),
      ),
      const SizedBox(height: 16),
      _buildAppsList(usage),
    ];
  }

  List<Widget> _buildBrowsingTimeTab(
      TodayUsage usage, AsyncValue<bool> accessibilityEnabled) {
    return accessibilityEnabled.when(
      loading: () => [const Center(child: CircularProgressIndicator())],
      error: (_, __) => [const SizedBox()],
      data: (enabled) {
        if (!enabled) {
          return [_buildAccessibilityPermissionPrompt()];
        }
        return [
          _buildSummaryCard(
            icon: Icons.public,
            count: _formatDuration(usage.browsingTimeMs),
            label: 'Browsing Time',
            values:
                usage.domains.take(10).map((d) => d.timeMs.toDouble()).toList(),
          ),
          const SizedBox(height: 16),
          _buildDomainsList(usage),
        ];
      },
    );
  }

  List<Widget> _buildScreenUnlocksTab(TodayUsage usage) {
    return [
      _buildSummaryCard(
        icon: Icons.lock_open,
        count: '${usage.unlockCount}',
        label: 'Phone Unlock Count',
        values: [usage.unlockCount.toDouble()],
      ),
      const SizedBox(height: 16),
      _buildSessionLengthBreakdown(usage),
    ];
  }

  Widget _buildAccessibilityPermissionPrompt() {
    return GlassCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.settings_accessibility,
              size: 100, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 24),
          Text(
            'ACCESSIBILITY PERMISSION',
            style: Theme.of(context)
                .textTheme
                .headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            'Please grant accessibility permission to start tracking your web browsing stats.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: () async {
              await ref
                  .read(blockerControllerProvider.notifier)
                  .openAccessibilitySettings();
              await Future.delayed(const Duration(milliseconds: 500));
              await ref
                  .read(blockerControllerProvider.notifier)
                  .refreshAccessibility();
            },
            child: const Text('Tap To Grant'),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required IconData icon,
    required String count,
    required String label,
    required List<double> values,
  }) {
    return GlassCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon,
                    size: 32, color: Theme.of(context).colorScheme.primary),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(count,
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  Text(
                    label,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.7),
                        ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(height: 120, child: _buildSimpleBarChart(values)),
        ],
      ),
    );
  }

  Widget _buildSessionLengthBreakdown(TodayUsage usage) {
    final Map<String, int> buckets = {
      '2-3 min': 0,
      '3-5 min': 0,
      '5-10 min': 0,
      '10-15 min': 0,
      '15-20 min': 0,
      '20-30 min': 0,
      '30-45 min': 0,
      '45-60 min': 0,
      '>60 min': 0,
    };

    for (final seg in usage.timeline) {
      final min = seg.durationMs / 60000;
      if (min < 2) {
        continue;
      }
      if (min < 3) {
        buckets['2-3 min'] = buckets['2-3 min']! + 1;
      } else if (min < 5) {
        buckets['3-5 min'] = buckets['3-5 min']! + 1;
      } else if (min < 10) {
        buckets['5-10 min'] = buckets['5-10 min']! + 1;
      } else if (min < 15) {
        buckets['10-15 min'] = buckets['10-15 min']! + 1;
      } else if (min < 20) {
        buckets['15-20 min'] = buckets['15-20 min']! + 1;
      } else if (min < 30) {
        buckets['20-30 min'] = buckets['20-30 min']! + 1;
      } else if (min < 45) {
        buckets['30-45 min'] = buckets['30-45 min']! + 1;
      } else if (min < 60) {
        buckets['45-60 min'] = buckets['45-60 min']! + 1;
      } else {
        buckets['>60 min'] = buckets['>60 min']! + 1;
      }
    }

    final maxCount = buckets.values.reduce((a, b) => a > b ? a : b);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Session length breakdown',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...buckets.entries.toList().reversed.map((e) {
            final pct = maxCount > 0 ? e.value / maxCount : 0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  SizedBox(
                      width: 80,
                      child: Text(e.key,
                          style: Theme.of(context).textTheme.bodySmall)),
                  Expanded(
                    child: Stack(
                      children: [
                        Container(
                          height: 24,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        FractionallySizedBox(
                          widthFactor: pct.toDouble(),
                          child: Container(
                            height: 24,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 30,
                    child: Text('${e.value}',
                        textAlign: TextAlign.right,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _formatDuration(int ms) {
    final s = (ms / 1000).round();
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    if (h > 0) return '${h}h ${m}m';
    if (m > 0) return '${m}m';
    return '${s}s';
  }

  Widget _buildSimpleBarChart(List<double> values) {
    if (values.isEmpty) return const SizedBox();
    final maxValue = values.reduce((a, b) => a > b ? a : b);
    if (maxValue == 0) return const SizedBox();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: values.map((v) {
        final h = (v / maxValue) * 100;
        return Container(
          width: 20,
          height: h.clamp(4, 100),
          decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(4)),
        );
      }).toList(),
    );
  }

  Widget _buildAppsList(TodayUsage usage) {
    if (usage.apps.isEmpty) {
      return const GlassCard(child: Text('No app usage data'));
    }
    final maxLaunches = usage.apps.first.launches;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Usage Overview',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...usage.apps.take(10).map((app) {
            final infoAsync = ref.watch(appInfoProvider(app.packageName));
            return InkWell(
              onTap: () {
                // Navigate to detail page
                infoAsync.whenData((info) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AppDetailPage(
                        app: app,
                        appName: info.name,
                        appIcon: info.iconBytes,
                        date: _selectedDate,
                      ),
                    ),
                  );
                });
              },
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    infoAsync.when(
                      loading: () => const CircleAvatar(
                          child: SizedBox(
                              width: 20,
                              height: 20,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2))),
                      error: (_, __) =>
                          const CircleAvatar(child: Icon(Icons.apps)),
                      data: (info) => info.iconBytes == null
                          ? const CircleAvatar(child: Icon(Icons.apps))
                          : CircleAvatar(
                              backgroundImage: MemoryImage(info.iconBytes!)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: infoAsync.when(
                                  loading: () => Text(app.packageName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  error: (_, __) => Text(app.packageName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  data: (info) => Text(info.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600)),
                                ),
                              ),
                              Text('${app.launches} launches',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.6))),
                            ],
                          ),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: maxLaunches > 0
                                  ? app.launches / maxLaunches
                                  : 0,
                              minHeight: 8,
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Theme.of(context).colorScheme.primary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.chevron_right,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDomainsList(TodayUsage usage) {
    if (usage.domains.isEmpty) {
      return GlassCard(
          child: Text('No browsing data',
              style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6))));
    }
    final maxTime = usage.domains.first.timeMs;
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Usage Overview',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...usage.domains.take(10).map((d) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.2),
                    child: Icon(Icons.public,
                        color: Theme.of(context).colorScheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                                child: Text(d.domain,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600))),
                            Text(_formatDuration(d.timeMs),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.6))),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: maxTime > 0 ? d.timeMs / maxTime : 0,
                            minHeight: 8,
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .surfaceContainerHighest,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                Theme.of(context).colorScheme.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTimelineTab(TodayUsage usage) {
    if (usage.timeline.isEmpty) {
      return GlassCard(
          child: Center(
              child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text('No timeline data',
                      style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6))))));
    }
    final reversed = usage.timeline.reversed.toList();
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(DateFormat('dd MMM yyyy').format(_selectedDate),
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...reversed.take(50).map((seg) {
            final start = DateTime.fromMillisecondsSinceEpoch(seg.startMs);
            final infoAsync = ref.watch(appInfoProvider(seg.packageName));
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      infoAsync.when(
                        loading: () => const CircleAvatar(
                            radius: 20,
                            child: SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))),
                        error: (_, __) => const CircleAvatar(
                            radius: 20, child: Icon(Icons.apps)),
                        data: (info) => info.iconBytes == null
                            ? const CircleAvatar(
                                radius: 20, child: Icon(Icons.apps))
                            : CircleAvatar(
                                radius: 20,
                                backgroundImage: MemoryImage(info.iconBytes!)),
                      ),
                      if (reversed.last != seg)
                        Container(
                          width: 2,
                          height: 40,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          decoration: BoxDecoration(
                              color:
                                  Theme.of(context).colorScheme.outlineVariant),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        infoAsync.when(
                          loading: () => Text(seg.packageName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          error: (_, __) => Text(seg.packageName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          data: (info) => Text(info.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 16)),
                        ),
                        const SizedBox(height: 4),
                        Text(DateFormat('hh:mm a').format(start),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface
                                        .withValues(alpha: 0.6))),
                      ],
                    ),
                  ),
                  Text(_formatDuration(seg.durationMs),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold)),
                ],
              ),
            );
          }),
          if (reversed.length > 50)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Center(
                  child: Text('Showing 50 most recent',
                      style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.5),
                          fontSize: 12))),
            ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TabButton(
      {required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: selected
              ? Theme.of(context).colorScheme.primary
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            color: selected
                ? Theme.of(context).colorScheme.onPrimary
                : Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
