class NotificationSettings {
  final bool dailyReminders;
  final String dailyReminderTime; // Format: "HH:mm"
  final bool streakProtection;
  final bool goalReminders;
  final bool goalCompleted;
  final bool breakReminders;
  final bool motivational;
  final bool achievementUnlocked;
  final bool weeklyReport;
  final String weeklyReportDay; // Monday, Tuesday, etc.

  const NotificationSettings({
    this.dailyReminders = true,
    this.dailyReminderTime = '09:00',
    this.streakProtection = true,
    this.goalReminders = true,
    this.goalCompleted = true,
    this.breakReminders = true,
    this.motivational = false,
    this.achievementUnlocked = true,
    this.weeklyReport = true,
    this.weeklyReportDay = 'Monday',
  });

  NotificationSettings copyWith({
    bool? dailyReminders,
    String? dailyReminderTime,
    bool? streakProtection,
    bool? goalReminders,
    bool? goalCompleted,
    bool? breakReminders,
    bool? motivational,
    bool? achievementUnlocked,
    bool? weeklyReport,
    String? weeklyReportDay,
  }) {
    return NotificationSettings(
      dailyReminders: dailyReminders ?? this.dailyReminders,
      dailyReminderTime: dailyReminderTime ?? this.dailyReminderTime,
      streakProtection: streakProtection ?? this.streakProtection,
      goalReminders: goalReminders ?? this.goalReminders,
      goalCompleted: goalCompleted ?? this.goalCompleted,
      breakReminders: breakReminders ?? this.breakReminders,
      motivational: motivational ?? this.motivational,
      achievementUnlocked: achievementUnlocked ?? this.achievementUnlocked,
      weeklyReport: weeklyReport ?? this.weeklyReport,
      weeklyReportDay: weeklyReportDay ?? this.weeklyReportDay,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dailyReminders': dailyReminders,
      'dailyReminderTime': dailyReminderTime,
      'streakProtection': streakProtection,
      'goalReminders': goalReminders,
      'goalCompleted': goalCompleted,
      'breakReminders': breakReminders,
      'motivational': motivational,
      'achievementUnlocked': achievementUnlocked,
      'weeklyReport': weeklyReport,
      'weeklyReportDay': weeklyReportDay,
    };
  }

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      dailyReminders: json['dailyReminders'] as bool? ?? true,
      dailyReminderTime: json['dailyReminderTime'] as String? ?? '09:00',
      streakProtection: json['streakProtection'] as bool? ?? true,
      goalReminders: json['goalReminders'] as bool? ?? true,
      goalCompleted: json['goalCompleted'] as bool? ?? true,
      breakReminders: json['breakReminders'] as bool? ?? true,
      motivational: json['motivational'] as bool? ?? false,
      achievementUnlocked: json['achievementUnlocked'] as bool? ?? true,
      weeklyReport: json['weeklyReport'] as bool? ?? true,
      weeklyReportDay: json['weeklyReportDay'] as String? ?? 'Monday',
    );
  }
}
