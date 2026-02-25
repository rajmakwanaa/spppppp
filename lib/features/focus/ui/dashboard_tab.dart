import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/glass_card.dart';
import '../../goals/data/goals_providers.dart';
import '../../focus/data/focus_providers.dart';
import '../../focus/data/focus_session.dart';

class DashboardTab extends ConsumerWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsStream = ref.watch(goalsRepoProvider).watchGoal();
    final sessionsStream =
        ref.watch(focusRepoProvider).latestSessions(limit: 20);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Row(
            children: [
              const Image(
                  image: AssetImage('assets/images/logo_small.png'),
                  width: 54,
                  height: 54),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ready to focus?',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(
                        'Start a session and let Study Space block distractions.',
                        style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant)),
                  ],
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
              Text('Focus Mode', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              const Text('Pomodoro + distraction blocker (Android).'),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => context.go('/home/focus'),
                icon: const Icon(Icons.timer_outlined),
                label: const Text('Start Focus Session'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: StreamBuilder<List<FocusSession>>(
                  stream: sessionsStream,
                  builder: (context, snap) {
                    final sessions = snap.data ?? [];
                    final mins = sessions.fold<double>(
                        0, (p, s) => p + (s.durationSeconds / 60.0));
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Recent focus'),
                        const SizedBox(height: 8),
                        Text('${mins.toStringAsFixed(0)} min',
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('${sessions.length} sessions',
                            style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant)),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: StreamBuilder(
                  stream: goalsStream,
                  builder: (context, snap) {
                    final goal = snap.data;
                    if (goal == null) {
                      return const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Goals'),
                          SizedBox(height: 8),
                          Text('Loading...',
                              style: TextStyle(
                                  fontSize: 22, fontWeight: FontWeight.w700)),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Daily Goal'),
                        const SizedBox(height: 8),
                        Text('${goal.dailyMinutes} min',
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text('${goal.currentStreak} day streak',
                            style: TextStyle(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant)),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        const GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Tip', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 8),
              Text('Write one goal. Set a timer. Block distractions. Repeat.'),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Today\'s Progress',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 6),
              StreamBuilder(
                stream: goalsStream,
                builder: (context, snap) {
                  final goal = snap.data;
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(10),
                      child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    );
                  }
                  if (goal == null) {
                    return const Text('Set your daily goal in Goals tab.');
                  }
                  return Column(
                    children: [
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(Icons.flag,
                            color: Theme.of(context).colorScheme.primary),
                        title: Text('Daily Goal: ${goal.dailyMinutes} minutes'),
                        subtitle: const Text('Keep your streak going!'),
                      ),
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.local_fire_department,
                            color: Colors.orange),
                        title:
                            Text('Current Streak: ${goal.currentStreak} days'),
                        subtitle: Text('Longest: ${goal.longestStreak} days'),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }
}
