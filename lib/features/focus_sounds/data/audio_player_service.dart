import 'package:audioplayers/audioplayers.dart';
import 'focus_sound.dart';

class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();
  FocusSound? _currentSound;
  double _volume = 0.5;

  AudioPlayerService() {
    _player.setReleaseMode(ReleaseMode.loop);
  }

  Future<void> play(FocusSound sound) async {
    if (sound.url == null && sound.assetPath == null) {
      throw Exception('Sound has no source');
    }

    try {
      await _player.stop();

      if (sound.url != null) {
        await _player.play(UrlSource(sound.url!));
      } else if (sound.assetPath != null) {
        await _player.play(AssetSource(sound.assetPath!));
      }

      _currentSound = sound;
      await _player.setVolume(_volume);
    } catch (e) {
      throw Exception('Failed to play sound: $e');
    }
  }

  Future<void> pause() async {
    await _player.pause();
  }

  Future<void> resume() async {
    await _player.resume();
  }

  Future<void> stop() async {
    await _player.stop();
    _currentSound = null;
  }

  Future<void> setVolume(double volume) async {
    _volume = volume.clamp(0.0, 1.0);
    await _player.setVolume(_volume);
  }

  double get volume => _volume;

  FocusSound? get currentSound => _currentSound;

  bool get isPlaying => _player.state == PlayerState.playing;

  Stream<PlayerState> get playerStateStream => _player.onPlayerStateChanged;

  void dispose() {
    _player.dispose();
  }
}
