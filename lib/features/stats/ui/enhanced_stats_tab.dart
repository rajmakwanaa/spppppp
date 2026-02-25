import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../usage/data/usage_models.dart';
import '../../usage/data/usage_providers.dart';

class EnhancedStatsTab extends ConsumerStatefulWidget {
  const EnhancedStatsTab({super.key});

  @override
  ConsumerState<EnhancedStatsTab> createState() => _EnhancedStatsTabState();
}

class _EnhancedStatsTabState extends ConsumerState<EnhancedStatsTab>
    with AutomaticKeepAliveClientMixin {
  DateTime _selectedDate = DateTime.now();

  @override
  bool get wantKeepAlive => true;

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
    return DateFormat('MMM dd, yyyy').format(_selectedDate);
  }

  String _formatDuration(int ms) {
    final s = (ms / 1000).round();
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    if (h > 0) return '${h}h ${m}m';
    if (m > 0) return '${m}m';
    return '${s}s';
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (!Platform.isAndroid) {
      return const Center(
        child: Text('Stats are only available on Android'),
      );
    }

    final usageAccess = ref.watch(hasUsageAccessProvider);

    return Column(
      children: [
        _buildDateSelector(context),
        Expanded(
          child: usageAccess.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: $e'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(hasUsageAccessProvider);
                      ref.invalidate(todayUsageProvider);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
            data: (hasAccess) {
              if (!hasAccess) {
                return _buildNoAccessView(context);
              }

              final todayUsage = ref.watch(todayUsageProvider);
              return todayUsage.when(
                loading: () => const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Loading usage data...'),
                    ],
                  ),
                ),
                error: (e, _) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Error loading data: $e'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.invalidate(todayUsageProvider),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
                data: (usage) {
                  if (usage == null) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.info_outline, size: 48),
                          const SizedBox(height: 16),
                          const Text('No usage data available'),
                          const SizedBox(height: 8),
                          const Text('Use your phone for a few minutes'),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => ref.invalidate(todayUsageProvider),
                            child: const Text('Refresh'),
                          ),
                        ],
                      ),
                    );
                  }
                  return _buildStatsContent(context, usage);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDateSelector(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: GlassCard(
        child: Row(
          children: [
            IconButton(
              onPressed: _previousDay,
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                _dateLabel,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            IconButton(
              onPressed: _isToday ? null : _nextDay,
              icon: const Icon(Icons.chevron_right),
            ),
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
    );
  }

  Widget _buildNoAccessView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.phone_android,
              size: 80,
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 24),
            Text(
              'Usage Access Required',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Enable Usage Access to view detailed statistics',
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

  Widget _buildStatsContent(BuildContext context, TodayUsage usage) {
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(todayUsageProvider),
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _buildOverviewCards(context, usage),
          const SizedBox(height: 16),
          _buildScreenTimeSection(context, usage),
          const SizedBox(height: 16),
          _buildAppLaunchesSection(context, usage),
          const SizedBox(height: 16),
          _buildBrowsingTimeSection(context, usage),
          const SizedBox(height: 16),
          _buildUnlocksSection(context, usage),
          const SizedBox(height: 16),
          _buildTimelineSection(context, usage),
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildOverviewCards(BuildContext context, TodayUsage usage) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily Overview',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _buildMetricCard(
                context,
                icon: Icons.phone_android,
                label: 'Screen Time',
                value: _formatDuration(usage.screenTimeMs),
                color: Colors.blue,
              ),
              _buildMetricCard(
                context,
                icon: Icons.rocket_launch,
                label: 'App Launches',
                value: '${usage.totalLaunches}',
                color: Colors.green,
              ),
              _buildMetricCard(
                context,
                icon: Icons.lock_open,
                label: 'Unlocks',
                value: '${usage.unlockCount}',
                color: Colors.orange,
              ),
              _buildMetricCard(
                context,
                icon: Icons.public,
                label: 'Browsing',
                value: _formatDuration(usage.browsingTimeMs),
                color: Colors.purple,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      width: (MediaQuery.of(context).size.width - 60) / 2,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildScreenTimeSection(BuildContext context, TodayUsage usage) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.phone_android,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Screen Time',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.blue.withValues(alpha: 0.2),
                  Colors.blue.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  _formatDuration(usage.screenTimeMs),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                ),
                Text(
                  'Total screen time today',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildHourlyBreakdown(context, usage),
        ],
      ),
    );
  }

  Widget _buildHourlyBreakdown(BuildContext context, TodayUsage usage) {
    final hourlyMinutes = List<double>.filled(24, 0);
    for (final seg in usage.timeline) {
      var start = DateTime.fromMillisecondsSinceEpoch(seg.startMs);
      final end = DateTime.fromMillisecondsSinceEpoch(seg.endMs);
      while (start.isBefore(end)) {
        final nextHour =
            DateTime(start.year, start.month, start.day, start.hour + 1);
        final sliceEnd = nextHour.isBefore(end) ? nextHour : end;
        final dur = sliceEnd.difference(start).inMinutes;
        if (dur > 0) hourlyMinutes[start.hour] += dur;
        start = sliceEnd;
      }
    }

    final maxMinutes = hourlyMinutes.reduce((a, b) => a > b ? a : b);
    if (maxMinutes == 0) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Hourly breakdown',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(24, (i) {
              final height = maxMinutes > 0
                  ? (hourlyMinutes[i] / maxMinutes) * 100.0
                  : 0.0;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 1),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        height: height.clamp(2.0, 100.0),
                        decoration: BoxDecoration(
                          color: Colors.blue,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 4),
                      if (i % 6 == 0)
                        Text(
                          '$i',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildAppLaunchesSection(BuildContext context, TodayUsage usage) {
    if (usage.apps.isEmpty) return const SizedBox();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.rocket_launch,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'App Launches',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${usage.totalLaunches} total app launches today',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
          ),
          const SizedBox(height: 16),
          ...usage.apps.take(10).map((app) {
            final infoAsync = ref.watch(appInfoProvider(app.packageName));
            return infoAsync.when(
              loading: () => const ListTile(
                leading: CircleAvatar(
                    child: CircularProgressIndicator(strokeWidth: 2)),
                title: Text('Loading...'),
              ),
              error: (_, __) => ListTile(
                leading: const CircleAvatar(child: Icon(Icons.apps)),
                title: Text(app.packageName,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                    '${app.launches} launches • ${_formatDuration(app.timeMs)}'),
              ),
              data: (info) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: info.iconBytes == null
                    ? const CircleAvatar(child: Icon(Icons.apps))
                    : CircleAvatar(
                        backgroundImage: MemoryImage(info.iconBytes!)),
                title: Text(
                  info.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                    '${app.launches} launches • ${_formatDuration(app.timeMs)}'),
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${app.launches}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBrowsingTimeSection(BuildContext context, TodayUsage usage) {
    if (usage.domains.isEmpty) {
      return GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.public,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Browsing Time',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Enable Accessibility permission to track browsing statistics',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
            ),
          ],
        ),
      );
    }

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.public, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Browsing Time',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${_formatDuration(usage.browsingTimeMs)} total browsing time',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
          ),
          const SizedBox(height: 16),
          ...usage.domains.take(10).map((domain) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: Colors.purple.withValues(alpha: 0.2),
                child: const Icon(Icons.public, color: Colors.purple),
              ),
              title: Text(
                domain.domain,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: Text(
                _formatDuration(domain.timeMs),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildUnlocksSection(BuildContext context, TodayUsage usage) {
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lock_open,
                  color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Screen Unlocks',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.orange.withValues(alpha: 0.2),
                  Colors.orange.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Text(
                  '${usage.unlockCount}',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.orange,
                      ),
                ),
                Text(
                  'Times unlocked today',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineSection(BuildContext context, TodayUsage usage) {
    if (usage.timeline.isEmpty) {
      return GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Usage Timeline',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'No timeline data available',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
            ),
          ],
        ),
      );
    }

    final reversed = usage.timeline.reversed.toList();
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Usage Timeline',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Complete timeline of app usage',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
          ),
          const SizedBox(height: 16),
          ...reversed.take(20).map((seg) {
            final start = DateTime.fromMillisecondsSinceEpoch(seg.startMs);
            final end = DateTime.fromMillisecondsSinceEpoch(seg.endMs);
            final infoAsync = ref.watch(appInfoProvider(seg.packageName));

            return infoAsync.when(
              loading: () => const ListTile(
                leading: CircleAvatar(
                    child: CircularProgressIndicator(strokeWidth: 2)),
                title: Text('Loading...'),
              ),
              error: (_, __) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(child: Icon(Icons.history)),
                title: Text(seg.packageName,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                subtitle: Text(
                  '${DateFormat('hh:mm a').format(start)} → ${DateFormat('hh:mm a').format(end)}',
                ),
                trailing: Text(
                  _formatDuration(seg.durationMs),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              data: (info) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: info.iconBytes == null
                    ? const CircleAvatar(child: Icon(Icons.history))
                    : CircleAvatar(
                        backgroundImage: MemoryImage(info.iconBytes!)),
                title: Text(
                  info.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${DateFormat('hh:mm a').format(start)} → ${DateFormat('hh:mm a').format(end)}',
                ),
                trailing: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _formatDuration(seg.durationMs),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
