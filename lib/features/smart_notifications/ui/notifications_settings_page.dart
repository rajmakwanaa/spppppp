import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../auth/data/providers.dart';
import '../data/notifications_providers.dart';

class NotificationsSettingsPage extends ConsumerWidget {
  const NotificationsSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(notificationSettingsProvider);
    final user = ref.watch(authStateProvider).value;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: const Center(child: Text('Please log in')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Notifications'),
        centerTitle: true,
      ),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (settings) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.1),
                    Theme.of(context)
                        .colorScheme
                        .secondary
                        .withValues(alpha: 0.1),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_active_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'Get intelligent reminders and motivational messages to stay on track',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Daily Reminders
            Text(
              'Daily Reminders',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: settings.dailyReminders,
                    onChanged: (value) async {
                      await ref
                          .read(notificationsRepoProvider)
                          .setDailyReminders(user.uid, value);
                      ref.invalidate(notificationSettingsProvider);
                    },
                    title: const Text('Daily Study Reminder'),
                    subtitle: const Text('Remind me to study every day'),
                    secondary: const Icon(Icons.calendar_today_rounded),
                  ),
                  if (settings.dailyReminders) ...[
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.access_time_rounded),
                      title: const Text('Reminder Time'),
                      subtitle: Text(settings.dailyReminderTime),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showTimePicker(
                          context, ref, user.uid, settings.dailyReminderTime),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Progress Notifications
            Text(
              'Progress Notifications',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: settings.streakProtection,
                    onChanged: (value) async {
                      await ref
                          .read(notificationsRepoProvider)
                          .setStreakProtection(user.uid, value);
                      ref.invalidate(notificationSettingsProvider);
                    },
                    title: const Text('Streak Protection'),
                    subtitle: const Text('Remind me to protect my streak'),
                    secondary: const Icon(Icons.local_fire_department_rounded),
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: settings.goalReminders,
                    onChanged: (value) async {
                      await ref
                          .read(notificationsRepoProvider)
                          .setGoalReminders(user.uid, value);
                      ref.invalidate(notificationSettingsProvider);
                    },
                    title: const Text('Goal Reminders'),
                    subtitle: const Text('Remind me about daily goals'),
                    secondary: const Icon(Icons.flag_rounded),
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: settings.goalCompleted,
                    onChanged: (value) async {
                      await ref
                          .read(notificationsRepoProvider)
                          .setGoalCompleted(user.uid, value);
                      ref.invalidate(notificationSettingsProvider);
                    },
                    title: const Text('Goal Completed'),
                    subtitle: const Text('Celebrate when I reach my goal'),
                    secondary: const Icon(Icons.celebration_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Session Notifications
            Text(
              'Session Notifications',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: settings.breakReminders,
                    onChanged: (value) async {
                      await ref
                          .read(notificationsRepoProvider)
                          .setBreakReminders(user.uid, value);
                      ref.invalidate(notificationSettingsProvider);
                    },
                    title: const Text('Break Reminders'),
                    subtitle: const Text('Remind me to take breaks'),
                    secondary: const Icon(Icons.coffee_rounded),
                  ),
                  const Divider(),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: settings.achievementUnlocked,
                    onChanged: (value) async {
                      await ref
                          .read(notificationsRepoProvider)
                          .setAchievementUnlocked(user.uid, value);
                      ref.invalidate(notificationSettingsProvider);
                    },
                    title: const Text('Achievement Unlocked'),
                    subtitle: const Text('Notify when I unlock achievements'),
                    secondary: const Icon(Icons.emoji_events_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Motivational
            Text(
              'Motivational',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: settings.motivational,
                    onChanged: (value) async {
                      await ref
                          .read(notificationsRepoProvider)
                          .setMotivational(user.uid, value);
                      ref.invalidate(notificationSettingsProvider);
                    },
                    title: const Text('Motivational Messages'),
                    subtitle: const Text('Random motivational quotes'),
                    secondary: const Icon(Icons.auto_awesome_rounded),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Reports
            Text(
              'Reports',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            GlassCard(
              child: Column(
                children: [
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: settings.weeklyReport,
                    onChanged: (value) async {
                      await ref
                          .read(notificationsRepoProvider)
                          .setWeeklyReport(user.uid, value);
                      ref.invalidate(notificationSettingsProvider);
                    },
                    title: const Text('Weekly Report'),
                    subtitle: const Text('Get weekly progress summary'),
                    secondary: const Icon(Icons.bar_chart_rounded),
                  ),
                  if (settings.weeklyReport) ...[
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.event_rounded),
                      title: const Text('Report Day'),
                      subtitle: Text(settings.weeklyReportDay),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _showDayPicker(
                          context, ref, user.uid, settings.weeklyReportDay),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  void _showTimePicker(BuildContext context, WidgetRef ref, String userId,
      String currentTime) async {
    final parts = currentTime.split(':');
    final initialTime = TimeOfDay(
      hour: int.parse(parts[0]),
      minute: int.parse(parts[1]),
    );

    final time = await showTimePicker(
      context: context,
      initialTime: initialTime,
    );

    if (time != null) {
      final timeString =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
      await ref
          .read(notificationsRepoProvider)
          .setDailyReminderTime(userId, timeString);
      ref.invalidate(notificationSettingsProvider);
    }
  }

  void _showDayPicker(
      BuildContext context, WidgetRef ref, String userId, String currentDay) {
    final days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Day'),
        content: RadioGroup<String>(
          groupValue: currentDay,
          onChanged: (value) async {
            if (value != null) {
              await ref
                  .read(notificationsRepoProvider)
                  .setWeeklyReportDay(userId, value);
              ref.invalidate(notificationSettingsProvider);
              if (context.mounted) Navigator.pop(context);
            }
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: days
                .map((day) => RadioListTile<String>(
                      value: day,
                      title: Text(day),
                    ))
                .toList(),
          ),
        ),
      ),
    );
  }
}
