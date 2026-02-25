import 'dart:io';

import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/space_scaffold.dart';
import '../data/blocker_providers.dart';

class AppPickerPage extends ConsumerStatefulWidget {
  const AppPickerPage({super.key});

  @override
  ConsumerState<AppPickerPage> createState() => _AppPickerPageState();
}

class _AppPickerPageState extends ConsumerState<AppPickerPage> {
  List<AppInfo>? _apps;
  String _q = '';
  bool _loading = true;
  String? _err;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!Platform.isAndroid) return;
    setState(() {
      _loading = true;
      _err = null;
    });
    try {
      final apps = await InstalledApps.getInstalledApps(false, true);
      apps.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      setState(() => _apps = apps);
    } catch (e) {
      setState(() => _err = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!Platform.isAndroid) {
      return const SpaceScaffold(
        body: Center(child: Text('App picker is Android-only.')),
      );
    }

    final blocked = ref
        .watch(blockerControllerProvider)
        .apps
        .map((e) => e.packageName)
        .toSet();
    final filtered = (_apps ?? []).where((a) {
      if (_q.isEmpty) return true;
      final s = _q.toLowerCase();
      return a.name.toLowerCase().contains(s) ||
          a.packageName.toLowerCase().contains(s);
    }).toList();

    return SpaceScaffold(
      appBar: AppBar(
        title: const Text('Add blocked apps'),
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search), hintText: 'Search apps'),
              onChanged: (v) => setState(() => _q = v),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _err != null
                    ? Center(child: Text('Error: $_err'))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, i) {
                          final a = filtered[i];
                          final isBlocked = blocked.contains(a.packageName);
                          final icon = a.icon != null
                              ? Image.memory(a.icon!, width: 34, height: 34)
                              : const Icon(Icons.apps);
                          return ListTile(
                            leading: icon,
                            title: Text(a.name),
                            subtitle: Text(a.packageName,
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            trailing:
                                isBlocked ? const Icon(Icons.check) : null,
                            onTap: () async {
                              await ref
                                  .read(blockerControllerProvider.notifier)
                                  .addApp(
                                      packageName: a.packageName,
                                      appName: a.name);
                              if (context.mounted) context.pop();
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
