import '../models/task.dart';

/// Model for tracking task statistics and progress
class TaskStatistics {
  final int totalTasks;
  final int completedTasks;
  final int pendingTasks;
  final int overdueTasks;
  final int dueTodayTasks;
  final Map<Priority, int> tasksByPriority;
  final Map<TaskCategory, int> tasksByCategory;
  final double completionRate;
  final int tasksCompletedToday;
  final int tasksCompletedThisWeek;

  TaskStatistics({
    required this.totalTasks,
    required this.completedTasks,
    required this.pendingTasks,
    required this.overdueTasks,
    required this.dueTodayTasks,
    required this.tasksByPriority,
    required this.tasksByCategory,
    required this.completionRate,
    required this.tasksCompletedToday,
    required this.tasksCompletedThisWeek,
  });

  /// Calculate statistics from a list of tasks
  factory TaskStatistics.fromTasks(List<Task> tasks) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = today.subtract(Duration(days: now.weekday - 1));

    final totalTasks = tasks.length;
    final completedTasks = tasks.where((t) => t.isDone).length;
    final pendingTasks = totalTasks - completedTasks;
    final overdueTasks = tasks.where((t) => t.isOverdue).length;
    final dueTodayTasks = tasks.where((t) => t.isDueToday).length;

    final tasksByPriority = <Priority, int>{};
    final tasksByCategory = <TaskCategory, int>{};

    for (final priority in Priority.values) {
      tasksByPriority[priority] = tasks.where((t) => t.priority == priority).length;
    }

    for (final category in TaskCategory.values) {
      tasksByCategory[category] = tasks.where((t) => t.category == category).length;
    }

    final completionRate = totalTasks > 0 ? (completedTasks / totalTasks) * 100 : 0.0;

    final tasksCompletedToday = tasks
        .where((t) => t.completedAt != null && 
                     t.completedAt!.isAfter(today) && 
                     t.completedAt!.isBefore(today.add(const Duration(days: 1))))
        .length;

    final tasksCompletedThisWeek = tasks
        .where((t) => t.completedAt != null && 
                     t.completedAt!.isAfter(weekStart) && 
                     t.completedAt!.isBefore(today.add(const Duration(days: 1))))
        .length;

    return TaskStatistics(
      totalTasks: totalTasks,
      completedTasks: completedTasks,
      pendingTasks: pendingTasks,
      overdueTasks: overdueTasks,
      dueTodayTasks: dueTodayTasks,
      tasksByPriority: tasksByPriority,
      tasksByCategory: tasksByCategory,
      completionRate: completionRate,
      tasksCompletedToday: tasksCompletedToday,
      tasksCompletedThisWeek: tasksCompletedThisWeek,
    );
  }
}