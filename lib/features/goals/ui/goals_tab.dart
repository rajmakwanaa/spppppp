import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../focus/data/focus_providers.dart';
import '../data/goals_providers.dart';

class GoalsTab extends ConsumerWidget {
  const GoalsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalStream = ref.watch(goalsRepoProvider).watchGoal();
    final sessionsStream =
        ref.watch(focusRepoProvider).latestSessions(limit: 100);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Study Goals',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      )),
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => _showGoalSettings(context, ref),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamBuilder(
            stream: goalStream,
            builder: (context, goalSnap) {
              if (!goalSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final goal = goalSnap.data!;

              return StreamBuilder(
                stream: sessionsStream,
                builder: (context, sessionsSnap) {
                  if (!sessionsSnap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final sessions = sessionsSnap.data!;
                  final now = DateTime.now();
                  final todayMinutes = sessions
                      .where((s) =>
                          s.createdAt.year == now.year &&
                          s.createdAt.month == now.month &&
                          s.createdAt.day == now.day)
                      .fold<int>(
                          0, (sum, s) => sum + (s.durationSeconds ~/ 60));

                  final progress =
                      (todayMinutes / goal.dailyMinutes).clamp(0.0, 1.0);

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Daily Goal Card
                        _DailyGoalCard(
                          todayMinutes: todayMinutes,
                          goalMinutes: goal.dailyMinutes,
                          progress: progress,
                        ),
                        const SizedBox(height: 20),

                        // Streak Cards
                        Row(
                          children: [
                            Expanded(
                              child: _StreakCard(
                                title: 'Current Streak',
                                days: goal.currentStreak,
                                icon: Icons.local_fire_department,
                                color: Colors.orange,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StreakCard(
                                title: 'Longest Streak',
                                days: goal.longestStreak,
                                icon: Icons.emoji_events,
                                color: Colors.amber,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Achievements
                        _AchievementsSection(
                          currentStreak: goal.currentStreak,
                          longestStreak: goal.longestStreak,
                          todayMinutes: todayMinutes,
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void _showGoalSettings(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();

    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Daily Goal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Daily study goal',
                hintText: 'Enter minutes',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixText: 'min',
              ),
              autofocus: true,
            ),
            const SizedBox(height: 12),
            Text(
              'Recommended: 60-180 minutes per day',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text.trim());
              if (value != null && value > 0 && value <= 600) {
                Navigator.pop(context, value);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null) {
      await ref.read(goalsRepoProvider).updateDailyGoal(result);
    }
  }
}

class _DailyGoalCard extends StatelessWidget {
  final int todayMinutes;
  final int goalMinutes;
  final double progress;

  const _DailyGoalCard({
    required this.todayMinutes,
    required this.goalMinutes,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final hours = todayMinutes ~/ 60;
    final mins = todayMinutes % 60;
    final goalHours = goalMinutes ~/ 60;
    final goalMins = goalMinutes % 60;

    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Today\'s Progress',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 160,
              width: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 160,
                    width: 160,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 14,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .onPrimaryContainer
                          .withValues(alpha: 0.2),
                      valueColor: AlwaysStoppedAnimation(
                        Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${hours}h ${mins}m',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color:
                              Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                      Text(
                        'of ${goalHours}h ${goalMins}m',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context)
                              .colorScheme
                              .onPrimaryContainer
                              .withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              progress >= 1.0
                  ? '🎉 Goal achieved!'
                  : '${((1 - progress) * goalMinutes).round()} min to go',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  final String title;
  final int days;
  final IconData icon;
  final Color color;

  const _StreakCard({
    required this.title,
    required this.days,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(
              '$days',
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementsSection extends StatelessWidget {
  final int currentStreak;
  final int longestStreak;
  final int todayMinutes;

  const _AchievementsSection({
    required this.currentStreak,
    required this.longestStreak,
    required this.todayMinutes,
  });

  @override
  Widget build(BuildContext context) {
    final achievements = [
      _Achievement('First Step', 'Complete 1 day', currentStreak >= 1),
      _Achievement('Getting Started', '3 day streak', currentStreak >= 3),
      _Achievement('Committed', '7 day streak', currentStreak >= 7),
      _Achievement('Dedicated', '14 day streak', currentStreak >= 14),
      _Achievement('Champion', '30 day streak', currentStreak >= 30),
      _Achievement('Legend', '60 day streak', currentStreak >= 60),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Achievements',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: achievements.map((a) {
            return _AchievementBadge(achievement: a);
          }).toList(),
        ),
      ],
    );
  }
}

class _Achievement {
  final String title;
  final String description;
  final bool unlocked;

  _Achievement(this.title, this.description, this.unlocked);
}

class _AchievementBadge extends StatelessWidget {
  final _Achievement achievement;

  const _AchievementBadge({required this.achievement});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: achievement.unlocked ? 1.0 : 0.4,
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: achievement.unlocked
              ? Theme.of(context).colorScheme.secondaryContainer
              : Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(
              achievement.unlocked ? Icons.emoji_events : Icons.lock_outline,
              size: 32,
              color: achievement.unlocked
                  ? Theme.of(context).colorScheme.onSecondaryContainer
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              achievement.title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: achievement.unlocked
                    ? Theme.of(context).colorScheme.onSecondaryContainer
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              achievement.description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                color: achievement.unlocked
                    ? Theme.of(context).colorScheme.onSecondaryContainer
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
