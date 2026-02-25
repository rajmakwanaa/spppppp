import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'audio_player_service.dart';
import 'focus_sound.dart';
import 'sounds_library.dart';

final audioPlayerServiceProvider = Provider<AudioPlayerService>((ref) {
  final service = AudioPlayerService();
  ref.onDispose(() => service.dispose());
  return service;
});

final currentSoundProvider = StateProvider<FocusSound?>((ref) => null);

final volumeProvider = StateProvider<double>((ref) => 0.5);

final isPlayingProvider = StreamProvider<bool>((ref) {
  final service = ref.watch(audioPlayerServiceProvider);
  return service.playerStateStream.map((state) => state == PlayerState.playing);
});

final favoriteSoundsProvider =
    StateNotifierProvider<FavoriteSoundsNotifier, List<String>>((ref) {
  return FavoriteSoundsNotifier();
});

class FavoriteSoundsNotifier extends StateNotifier<List<String>> {
  FavoriteSoundsNotifier() : super([]) {
    _loadFavorites();
  }

  static const _key = 'favorite_sounds';

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getStringList(_key) ?? [];
  }

  Future<void> toggleFavorite(String soundId) async {
    final prefs = await SharedPreferences.getInstance();
    if (state.contains(soundId)) {
      state = state.where((id) => id != soundId).toList();
    } else {
      state = [...state, soundId];
    }
    await prefs.setStringList(_key, state);
  }

  bool isFavorite(String soundId) => state.contains(soundId);
}

final soundsByCategoryProvider =
    Provider.family<List<FocusSound>, SoundCategory>((ref, category) {
  return SoundsLibrary.getByCategory(category);
});

final favoriteSoundsListProvider = Provider<List<FocusSound>>((ref) {
  final favoriteIds = ref.watch(favoriteSoundsProvider);
  return favoriteIds
      .map((id) => SoundsLibrary.getById(id))
      .whereType<FocusSound>()
      .toList();
});
