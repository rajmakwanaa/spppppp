import 'package:flutter/material.dart';
import 'session_template.dart';

class TemplatesLibrary {
  static final List<SessionTemplate> defaults = [
    // Quick Focus
    const SessionTemplate(
      id: 'quick_15',
      name: 'Quick Focus',
      description: 'Short burst of concentration',
      durationMinutes: 15,
      icon: Icons.flash_on_rounded,
      color: Color(0xFFFBBF24),
      category: TemplateCategory.quick,
    ),
    const SessionTemplate(
      id: 'pomodoro',
      name: 'Pomodoro',
      description: 'Classic 25-minute technique',
      durationMinutes: 25,
      icon: Icons.timer_rounded,
      color: Color(0xFFEF4444),
      category: TemplateCategory.quick,
    ),
    const SessionTemplate(
      id: 'quick_30',
      name: 'Half Hour',
      description: 'Perfect for quick tasks',
      durationMinutes: 30,
      icon: Icons.schedule_rounded,
      color: Color(0xFFF59E0B),
      category: TemplateCategory.quick,
    ),

    // Standard Sessions
    const SessionTemplate(
      id: 'study_45',
      name: 'Study Sprint',
      description: 'Ideal for focused studying',
      durationMinutes: 45,
      icon: Icons.menu_book_rounded,
      color: Color(0xFF3B82F6),
      category: TemplateCategory.standard,
    ),
    const SessionTemplate(
      id: 'standard_60',
      name: 'One Hour',
      description: 'Standard focus session',
      durationMinutes: 60,
      icon: Icons.access_time_rounded,
      color: Color(0xFF8B5CF6),
      category: TemplateCategory.standard,
    ),
    const SessionTemplate(
      id: 'study_90',
      name: 'Extended Study',
      description: 'Deep work session',
      durationMinutes: 90,
      icon: Icons.school_rounded,
      color: Color(0xFF6366F1),
      category: TemplateCategory.standard,
    ),

    // Deep Work
    const SessionTemplate(
      id: 'deep_120',
      name: 'Deep Work',
      description: 'Maximum concentration mode',
      durationMinutes: 120,
      icon: Icons.psychology_rounded,
      color: Color(0xFF8B5CF6),
      category: TemplateCategory.deep,
      strictMode: true,
    ),
    const SessionTemplate(
      id: 'exam_prep',
      name: 'Exam Prep',
      description: 'Intensive exam preparation',
      durationMinutes: 150,
      icon: Icons.assignment_rounded,
      color: Color(0xFFEC4899),
      category: TemplateCategory.deep,
      strictMode: true,
    ),
    const SessionTemplate(
      id: 'marathon',
      name: 'Marathon',
      description: 'Ultimate focus challenge',
      durationMinutes: 180,
      icon: Icons.fitness_center_rounded,
      color: Color(0xFF10B981),
      category: TemplateCategory.deep,
      strictMode: true,
    ),
  ];

  static List<SessionTemplate> getByCategory(TemplateCategory category) {
    return defaults.where((t) => t.category == category).toList();
  }

  static SessionTemplate? getById(String id) {
    try {
      return defaults.firstWhere((t) => t.id == id);
    } catch (e) {
      return null;
    }
  }

  static String getCategoryName(TemplateCategory category) {
    switch (category) {
      case TemplateCategory.quick:
        return 'Quick Focus';
      case TemplateCategory.standard:
        return 'Standard';
      case TemplateCategory.deep:
        return 'Deep Work';
      case TemplateCategory.custom:
        return 'Custom';
    }
  }

  static String getCategoryDescription(TemplateCategory category) {
    switch (category) {
      case TemplateCategory.quick:
        return '15-30 minutes';
      case TemplateCategory.standard:
        return '45-90 minutes';
      case TemplateCategory.deep:
        return '2+ hours';
      case TemplateCategory.custom:
        return 'Your templates';
    }
  }

  static IconData getCategoryIcon(TemplateCategory category) {
    switch (category) {
      case TemplateCategory.quick:
        return Icons.flash_on_rounded;
      case TemplateCategory.standard:
        return Icons.timer_rounded;
      case TemplateCategory.deep:
        return Icons.psychology_rounded;
      case TemplateCategory.custom:
        return Icons.edit_rounded;
    }
  }
}
