import 'package:flutter/material.dart';

enum TemplateCategory {
  quick,
  standard,
  deep,
  custom,
}

class SessionTemplate {
  final String id;
  final String name;
  final String description;
  final int durationMinutes;
  final IconData icon;
  final Color color;
  final TemplateCategory category;
  final bool isCustom;
  final List<String>? blockedApps;
  final String? focusSoundId;
  final bool strictMode;

  const SessionTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.durationMinutes,
    required this.icon,
    required this.color,
    required this.category,
    this.isCustom = false,
    this.blockedApps,
    this.focusSoundId,
    this.strictMode = false,
  });

  SessionTemplate copyWith({
    String? id,
    String? name,
    String? description,
    int? durationMinutes,
    IconData? icon,
    Color? color,
    TemplateCategory? category,
    bool? isCustom,
    List<String>? blockedApps,
    String? focusSoundId,
    bool? strictMode,
  }) {
    return SessionTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      icon: icon ?? this.icon,
      color: color ?? this.color,
      category: category ?? this.category,
      isCustom: isCustom ?? this.isCustom,
      blockedApps: blockedApps ?? this.blockedApps,
      focusSoundId: focusSoundId ?? this.focusSoundId,
      strictMode: strictMode ?? this.strictMode,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'durationMinutes': durationMinutes,
      'category': category.index,
      'isCustom': isCustom,
      'blockedApps': blockedApps,
      'focusSoundId': focusSoundId,
      'strictMode': strictMode,
    };
  }

  factory SessionTemplate.fromJson(Map<String, dynamic> json) {
    return SessionTemplate(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      durationMinutes: json['durationMinutes'] as int,
      icon: Icons.timer_rounded, // Default icon for custom templates
      color: const Color(0xFF8B5CF6), // Default color
      category: TemplateCategory.values[json['category'] as int],
      isCustom: json['isCustom'] as bool? ?? false,
      blockedApps: (json['blockedApps'] as List<dynamic>?)?.cast<String>(),
      focusSoundId: json['focusSoundId'] as String?,
      strictMode: json['strictMode'] as bool? ?? false,
    );
  }

  String get durationText {
    if (durationMinutes < 60) {
      return '$durationMinutes min';
    } else {
      final hours = durationMinutes ~/ 60;
      final mins = durationMinutes % 60;
      if (mins == 0) {
        return '$hours ${hours == 1 ? 'hour' : 'hours'}';
      }
      return '$hours h $mins min';
    }
  }
}
