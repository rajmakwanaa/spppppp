import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/space_scaffold.dart';
import '../data/providers.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});
  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  bool _showPass = false;
  String? _err;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await ref.read(authRepoProvider).signIn(
            email: _email.text.trim(),
            password: _pass.text,
          );
      if (mounted) context.go('/home');
    } on FirebaseException catch (e) {
      String errorMsg = 'An error occurred';
      if (e.code == 'network-request-failed') {
        errorMsg =
            'Network error. Please check your internet connection and try again.';
      } else if (e.code == 'user-not-found') {
        errorMsg = 'No account found with this email.';
      } else if (e.code == 'wrong-password') {
        errorMsg = 'Incorrect password.';
      } else if (e.code == 'invalid-email') {
        errorMsg = 'Invalid email address.';
      } else if (e.code == 'user-disabled') {
        errorMsg = 'This account has been disabled.';
      } else {
        errorMsg = e.message ?? e.code;
      }
      setState(() => _err = errorMsg);
    } catch (e) {
      setState(() => _err = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _google() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final cred = await ref.read(authRepoProvider).signInWithGoogle();
      final user = cred.user;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set(
          {
            'email': user.email,
            'displayName': user.displayName,
            'photoUrl': user.photoURL,
            'lastLoginAt': FieldValue.serverTimestamp(),
            'createdAt': FieldValue.serverTimestamp(),
            'strictMode': false,
          },
          SetOptions(merge: true),
        );
      }
      if (mounted) context.go('/home');
    } on FirebaseException catch (e) {
      setState(() => _err = e.message ?? e.code);
    } catch (e) {
      setState(() => _err = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SpaceScaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              children: [
                const SizedBox(height: 14),
                const Image(
                  image: AssetImage('assets/images/logo_small.png'),
                  width: 86,
                  height: 86,
                ),
                const SizedBox(height: 10),
                Text(
                  'Study Space',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.3,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Login to start your focus sessions',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: cs.onSurface.withValues(alpha: 0.72)),
                ),
                const SizedBox(height: 18),
                GlassCard(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Welcome back',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.alternate_email_rounded),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _pass,
                        obscureText: !_showPass,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) {
                          if (!_busy) _submit();
                        },
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_rounded),
                          suffixIcon: IconButton(
                            onPressed: () =>
                                setState(() => _showPass = !_showPass),
                            icon: Icon(
                              _showPass
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _busy ? null : () => context.go('/forgot'),
                          child: const Text('Forgot password?'),
                        ),
                      ),
                      if (_err != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _err!,
                          style: TextStyle(color: cs.error),
                        ),
                      ],
                      const SizedBox(height: 14),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: _busy
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Login'),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                              child: Divider(
                                  color: cs.onSurface.withValues(alpha: 0.20))),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            child: Text('OR',
                                style: TextStyle(
                                    color:
                                        cs.onSurface.withValues(alpha: 0.65))),
                          ),
                          Expanded(
                              child: Divider(
                                  color: cs.onSurface.withValues(alpha: 0.20))),
                        ],
                      ),
                      const SizedBox(height: 14),
                      OutlinedButton.icon(
                        onPressed: _busy ? null : _google,
                        icon: const Image(
                          image: AssetImage('assets/images/google_logo.png'),
                          width: 18,
                          height: 18,
                        ),
                        label: const Text('Continue with Google'),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('New here?',
                              style: TextStyle(
                                  color: cs.onSurface.withValues(alpha: 0.75))),
                          TextButton(
                            onPressed:
                                _busy ? null : () => context.go('/register'),
                            child: const Text('Create account'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
