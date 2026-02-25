import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/theme_provider.dart';
import '../../../shared/widgets/glass_card.dart';
import '../../auth/data/providers.dart';
import '../../device_control/data/device_control_providers.dart';
import '../../usage/data/usage_providers.dart';
import '../data/settings_providers.dart';

class SettingsTab extends ConsumerWidget {
  const SettingsTab({super.key});

  void _showThemeDialog(
      BuildContext context, WidgetRef ref, AppThemeMode currentTheme) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Theme'),
        content: RadioGroup<AppThemeMode>(
          groupValue: currentTheme,
          onChanged: (value) {
            if (value != null) {
              ref.read(themeProvider.notifier).setTheme(value);
              Navigator.pop(context);
            }
          },
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<AppThemeMode>(
                value: AppThemeMode.light,
                title: Text('Light'),
                subtitle: Text('Always use light theme'),
              ),
              RadioListTile<AppThemeMode>(
                value: AppThemeMode.dark,
                title: Text('Dark'),
                subtitle: Text('Always use dark theme'),
              ),
              RadioListTile<AppThemeMode>(
                value: AppThemeMode.system,
                title: Text('System'),
                subtitle: Text('Follow system settings'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(userSettingsProvider);
    final notifAccessAsync = ref.watch(notificationAccessProvider);
    final notifEnabledAsync = ref.watch(notificationBlockingEnabledProvider);
    final notifCountAsync = ref.watch(notificationsBlockedTodayProvider);
    final historyEnabledAsync = ref.watch(usageHistoryEnabledProvider);
    final cloudSyncAsync = ref.watch(usageCloudSyncEnabledProvider);

    final currentTheme = ref.watch(themeProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Appearance', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  currentTheme == AppThemeMode.dark
                      ? Icons.dark_mode_rounded
                      : currentTheme == AppThemeMode.light
                          ? Icons.light_mode_rounded
                          : Icons.brightness_auto_rounded,
                ),
                title: const Text('Theme'),
                subtitle: Text(
                  currentTheme == AppThemeMode.dark
                      ? 'Dark'
                      : currentTheme == AppThemeMode.light
                          ? 'Light'
                          : 'System',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => _showThemeDialog(context, ref, currentTheme),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Focus protection',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 10),
              settingsAsync.when(
                data: (s) => SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: s.strictMode,
                  onChanged: (v) =>
                      ref.read(settingsRepoProvider).setStrictMode(v),
                  title: const Text('Strict Mode'),
                  subtitle: const Text(
                      'Require PIN to stop a running focus session early.'),
                ),
                loading: () => const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('Loading settings...'),
                  trailing: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2)),
                ),
                error: (e, _) => Text('Error: $e'),
              ),
              const Divider(),
              settingsAsync.when(
                data: (s) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Set / Change PIN'),
                  subtitle:
                      Text(s.pinHash == null ? 'No PIN set' : 'PIN is set'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.go('/home/settings/pin'),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ],
          ),
        ),
        if (Platform.isAndroid) const SizedBox(height: 14),
        if (Platform.isAndroid)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notifications',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Optionally block notifications from apps you\'ve blocked (Android).',
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 10),
                notifAccessAsync.when(
                  loading: () => const ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Checking notification access...'),
                    trailing: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  error: (e, _) => Text('Error: $e'),
                  data: (hasAccess) {
                    return Column(
                      children: [
                        if (!hasAccess)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading:
                                const Icon(Icons.notifications_off_rounded),
                            title:
                                const Text('Notification access not enabled'),
                            subtitle: const Text(
                                'Enable Notification Access to allow Study Space to block notifications.'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () async {
                              await ref
                                  .read(deviceControlPlatformProvider)
                                  .openNotificationAccessSettings();
                            },
                          )
                        else
                          const ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Icon(Icons.notifications_active_rounded),
                            title: Text('Notification access enabled'),
                          ),
                        const Divider(),
                        notifEnabledAsync.when(
                          loading: () => const ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text('Loading notification settings...'),
                            trailing: SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          error: (e, _) => Text('Error: $e'),
                          data: (enabled) => SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: enabled,
                            onChanged: hasAccess
                                ? (v) async {
                                    await ref
                                        .read(deviceControlPlatformProvider)
                                        .setNotificationBlockingEnabled(v);
                                    ref.invalidate(
                                        notificationBlockingEnabledProvider);
                                    ref.invalidate(
                                        notificationsBlockedTodayProvider);
                                  }
                                : null,
                            title: const Text(
                                'Block notifications from blocked apps'),
                            subtitle: const Text(
                                'Cancels notifications from apps you selected in the Blocker tab.'),
                          ),
                        ),
                        notifCountAsync.when(
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                          data: (c) => ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.block_rounded),
                            title: const Text('Notifications blocked today'),
                            trailing: Text(
                              c.toString(),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        if (Platform.isAndroid) const SizedBox(height: 14),
        if (Platform.isAndroid)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Usage history',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Store daily screen time history locally and (optionally) sync to your Firebase account.',
                  style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 10),
                historyEnabledAsync.when(
                  loading: () => const ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Loading history settings...'),
                    trailing: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                  error: (e, _) => Text('Error: $e'),
                  data: (enabled) => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: enabled,
                    onChanged: (v) async {
                      await ref
                          .read(usageHistoryRepoProvider)
                          .setHistoryEnabled(v);
                      if (!v) {
                        await ref
                            .read(usageHistoryRepoProvider)
                            .clearLocalHistory();
                      }
                      ref.invalidate(usageHistoryEnabledProvider);
                      ref.invalidate(usageHistoryProvider(7));
                      ref.invalidate(usageHistoryProvider(30));
                    },
                    title: const Text('Save daily usage history'),
                    subtitle: const Text('Needed for weekly/monthly graphs.'),
                  ),
                ),
                const Divider(),
                cloudSyncAsync.when(
                  loading: () => const ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Loading cloud sync...'),
                    trailing: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                  error: (e, _) => Text('Error: $e'),
                  data: (enabled) => SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: enabled,
                    onChanged: (v) async {
                      await ref
                          .read(usageHistoryRepoProvider)
                          .setCloudSyncEnabled(v);
                      ref.invalidate(usageCloudSyncEnabledProvider);
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(v
                                ? 'Cloud sync enabled'
                                : 'Cloud sync disabled')),
                      );
                    },
                    title: const Text('Sync history to cloud'),
                    subtitle: const Text(
                        'Saves daily totals to Firestore (users/{uid}/usageDaily).'),
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_outline_rounded),
                  title: const Text('Clear local usage history'),
                  subtitle:
                      const Text('Removes stored daily data on this device.'),
                  onTap: () async {
                    await ref
                        .read(usageHistoryRepoProvider)
                        .clearLocalHistory();
                    ref.invalidate(usageHistoryProvider(7));
                    ref.invalidate(usageHistoryProvider(30));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Local usage history cleared')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Account', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.logout),
                title: const Text('Sign out'),
                onTap: () async {
                  await ref.read(authRepoProvider).signOut();
                  if (context.mounted) context.go('/login');
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
