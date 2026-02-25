import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../shared/widgets/glass_card.dart';
import '../../auth/data/providers.dart';
import '../../goals/data/goals_providers.dart';
import '../data/focus_providers.dart';
import '../data/focus_session.dart';

class ModernDashboardTab extends ConsumerWidget {
  const ModernDashboardTab({super.key});

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  String _getMotivationalMessage() {
    final messages = [
      'Aaj padhna hi hai! 💪',
      'Let\'s crush your goals today!',
      'Focus mode: ON 🎯',
      'Your future self will thank you!',
      'One step closer to success!',
      'Make today count! ✨',
    ];
    return messages[DateTime.now().day % messages.length];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(authStateProvider);
    final goalsStream = ref.watch(goalsRepoProvider).watchGoal();
    final sessionsStream =
        ref.watch(focusRepoProvider).latestSessions(limit: 20);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // User Greeting Header
        userAsync.when(
          loading: () => const SizedBox(),
          error: (_, __) => const SizedBox(),
          data: (user) {
            final userName = user?.displayName?.split(' ').first ?? 'User';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_getGreeting()},',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.7),
                      ),
                ),
                Text(
                  userName,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, MMMM d').format(DateTime.now()),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.6),
                      ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),

        // Motivational Card
        GlassCard(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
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
                  child: Icon(
                    Icons.rocket_launch,
                    size: 32,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getMotivationalMessage(),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Start a focus session now',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.7),
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Quick Action Button
        FilledButton.icon(
          onPressed: () => context.go('/home/focus'),
          icon: const Icon(Icons.timer_outlined, size: 24),
          label: const Text('Start Focus Session'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 24),

        // Stats Cards
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.local_fire_department,
                iconColor: Colors.orange,
                title: 'Streak',
                stream: goalsStream,
                builder: (goal) =>
                    goal != null ? '${goal.currentStreak} days' : '0 days',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.timer_outlined,
                iconColor: Colors.blue,
                title: 'Today',
                stream: sessionsStream,
                builder: (sessions) {
                  if (sessions == null) return '0 min';
                  final today = DateTime.now();
                  final todaySessions = sessions.where((s) {
                    return s.createdAt.year == today.year &&
                        s.createdAt.month == today.month &&
                        s.createdAt.day == today.day;
                  }).toList();
                  final mins = todaySessions.fold<double>(
                      0, (p, s) => p + (s.durationSeconds / 60.0));
                  return '${mins.toStringAsFixed(0)} min';
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.flag_outlined,
                iconColor: Colors.green,
                title: 'Goal',
                stream: goalsStream,
                builder: (goal) =>
                    goal != null ? '${goal.dailyMinutes} min' : 'Not set',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                context,
                icon: Icons.trending_up,
                iconColor: Colors.purple,
                title: 'Sessions',
                stream: sessionsStream,
                builder: (sessions) =>
                    sessions != null ? '${sessions.length}' : '0',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // Today's Progress
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.today_outlined,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Today\'s Progress',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              StreamBuilder(
                stream: goalsStream,
                builder: (context, goalSnap) {
                  return StreamBuilder<List<FocusSession>>(
                    stream: sessionsStream,
                    builder: (context, sessionsSnap) {
                      final goal = goalSnap.data;
                      final sessions = sessionsSnap.data ?? [];

                      final today = DateTime.now();
                      final todaySessions = sessions.where((s) {
                        return s.createdAt.year == today.year &&
                            s.createdAt.month == today.month &&
                            s.createdAt.day == today.day;
                      }).toList();

                      final todayMins = todaySessions.fold<double>(
                          0, (p, s) => p + (s.durationSeconds / 60.0));
                      final goalMins = goal?.dailyMinutes ?? 60;
                      final progress = (todayMins / goalMins).clamp(0.0, 1.0);

                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${todayMins.toStringAsFixed(0)} / $goalMins min',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Text(
                                '${(progress * 100).toStringAsFixed(0)}%',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 12,
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .surfaceContainerHighest,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ),
                          if (progress >= 1.0) ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.check_circle,
                                      color: Colors.green),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Goal completed! 🎉',
                                      style: TextStyle(
                                        color: Colors.green.shade700,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick Tips
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.lightbulb_outline,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Pro Tip',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Use the Pomodoro technique: 25 minutes of focused work followed by a 5-minute break. Your brain will thank you!',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.8),
                    ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
      ],
    );
  }

  Widget _buildStatCard<T>(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String title,
    required Stream<T> stream,
    required String Function(T?) builder,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: StreamBuilder<T>(
        stream: stream,
        builder: (context, snap) {
          final value = builder(snap.data);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor, size: 24),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6),
                    ),
              ),
            ],
          );
        },
      ),
    );
  }
}
