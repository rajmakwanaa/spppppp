import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../blocker/data/blocker_providers.dart';
import '../../settings/data/pin_hasher.dart';
import '../../settings/data/settings_providers.dart';
import '../../goals/data/goals_providers.dart';
import '../data/focus_providers.dart';
import '../data/focus_session.dart';
import '../services/focus_lock_manager.dart';

class FocusSessionPage extends ConsumerStatefulWidget {
  const FocusSessionPage({super.key});

  @override
  ConsumerState<FocusSessionPage> createState() => _FocusSessionPageState();
}

class _FocusSessionPageState extends ConsumerState<FocusSessionPage> {
  static const _focusPresets = [25, 30, 45, 60];
  static const _breakPresets = [5, 10, 15];

  int _focusMinutes = 25;
  int _breakMinutes = 5;

  final _customFocusController = TextEditingController();
  final _customBreakController = TextEditingController();

  bool _inBreak = false;
  bool _running = false;

  late int _remaining = _focusMinutes * 60;
  int _focusSpent = 0;

  Timer? _t;

  @override
  void initState() {
    super.initState();
    _remaining = _focusMinutes * 60;
  }

  int get _focusTotal => _focusMinutes * 60;
  int get _breakTotal => _breakMinutes * 60;

  void _applyPreset({int? focus, int? brk}) {
    if (_running) return;
    setState(() {
      _focusMinutes = focus ?? _focusMinutes;
      _breakMinutes = brk ?? _breakMinutes;
      _inBreak = false;
      _focusSpent = 0;
      _remaining = _focusTotal;
    });
  }

