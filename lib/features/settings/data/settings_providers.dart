import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/providers.dart';
import '../../../shared/providers.dart';
import 'settings_repo.dart';
import 'user_settings.dart';

final settingsRepoProvider = Provider<SettingsRepo>((ref) {
  return SettingsRepo(ref.watch(firestoreProvider), ref.watch(firebaseAuthProvider));
});

final userSettingsProvider = StreamProvider<UserSettings>((ref) {
  return ref.watch(settingsRepoProvider).watch();
});
