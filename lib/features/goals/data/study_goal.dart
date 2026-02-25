class StudyGoal {
  final String id;
  final int dailyMinutes;
  final int currentStreak;
  final int longestStreak;
  final DateTime lastStudyDate;
  final DateTime createdAt;

  StudyGoal({
    required this.id,
    required this.dailyMinutes,
    required this.currentStreak,
    required this.longestStreak,
    required this.lastStudyDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'dailyMinutes': dailyMinutes,
        'currentStreak': currentStreak,
        'longestStreak': longestStreak,
        'lastStudyDate': lastStudyDate,
        'createdAt': createdAt,
      };

  factory StudyGoal.fromMap(String id, Map<String, dynamic> map) => StudyGoal(
        id: id,
        dailyMinutes: (map['dailyMinutes'] ?? 120) as int,
        currentStreak: (map['currentStreak'] ?? 0) as int,
        longestStreak: (map['longestStreak'] ?? 0) as int,
        lastStudyDate: map['lastStudyDate'] == null
            ? DateTime.now()
            : (map['lastStudyDate'] as dynamic).toDate(),
        createdAt: map['createdAt'] == null
            ? DateTime.now()
            : (map['createdAt'] as dynamic).toDate(),
      );
}