  Future<void> _start() async {
    if (_running) return;

    // Check overlay permission
    final canOverlay = await FocusLockManager.canDrawOverlays();
    if (!canOverlay && mounted) {
      final shouldContinue = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Screen Lock Permission'),
          content: const Text(
            'To prevent distractions, Study Space needs permission to display over other apps. This keeps you focused during study sessions.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Skip'),
            ),
            FilledButton(
              onPressed: () async {
                await FocusLockManager.openOverlaySettings();
                if (context.mounted) Navigator.pop(context, true);
              },
              child: const Text('Grant Permission'),
            ),
          ],
        ),
      );
      if (shouldContinue != true) return;
    }

    // enable blocker
    await ref.read(blockerControllerProvider.notifier).setFocusActive(true);

    // Start focus lock service
    await FocusLockManager.startFocusLock(_fmt(_remaining));

    setState(() => _running = true);
    _t = Timer.periodic(const Duration(seconds: 1), (_) async {
      if (!mounted) return;
      setState(() {
        _remaining = (_remaining - 1).clamp(0, 1 << 30);
        if (!_inBreak) _focusSpent = (_focusSpent + 1).clamp(0, _focusTotal);
      });

      // Update focus lock overlay every second
      await FocusLockManager.updateFocusLockTime(_fmt(_remaining));

      if (_remaining == 0) {
        _t?.cancel();
        if (!_inBreak) {
          // focus finished -> move to break
          await FocusLockManager.stopFocusLock();
          setState(() {
            _running = false;
            _inBreak = true;
            _remaining = _breakTotal;
          });
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Focus complete! Break time.')));
          }
        } else {
          // break finished -> end session
          setState(() => _running = false);
          if (mounted) {
            await _finishAndSave(completed: true);
          }
        }
      }
    });
  }

  void _pause() {
    _t?.cancel();
    FocusLockManager.stopFocusLock();
    setState(() => _running = false);
  }

  Future<bool> _requirePinIfNeeded() async {
    final settings = await ref.read(settingsRepoProvider).getOnce();
    if (!settings.strictMode) return true;

    final pinHash = settings.pinHash;
    if (pinHash == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Strict Mode is ON but no PIN is set. Set PIN in Settings first.')),
        );
      }
      return false;
    }

    if (!mounted) return false;
    final ok = await showDialog<bool>(
          context: context,
          builder: (context) => _PinDialog(expectedHash: pinHash),
        ) ??
        false;

    return ok;
  }

  Future<void> _stopEarly() async {
    final ok = await _requirePinIfNeeded();
    if (!ok) return;
    await _finishAndSave(completed: false);
  }

  Future<void> _finishAndSave({required bool completed}) async {
    _t?.cancel();
    // Stop focus lock
    await FocusLockManager.stopFocusLock();
    // disable blocker
    await ref.read(blockerControllerProvider.notifier).setFocusActive(false);

    final session = FocusSession(
      id: 'local',
      durationSeconds: _focusSpent.clamp(0, _focusTotal),
      breaksSeconds:
          _inBreak ? (_breakTotal - _remaining).clamp(0, _breakTotal) : 0,
      completed: completed && _focusSpent >= _focusTotal,
      createdAt: DateTime.now(),
    );
    await ref.read(focusRepoProvider).addSession(session);

    // Update streak if session completed
    if (completed && _focusSpent >= _focusTotal) {
      try {
        // Calculate today's total minutes from all sessions
        final sessions =
            await ref.read(focusRepoProvider).latestSessions(limit: 100).first;
        final now = DateTime.now();
        final todayMinutes = sessions
            .where((s) =>
                s.createdAt.year == now.year &&
                s.createdAt.month == now.month &&
                s.createdAt.day == now.day)
            .fold<int>(0, (sum, s) => sum + (s.durationSeconds ~/ 60));

        await ref.read(goalsRepoProvider).updateStreak(todayMinutes);
      } catch (e) {
        // Ignore errors in streak update
      }
    }

    if (mounted) Navigator.of(context).pop();
  }

  String _fmt(int s) {
    final m = (s ~/ 60).toString().padLeft(2, '0');
    final r = (s % 60).toString().padLeft(2, '0');
    return '$m:$r';
  }

  double get _progress {
    final total = _inBreak ? _breakTotal : _focusTotal;
    if (total == 0) return 0;
    return 1 - (_remaining / total);
  }

  Future<void> _showCustomTimeDialog(bool isFocus) async {
    final controller =
        isFocus ? _customFocusController : _customBreakController;
    controller.text =
        isFocus ? _focusMinutes.toString() : _breakMinutes.toString();

    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isFocus ? 'Custom Focus Time' : 'Custom Break Time'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Minutes',
                hintText: 'Enter time in minutes',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                suffixText: 'min',
              ),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            Text(
              'Enter a value between 1 and 180 minutes',
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text.trim());
              if (value != null && value > 0 && value <= 180) {
                Navigator.pop(context, value);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a valid time (1-180 minutes)'),
                  ),
                );
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );

    if (result != null) {
      if (isFocus) {
        _applyPreset(focus: result);
      } else {
        _applyPreset(brk: result);
      }
    }
  }

  @override
  void dispose() {
    _t?.cancel();
    _customFocusController.dispose();
    _customBreakController.dispose();
    // best effort: ensure blocker OFF when leaving screen
    ref.read(blockerControllerProvider.notifier).setFocusActive(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = _inBreak ? 'Break' : 'Focus';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        if (!_running && _focusSpent == 0) {
          await ref
              .read(blockerControllerProvider.notifier)
              .setFocusActive(false);
          if (context.mounted) Navigator.of(context).pop();
          return;
        }
        final ok = await _requirePinIfNeeded();
        if (ok) {
          await ref
              .read(blockerControllerProvider.notifier)
              .setFocusActive(false);
          if (context.mounted) Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('$label Session')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!_running && _focusSpent == 0) ...[
                  _PresetRow(
                    title: 'Focus minutes',
                    values: _focusPresets,
                    selected: _focusMinutes,
                    onSelect: (v) => _applyPreset(focus: v),
                    onCustom: () => _showCustomTimeDialog(true),
                  ),
                  const SizedBox(height: 16),
                  _PresetRow(
                    title: 'Break minutes',
                    values: _breakPresets,
                    selected: _breakMinutes,
                    onSelect: (v) => _applyPreset(brk: v),
                    onCustom: () => _showCustomTimeDialog(false),
                  ),
                  const SizedBox(height: 20),
                ],
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(label,
                            style: Theme.of(context)
                                .textTheme
                                .headlineSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                )),
                        const SizedBox(height: 20),
                        SizedBox(
                          height: 200,
                          width: 200,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                height: 200,
                                width: 200,
                                child: CircularProgressIndicator(
                                  value: _progress,
                                  strokeWidth: 12,
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .surfaceContainerHighest
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                              Text(_fmt(_remaining),
                                  style: const TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -1)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                            _inBreak
                                ? 'Take a short break.'
                                : 'Deep work: one task, one timer.',
                            style: TextStyle(
                              fontSize: 15,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                            textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _running ? _pause : _start,
                        icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                        label: Text(_running ? 'Pause' : 'Start'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed:
                            (_running || _focusSpent > 0) ? _stopEarly : null,
                        icon: const Icon(Icons.stop_circle_outlined),
                        label: const Text('End'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Tip: Enable app blocking in Blocker tab for a stayfocused-like experience.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PresetRow extends StatelessWidget {
  final String title;
  final List<int> values;
  final int selected;
  final ValueChanged<int> onSelect;
  final VoidCallback onCustom;

  const _PresetRow({
    required this.title,
    required this.values,
    required this.selected,
    required this.onSelect,
    required this.onCustom,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            )),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final v in values)
              ChoiceChip(
                label: Text('$v'),
                selected: v == selected,
                onSelected: (_) => onSelect(v),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            // Custom button
            ActionChip(
              label: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.edit_outlined, size: 16),
                  SizedBox(width: 4),
                  Text('Custom'),
                ],
              ),
              onPressed: onCustom,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              labelStyle: TextStyle(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _PinDialog extends StatefulWidget {
  final String expectedHash;

  const _PinDialog({required this.expectedHash});

  @override
  State<_PinDialog> createState() => _PinDialogState();
}

class _PinDialogState extends State<_PinDialog> {
  final _pin = TextEditingController();
  String? _err;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _check() {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final entered = _pin.text.trim();
    final h = hashPin(uid: uid, pin: entered);
    if (h == widget.expectedHash) {
      Navigator.pop(context, true);
    } else {
      setState(() => _err = 'Wrong PIN');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Enter PIN'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _pin,
            obscureText: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'PIN'),
            onSubmitted: (_) => _check(),
          ),
          if (_err != null) ...[
            const SizedBox(height: 10),
            Text(_err!,
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel')),
        FilledButton(onPressed: _check, child: const Text('Verify')),
      ],
    );
  }
}
