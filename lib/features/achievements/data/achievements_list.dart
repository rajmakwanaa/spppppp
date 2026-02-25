import 'package:flutter/material.dart';
import 'achievement.dart';

class AchievementsList {
  static final List<Achievement> all = [
    // First Steps
    Achievement(
      id: 'first_focus',
      title: 'First Focus',
      description: 'Complete your first focus session',
      icon: Icons.rocket_launch_rounded,
      color: const Color(0xFF10B981),
      targetValue: 1,
    ),
    Achievement(
      id: 'first_goal',
      title: 'Goal Setter',
      description: 'Set your first study goal',
      icon: Icons.flag_rounded,
      color: const Color(0xFF3B82F6),
      targetValue: 1,
    ),

    // Streaks
    Achievement(
      id: 'streak_3',
      title: '3-Day Streak',
      description: 'Study for 3 consecutive days',
      icon: Icons.local_fire_department_rounded,
      color: const Color(0xFFF59E0B),
      targetValue: 3,
    ),
    Achievement(
      id: 'streak_7',
      title: 'Week Warrior',
      description: 'Study for 7 consecutive days',
      icon: Icons.local_fire_department_rounded,
      color: const Color(0xFFEF4444),
      targetValue: 7,
    ),
    Achievement(
      id: 'streak_30',
      title: 'Monthly Master',
      description: 'Study for 30 consecutive days',
      icon: Icons.local_fire_department_rounded,
      color: const Color(0xFF8B5CF6),
      targetValue: 30,
    ),

    // Session Count
    Achievement(
      id: 'sessions_10',
      title: 'Getting Started',
      description: 'Complete 10 focus sessions',
      icon: Icons.timer_rounded,
      color: const Color(0xFF06B6D4),
      targetValue: 10,
    ),
    Achievement(
      id: 'sessions_50',
      title: 'Dedicated Learner',
      description: 'Complete 50 focus sessions',
      icon: Icons.timer_rounded,
      color: const Color(0xFF0EA5E9),
      targetValue: 50,
    ),
    Achievement(
      id: 'sessions_100',
      title: 'Century Club',
      description: 'Complete 100 focus sessions',
      icon: Icons.emoji_events_rounded,
      color: const Color(0xFFFBBF24),
      targetValue: 100,
    ),

    // Time-based
    Achievement(
      id: 'early_bird',
      title: 'Early Bird',
      description: 'Start a session before 6 AM',
      icon: Icons.wb_sunny_rounded,
      color: const Color(0xFFFCD34D),
      targetValue: 1,
    ),
    Achievement(
      id: 'night_owl',
      title: 'Night Owl',
      description: 'Study after 10 PM',
      icon: Icons.nightlight_round,
      color: const Color(0xFF6366F1),
      targetValue: 1,
    ),

    // Duration
    Achievement(
      id: 'marathon',
      title: 'Marathon Session',
      description: 'Complete a 2-hour focus session',
      icon: Icons.fitness_center_rounded,
      color: const Color(0xFFEC4899),
      targetValue: 1,
    ),
    Achievement(
      id: 'total_10h',
      title: '10 Hours Total',
      description: 'Accumulate 10 hours of focus time',
      icon: Icons.access_time_rounded,
      color: const Color(0xFF14B8A6),
      targetValue: 600, // minutes
    ),
    Achievement(
      id: 'total_50h',
      title: '50 Hours Total',
      description: 'Accumulate 50 hours of focus time',
      icon: Icons.access_time_rounded,
      color: const Color(0xFF0D9488),
      targetValue: 3000, // minutes
    ),
    Achievement(
      id: 'total_100h',
      title: '100 Hours Master',
      description: 'Accumulate 100 hours of focus time',
      icon: Icons.military_tech_rounded,
      color: const Color(0xFFF59E0B),
      targetValue: 6000, // minutes
    ),

    // Special
    Achievement(
      id: 'perfect_week',
      title: 'Perfect Week',
      description: 'Meet your daily goal every day for a week',
      icon: Icons.star_rounded,
      color: const Color(0xFFFBBF24),
      targetValue: 7,
    ),
    Achievement(
      id: 'distraction_free',
      title: 'Distraction Free',
      description: 'Complete 10 sessions without breaking focus',
      icon: Icons.block_rounded,
      color: const Color(0xFF8B5CF6),
      targetValue: 10,
    ),
  ];

  static Achievement? getById(String id) {
    try {
      return all.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }
}
