import 'dart:math';

class NotificationMessages {
  static final Random _random = Random();

  // Daily Reminders
  static final List<String> dailyReminders = [
    'Time to focus! You haven\'t studied today 📚',
    'Your brain is ready for some learning! Let\'s go 🧠',
    'A little progress each day adds up! Start now 💪',
    'Your future self will thank you for studying today ✨',
    'Don\'t break the chain! Time for your daily focus 🔥',
    'Knowledge is power! Let\'s build some today 🚀',
    'The best time to study was yesterday. The next best time is now ⏰',
    'Your goals are waiting! Let\'s make progress 🎯',
  ];

  // Streak Protection
  static final List<String> streakProtection = [
    'You\'re on a {streak}-day streak! Don\'t break it now 🔥',
    'Protect your {streak}-day streak! Just one session today 💪',
    'Your {streak}-day streak is impressive! Keep it going 🌟',
    '{streak} days strong! Let\'s make it {next} 🚀',
    'Don\'t let your {streak}-day streak end! Quick session? ⚡',
  ];

  // Goal Reminders
  static final List<String> goalReminders = [
    'You need {remaining} more minutes to reach today\'s goal 🎯',
    'Almost there! {remaining} minutes left for your goal 💪',
    'You\'re {percent}% to your goal! Finish strong 🔥',
    'Don\'t give up now! {remaining} minutes to go ⏰',
    'Your goal is within reach! {remaining} minutes left 🌟',
  ];

  // Goal Completed
  static final List<String> goalCompleted = [
    '🎉 Goal completed! You\'re amazing!',
    '🌟 Daily goal achieved! Keep crushing it!',
    '💪 You did it! Goal completed for today!',
    '🔥 On fire! Another goal in the books!',
    '✨ Fantastic! You\'ve reached your goal!',
    '🚀 Goal smashed! You\'re unstoppable!',
    '🎯 Bullseye! Goal completed perfectly!',
  ];

  // Break Reminders
  static final List<String> breakReminders = [
    'Time for a break! Rest your mind for 5 minutes 🧘',
    'Great work! Take a short break now 💆',
    'You\'ve earned a break! Stretch and relax 🌿',
    'Break time! Your brain needs rest too 🌸',
    'Pause and recharge! 5-minute break 🔋',
  ];

  // Motivational Messages
  static final List<String> motivational = [
    'Believe in yourself! You can do this 💪',
    'Every expert was once a beginner. Keep going! 🌱',
    'Success is the sum of small efforts repeated daily 🎯',
    'You\'re capable of amazing things! 🌟',
    'Focus on progress, not perfection ✨',
    'Your dedication will pay off! Keep pushing 🚀',
    'Great things never come from comfort zones 🔥',
    'You\'re building your future, one session at a time 🏗️',
  ];

  // Achievement Unlocked
  static String achievementUnlocked(String achievementName) {
    return '🏆 Achievement Unlocked: $achievementName!';
  }

  // Weekly Report
  static final List<String> weeklyReport = [
    'Your weekly report is ready! Check your progress 📊',
    'Week summary available! See how you did 📈',
    'Time to review your week! Great insights await 🎯',
    'Weekly stats are in! You\'re making progress 🌟',
  ];

  // Helper methods
  static String getRandomDailyReminder() {
    return dailyReminders[_random.nextInt(dailyReminders.length)];
  }

  static String getStreakProtection(int streak) {
    final message = streakProtection[_random.nextInt(streakProtection.length)];
    return message
        .replaceAll('{streak}', streak.toString())
        .replaceAll('{next}', (streak + 1).toString());
  }

  static String getGoalReminder(int remainingMinutes, int percent) {
    final message = goalReminders[_random.nextInt(goalReminders.length)];
    return message
        .replaceAll('{remaining}', remainingMinutes.toString())
        .replaceAll('{percent}', percent.toString());
  }

  static String getRandomGoalCompleted() {
    return goalCompleted[_random.nextInt(goalCompleted.length)];
  }

  static String getRandomBreakReminder() {
    return breakReminders[_random.nextInt(breakReminders.length)];
  }

  static String getRandomMotivational() {
    return motivational[_random.nextInt(motivational.length)];
  }

  static String getRandomWeeklyReport() {
    return weeklyReport[_random.nextInt(weeklyReport.length)];
  }
}
