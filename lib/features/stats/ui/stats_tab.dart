import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/glass_card.dart';
import '../../focus/data/focus_providers.dart';
import '../../focus/data/focus_session.dart';
import '../../usage/data/usage_models.dart';
import '../../usage/data/usage_providers.dart';

class StatsTab extends ConsumerWidget {
  const StatsTab({super.key});

  String _fmtDuration(int ms) {
    final s = (ms / 1000).round();
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    if (h <= 0) return '${m}m';
    if (m <= 0) return '${h}h';
    return '${h}h ${m}m';
  }

  List<double> _hourlyMinutes(List<UsageSegment> segs) {
    final buckets = List<double>.filled(24, 0);
    for (final seg in segs) {
      var start = DateTime.fromMillisecondsSinceEpoch(seg.startMs);
      final end = DateTime.fromMillisecondsSinceEpoch(seg.endMs);
      while (start.isBefore(end)) {
        final nextHour =
            DateTime(start.year, start.month, start.day, start.hour + 1);
        final sliceEnd = nextHour.isBefore(end) ? nextHour : end;
        final dur = sliceEnd.difference(start).inMinutes;
        if (dur > 0) buckets[start.hour] += dur;
        start = sliceEnd;
      }
    }
    return buckets;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stream = ref.watch(focusRepoProvider).latestSessions(limit: 60);
    final usageAccess = ref.watch(hasUsageAccessProvider);
    final todayUsage = ref.watch(todayUsageProvider);

    return StreamBuilder<List<FocusSession>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final sessions = snap.data ?? [];

        final now = DateTime.now();
        final startDay = DateTime(now.year, now.month, now.day)
            .subtract(const Duration(days: 6));
        final dayTotals = <DateTime, double>{};
        for (int i = 0; i < 7; i++) {
          final d = startDay.add(Duration(days: i));
          dayTotals[DateTime(d.year, d.month, d.day)] = 0;
        }
        for (final s in sessions) {
          final d =
              DateTime(s.createdAt.year, s.createdAt.month, s.createdAt.day);
          if (dayTotals.containsKey(d)) {
            dayTotals[d] = (dayTotals[d] ?? 0) + (s.durationSeconds / 60.0);
          }
        }

        final bars = <BarChartGroupData>[];
        final keys = dayTotals.keys.toList()..sort((a, b) => a.compareTo(b));
        for (var i = 0; i < keys.length; i++) {
          bars.add(
            BarChartGroupData(
              x: i,
              barRods: [BarChartRodData(toY: dayTotals[keys[i]] ?? 0)],
            ),
          );
        }

        final totalMins7d = dayTotals.values.fold<double>(0, (p, v) => p + v);

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(hasUsageAccessProvider);
            ref.invalidate(todayUsageProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (Platform.isAndroid)
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text('Device insights',
                                style: Theme.of(context).textTheme.titleLarge),
                          ),
                          IconButton(
                            tooltip: 'Refresh',
                            onPressed: () {
                              ref.invalidate(hasUsageAccessProvider);
                              ref.invalidate(todayUsageProvider);
                            },
                            icon: const Icon(Icons.refresh),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Screen time, unlocks, browsing time, launches & timeline (Android).',
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.72),
                        ),
                      ),
                      const SizedBox(height: 12),
                      usageAccess.when(
                        loading: () => const Padding(
                          padding: EdgeInsets.all(8),
                          child: LinearProgressIndicator(),
                        ),
                        error: (e, _) => Text('Usage access error: $e'),
                        data: (has) {
                          if (!has) {
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Enable “Usage access” to show device statistics.',
                                ),
                                const SizedBox(height: 10),
                                FilledButton.icon(
                                  onPressed: () => ref
                                      .read(usagePlatformProvider)
                                      .openUsageAccessSettings(),
                                  icon: const Icon(Icons.settings),
                                  label:
                                      const Text('Open usage access settings'),
                                ),
                              ],
                            );
                          }

                          return todayUsage.when(
                            loading: () => const Padding(
                              padding: EdgeInsets.all(8),
                              child: LinearProgressIndicator(),
                            ),
                            error: (e, _) => Text('Usage stats error: $e'),
                            data: (u) {
                              if (u == null) {
                                return const Text(
                                    'No usage data yet. Pull to refresh.');
                              }

                              final cs = Theme.of(context).colorScheme;
                              final hourMins = _hourlyMinutes(u.timeline);
                              final hourBars = <BarChartGroupData>[];
                              for (var i = 0; i < 24; i++) {
                                hourBars.add(
                                  BarChartGroupData(
                                    x: i,
                                    barRods: [
                                      BarChartRodData(toY: hourMins[i])
                                    ],
                                  ),
                                );
                              }

                              Widget metric(String label, String value) {
                                return Container(
                                  width: 200,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: cs.surface.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: cs.primary.withValues(alpha: 0.16),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        label,
                                        style: TextStyle(
                                          color: cs.onSurface
                                              .withValues(alpha: 0.70),
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        value,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }

                              final lastSegs = u.timeline.isEmpty
                                  ? const <UsageSegment>[]
                                  : u.timeline.reversed.take(12).toList();

                              final topDomains = u.domains.isEmpty
                                  ? const <DomainUsage>[]
                                  : u.domains.take(8).toList(growable: false);

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 10,
                                    children: [
                                      metric('Screen time today',
                                          _fmtDuration(u.screenTimeMs)),
                                      metric('Unlocks', '${u.unlockCount}'),
                                      metric(
                                          'App launches', '${u.totalLaunches}'),
                                      metric('Browsing time',
                                          _fmtDuration(u.browsingTimeMs)),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  Text('Usage by hour',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    height: 180,
                                    child: BarChart(
                                      BarChartData(
                                        gridData: const FlGridData(show: false),
                                        borderData: FlBorderData(show: false),
                                        barGroups: hourBars,
                                        titlesData: FlTitlesData(
                                          topTitles: const AxisTitles(
                                              sideTitles: SideTitles(
                                                  showTitles: false)),
                                          rightTitles: const AxisTitles(
                                              sideTitles: SideTitles(
                                                  showTitles: false)),
                                          leftTitles: const AxisTitles(
                                              sideTitles: SideTitles(
                                                  showTitles: false)),
                                          bottomTitles: AxisTitles(
                                            sideTitles: SideTitles(
                                              showTitles: true,
                                              interval: 6,
                                              getTitlesWidget: (value, meta) {
                                                final i = value.toInt();
                                                return Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 6),
                                                  child: Text(
                                                    i.toString(),
                                                    style: const TextStyle(
                                                        fontSize: 10),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text('Top apps today',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium),
                                  const SizedBox(height: 6),
                                  if (u.apps.isEmpty)
                                    const Text('No app usage found.')
                                  else
                                    ...u.apps.take(8).map((a) {
                                      final infoAsync = ref.watch(
                                          appInfoProvider(a.packageName));
                                      return ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: infoAsync.when(
                                          loading: () => const CircleAvatar(
                                            child: SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                  strokeWidth: 2),
                                            ),
                                          ),
                                          error: (_, __) => const CircleAvatar(
                                            child: Icon(Icons.apps_rounded),
                                          ),
                                          data: (info) {
                                            if (info.iconBytes == null) {
                                              return const CircleAvatar(
                                                child: Icon(Icons.apps_rounded),
                                              );
                                            }
                                            return CircleAvatar(
                                              backgroundImage:
                                                  MemoryImage(info.iconBytes!),
                                            );
                                          },
                                        ),
                                        title: infoAsync.when(
                                          loading: () => Text(
                                            a.packageName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          error: (_, __) => Text(
                                            a.packageName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          data: (info) => Text(
                                            info.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        subtitle: Text(
                                          '${_fmtDuration(a.timeMs)} • ${a.launches} opens',
                                        ),
                                      );
                                    }),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text('Top websites today',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium),
                                      ),
                                      if (topDomains.isNotEmpty)
                                        Text(
                                          '(${topDomains.length} shown)',
                                          style: TextStyle(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurface
                                                .withValues(alpha: 0.65),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  if (topDomains.isEmpty)
                                    Text(
                                      'No domain data yet. Enable Accessibility to track browsing by domain.',
                                      style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .onSurface
                                            .withValues(alpha: 0.72),
                                      ),
                                    )
                                  else
                                    ...topDomains.map(
                                      (d) => ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading:
                                            const Icon(Icons.public_rounded),
                                        title: Text(
                                          d.domain,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        subtitle: Text(_fmtDuration(d.timeMs)),
                                      ),
                                    ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text('Usage timeline',
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium),
                                      ),
                                      TextButton.icon(
                                        onPressed: () {
                                          context.go(
                                              '/home/usage/timeline?start=${u.dayStartMs}');
                                        },
                                        icon: const Icon(
                                            Icons.open_in_new_rounded,
                                            size: 18),
                                        label: const Text('Full timeline'),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  if (lastSegs.isEmpty)
                                    const Text('No timeline events yet.')
                                  else
                                    ...lastSegs.map(
                                      (s) {
                                        final start =
                                            DateTime.fromMillisecondsSinceEpoch(
                                                s.startMs);
                                        final end =
                                            DateTime.fromMillisecondsSinceEpoch(
                                                s.endMs);
                                        final infoAsync = ref.watch(
                                            appInfoProvider(s.packageName));
                                        return ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          leading: infoAsync.when(
                                            loading: () => const CircleAvatar(
                                              child: SizedBox(
                                                width: 16,
                                                height: 16,
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2),
                                              ),
                                            ),
                                            error: (_, __) =>
                                                const CircleAvatar(
                                              child: Icon(Icons
                                                  .history_toggle_off_rounded),
                                            ),
                                            data: (info) {
                                              if (info.iconBytes == null) {
                                                return const CircleAvatar(
                                                  child: Icon(Icons
                                                      .history_toggle_off_rounded),
                                                );
                                              }
                                              return CircleAvatar(
                                                backgroundImage: MemoryImage(
                                                    info.iconBytes!),
                                              );
                                            },
                                          ),
                                          title: infoAsync.when(
                                            loading: () => Text(
                                              s.packageName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            error: (_, __) => Text(
                                              s.packageName,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            data: (info) => Text(
                                              info.name,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          subtitle: Text(
                                            '${DateFormat('hh:mm a').format(start)} → ${DateFormat('hh:mm a').format(end)}',
                                          ),
                                          trailing: Text(
                                            _fmtDuration(s.durationMs),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w700),
                                          ),
                                        );
                                      },
                                    ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                    ],
                  ),
                ),
              if (Platform.isAndroid) const SizedBox(height: 14),
              if (Platform.isAndroid) const _DeviceHistoryCard(),
              if (Platform.isAndroid) const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('This week',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                        '${totalMins7d.toStringAsFixed(0)} min focused in last 7 days'),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 220,
                      child: BarChart(
                        BarChartData(
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            leftTitles: const AxisTitles(
                                sideTitles: SideTitles(showTitles: false)),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  final i = value.toInt();
                                  if (i < 0 || i >= keys.length) {
                                    return const SizedBox.shrink();
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(DateFormat('E').format(keys[i]),
                                        style: const TextStyle(fontSize: 11)),
                                  );
                                },
                              ),
                            ),
                          ),
                          barGroups: bars,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Session timeline',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 10),
                    if (sessions.isEmpty)
                      const Text('No sessions yet. Start one from Dashboard.'),
                    if (sessions.isNotEmpty)
                      ...sessions.take(15).map(
                            (s) => ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.timer_outlined),
                              title: Text(
                                  '${(s.durationSeconds / 60).round()} min • ${s.completed ? 'Completed' : 'Stopped'}'),
                              subtitle: Text(DateFormat('dd MMM, hh:mm a')
                                  .format(s.createdAt)),
                            ),
                          ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DeviceHistoryCard extends ConsumerStatefulWidget {
  const _DeviceHistoryCard();

  @override
  ConsumerState<_DeviceHistoryCard> createState() => _DeviceHistoryCardState();
}

class _DeviceHistoryCardState extends ConsumerState<_DeviceHistoryCard> {
  int _days = 7;

  String _fmtDuration(int ms) {
    final s = (ms / 1000).round();
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    if (h <= 0) return '${m}m';
    if (m <= 0) return '${h}h';
    return '${h}h ${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final historyAsync = ref.watch(usageHistoryProvider(_days));
    final cs = Theme.of(context).colorScheme;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Device history',
                    style: Theme.of(context).textTheme.titleLarge),
              ),
              SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 7, label: Text('7d')),
                  ButtonSegment(value: 30, label: Text('30d')),
                ],
                selected: {_days},
                onSelectionChanged: (v) {
                  setState(() => _days = v.first);
                },
              )
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Stored locally (SharedPreferences). Missing days are backfilled from UsageStats when possible.',
            style: TextStyle(color: cs.onSurface.withValues(alpha: 0.72)),
          ),
          const SizedBox(height: 12),
          historyAsync.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, _) => Text('History error: $e'),
            data: (days) {
              if (days.isEmpty) {
                return Text(
                  'No history yet. Open the app for a day and refresh Stats.',
                  style: TextStyle(color: cs.onSurface.withValues(alpha: 0.72)),
                );
              }

              // Chart values in minutes.
              final mins = days
                  .map((d) => d.screenTimeMs / 60000.0)
                  .toList(growable: false);
              final maxY =
                  (mins.isEmpty ? 0.0 : mins.reduce((a, b) => a > b ? a : b))
                      .clamp(1.0, 24 * 60.0);

              Widget chart() {
                if (_days <= 7) {
                  final barGroups = <BarChartGroupData>[];
                  for (int i = 0; i < days.length; i++) {
                    barGroups.add(
                      BarChartGroupData(
                        x: i,
                        barRods: [BarChartRodData(toY: mins[i].toDouble())],
                      ),
                    );
                  }
                  return SizedBox(
                    height: 180,
                    child: BarChart(
                      BarChartData(
                        maxY: maxY,
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: barGroups,
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          leftTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final i = value.toInt();
                                if (i < 0 || i >= days.length) {
                                  return const SizedBox.shrink();
                                }
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                      DateFormat('E').format(days[i].date),
                                      style: const TextStyle(fontSize: 11)),
                                );
                              },
                            ),
                          ),
                        ),
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchCallback: (event, resp) {
                            if (!event.isInterestedForInteractions) return;
                            final idx = resp?.spot?.touchedBarGroupIndex;
                            if (idx == null || idx < 0 || idx >= days.length) {
                              return;
                            }
                            final start = days[idx].dayStartMs;
                            context.go('/home/usage/timeline?start=$start');
                          },
                        ),
                      ),
                    ),
                  );
                }

                final spots = <FlSpot>[];
                for (int i = 0; i < days.length; i++) {
                  spots.add(FlSpot(i.toDouble(), mins[i].toDouble()));
                }
                return SizedBox(
                  height: 180,
                  child: LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: maxY,
                      gridData: const FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 7,
                            getTitlesWidget: (value, meta) {
                              final i = value.toInt();
                              if (i < 0 || i >= days.length) {
                                return const SizedBox.shrink();
                              }
                              return Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Text(
                                    DateFormat('d MMM').format(days[i].date),
                                    style: const TextStyle(fontSize: 10)),
                              );
                            },
                          ),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          dotData: const FlDotData(show: false),
                          barWidth: 3,
                        )
                      ],
                      lineTouchData: LineTouchData(
                        enabled: true,
                        touchCallback: (event, resp) {
                          if (!event.isInterestedForInteractions) return;
                          final spots = resp?.lineBarSpots;
                          if (spots == null || spots.isEmpty) return;
                          final idx = spots.first.x.toInt();
                          if (idx < 0 || idx >= days.length) return;
                          final start = days[idx].dayStartMs;
                          context.go('/home/usage/timeline?start=$start');
                        },
                      ),
                    ),
                  ),
                );
              }

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  chart(),
                  const SizedBox(height: 12),
                  Text('Recent days',
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 6),
                  ...days.reversed.take(_days <= 7 ? 7 : 10).map(
                        (d) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.calendar_month_rounded),
                          title: Text(DateFormat('EEE, dd MMM').format(d.date)),
                          subtitle: Text(
                            'Screen: ${_fmtDuration(d.screenTimeMs)} • Browsing: ${_fmtDuration(d.browsingTimeMs)} • Unlocks: ${d.unlockCount}',
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context
                              .go('/home/usage/timeline?start=${d.dayStartMs}'),
                        ),
                      ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
