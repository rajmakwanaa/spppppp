import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/notification_service.dart';
import '../../auth/data/providers.dart';
import 'achievement.dart';
import 'achievements_repo.dart';

final achievementsRepoProvider = Provider<AchievementsRepository>((ref) {
  return AchievementsRepository(
    ref.watch(analyticsServiceProvider),
    ref.watch(notificationServiceProvider),
  );
});

final achievementsProvider = StreamProvider<List<Achievement>>((ref) async* {
  final user = ref.watch(authStateProvider).value;
  if (user == null) {
    yield [];
    return;
  }

  final repo = ref.watch(achievementsRepoProvider);

  // Initial load
  yield await repo.getAchievements(user.uid);

  // Refresh every 5 seconds to check for updates
  await for (final _ in Stream.periodic(const Duration(seconds: 5))) {
    yield await repo.getAchievements(user.uid);
  }
});

final unlockedAchievementsProvider = Provider<List<Achievement>>((ref) {
  final achievements = ref.watch(achievementsProvider).value ?? [];
  return achievements.where((a) => a.unlocked).toList()
    ..sort((a, b) => (b.unlockedAt ?? DateTime(2000))
        .compareTo(a.unlockedAt ?? DateTime(2000)));
});

final lockedAchievementsProvider = Provider<List<Achievement>>((ref) {
  final achievements = ref.watch(achievementsProvider).value ?? [];
  return achievements.where((a) => !a.unlocked).toList()
    ..sort((a, b) => b.progress.compareTo(a.progress));
});

final achievementStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final achievements = ref.watch(achievementsProvider).value ?? [];
  final unlocked = achievements.where((a) => a.unlocked).length;
  final total = achievements.length;
  final percentage = total > 0 ? (unlocked / total * 100).round() : 0;

  return {
    'unlocked': unlocked,
    'total': total,
    'percentage': percentage,
  };
});
