/// Priority levels for tasks
enum Priority { high, medium, low }

/// Task categories for better organization
enum TaskCategory { work, personal, shopping, health, education, finance, other }

/// Task model representing a todo item with priority, category, and completion status
class Task {
  /// Unique identifier for the task
  final String id;
  
  /// Name/description of the task
  String name;
  
  /// Whether the task is completed
  bool isDone;
  
  /// Priority level of the task
  Priority priority;
  
  /// Category/tag for the task
  TaskCategory category;
  
  /// Due date for the task (optional)
  DateTime? dueDate;
  
  /// Additional notes for the task
  String notes;
  
  /// When the task was created
  DateTime createdAt;
  
  /// When the task was completed (if completed)
  DateTime? completedAt;

  Task({
    required this.id,
    required this.name,
    this.isDone = false,
    this.priority = Priority.medium,
    this.category = TaskCategory.other,
    this.dueDate,
    this.notes = '',
    DateTime? createdAt,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Creates a Task from JSON map
  factory Task.fromJson(Map<String, dynamic> m) => Task(
    id: m['id'] as String,
    name: m['name'] as String,
    isDone: m['isDone'] as bool,
    priority: Priority.values.firstWhere((p) => p.name == m['priority']),
    category: TaskCategory.values.firstWhere((c) => c.name == (m['category'] ?? 'other')),
    dueDate: m['dueDate'] != null ? DateTime.parse(m['dueDate'] as String) : null,
    notes: m['notes'] as String? ?? '',
    createdAt: DateTime.parse(m['createdAt'] as String),
    completedAt: m['completedAt'] != null ? DateTime.parse(m['completedAt'] as String) : null,
  );

  /// Converts Task to JSON map
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'isDone': isDone,
    'priority': priority.name,
    'category': category.name,
    'dueDate': dueDate?.toIso8601String(),
    'notes': notes,
    'createdAt': createdAt.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
  };

  /// Creates a copy of this task with updated fields
  Task copyWith({
    String? name,
    bool? isDone,
    Priority? priority,
    TaskCategory? category,
    DateTime? dueDate,
    String? notes,
    DateTime? completedAt,
  }) => Task(
    id: id,
    name: name ?? this.name,
    isDone: isDone ?? this.isDone,
    priority: priority ?? this.priority,
    category: category ?? this.category,
    dueDate: dueDate ?? this.dueDate,
    notes: notes ?? this.notes,
    createdAt: createdAt,
    completedAt: completedAt ?? this.completedAt,
  );

  /// Checks if the task is overdue
  bool get isOverdue {
    if (dueDate == null || isDone) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  /// Checks if the task is due today
  bool get isDueToday {
    if (dueDate == null) return false;
    final now = DateTime.now();
    return dueDate!.year == now.year && 
           dueDate!.month == now.month && 
           dueDate!.day == now.day;
  }

  /// Gets days until due date (negative if overdue)
  int? get daysUntilDue {
    if (dueDate == null) return null;
    final now = DateTime.now();
    final difference = dueDate!.difference(DateTime(now.year, now.month, now.day));
    return difference.inDays;
  }
}

/// Helper function to get numeric rank for priority sorting
int priorityRank(Priority p) {
  switch (p) {
    case Priority.high: return 0;
    case Priority.medium: return 1;
    case Priority.low: return 2;
  }
}

/// Extension to get display name for Priority
extension PriorityExtension on Priority {
  String get displayName {
    switch (this) {
      case Priority.high: return 'High';
      case Priority.medium: return 'Medium';
      case Priority.low: return 'Low';
    }
  }

  /// Get color for priority
  int get colorValue {
    switch (this) {
      case Priority.high: return 0xFFE53E3E; // Red
      case Priority.medium: return 0xFFDD6B20; // Orange
      case Priority.low: return 0xFF38A169; // Green
    }
  }
}

/// Extension to get display name for TaskCategory
extension TaskCategoryExtension on TaskCategory {
  String get displayName {
    switch (this) {
      case TaskCategory.work: return 'Work';
      case TaskCategory.personal: return 'Personal';
      case TaskCategory.shopping: return 'Shopping';
      case TaskCategory.health: return 'Health';
      case TaskCategory.education: return 'Education';
      case TaskCategory.finance: return 'Finance';
      case TaskCategory.other: return 'Other';
    }
  }

  /// Get icon for category
  int get iconCodePoint {
    switch (this) {
      case TaskCategory.work: return 0xe1a0; // work
      case TaskCategory.personal: return 0xe7fd; // person
      case TaskCategory.shopping: return 0xe59c; // shopping_cart
      case TaskCategory.health: return 0xe550; // local_hospital
      case TaskCategory.education: return 0xe80c; // school
      case TaskCategory.finance: return 0xe227; // attach_money
      case TaskCategory.other: return 0xe5c3; // label
    }
  }

  /// Get color for category
  int get colorValue {
    switch (this) {
      case TaskCategory.work: return 0xFF3182CE; // Blue
      case TaskCategory.personal: return 0xFF805AD5; // Purple
      case TaskCategory.shopping: return 0xFFD69E2E; // Yellow
      case TaskCategory.health: return 0xFF38A169; // Green
      case TaskCategory.education: return 0xFF319795; // Teal
      case TaskCategory.finance: return 0xFFE53E3E; // Red
      case TaskCategory.other: return 0xFF718096; // Gray
    }
  }
}