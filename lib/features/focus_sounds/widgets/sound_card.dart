import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/focus_sound.dart';
import '../data/focus_sounds_providers.dart';

class SoundCard extends ConsumerWidget {
  final FocusSound sound;

  const SoundCard({super.key, required this.sound});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentSound = ref.watch(currentSoundProvider);
    final isPlayingAsync = ref.watch(isPlayingProvider);
    final favorites = ref.watch(favoriteSoundsProvider);
    final isFavorite = favorites.contains(sound.id);
    final isCurrentSound = currentSound?.id == sound.id;
    final isPlaying = isPlayingAsync.value ?? false;

    return GestureDetector(
      onTap: () => _handleTap(context, ref, isCurrentSound, isPlaying),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              sound.color.withValues(alpha: isCurrentSound ? 0.3 : 0.1),
              sound.color.withValues(alpha: isCurrentSound ? 0.2 : 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isCurrentSound
                ? sound.color
                : sound.color.withValues(alpha: 0.2),
            width: isCurrentSound ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: sound.color.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      sound.icon,
                      color: sound.color,
                      size: 28,
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Name
                  Text(
                    sound.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Description
                  Text(
                    sound.description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.6),
                        ),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Playing indicator
            if (isCurrentSound && isPlaying)
              Positioned(
                top: 8,
                left: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: sound.color,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.graphic_eq_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Playing',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Favorite button
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : sound.color,
                  size: 20,
                ),
                onPressed: () {
                  ref
                      .read(favoriteSoundsProvider.notifier)
                      .toggleFavorite(sound.id);
                },
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ),

            // Premium badge
            if (sound.isPremium)
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star,
                        size: 10,
                        color: Colors.white,
                      ),
                      SizedBox(width: 2),
                      Text(
                        'PRO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _handleTap(BuildContext context, WidgetRef ref, bool isCurrentSound,
      bool isPlaying) async {
    final service = ref.read(audioPlayerServiceProvider);

    if (isCurrentSound) {
      // Toggle play/pause
      if (isPlaying) {
        await service.pause();
      } else {
        await service.resume();
      }
    } else {
      // Play new sound
      try {
        await service.play(sound);
        ref.read(currentSoundProvider.notifier).state = sound;
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to play sound: $e')),
          );
        }
      }
    }
  }
}
