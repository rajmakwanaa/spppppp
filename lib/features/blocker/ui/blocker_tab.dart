import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/glass_card.dart';
import '../data/blocker_providers.dart';

class BlockerTab extends ConsumerWidget {
  const BlockerTab({super.key});

  Future<List<String>?> _editStringList(
    BuildContext context, {
    required String title,
    required List<String> initial,
    required String hint,
  }) {
    final input = TextEditingController();
    final list = [...initial];

    return showDialog<List<String>>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(title),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: input,
                      decoration: InputDecoration(
                        hintText: hint,
                        suffixIcon: IconButton(
                          onPressed: () {
                            final v = input.text.trim();
                            if (v.isEmpty) return;
                            if (!list.contains(v)) {
                              setState(() => list.add(v));
                            }
                            input.clear();
                          },
                          icon: const Icon(Icons.add_circle_outline_rounded),
                        ),
                      ),
                      onSubmitted: (_) {
                        final v = input.text.trim();
                        if (v.isEmpty) return;
                        if (!list.contains(v)) {
                          setState(() => list.add(v));
                        }
                        input.clear();
                      },
                    ),
                    const SizedBox(height: 12),
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: list.length,
                        itemBuilder: (context, i) {
                          final v = list[i];
                          return ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(v),
                            trailing: IconButton(
                              onPressed: () => setState(() => list.removeAt(i)),
                              icon: const Icon(Icons.close_rounded),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(list),
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(blockerControllerProvider);

    if (!Platform.isAndroid) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'App blocking is Android-only.\n\n'
            'On iOS, Study Space still supports Focus Timer, Tasks, and Stats.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Distraction Blocker',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text(
                  'Blocks selected apps while Focus Mode is active (Android).'),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: state.blockerEnabled,
                onChanged: state.accessibilityEnabled
                    ? (v) => ref
                        .read(blockerControllerProvider.notifier)
                        .setBlockerEnabled(v)
                    : null,
                title: const Text('Focus blocking'),
                subtitle: Text(state.accessibilityEnabled
                    ? 'On/Off'
                    : 'Enable Accessibility service to use blocker'),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(state.accessibilityEnabled
                    ? Icons.check_circle_outline
                    : Icons.warning_amber_outlined),
                title: Text(state.accessibilityEnabled
                    ? 'Accessibility enabled'
                    : 'Accessibility not enabled'),
                subtitle: const Text('Required for blocking apps.'),
                trailing: FilledButton(
                  onPressed: () async {
                    await ref
                        .read(blockerControllerProvider.notifier)
                        .openAccessibilitySettings();
                    // user will come back from settings
                    await Future.delayed(const Duration(milliseconds: 500));
                    await ref
                        .read(blockerControllerProvider.notifier)
                        .refreshAccessibility();
                  },
                  child: Text(state.accessibilityEnabled ? 'Manage' : 'Enable'),
                ),
              ),
            ],
          ),
        ),
        if (state.isAndroid) const SizedBox(height: 14),
        if (state.isAndroid)
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Blocked apps',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                if (state.apps.isEmpty)
                  const Text(
                      'No apps blocked. Tap “Add apps” to select distracting apps.'),
                if (state.apps.isNotEmpty)
                  ...state.apps.map(
                    (a) => Dismissible(
                      key: ValueKey(a.packageName),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withAlpha(64),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Icon(Icons.delete_outline),
                            SizedBox(width: 8),
                            Text('Remove'),
                          ],
                        ),
                      ),
                      onDismissed: (_) => ref
                          .read(blockerControllerProvider.notifier)
                          .removeApp(a.packageName),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.apps),
                        title: Text(a.appName),
                        subtitle: Text(a.packageName,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: IconButton(
                          tooltip: 'Remove',
                          onPressed: () => ref
                              .read(blockerControllerProvider.notifier)
                              .removeApp(a.packageName),
                          icon: const Icon(Icons.close),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: state.accessibilityEnabled
                      ? () => context.go('/home/blocker/apps')
                      : null,
                  icon: const Icon(Icons.add),
                  label: const Text('Add apps'),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text('Advanced blocking',
                        style: Theme.of(context).textTheme.titleLarge),
                  ),
                  IconButton(
                    tooltip: 'Refresh counts',
                    onPressed: () => ref
                        .read(blockerControllerProvider.notifier)
                        .refreshBlockCounts(),
                    icon: const Icon(Icons.refresh),
                  )
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Blocks Shorts/Reels, websites and keywords (best-effort via Accessibility).',
                style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.72),
                ),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: state.shortsReelsEnabled,
                onChanged: state.accessibilityEnabled
                    ? (v) => ref
                        .read(blockerControllerProvider.notifier)
                        .setShortsReelsEnabled(v)
                    : null,
                title: const Text('Block Shorts / Reels'),
                subtitle: const Text('YouTube Shorts, Instagram Reels etc.'),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.text_fields_rounded),
                title: const Text('Blocked keywords'),
                subtitle: Text('${state.blockedKeywords.length} keywords'),
                trailing: const Icon(Icons.chevron_right),
                onTap: state.accessibilityEnabled
                    ? () async {
                        final updated = await _editStringList(
                          context,
                          title: 'Blocked keywords',
                          initial: state.blockedKeywords,
                          hint: 'e.g. reels, shorts, games',
                        );
                        if (updated != null) {
                          await ref
                              .read(blockerControllerProvider.notifier)
                              .setBlockedKeywords(updated);
                        }
                      }
                    : null,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.public_off_rounded),
                title: const Text('Blocked websites'),
                subtitle: Text('${state.blockedDomains.length} domains'),
                trailing: const Icon(Icons.chevron_right),
                onTap: state.accessibilityEnabled
                    ? () async {
                        final updated = await _editStringList(
                          context,
                          title: 'Blocked websites',
                          initial: state.blockedDomains,
                          hint: 'e.g. instagram.com, youtube.com',
                        );
                        if (updated != null) {
                          await ref
                              .read(blockerControllerProvider.notifier)
                              .setBlockedDomains(updated);
                        }
                      }
                    : null,
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.bar_chart_rounded),
                title: const Text('Blocks today'),
                subtitle: Text(
                  'Total: ${state.blockCountsToday['total'] ?? 0} • '
                  'Apps: ${state.blockCountsToday['app'] ?? 0} • '
                  'Keywords: ${state.blockCountsToday['keyword'] ?? 0} • '
                  'Sites: ${state.blockCountsToday['site'] ?? 0} • '
                  'Shorts/Reels: ${state.blockCountsToday['shorts'] ?? 0}',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Note', style: TextStyle(fontWeight: FontWeight.w700)),
              SizedBox(height: 8),
              Text(
                  'If a blocked app opens, Study Space will show an overlay and send you back to focus.'),
            ],
          ),
        ),
      ],
    );
  }
}
