// lib/screens/dashboard_screen.dart
// This file contains the updated Dashboard Screen with interactive charts.

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/task.dart';
import '../providers/tasks_provider.dart';

/// Defines the different views for the chart.
enum ChartView { daily, weekly, monthly }

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  // Keeps track of the currently selected chart view (daily, weekly, or monthly).
  ChartView _selectedView = ChartView.daily;

  // ------------------ STATS FUNCTIONS ------------------

  /// Calculates task statistics for the last N days.
  List<Map<String, dynamic>> getDailyStats(List<Task> tasks, int days) {
    final now = DateTime.now();
    final stats = <Map<String, dynamic>>[];

    for (int i = 0; i < days; i++) {
      final day = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      final nextDay = day.add(const Duration(days: 1));

      final added = tasks
          .where(
            (t) => !t.createdAt.isBefore(day) && t.createdAt.isBefore(nextDay),
          )
          .length;
      final completed = tasks
          .where(
            (t) =>
                t.isCompleted &&
                t.completedAt != null &&
                !t.completedAt!.isBefore(day) &&
                t.completedAt!.isBefore(nextDay),
          )
          .length;
      final pending = tasks
          .where(
            (t) =>
                !t.isCompleted &&
                !t.createdAt.isBefore(day) &&
                t.createdAt.isBefore(nextDay),
          )
          .length;

      stats.add({
        'label': DateFormat(
          'E',
        ).format(day), // 'E' formats to weekday name (e.g., 'Mon')
        'added': added,
        'completed': completed,
        'pending': pending,
      });
    }

    return stats.reversed.toList();
  }

  /// Calculates task statistics for the last N weeks.
  List<Map<String, dynamic>> getWeeklyStats(List<Task> tasks, int weeks) {
    final now = DateTime.now();
    final stats = <Map<String, dynamic>>[];

    for (int i = 0; i < weeks; i++) {
      final start = now.subtract(Duration(days: (i + 1) * 7));
      final end = now.subtract(Duration(days: i * 7));

      final added = tasks
          .where(
            (t) => !t.createdAt.isBefore(start) && t.createdAt.isBefore(end),
          )
          .length;
      final completed = tasks
          .where(
            (t) =>
                t.isCompleted &&
                t.completedAt != null &&
                !t.completedAt!.isBefore(start) &&
                t.completedAt!.isBefore(end),
          )
          .length;
      final pending = tasks
          .where(
            (t) =>
                !t.isCompleted &&
                !t.createdAt.isBefore(start) &&
                t.createdAt.isBefore(end),
          )
          .length;

      stats.add({
        'label': 'W${weeks - i}',
        'added': added,
        'completed': completed,
        'pending': pending,
      });
    }

    return stats.reversed.toList();
  }

  /// Calculates task statistics for the last N months.
  List<Map<String, dynamic>> getMonthlyStats(List<Task> tasks, int months) {
    final now = DateTime.now();
    final stats = <Map<String, dynamic>>[];

    for (int i = 0; i < months; i++) {
      final month = DateTime(now.year, now.month - i, 1);
      final nextMonth = DateTime(month.year, month.month + 1, 1);

      final added = tasks
          .where(
            (t) =>
                !t.createdAt.isBefore(month) && t.createdAt.isBefore(nextMonth),
          )
          .length;
      final completed = tasks
          .where(
            (t) =>
                t.isCompleted &&
                t.completedAt != null &&
                !t.completedAt!.isBefore(month) &&
                t.completedAt!.isBefore(nextMonth),
          )
          .length;
      final pending = tasks
          .where(
            (t) =>
                !t.isCompleted &&
                !t.createdAt.isBefore(month) &&
                t.createdAt.isBefore(nextMonth),
          )
          .length;

      stats.add({
        'label': DateFormat('MMM').format(month),
        'added': added,
        'completed': completed,
        'pending': pending,
      });
    }

    return stats.reversed.toList();
  }

  /// Gets a count of tasks (added, completed, pending) within a specific date range.
  Map<String, int> getTaskStatsInPeriod(
    List<Task> tasks,
    DateTime start,
    DateTime end,
  ) {
    final added = tasks
        .where((t) => !t.createdAt.isBefore(start) && t.createdAt.isBefore(end))
        .length;
    final completed = tasks
        .where(
          (t) =>
              t.isCompleted &&
              t.completedAt != null &&
              !t.completedAt!.isBefore(start) &&
              t.completedAt!.isBefore(end),
        )
        .length;
    final pending = tasks
        .where(
          (t) =>
              !t.isCompleted &&
              !t.createdAt.isBefore(start) &&
              t.createdAt.isBefore(end),
        )
        .length;

    return {"added": added, "completed": completed, "pending": pending};
  }

  // ------------------ UI HELPERS ------------------

  /// Builds the interactive bar chart.
  Widget buildChart(List<Map<String, dynamic>> stats) {
    return SizedBox(
      height: 250,
      child: BarChart(
        BarChartData(
          barTouchData: BarTouchData(
            enabled: true,
            touchTooltipData: BarTouchTooltipData(
              // tooltipBgColor: Colors.black87,
              getTooltipItem: (group, groupIndex, rod, rodIndex) {
                final stat = stats[group.x.toInt()];
                String label = stat['label'];
                String category = rodIndex == 0
                    ? "Added"
                    : rodIndex == 1
                    ? "Completed"
                    : "Pending";
                return BarTooltipItem(
                  "$label\n$category: ${rod.toY.toInt()}",
                  const TextStyle(color: Colors.white),
                );
              },
            ),
          ),
          barGroups: stats.asMap().entries.map((entry) {
            int index = entry.key;
            var stat = entry.value;

            return BarChartGroupData(
              x: index,
              barRods: [
                // Bar for 'Added' tasks
                BarChartRodData(
                  toY: stat['added'].toDouble(),
                  color: Colors.blue,
                ),
                // Bar for 'Completed' tasks
                BarChartRodData(
                  toY: stat['completed'].toDouble(),
                  color: Colors.green,
                ),
                // Bar for 'Pending' tasks
                BarChartRodData(
                  toY: stat['pending'].toDouble(),
                  color: Colors.orange,
                ),
              ],
              barsSpace: 4,
            );
          }).toList(),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  // Prevents errors if value is out of bounds
                  if (value.toInt() < 0 || value.toInt() >= stats.length) {
                    return const SizedBox.shrink();
                  }
                  return Text(stats[value.toInt()]['label']);
                },
              ),
            ),
          ),
          gridData: FlGridData(show: true),
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }

  /// Builds the legend for the chart.
  Widget buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildLegendItem(Colors.blue, "Added"),
        _buildLegendItem(Colors.green, "Completed"),
        _buildLegendItem(Colors.orange, "Pending"),
      ],
    );
  }

  /// Helper widget for a single legend item.
  Widget _buildLegendItem(Color color, String text) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(fontSize: 14)),
      ],
    );
  }

  /// Helper widget for a statistical summary card.
  Widget _buildStatCard({
    required String title,
    required int added,
    required int completed,
    required int pending,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text("Added: $added"),
            Text("Completed: $completed"),
            Text("Pending: $pending"),
          ],
        ),
      ),
    );
  }

  // ------------------ MAIN BUILD ------------------

  @override
  Widget build(BuildContext context) {
    final allTasks = ref.watch(tasksProvider);
    final now = DateTime.now();

    List<Map<String, dynamic>> stats;
    switch (_selectedView) {
      case ChartView.daily:
        stats = getDailyStats(allTasks, 7);
        break;
      case ChartView.weekly:
        stats = getWeeklyStats(allTasks, 4);
        break;
      case ChartView.monthly:
        stats = getMonthlyStats(allTasks, 12);
        break;
    }

    final todayStats = getTaskStatsInPeriod(
      allTasks,
      DateTime(now.year, now.month, now.day),
      now,
    );
    final weeklyStats = getTaskStatsInPeriod(
      allTasks,
      now.subtract(const Duration(days: 7)),
      now,
    );
    final monthlyStats = getTaskStatsInPeriod(
      allTasks,
      DateTime(now.year, now.month, 1),
      now,
    );
    final quarterlyStats = getTaskStatsInPeriod(
      allTasks,
      DateTime(now.year, (now.month - 1) ~/ 3 * 3 + 1, 1),
      now,
    );
    final yearlyStats = getTaskStatsInPeriod(
      allTasks,
      DateTime(now.year, 1, 1),
      now,
    );

    return Scaffold(
      appBar: AppBar(title: const Text("Dashboard")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Stats Chart",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                DropdownButton<ChartView>(
                  value: _selectedView,
                  items: const [
                    DropdownMenuItem(
                      value: ChartView.daily,
                      child: Text("Daily"),
                    ),
                    DropdownMenuItem(
                      value: ChartView.weekly,
                      child: Text("Weekly"),
                    ),
                    DropdownMenuItem(
                      value: ChartView.monthly,
                      child: Text("Monthly"),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() => _selectedView = val!);
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            buildChart(stats),
            const SizedBox(height: 12),
            buildLegend(),
            const SizedBox(height: 24),
            _buildStatCard(
              title: 'Today',
              added: todayStats['added']!,
              completed: todayStats['completed']!,
              pending: todayStats['pending']!,
            ),
            const SizedBox(height: 16),
            _buildStatCard(
              title: 'Weekly (Last 7 Days)',
              added: weeklyStats['added']!,
              completed: weeklyStats['completed']!,
              pending: weeklyStats['pending']!,
            ),
            const SizedBox(height: 16),
            _buildStatCard(
              title: 'Monthly',
              added: monthlyStats['added']!,
              completed: monthlyStats['completed']!,
              pending: monthlyStats['pending']!,
            ),
            const SizedBox(height: 16),
            _buildStatCard(
              title: 'Quarterly',
              added: quarterlyStats['added']!,
              completed: quarterlyStats['completed']!,
              pending: quarterlyStats['pending']!,
            ),
            const SizedBox(height: 16),
            _buildStatCard(
              title: 'Yearly',
              added: yearlyStats['added']!,
              completed: yearlyStats['completed']!,
              pending: yearlyStats['pending']!,
            ),
          ],
        ),
      ),
    );
  }
}
