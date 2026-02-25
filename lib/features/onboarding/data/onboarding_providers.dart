import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/data/providers.dart';
import 'onboarding_repo.dart';

final onboardingRepoProvider = Provider<OnboardingRepo>((ref) {
  return OnboardingRepo();
});

// Provider that checks onboarding status for current user
final onboardingCompletedProvider = FutureProvider<bool>((ref) async {
  final user = await ref.watch(authStateProvider.future);
  if (user == null) return true; // No user, skip onboarding

  final repo = ref.watch(onboardingRepoProvider);
  return repo.isCompleted(user.uid);
});

// Provider to mark onboarding as completed for current user
final markOnboardingCompletedProvider =
    FutureProvider.autoDispose<void>((ref) async {
  final user = await ref.watch(authStateProvider.future);
  if (user == null) return;

  final repo = ref.watch(onboardingRepoProvider);
  await repo.markCompleted(user.uid);
});
