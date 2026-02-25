import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../usage/data/usage_providers.dart';

class WeeklyStatsView extends ConsumerWidget {
  const WeeklyStatsView({super.key});

  String _formatDuration(int ms) {
    final s = (ms / 1000).round();
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    if (h > 0) return '${h}h ${m}m';
    if (m > 0) return '${m}m';
    return '${s}s';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historyAsync = ref.watch(usageHistoryProvider(7));

    return historyAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (history) {
        if (history.isEmpty) {
          return const Center(child: Text('No weekly data available'));
        }

        int totalScreenTime = 0;
        int totalUnlocks = 0;
        int totalLaunches = 0;

        for (final day in history) {
          totalScreenTime += day.screenTimeMs;
          totalUnlocks += day.unlockCount;
          totalLaunches += day.totalLaunches;
        }

        final avgScreenTime = totalScreenTime ~/ history.length;
        final avgUnlocks = totalUnlocks ~/ history.length;
        final avgLaunches = totalLaunches ~/ history.length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Weekly Summary',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  _buildSummaryRow(
                    context,
                    'Total Screen Time',
                    _formatDuration(totalScreenTime),
                    Colors.blue,
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryRow(
                    context,
                    'Average Daily',
                    _formatDuration(avgScreenTime),
                    Colors.blue.withValues(alpha: 0.7),
                  ),
                  const Divider(height: 24),
                  _buildSummaryRow(
                    context,
                    'Total Unlocks',
                    '$totalUnlocks',
                    Colors.orange,
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryRow(
                    context,
                    'Average Daily',
                    '$avgUnlocks',
                    Colors.orange.withValues(alpha: 0.7),
                  ),
                  const Divider(height: 24),
                  _buildSummaryRow(
                    context,
                    'Total Launches',
                    '$totalLaunches',
                    Colors.green,
                  ),
                  const SizedBox(height: 12),
                  _buildSummaryRow(
                    context,
                    'Average Daily',
                    '$avgLaunches',
                    Colors.green.withValues(alpha: 0.7),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Daily Breakdown',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 16),
                  ...history.reversed.map((day) {
                    final date =
                        DateTime.fromMillisecondsSinceEpoch(day.dayStartMs);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('EEEE, MMM dd').format(date),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _buildDayMetric(
                                  context,
                                  'Screen',
                                  _formatDuration(day.screenTimeMs),
                                  Colors.blue,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildDayMetric(
                                  context,
                                  'Unlocks',
                                  '${day.unlockCount}',
                                  Colors.orange,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildDayMetric(
                                  context,
                                  'Launches',
                                  '${day.totalLaunches}',
                                  Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
        ),
      ],
    );
  }

  Widget _buildDayMetric(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
