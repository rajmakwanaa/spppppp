import 'package:flutter/material.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final bool unlocked;
  final DateTime? unlockedAt;
  final int targetValue;
  final int currentValue;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.unlocked = false,
    this.unlockedAt,
    this.targetValue = 1,
    this.currentValue = 0,
  });

  double get progress => currentValue / targetValue;

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    IconData? icon,
    Color? color,
    bool? unlocked,
    DateTime? unlockedAt,
    int? targetValue,
    int? currentValue,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      unlocked: unlocked ?? this.unlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'unlocked': unlocked,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'currentValue': currentValue,
    };
  }

  factory Achievement.fromJson(
      Map<String, dynamic> json, Achievement template) {
    return template.copyWith(
      unlocked: json['unlocked'] as bool? ?? false,
      unlockedAt: json['unlockedAt'] != null
          ? DateTime.parse(json['unlockedAt'] as String)
          : null,
      currentValue: json['currentValue'] as int? ?? 0,
    );
  }
}
