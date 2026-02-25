import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/analytics_service.dart';
import '../../auth/data/providers.dart';
import '../../../shared/providers.dart';
import 'blocker_repo.dart';
import 'blocker_platform.dart';
import 'blocked_app.dart';

class BlockerState {
  final bool isAndroid;
  final bool accessibilityEnabled;
  final bool blockerEnabled;
  final List<BlockedApp> apps;
  final bool shortsReelsEnabled;
  final List<String> blockedKeywords;
  final List<String> blockedDomains;
  final Map<String, int> blockCountsToday;

  const BlockerState({
    required this.isAndroid,
    required this.accessibilityEnabled,
    required this.blockerEnabled,
    required this.apps,
    required this.shortsReelsEnabled,
    required this.blockedKeywords,
    required this.blockedDomains,
    required this.blockCountsToday,
  });

  BlockerState copyWith({
    bool? accessibilityEnabled,
    bool? blockerEnabled,
    List<BlockedApp>? apps,
    bool? shortsReelsEnabled,
    List<String>? blockedKeywords,
    List<String>? blockedDomains,
    Map<String, int>? blockCountsToday,
  }) {
    return BlockerState(
      isAndroid: isAndroid,
      accessibilityEnabled: accessibilityEnabled ?? this.accessibilityEnabled,
      blockerEnabled: blockerEnabled ?? this.blockerEnabled,
      apps: apps ?? this.apps,
      shortsReelsEnabled: shortsReelsEnabled ?? this.shortsReelsEnabled,
      blockedKeywords: blockedKeywords ?? this.blockedKeywords,
      blockedDomains: blockedDomains ?? this.blockedDomains,
      blockCountsToday: blockCountsToday ?? this.blockCountsToday,
    );
  }
}

class BlockerController extends StateNotifier<BlockerState> {
  final BlockerRepo _repo;
  final BlockerPlatform _platform;
  late final StreamSubscription _sub;

  BlockerController(this._repo, this._platform)
      : super(
          BlockerState(
            isAndroid: BlockerPlatform.isAndroid,
            accessibilityEnabled: false,
            blockerEnabled: false,
            apps: const [],
            shortsReelsEnabled: false,
            blockedKeywords: const [],
            blockedDomains: const [],
            blockCountsToday: const {},
          ),
        ) {
    _sub = _repo.watchBlockedApps().listen((apps) async {
      state = state.copyWith(apps: apps);
      await _platform.setBlockedApps(apps.map((e) => e.packageName).toList());
    });
    _init();
  }

  Future<void> _init() async {
    if (!state.isAndroid) return;
    final enabled = await _platform.isAccessibilityEnabled();
    final shorts = await _platform.getShortsReelsEnabled();
    final keywords = await _platform.getBlockedKeywords();
    final domains = await _platform.getBlockedDomains();
    final counts = await _platform.getBlockCountsToday();
    state = state.copyWith(
      accessibilityEnabled: enabled,
      shortsReelsEnabled: shorts,
      blockedKeywords: keywords,
      blockedDomains: domains,
      blockCountsToday: counts,
    );
  }

  Future<void> refreshAccessibility() async {
    if (!state.isAndroid) return;
    final enabled = await _platform.isAccessibilityEnabled();
    state = state.copyWith(accessibilityEnabled: enabled);
  }

  Future<void> openAccessibilitySettings() async {
    await _platform.openAccessibilitySettings();
  }

  Future<void> setBlockerEnabled(bool enabled) async {
    state = state.copyWith(blockerEnabled: enabled);
    await _platform.setBlockerEnabled(enabled);
  }

  Future<void> setShortsReelsEnabled(bool enabled) async {
    state = state.copyWith(shortsReelsEnabled: enabled);
    await _platform.setShortsReelsEnabled(enabled);
  }

  Future<void> setBlockedKeywords(List<String> keywords) async {
    final clean =
        keywords.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    state = state.copyWith(blockedKeywords: clean);
    await _platform.setBlockedKeywords(clean);
  }

  Future<void> setBlockedDomains(List<String> domains) async {
    final clean =
        domains.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    state = state.copyWith(blockedDomains: clean);
    await _platform.setBlockedDomains(clean);
  }

  Future<void> refreshBlockCounts() async {
    if (!state.isAndroid) return;
    final counts = await _platform.getBlockCountsToday();
    state = state.copyWith(blockCountsToday: counts);
  }

  Future<void> addApp(
      {required String packageName, required String appName}) async {
    await _repo.addBlockedApp(packageName: packageName, appName: appName);
  }

  Future<void> removeApp(String packageName) async {
    await _repo.removeBlockedApp(packageName);
  }

  Future<void> setFocusActive(bool active) async {
    // Called by Focus Mode to enable/disable blocking.
    if (!state.isAndroid) return;
    await setBlockerEnabled(active);
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

final blockerRepoProvider = Provider<BlockerRepo>((ref) {
  return BlockerRepo(
    ref.watch(firestoreProvider),
    ref.watch(firebaseAuthProvider),
    ref.watch(analyticsServiceProvider),
  );
});

final blockerPlatformProvider =
    Provider<BlockerPlatform>((ref) => BlockerPlatform());

final blockerControllerProvider =
    StateNotifierProvider<BlockerController, BlockerState>((ref) {
  final c = BlockerController(
      ref.watch(blockerRepoProvider), ref.watch(blockerPlatformProvider));
  return c;
});
