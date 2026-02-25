import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/glass_card.dart';
import '../data/usage_models.dart';
import '../data/usage_providers.dart';

enum _TimelineFilter { all, apps, web }

enum _ViewMode { timeline, grouped }

class UsageTimelinePage extends ConsumerStatefulWidget {
  final int dayStartMs;
  const UsageTimelinePage({super.key, required this.dayStartMs});

  @override
  ConsumerState<UsageTimelinePage> createState() => _UsageTimelinePageState();
}

class _UsageTimelinePageState extends ConsumerState<UsageTimelinePage> {
  late DateTime _day;
  _TimelineFilter _filter = _TimelineFilter.all;
  _ViewMode _mode = _ViewMode.timeline;

  @override
  void initState() {
    super.initState();
    final d = DateTime.fromMillisecondsSinceEpoch(widget.dayStartMs);
    _day = DateTime(d.year, d.month, d.day);
  }

  int get _dayStartMs => _day.millisecondsSinceEpoch;

  String _fmtDuration(int ms) {
    final s = (ms / 1000).round();
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    if (h <= 0) return '${m}m';
    if (m <= 0) return '${h}h';
    return '${h}h ${m}m';
  }

  Future<void> _pickDate(BuildContext context) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(now.year - 1, 1, 1),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked == null) return;
    setState(() {
      _day = DateTime(picked.year, picked.month, picked.day);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!Platform.isAndroid) {
      return Scaffold(
        appBar: AppBar(title: const Text('Usage timeline')),
        body:
            const Center(child: Text('Device usage timeline is Android-only.')),
      );
    }

    final hasAccessAsync = ref.watch(hasUsageAccessProvider);
    final usageAsync = ref.watch(usageForDayProvider(_dayStartMs));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Usage timeline'),
        actions: [
          IconButton(
            tooltip: 'Pick date',
            onPressed: () => _pickDate(context),
            icon: const Icon(Icons.date_range_rounded),
          ),
        ],
      ),
      body: hasAccessAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Usage access error: $e')),
        data: (has) {
          if (!has) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.lock_outline_rounded, size: 44),
                      const SizedBox(height: 10),
                      const Text(
                        'Enable “Usage access” to see your all‑day timeline.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This permission is required for screen time, app opens and timeline events.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.72),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: () => ref
                            .read(usagePlatformProvider)
                            .openUsageAccessSettings(),
                        icon: const Icon(Icons.settings),
                        label: const Text('Open usage access settings'),
                      )
                    ],
                  ),
                ),
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(usageForDayProvider(_dayStartMs));
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            tooltip: 'Previous day',
                            onPressed: () {
                              setState(() => _day =
                                  _day.subtract(const Duration(days: 1)));
                            },
                            icon: const Icon(Icons.chevron_left_rounded),
                          ),
                          Expanded(
                            child: Center(
                              child: Text(
                                DateFormat('EEE, dd MMM yyyy').format(_day),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900, fontSize: 16),
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Next day',
                            onPressed: _day.isBefore(DateTime(
                                    DateTime.now().year,
                                    DateTime.now().month,
                                    DateTime.now().day))
                                ? () {
                                    setState(() => _day =
                                        _day.add(const Duration(days: 1)));
                                  }
                                : null,
                            icon: const Icon(Icons.chevron_right_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          ChoiceChip(
                            label: const Text('Timeline'),
                            selected: _mode == _ViewMode.timeline,
                            onSelected: (_) =>
                                setState(() => _mode = _ViewMode.timeline),
                          ),
                          ChoiceChip(
                            label: const Text('Grouped'),
                            selected: _mode == _ViewMode.grouped,
                            onSelected: (_) =>
                                setState(() => _mode = _ViewMode.grouped),
                          ),
                          const SizedBox(width: 4),
                          ChoiceChip(
                            label: const Text('All'),
                            selected: _filter == _TimelineFilter.all,
                            onSelected: (_) =>
                                setState(() => _filter = _TimelineFilter.all),
                          ),
                          ChoiceChip(
                            label: const Text('Apps'),
                            selected: _filter == _TimelineFilter.apps,
                            onSelected: (_) =>
                                setState(() => _filter = _TimelineFilter.apps),
                          ),
                          ChoiceChip(
                            label: const Text('Web'),
                            selected: _filter == _TimelineFilter.web,
                            onSelected: (_) =>
                                setState(() => _filter = _TimelineFilter.web),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                usageAsync.when(
                  loading: () => const LinearProgressIndicator(),
                  error: (e, _) => Text('Usage data error: $e'),
                  data: (u) {
                    if (u == null) {
                      return const GlassCard(
                          child: Text(
                              'No usage data for this day. Pull to refresh.'));
                    }

                    Widget metric(String label, String value) {
                      final cs = Theme.of(context).colorScheme;
                      return Container(
                        width: 220,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: cs.surface.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color: cs.primary.withValues(alpha: 0.16)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(label,
                                style: TextStyle(
                                    color: cs.onSurface.withValues(alpha: 0.70),
                                    fontSize: 12)),
                            const SizedBox(height: 4),
                            Text(value,
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      );
                    }

                    final summary = GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Summary',
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              metric(
                                  'Screen time', _fmtDuration(u.screenTimeMs)),
                              metric('Browsing time',
                                  _fmtDuration(u.browsingTimeMs)),
                              metric('Unlocks', '${u.unlockCount}'),
                              metric('App opens', '${u.totalLaunches}'),
                            ],
                          ),
                        ],
                      ),
                    );

                    if (_mode == _ViewMode.grouped) {
                      return Column(
                        children: [
                          summary,
                          const SizedBox(height: 14),
                          GlassCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Top apps',
                                    style:
                                        Theme.of(context).textTheme.titleLarge),
                                const SizedBox(height: 8),
                                if (u.apps.isEmpty)
                                  const Text('No app usage found.')
                                else
                                  ...u.apps.take(20).map((a) {
                                    final infoAsync = ref
                                        .watch(appInfoProvider(a.packageName));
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
                                            child: Icon(Icons.apps_rounded)),
                                        data: (info) {
                                          if (info.iconBytes == null) {
                                            return const CircleAvatar(
                                                child:
                                                    Icon(Icons.apps_rounded));
                                          }
                                          return CircleAvatar(
                                              backgroundImage:
                                                  MemoryImage(info.iconBytes!));
                                        },
                                      ),
                                      title: infoAsync.when(
                                        loading: () => Text(a.packageName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                        error: (_, __) => Text(a.packageName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                        data: (info) => Text(info.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                      ),
                                      subtitle: Text(
                                          '${_fmtDuration(a.timeMs)} • ${a.launches} opens'),
                                    );
                                  }),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (_filter != _TimelineFilter.apps)
                            GlassCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Top websites',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge),
                                  const SizedBox(height: 8),
                                  if (u.domains.isEmpty)
                                    Text(
                                      'No domain data yet. Enable Accessibility to track domains.',
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface
                                              .withValues(alpha: 0.72)),
                                    )
                                  else
                                    ...u.domains.take(30).map(
                                          (d) => ListTile(
                                            contentPadding: EdgeInsets.zero,
                                            leading: const Icon(
                                                Icons.public_rounded),
                                            title: Text(d.domain,
                                                maxLines: 1,
                                                overflow:
                                                    TextOverflow.ellipsis),
                                            trailing: Text(
                                                _fmtDuration(d.timeMs),
                                                style: const TextStyle(
                                                    fontWeight:
                                                        FontWeight.w800)),
                                          ),
                                        ),
                                ],
                              ),
                            ),
                        ],
                      );
                    }

                    // Timeline mode
                    final items = <_TimelineItem>[];
                    if (_filter == _TimelineFilter.all ||
                        _filter == _TimelineFilter.apps) {
                      for (final s in u.timeline) {
                        items.add(_TimelineItem.app(s));
                      }
                    }
                    if (_filter == _TimelineFilter.all ||
                        _filter == _TimelineFilter.web) {
                      for (final s in u.domainTimeline) {
                        items.add(_TimelineItem.domain(s));
                      }
                    }
                    items.sort((a, b) => a.startMs.compareTo(b.startMs));

                    return Column(
                      children: [
                        summary,
                        const SizedBox(height: 14),
                        GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('All‑day timeline',
                                  style:
                                      Theme.of(context).textTheme.titleLarge),
                              const SizedBox(height: 8),
                              if (items.isEmpty)
                                const Text(
                                    'No timeline events found for this day.')
                              else
                                ...items.take(220).map(
                                  (it) {
                                    final start =
                                        DateTime.fromMillisecondsSinceEpoch(
                                            it.startMs);
                                    final end =
                                        DateTime.fromMillisecondsSinceEpoch(
                                            it.endMs);
                                    final range =
                                        '${DateFormat('hh:mm a').format(start)} → ${DateFormat('hh:mm a').format(end)}';

                                    if (it.isDomain) {
                                      return ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading:
                                            const Icon(Icons.public_rounded),
                                        title: Text(it.domain!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                        subtitle: Text(range),
                                        trailing: Text(
                                            _fmtDuration(it.durationMs),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w800)),
                                      );
                                    }

                                    final infoAsync = ref.watch(
                                        appInfoProvider(it.packageName!));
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
                                            child: Icon(Icons
                                                .history_toggle_off_rounded)),
                                        data: (info) {
                                          if (info.iconBytes == null) {
                                            return const CircleAvatar(
                                                child: Icon(Icons
                                                    .history_toggle_off_rounded));
                                          }
                                          return CircleAvatar(
                                              backgroundImage:
                                                  MemoryImage(info.iconBytes!));
                                        },
                                      ),
                                      title: infoAsync.when(
                                        loading: () => Text(it.packageName!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                        error: (_, __) => Text(it.packageName!,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                        data: (info) => Text(info.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis),
                                      ),
                                      subtitle: Text(range),
                                      trailing: Text(
                                          _fmtDuration(it.durationMs),
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w800)),
                                    );
                                  },
                                )
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        if (items.length > 220)
                          Text(
                            'Showing first 220 events (performance).',
                            style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.70)),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TimelineItem {
  final String? packageName;
  final String? domain;
  final int startMs;
  final int endMs;
  final bool isDomain;

  const _TimelineItem._({
    required this.packageName,
    required this.domain,
    required this.startMs,
    required this.endMs,
    required this.isDomain,
  });

  factory _TimelineItem.app(UsageSegment s) => _TimelineItem._(
        packageName: s.packageName,
        domain: null,
        startMs: s.startMs,
        endMs: s.endMs,
        isDomain: false,
      );

  factory _TimelineItem.domain(DomainSegment s) => _TimelineItem._(
        packageName: null,
        domain: s.domain,
        startMs: s.startMs,
        endMs: s.endMs,
        isDomain: true,
      );

  int get durationMs => (endMs - startMs).clamp(0, 1 << 31);
}
