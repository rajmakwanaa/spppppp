import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/glass_card.dart';
import '../../../shared/widgets/space_scaffold.dart';
import '../data/pin_hasher.dart';
import '../data/settings_providers.dart';

class PinSetupPage extends ConsumerStatefulWidget {
  const PinSetupPage({super.key});

  @override
  ConsumerState<PinSetupPage> createState() => _PinSetupPageState();
}

class _PinSetupPageState extends ConsumerState<PinSetupPage> {
  final _pin1 = TextEditingController();
  final _pin2 = TextEditingController();
  bool _busy = false;
  String? _err;

  @override
  void dispose() {
    _pin1.dispose();
    _pin2.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final p1 = _pin1.text.trim();
    final p2 = _pin2.text.trim();
    if (p1.length < 4) {
      setState(() => _err = 'PIN must be at least 4 digits.');
      return;
    }
    if (p1 != p2) {
      setState(() => _err = 'PINs do not match.');
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      final h = hashPin(uid: uid, pin: p1);
      await ref.read(settingsRepoProvider).setPinHash(h);
      if (mounted) context.pop();
    } catch (e) {
      setState(() => _err = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clear() async {
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await ref.read(settingsRepoProvider).setPinHash(null);
      if (mounted) context.pop();
    } catch (e) {
      setState(() => _err = e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SpaceScaffold(
      appBar: AppBar(title: const Text('Set PIN')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: GlassCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Strict Mode PIN', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  const Text('Used to stop a running focus session early when Strict Mode is enabled.'),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _pin1,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'New PIN'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _pin2,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Confirm PIN'),
                  ),
                  const SizedBox(height: 12),
                  if (_err != null) ...[
                    Text(_err!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
                    const SizedBox(height: 8),
                  ],
                  FilledButton(
                    onPressed: _busy ? null : _save,
                    child: _busy
                        ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Save PIN'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _busy ? null : _clear,
                    child: const Text('Remove PIN'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
