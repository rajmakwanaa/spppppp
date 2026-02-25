import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/notification_service.dart';
import '../../auth/data/providers.dart';
import '../../../shared/providers.dart';
import 'goals_repo.dart';

final goalsRepoProvider = Provider<GoalsRepo>((ref) {
  return GoalsRepo(
    ref.watch(firestoreProvider),
    ref.watch(firebaseAuthProvider),
    ref.watch(analyticsServiceProvider),
    ref.watch(notificationServiceProvider),
  );
});
