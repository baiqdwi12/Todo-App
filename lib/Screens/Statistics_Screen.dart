import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../Providers/Todo_Providers.dart';
import '../Models/Statistics.dart';
import '../constants/app_styles.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text('Statistics', style: AppStyles.appBarTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.deepPurple),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<TodoProvider>(
        builder: (context, todoProvider, child) {
          final stats = todoProvider.statistics;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _OverviewCards(stats: stats),
                const SizedBox(height: 24),
                _StreakSection(stats: stats),
                const SizedBox(height: 24),
                _WeeklyProgressChart(stats: stats),
                const SizedBox(height: 24),
                _MonthlyProgressChart(stats: stats),
                const SizedBox(height: 24),
                _AchievementsSection(stats: stats),
                const SizedBox(height: 24),
                _MotivationalSection(stats: stats),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OverviewCards extends StatelessWidget {
  final Statistics stats;
  const _OverviewCards({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Overview', style: AppStyles.heading3),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Total',
                value: stats.totalTodos.toString(),
                icon: Icons.list_alt,
                color: Colors.deepPurple,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Completed',
                value: stats.completedTodos.toString(),
                icon: Icons.check_circle,
                color: Colors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Ongoing',
                value: stats.ongoingTodos.toString(),
                icon: Icons.pending,
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Rate',
                value: '${stats.completionRate.toStringAsFixed(1)}%',
                icon: Icons.trending_up,
                color: Colors.blue,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(value, style: AppStyles.statNumber.copyWith(color: color)),
          Text(
            title,
            style: AppStyles.statLabel.copyWith(color: color.withOpacity(0.8)),
          ),
        ],
      ),
    );
  }
}

class _StreakSection extends StatelessWidget {
  final Statistics stats;
  const _StreakSection({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.deepPurple, Colors.deepOrange],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '🔥 Current Streak',
                  style: AppStyles.labelMedium.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  '${stats.currentStreak} days',
                  style: AppStyles.heading1.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '🏆 Longest Streak',
                  style: AppStyles.labelMedium.copyWith(color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  '${stats.longestStreak} days',
                  style: AppStyles.heading1.copyWith(color: Colors.white),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyProgressChart extends StatelessWidget {
  final Statistics stats;
  const _WeeklyProgressChart({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Weekly Progress', style: AppStyles.heading3),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY:
                  stats.weeklyProgress
                      .map((p) => p.total.toDouble())
                      .reduce((a, b) => a > b ? a : b) +
                  2,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: true),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      const days = [
                        'Mon',
                        'Tue',
                        'Wed',
                        'Thu',
                        'Fri',
                        'Sat',
                        'Sun',
                      ];
                      return Text(
                        days[value.toInt()],
                        style: AppStyles.labelMedium.copyWith(
                          color: Colors.deepPurple,
                        ),
                      );
                    },
                  ),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: false),
              barGroups: stats.weeklyProgress.asMap().entries.map((entry) {
                final i = entry.key;
                final progress = entry.value;
                return BarChartGroupData(
                  x: i,
                  barRods: [
                    BarChartRodData(
                      toY: progress.total.toDouble(),
                      color: Colors.grey[300],
                      width: 20,
                    ),
                    BarChartRodData(
                      toY: progress.completed.toDouble(),
                      color: Colors.deepPurple,
                      width: 20,
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

class _MonthlyProgressChart extends StatelessWidget {
  final Statistics stats;
  const _MonthlyProgressChart({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Monthly Overview', style: AppStyles.heading3),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: LineChart(
            LineChartData(
              gridData: FlGridData(show: false),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: true),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      const months = ['Jan', 'Feb', 'Mar', 'Apr'];
                      return Text(
                        months[value.toInt()],
                        style: AppStyles.labelMedium.copyWith(
                          color: Colors.deepOrange,
                        ),
                      );
                    },
                  ),
                ),
                rightTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: stats.monthlyProgress.asMap().entries.map((entry) {
                    return FlSpot(
                      entry.key.toDouble(),
                      entry.value.completionRate,
                    );
                  }).toList(),
                  isCurved: true,
                  color: Colors.deepOrange,
                  barWidth: 3,
                  dotData: FlDotData(show: true),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AchievementsSection extends StatelessWidget {
  final Statistics stats;
  const _AchievementsSection({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Achievements', style: AppStyles.heading3),
        const SizedBox(height: 16),
        if (stats.achievements.isEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                'Complete more todos to unlock achievements!',
                style: AppStyles.bodyMedium.copyWith(color: Colors.grey[600]),
              ),
            ),
          )
        else
          ...stats.achievements
              .map((achievement) => _AchievementCard(achievement: achievement))
              .toList(),
      ],
    );
  }
}

class _AchievementCard extends StatelessWidget {
  final Achievement achievement;
  const _AchievementCard({required this.achievement});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.deepPurple.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.deepPurple.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Text(achievement.emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(achievement.title, style: AppStyles.todoTitle),
                Text(achievement.description, style: AppStyles.todoDescription),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MotivationalSection extends StatelessWidget {
  final Statistics stats;
  const _MotivationalSection({required this.stats});

  @override
  Widget build(BuildContext context) {
    String message = 'Keep up the great work!';
    String emoji = '🎉';

    if (stats.completionRate >= 80) {
      message = 'You\'re absolutely crushing it!';
      emoji = '🚀';
    } else if (stats.completionRate >= 60) {
      message = 'You\'re doing great!';
      emoji = '💪';
    } else if (stats.completionRate >= 40) {
      message = 'You\'re making progress!';
      emoji = '📈';
    } else if (stats.completionRate >= 20) {
      message = 'Every step counts!';
      emoji = '🌟';
    } else {
      message = 'Start your journey today!';
      emoji = '✨';
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.deepPurple.withOpacity(0.1),
            Colors.deepOrange.withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.deepPurple.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(message, style: AppStyles.heading3, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            'Completion Rate: ${stats.completionRate.toStringAsFixed(1)}%',
            style: AppStyles.bodyMedium.copyWith(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
