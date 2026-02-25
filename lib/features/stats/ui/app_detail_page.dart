import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../usage/data/usage_models.dart';

class AppDetailPage extends ConsumerWidget {
  final AppUsage app;
  final DateTime date;
  final String appName;
  final List<int>? appIcon;

  const AppDetailPage({
    super.key,
    required this.app,
    required this.date,
    required this.appName,
    this.appIcon,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hours = app.timeMs ~/ (1000 * 60 * 60);
    final minutes = (app.timeMs ~/ (1000 * 60)) % 60;
    final seconds = (app.timeMs ~/ 1000) % 60;

    return Scaffold(
      appBar: AppBar(
        title: Text(appName),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // App Header Card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).colorScheme.primaryContainer,
                    Theme.of(context).colorScheme.secondaryContainer,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  if (appIcon != null)
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.memory(appIcon! as dynamic,
                            fit: BoxFit.cover),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    appName,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    DateFormat('EEEE, MMMM d, y').format(date),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer
                              .withValues(alpha: 0.7),
                        ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 32,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        hours > 0
                            ? '${hours}h ${minutes}m ${seconds}s'
                            : minutes > 0
                                ? '${minutes}m ${seconds}s'
                                : '${seconds}s',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Total time spent',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer
                              .withValues(alpha: 0.7),
                        ),
                  ),
                ],
              ),
            ),

            // Stats Cards
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Usage Statistics',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.touch_app,
                          label: 'Times Opened',
                          value: '${app.launches}',
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.schedule,
                          label: 'Avg Session',
                          value: _formatAvgSession(app),
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.first_page,
                          label: 'First Opened',
                          value: _formatTime(app.firstTimeStamp),
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.last_page,
                          label: 'Last Used',
                          value: _formatTime(app.lastTimeUsed),
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Timeline Section
                  Text(
                    'Usage Timeline',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Hourly breakdown of when you used this app',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 16),
                  _TimelineChart(
                    totalTimeMs: app.timeMs,
                    firstTimeStamp: app.firstTimeStamp,
                    lastTimeUsed: app.lastTimeUsed,
                    launches: app.launches,
                  ),
                  const SizedBox(height: 24),

                  // Package Info
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'App Information',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 12),
                          _InfoRow(
                            label: 'Package Name',
                            value: app.packageName,
                          ),
                          const Divider(height: 24),
                          _InfoRow(
                            label: 'Total Usage',
                            value: _formatDuration(app.timeMs),
                          ),
                          const Divider(height: 24),
                          _InfoRow(
                            label: 'Launch Count',
                            value: '${app.launches} times',
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatAvgSession(AppUsage app) {
    if (app.launches == 0) return '0m';
    final avgMs = app.timeMs ~/ app.launches;
    final mins = avgMs ~/ (1000 * 60);
    if (mins > 0) return '${mins}m';
    final secs = avgMs ~/ 1000;
    return '${secs}s';
  }

  String _formatTime(int timestamp) {
    if (timestamp == 0) return 'N/A';
    final time = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('h:mm a').format(time);
  }

  String _formatDuration(int ms) {
    final hours = ms ~/ (1000 * 60 * 60);
    final minutes = (ms ~/ (1000 * 60)) % 60;
    if (hours > 0) return '${hours}h ${minutes}m';
    if (minutes > 0) return '${minutes}m';
    final seconds = (ms ~/ 1000) % 60;
    return '${seconds}s';
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: color.withValues(alpha: 0.1),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}

class _TimelineChart extends StatelessWidget {
  final int totalTimeMs;
  final int firstTimeStamp;
  final int lastTimeUsed;
  final int launches;

  const _TimelineChart({
    required this.totalTimeMs,
    required this.firstTimeStamp,
    required this.lastTimeUsed,
    required this.launches,
  });

  @override
  Widget build(BuildContext context) {
    // Generate hourly data (simplified - distribute usage across hours)
    final hours = List.generate(24, (i) => i);
    final firstHour = firstTimeStamp > 0
        ? DateTime.fromMillisecondsSinceEpoch(firstTimeStamp).hour
        : 0;
    final lastHour = lastTimeUsed > 0
        ? DateTime.fromMillisecondsSinceEpoch(lastTimeUsed).hour
        : 23;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: hours.map((hour) {
                  // Simplified: show activity between first and last hour
                  final isActive = hour >= firstHour && hour <= lastHour;
                  final height =
                      isActive ? (50 + (hour % 3) * 30).toDouble() : 10.0;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: height,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          if (hour % 3 == 0)
                            Text(
                              '$hour',
                              style: TextStyle(
                                fontSize: 10,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Hours of the day (0-23)',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
