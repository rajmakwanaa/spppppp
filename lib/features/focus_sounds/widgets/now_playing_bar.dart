import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/focus_sound.dart';
import '../data/focus_sounds_providers.dart';

class NowPlayingBar extends ConsumerWidget {
  final FocusSound sound;
  final bool isPlaying;

  const NowPlayingBar({
    super.key,
    required this.sound,
    required this.isPlaying,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final volume = ref.watch(volumeProvider);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Main controls
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                // Sound icon
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: sound.color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    sound.icon,
                    color: sound.color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),

                // Sound info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sound.name,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isPlaying ? 'Playing' : 'Paused',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6),
                            ),
                      ),
                    ],
                  ),
                ),

                // Play/Pause button
                IconButton(
                  icon: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    size: 32,
                  ),
                  onPressed: () => _togglePlayPause(ref),
                  style: IconButton.styleFrom(
                    backgroundColor: sound.color.withValues(alpha: 0.2),
                    foregroundColor: sound.color,
                  ),
                ),
                const SizedBox(width: 8),

                // Stop button
                IconButton(
                  icon: const Icon(Icons.stop_rounded),
                  onPressed: () => _stop(ref),
                  style: IconButton.styleFrom(
                    backgroundColor:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ),

          // Volume slider
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(
                  Icons.volume_down_rounded,
                  size: 20,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                ),
                Expanded(
                  child: Slider(
                    value: volume,
                    onChanged: (value) {
                      ref.read(volumeProvider.notifier).state = value;
                      ref.read(audioPlayerServiceProvider).setVolume(value);
                    },
                    activeColor: sound.color,
                  ),
                ),
                Icon(
                  Icons.volume_up_rounded,
                  size: 20,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _togglePlayPause(WidgetRef ref) async {
    final service = ref.read(audioPlayerServiceProvider);
    if (isPlaying) {
      await service.pause();
    } else {
      await service.resume();
    }
  }

  void _stop(WidgetRef ref) async {
    final service = ref.read(audioPlayerServiceProvider);
    await service.stop();
    ref.read(currentSoundProvider.notifier).state = null;
  }
}
