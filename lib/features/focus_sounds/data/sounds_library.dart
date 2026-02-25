import 'package:flutter/material.dart';
import 'focus_sound.dart';

class SoundsLibrary {
  static final List<FocusSound> all = [
    // Nature Sounds
    const FocusSound(
      id: 'rain',
      name: 'Rain',
      description: 'Gentle rain sounds for deep focus',
      icon: Icons.water_drop_rounded,
      color: Color(0xFF3B82F6),
      category: SoundCategory.nature,
      url: 'https://assets.mixkit.co/active_storage/sfx/2390/2390-preview.mp3',
    ),
    const FocusSound(
      id: 'ocean',
      name: 'Ocean Waves',
      description: 'Calming ocean waves',
      icon: Icons.waves_rounded,
      color: Color(0xFF06B6D4),
      category: SoundCategory.nature,
      url: 'https://assets.mixkit.co/active_storage/sfx/2393/2393-preview.mp3',
    ),
    const FocusSound(
      id: 'forest',
      name: 'Forest',
      description: 'Birds chirping in the forest',
      icon: Icons.forest_rounded,
      color: Color(0xFF10B981),
      category: SoundCategory.nature,
      url: 'https://assets.mixkit.co/active_storage/sfx/2392/2392-preview.mp3',
    ),
    const FocusSound(
      id: 'thunder',
      name: 'Thunderstorm',
      description: 'Distant thunder with rain',
      icon: Icons.thunderstorm_rounded,
      color: Color(0xFF6366F1),
      category: SoundCategory.nature,
      url: 'https://assets.mixkit.co/active_storage/sfx/2394/2394-preview.mp3',
    ),
    const FocusSound(
      id: 'wind',
      name: 'Wind',
      description: 'Gentle wind blowing',
      icon: Icons.air_rounded,
      color: Color(0xFF8B5CF6),
      category: SoundCategory.nature,
      url: 'https://assets.mixkit.co/active_storage/sfx/2395/2395-preview.mp3',
    ),

    // Ambient Sounds
    const FocusSound(
      id: 'cafe',
      name: 'Coffee Shop',
      description: 'Ambient coffee shop chatter',
      icon: Icons.local_cafe_rounded,
      color: Color(0xFF92400E),
      category: SoundCategory.ambient,
      url: 'https://assets.mixkit.co/active_storage/sfx/2396/2396-preview.mp3',
    ),
    const FocusSound(
      id: 'library',
      name: 'Library',
      description: 'Quiet library ambience',
      icon: Icons.menu_book_rounded,
      color: Color(0xFF78350F),
      category: SoundCategory.ambient,
      url: 'https://assets.mixkit.co/active_storage/sfx/2397/2397-preview.mp3',
    ),
    const FocusSound(
      id: 'fireplace',
      name: 'Fireplace',
      description: 'Crackling fireplace',
      icon: Icons.fireplace_rounded,
      color: Color(0xFFEF4444),
      category: SoundCategory.ambient,
      url: 'https://assets.mixkit.co/active_storage/sfx/2398/2398-preview.mp3',
    ),

    // White/Brown/Pink Noise
    const FocusSound(
      id: 'white_noise',
      name: 'White Noise',
      description: 'Pure white noise for blocking distractions',
      icon: Icons.graphic_eq_rounded,
      color: Color(0xFF6B7280),
      category: SoundCategory.noise,
      url: 'https://assets.mixkit.co/active_storage/sfx/2399/2399-preview.mp3',
    ),
    const FocusSound(
      id: 'brown_noise',
      name: 'Brown Noise',
      description: 'Deep brown noise for concentration',
      icon: Icons.equalizer_rounded,
      color: Color(0xFF78350F),
      category: SoundCategory.noise,
      url: 'https://assets.mixkit.co/active_storage/sfx/2400/2400-preview.mp3',
    ),
    const FocusSound(
      id: 'pink_noise',
      name: 'Pink Noise',
      description: 'Balanced pink noise',
      icon: Icons.show_chart_rounded,
      color: Color(0xFFEC4899),
      category: SoundCategory.noise,
      url: 'https://assets.mixkit.co/active_storage/sfx/2401/2401-preview.mp3',
    ),

    // Music (Lo-fi style)
    const FocusSound(
      id: 'lofi',
      name: 'Lo-fi Beats',
      description: 'Chill lo-fi music for studying',
      icon: Icons.music_note_rounded,
      color: Color(0xFF8B5CF6),
      category: SoundCategory.music,
      url: 'https://assets.mixkit.co/active_storage/sfx/2402/2402-preview.mp3',
      isPremium: true,
    ),
  ];

  static List<FocusSound> getByCategory(SoundCategory category) {
    return all.where((sound) => sound.category == category).toList();
  }

  static FocusSound? getById(String id) {
    try {
      return all.firstWhere((sound) => sound.id == id);
    } catch (e) {
      return null;
    }
  }

  static List<SoundCategory> get categories => SoundCategory.values;

  static String getCategoryName(SoundCategory category) {
    switch (category) {
      case SoundCategory.nature:
        return 'Nature';
      case SoundCategory.ambient:
        return 'Ambient';
      case SoundCategory.noise:
        return 'White Noise';
      case SoundCategory.music:
        return 'Music';
    }
  }

  static IconData getCategoryIcon(SoundCategory category) {
    switch (category) {
      case SoundCategory.nature:
        return Icons.nature_rounded;
      case SoundCategory.ambient:
        return Icons.location_city_rounded;
      case SoundCategory.noise:
        return Icons.graphic_eq_rounded;
      case SoundCategory.music:
        return Icons.music_note_rounded;
    }
  }
}
