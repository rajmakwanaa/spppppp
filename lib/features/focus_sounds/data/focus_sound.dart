import 'package:flutter/material.dart';

enum SoundCategory {
  nature,
  ambient,
  noise,
  music,
}

class FocusSound {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final SoundCategory category;
  final String? assetPath; // For local assets
  final String? url; // For online streaming
  final bool isPremium;

  const FocusSound({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.category,
    this.assetPath,
    this.url,
    this.isPremium = false,
  });

  // For now, we'll use URLs to free sound resources
  // In production, you can add local assets or premium content
  bool get isAvailable => url != null || assetPath != null;
}
