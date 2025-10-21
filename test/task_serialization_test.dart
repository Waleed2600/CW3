import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager_setstate/models/task.dart';

void main() {
  group('Task Serialization Tests', () {
    test('Task toJson and fromJson round trip', () {
      // Create a test task
      final originalTask = Task(
        id: '123e4567-e89b-12d3-a456-426614174000',
        name: 'Test task',
        isDone: true,
        priority: Priority.high,
        createdAt: DateTime(2023, 10, 20, 12, 30, 45),
      );

      // Convert to JSON and back
      final json = originalTask.toJson();
      final restoredTask = Task.fromJson(json);

      // Verify all fields are preserved
      expect(restoredTask.id, equals(originalTask.id));
      expect(restoredTask.name, equals(originalTask.name));
      expect(restoredTask.isDone, equals(originalTask.isDone));
      expect(restoredTask.priority, equals(originalTask.priority));
      expect(restoredTask.createdAt, equals(originalTask.createdAt));
    });

    test('Priority names are correctly serialized', () {
      // Test all priority levels
      final highPriorityTask = Task(
        id: '1',
        name: 'High priority task',
        priority: Priority.high,
      );

      final mediumPriorityTask = Task(
        id: '2',
        name: 'Medium priority task',
        priority: Priority.medium,
      );

      final lowPriorityTask = Task(
        id: '3',
        name: 'Low priority task',
        priority: Priority.low,
      );

      // Verify priority names in JSON
      expect(highPriorityTask.toJson()['priority'], equals('high'));
      expect(mediumPriorityTask.toJson()['priority'], equals('medium'));
      expect(lowPriorityTask.toJson()['priority'], equals('low'));

      // Verify round trip preserves priority
      expect(Task.fromJson(highPriorityTask.toJson()).priority, equals(Priority.high));
      expect(Task.fromJson(mediumPriorityTask.toJson()).priority, equals(Priority.medium));
      expect(Task.fromJson(lowPriorityTask.toJson()).priority, equals(Priority.low));
    });

    test('Default values are correctly applied', () {
      final task = Task(
        id: 'test-id',
        name: 'Test task',
      );

      expect(task.isDone, equals(false));
      expect(task.priority, equals(Priority.medium));
      expect(task.createdAt, isNotNull);
    });

    test('DateTime serialization preserves time', () {
      final specificTime = DateTime(2023, 10, 20, 14, 30, 45, 123);
      final task = Task(
        id: 'test-id',
        name: 'Test task',
        createdAt: specificTime,
      );

      final json = task.toJson();
      final restoredTask = Task.fromJson(json);

      expect(restoredTask.createdAt, equals(specificTime));
    });

    test('copyWith creates correct copy', () {
      final originalTask = Task(
        id: 'test-id',
        name: 'Original name',
        isDone: false,
        priority: Priority.low,
      );

      final copiedTask = originalTask.copyWith(
        name: 'Updated name',
        isDone: true,
        priority: Priority.high,
      );

      // Original should be unchanged
      expect(originalTask.name, equals('Original name'));
      expect(originalTask.isDone, equals(false));
      expect(originalTask.priority, equals(Priority.low));

      // Copy should have updated values
      expect(copiedTask.name, equals('Updated name'));
      expect(copiedTask.isDone, equals(true));
      expect(copiedTask.priority, equals(Priority.high));

      // ID and createdAt should be preserved
      expect(copiedTask.id, equals(originalTask.id));
      expect(copiedTask.createdAt, equals(originalTask.createdAt));
    });
  });

  group('Priority Helper Tests', () {
    test('priorityRank returns correct values', () {
      expect(priorityRank(Priority.high), equals(0));
      expect(priorityRank(Priority.medium), equals(1));
      expect(priorityRank(Priority.low), equals(2));
    });

    test('Priority display names are correct', () {
      expect(Priority.high.displayName, equals('High'));
      expect(Priority.medium.displayName, equals('Medium'));
      expect(Priority.low.displayName, equals('Low'));
    });
  });

  group('Task Sorting Tests', () {
    test('Tasks are sorted by priority then by creation date', () {
      final now = DateTime.now();
      final tasks = [
        Task(id: '1', name: 'Low 1', priority: Priority.low, createdAt: now.subtract(const Duration(minutes: 10))),
        Task(id: '2', name: 'High 1', priority: Priority.high, createdAt: now.subtract(const Duration(minutes: 5))),
        Task(id: '3', name: 'Medium 1', priority: Priority.medium, createdAt: now.subtract(const Duration(minutes: 15))),
        Task(id: '4', name: 'High 2', priority: Priority.high, createdAt: now.subtract(const Duration(minutes: 20))),
        Task(id: '5', name: 'Medium 2', priority: Priority.medium, createdAt: now),
      ];

      // Sort using the same logic as the app
      tasks.sort((a, b) {
        final priorityComparison = priorityRank(a.priority).compareTo(priorityRank(b.priority));
        if (priorityComparison != 0) {
          return priorityComparison;
        }
        return b.createdAt.compareTo(a.createdAt); // Newest first
      });

      // Verify order: High (newest first), then Medium (newest first), then Low
      expect(tasks[0].name, equals('High 1')); // High, newer
      expect(tasks[1].name, equals('High 2')); // High, older
      expect(tasks[2].name, equals('Medium 2')); // Medium, newer
      expect(tasks[3].name, equals('Medium 1')); // Medium, older
      expect(tasks[4].name, equals('Low 1')); // Low
    });
  });
}