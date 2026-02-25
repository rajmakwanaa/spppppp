enum NotificationType {
  dailyReminder,
  streakProtection,
  goalReminder,
  goalCompleted,
  breakReminder,
  motivational,
  achievementUnlocked,
  weeklyReport,
}

class SmartNotification {
  final String id;
  final String title;
  final String body;
  final NotificationType type;
  final DateTime scheduledTime;
  final Map<String, dynamic>? data;

  const SmartNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.scheduledTime,
    this.data,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'type': type.index,
      'scheduledTime': scheduledTime.toIso8601String(),
      'data': data,
    };
  }

  factory SmartNotification.fromJson(Map<String, dynamic> json) {
    return SmartNotification(
      id: json['id'] as String,
      title: json['title'] as String,
      body: json['body'] as String,
      type: NotificationType.values[json['type'] as int],
      scheduledTime: DateTime.parse(json['scheduledTime'] as String),
      data: json['data'] as Map<String, dynamic>?,
    );
  }
}
