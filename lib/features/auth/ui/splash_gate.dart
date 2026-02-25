import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/space_scaffold.dart';
import '../../onboarding/data/onboarding_providers.dart';
import '../data/providers.dart';

class SplashGate extends ConsumerWidget {
  const SplashGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final onboardingCompleted = ref.watch(onboardingCompletedProvider);

    return authState.when(
      data: (user) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (user == null) {
            context.go('/login');
          } else {
            // Check if onboarding is completed
            onboardingCompleted.when(
              data: (completed) {
                if (!completed) {
                  context.go('/onboarding');
                } else {
                  context.go('/home');
                }
              },
              loading: () {},
              error: (_, __) => context.go('/home'),
            );
          }
        });
        return const _SplashView();
      },
      loading: () => const _SplashView(),
      error: (e, _) => SpaceScaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Startup error: $e'),
          ),
        ),
      ),
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return const SpaceScaffold(body: Center(child: _AnimatedSplash()));
  }
}

class _AnimatedSplash extends StatefulWidget {
  const _AnimatedSplash();

  @override
  State<_AnimatedSplash> createState() => _AnimatedSplashState();
}

class _AnimatedSplashState extends State<_AnimatedSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = Curves.easeInOut.transform(_c.value);
        final scale = 0.92 + (t * 0.06);
        final glow = 0.18 + (t * 0.22);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: cs.primary.withValues(alpha: glow),
                    blurRadius: 44,
                    spreadRadius: 2,
                  )
                ],
              ),
              child: Transform.scale(
                scale: scale,
                child: const Image(
                  image: AssetImage('assets/images/logo_small.png'),
                  width: 140,
                  height: 140,
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Study Space',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              'Focus • Block distractions • Track progress',
              style: TextStyle(color: cs.onSurface.withValues(alpha: 0.75)),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: 26,
              height: 26,
              child: CircularProgressIndicator(
                strokeWidth: 2.6,
                valueColor: AlwaysStoppedAnimation<Color>(
                  cs.primary.withValues(alpha: 0.95),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
