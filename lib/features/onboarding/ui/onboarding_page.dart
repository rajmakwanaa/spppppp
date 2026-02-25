import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/space_scaffold.dart';
import '../../auth/data/providers.dart';
import '../../device_control/data/device_control_providers.dart';
import '../../usage/data/usage_providers.dart';
import '../data/onboarding_providers.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int _currentStep = 0;

  @override
  Widget build(BuildContext context) {
    final usageAccessAsync = ref.watch(hasUsageAccessProvider);
    final notifAccessAsync = ref.watch(notificationAccessProvider);

    return SpaceScaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  onPageChanged: (index) =>
                      setState(() => _currentStep = index),
                  children: [
                    _buildWelcomeStep(),
                    _buildUsageAccessStep(usageAccessAsync),
                    _buildNotificationAccessStep(notifAccessAsync),
                    _buildCompleteStep(),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  4,
                  (index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentStep == index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentStep == index
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          'assets/images/logo.png',
          width: 120,
          height: 120,
        ),
        const SizedBox(height: 30),
        Text(
          'Welcome to Study Space',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          'Block distractions, track your focus time, and boost your productivity',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.7),
              ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 40),
        Text(
          'Swipe to continue →',
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildUsageAccessStep(AsyncValue<bool> usageAccessAsync) {
    return usageAccessAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (hasAccess) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasAccess ? Icons.check_circle : Icons.phone_android,
              size: 80,
              color: hasAccess
                  ? Colors.green
                  : Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 30),
            Text(
              'Usage Access',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Enable Usage Access to track your screen time, app usage, and productivity stats',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.7),
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),
            if (Platform.isAndroid && !hasAccess)
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How to enable:',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildStep('1', 'Tap the button below'),
                    _buildStep('2', 'Find "Study Space" in the list'),
                    _buildStep('3', 'Toggle the switch to enable'),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            if (Platform.isAndroid && !hasAccess)
              FilledButton.icon(
                onPressed: () async {
                  await ref
                      .read(usagePlatformProvider)
                      .openUsageAccessSettings();
                  // Refresh after returning
                  Future.delayed(const Duration(seconds: 1), () {
                    if (mounted) ref.invalidate(hasUsageAccessProvider);
                  });
                },
                icon: const Icon(Icons.settings),
                label: const Text('Open Settings'),
                style: FilledButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
            if (hasAccess)
              Column(
                children: [
                  const Text(
                    '✓ Usage Access Enabled',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Swipe to continue →',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            if (Platform.isAndroid && !hasAccess)
              TextButton(
                onPressed: () => setState(() => _currentStep = 2),
                child: const Text('Skip for now'),
              ),
          ],
        );
      },
    );
  }

  Widget _buildNotificationAccessStep(AsyncValue<bool> notifAccessAsync) {
    return notifAccessAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (hasAccess) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasAccess ? Icons.check_circle : Icons.notifications_off,
              size: 80,
              color: hasAccess
                  ? Colors.green
                  : Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 30),
            Text(
              'Notification Access',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                'Block notifications from distracting apps during focus sessions (Optional)',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.7),
                    ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),
            if (Platform.isAndroid && !hasAccess)
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'How to enable:',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildStep('1', 'Tap the button below'),
                    _buildStep('2', 'Find "Study Space" in the list'),
                    _buildStep('3', 'Toggle the switch to enable'),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: Colors.orange.withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.info_outline,
                              color: Colors.orange, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Android may show a security warning. This is normal for notification access.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurface
                                    .withValues(alpha: 0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
            if (Platform.isAndroid && !hasAccess)
              FilledButton.icon(
                onPressed: () async {
                  await ref
                      .read(deviceControlPlatformProvider)
                      .openNotificationAccessSettings();
                  // Refresh after returning
                  Future.delayed(const Duration(seconds: 1), () {
                    if (mounted) ref.invalidate(notificationAccessProvider);
                  });
                },
                icon: const Icon(Icons.settings),
                label: const Text('Open Settings'),
                style: FilledButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
            if (hasAccess)
              Column(
                children: [
                  const Text(
                    '✓ Notification Access Enabled',
                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Swipe to continue →',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            if (Platform.isAndroid && !hasAccess)
              TextButton(
                onPressed: () => setState(() => _currentStep = 3),
                child: const Text('Skip (Optional)'),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCompleteStep() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.celebration,
          size: 80,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 30),
        Text(
          'All Set!',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'You\'re ready to start your focus journey. Block distractions and track your productivity!',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 40),
        FilledButton.icon(
          onPressed: () async {
            // Get current user
            final user = await ref.read(authStateProvider.future);
            if (user != null) {
              await ref.read(onboardingRepoProvider).markCompleted(user.uid);
            }
            if (!mounted) return;
            context.go('/home');
          },
          icon: const Icon(Icons.arrow_forward),
          label: const Text('Get Started'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color:
                  Theme.of(context).colorScheme.primary.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
