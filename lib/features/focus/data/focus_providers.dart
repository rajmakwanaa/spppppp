import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/providers.dart';
import '../../../shared/providers.dart';
import '../../../core/services/analytics_service.dart';
import '../../../core/services/notification_service.dart';
import 'focus_repo.dart';

final focusRepoProvider = Provider<FocusRepo>((ref) {
  return FocusRepo(
    ref.watch(firestoreProvider),
    ref.watch(firebaseAuthProvider),
    ref.watch(analyticsServiceProvider),
    ref.watch(notificationServiceProvider),
  );
});
