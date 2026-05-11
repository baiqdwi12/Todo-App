import 'Todo.dart';

class Statistics {
  final int totalTodos;
  final int completedTodos;
  final int ongoingTodos;
  final double completionRate;
  final int currentStreak;
  final int longestStreak;
  final List<DailyProgress> weeklyProgress;
  final List<MonthlyProgress> monthlyProgress;
  final List<Achievement> achievements;

  Statistics({
    required this.totalTodos,
    required this.completedTodos,
    required this.ongoingTodos,
    required this.completionRate,
    required this.currentStreak,
    required this.longestStreak,
    required this.weeklyProgress,
    required this.monthlyProgress,
    required this.achievements,
  });

  factory Statistics.fromTodos(List<Todo> todos) {
    final now = DateTime.now();
    final totalTodos = todos.length;
    final completedTodos = todos.where((t) => t.isCompleted).length;
    final ongoingTodos = totalTodos - completedTodos;
    final completionRate = totalTodos > 0
        ? (completedTodos / totalTodos) * 100
        : 0.0;

    // Calculate streaks
    final sortedTodos = todos.where((t) => t.isCompleted).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

    int currentStreak = 0;
    int longestStreak = 0;
    int tempStreak = 0;
    DateTime? lastDate;

    for (final todo in sortedTodos) {
      final todoDate = DateTime(
        todo.updatedAt.year,
        todo.updatedAt.month,
        todo.updatedAt.day,
      );
      if (lastDate == null) {
        lastDate = todoDate;
        tempStreak = 1;
      } else {
        final diff = lastDate.difference(todoDate).inDays;
        if (diff == 1) {
          tempStreak++;
        } else {
          if (tempStreak > longestStreak) longestStreak = tempStreak;
          tempStreak = 1;
        }
        lastDate = todoDate;
      }
    }
    if (tempStreak > longestStreak) longestStreak = tempStreak;

    // Current streak (last 7 days)
    final weekAgo = now.subtract(const Duration(days: 7));
    final recentTodos = todos
        .where((t) => t.isCompleted && t.updatedAt.isAfter(weekAgo))
        .toList();

    currentStreak = _calculateCurrentStreak(recentTodos, now);

    // Weekly progress
    final weeklyProgress = _calculateWeeklyProgress(todos, now);

    // Monthly progress
    final monthlyProgress = _calculateMonthlyProgress(todos, now);

    // Achievements
    final achievements = _calculateAchievements(
      completedTodos,
      currentStreak,
      longestStreak,
      completionRate,
    );

    return Statistics(
      totalTodos: totalTodos,
      completedTodos: completedTodos,
      ongoingTodos: ongoingTodos,
      completionRate: completionRate,
      currentStreak: currentStreak,
      longestStreak: longestStreak,
      weeklyProgress: weeklyProgress,
      monthlyProgress: monthlyProgress,
      achievements: achievements,
    );
  }

  static int _calculateCurrentStreak(List<Todo> recentTodos, DateTime now) {
    int streak = 0;
    for (int i = 0; i < 7; i++) {
      final checkDate = now.subtract(Duration(days: i));
      final hasTodoOnDate = recentTodos.any((t) {
        final todoDate = DateTime(
          t.updatedAt.year,
          t.updatedAt.month,
          t.updatedAt.day,
        );
        return todoDate.isAtSameMomentAs(checkDate);
      });
      if (hasTodoOnDate) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  static List<DailyProgress> _calculateWeeklyProgress(
    List<Todo> todos,
    DateTime now,
  ) {
    final weekProgress = <DailyProgress>[];
    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayTodos = todos.where((t) {
        final todoDate = DateTime(
          t.createdAt.year,
          t.createdAt.month,
          t.createdAt.day,
        );
        return todoDate.isAtSameMomentAs(date);
      }).toList();

      final completed = dayTodos.where((t) => t.isCompleted).length;
      final total = dayTodos.length;

      weekProgress.add(
        DailyProgress(date: date, completed: completed, total: total),
      );
    }
    return weekProgress;
  }

  static List<MonthlyProgress> _calculateMonthlyProgress(
    List<Todo> todos,
    DateTime now,
  ) {
    final monthProgress = <MonthlyProgress>[];
    for (int i = 3; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final monthTodos = todos.where((t) {
        return t.createdAt.year == month.year &&
            t.createdAt.month == month.month;
      }).toList();

      final completed = monthTodos.where((t) => t.isCompleted).length;
      final total = monthTodos.length;

      monthProgress.add(
        MonthlyProgress(month: month, completed: completed, total: total),
      );
    }
    return monthProgress;
  }

  static List<Achievement> _calculateAchievements(
    int completed,
    int currentStreak,
    int longestStreak,
    double completionRate,
  ) {
    final achievements = <Achievement>[];

    if (completed >= 1)
      achievements.add(
        Achievement('First Step', 'Complete your first todo', '🥇'),
      );
    if (completed >= 10)
      achievements.add(
        Achievement('Getting Started', 'Complete 10 todos', '🎯'),
      );
    if (completed >= 50)
      achievements.add(Achievement('Productive', 'Complete 50 todos', '🚀'));
    if (completed >= 100)
      achievements.add(Achievement('Master', 'Complete 100 todos', '👑'));

    if (currentStreak >= 3)
      achievements.add(Achievement('Consistent', '3-day streak', '🔥'));
    if (currentStreak >= 7)
      achievements.add(Achievement('Week Warrior', '7-day streak', '⚡'));
    if (currentStreak >= 30)
      achievements.add(Achievement('Unstoppable', '30-day streak', '💎'));

    if (longestStreak >= 7)
      achievements.add(
        Achievement('Streak Master', 'Longest streak: 7 days', '🏆'),
      );
    if (completionRate >= 80)
      achievements.add(
        Achievement('High Achiever', '80%+ completion rate', '⭐'),
      );

    return achievements;
  }
}

class DailyProgress {
  final DateTime date;
  final int completed;
  final int total;

  DailyProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  double get completionRate => total > 0 ? (completed / total) * 100 : 0.0;
}

class MonthlyProgress {
  final DateTime month;
  final int completed;
  final int total;

  MonthlyProgress({
    required this.month,
    required this.completed,
    required this.total,
  });

  double get completionRate => total > 0 ? (completed / total) * 100 : 0.0;
}

class Achievement {
  final String title;
  final String description;
  final String emoji;

  Achievement(this.title, this.description, this.emoji);
}
