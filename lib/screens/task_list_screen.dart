import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../models/task_statistics.dart';
import '../services/task_store.dart';

/// Enhanced task list screen with search, filters, categories, and statistics
class TaskListScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;

  const TaskListScreen({
    required this.onThemeToggle,
    Key? key,
  }) : super(key: key);

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> with TickerProviderStateMixin {
  final List<Task> _allTasks = [];
  List<Task> _filteredTasks = [];
  final TextEditingController _taskController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final TaskStore _taskStore = TaskStore();
  Priority _selectedPriority = Priority.medium;
  TaskCategory _selectedCategory = TaskCategory.other;
  DateTime? _selectedDueDate;
  final Uuid _uuid = const Uuid();
  Task? _recentlyDeletedTask;
  int? _recentlyDeletedIndex;
  
  // Filter states
  String _searchQuery = '';
  Priority? _filterPriority;
  TaskCategory? _filterCategory;
  bool _showCompletedOnly = false;
  bool _showOverdueOnly = false;
  bool _showDueTodayOnly = false;
  
  // Additional filter states for enhanced UI
  bool? _statusFilter;
  Priority? _priorityFilter;
  TaskCategory? _categoryFilter;
  
  // UI states
  bool _showAddTaskExpanded = false;
  bool _showEnhancedAddForm = false;
  bool _showStatistics = false;
  late AnimationController _addTaskAnimationController;
  late AnimationController _statisticsAnimationController;

  @override
  void initState() {
    super.initState();
    _addTaskAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _statisticsAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _loadTasks();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _taskController.dispose();
    _notesController.dispose();
    _searchController.dispose();
    _addTaskAnimationController.dispose();
    _statisticsAnimationController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
      _applyFilters();
    });
  }

  void _applyFilters() {
    _filteredTasks = _allTasks.where((task) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final matchesSearch = task.name.toLowerCase().contains(_searchQuery) ||
                             task.notes.toLowerCase().contains(_searchQuery);
        if (!matchesSearch) return false;
      }
      
      // Priority filter
      if (_filterPriority != null && task.priority != _filterPriority) {
        return false;
      }
      
      // Category filter
      if (_filterCategory != null && task.category != _filterCategory) {
        return false;
      }
      
      // Completion filter
      if (_showCompletedOnly && !task.isDone) {
        return false;
      }
      
      // Overdue filter
      if (_showOverdueOnly && !task.isOverdue) {
        return false;
      }
      
      // Due today filter
      if (_showDueTodayOnly && !task.isDueToday) {
        return false;
      }
      
      return true;
    }).toList();
    
    _sortTasks();
  }

  /// Loads tasks from storage and updates UI
  Future<void> _loadTasks() async {
    final tasks = await _taskStore.loadTasks();
    setState(() {
      _allTasks.clear();
      _allTasks.addAll(tasks);
      _applyFilters();
    });
  }

  /// Saves tasks to storage
  Future<void> _saveTasks() async {
    await _taskStore.saveTasks(_allTasks);
  }

  /// Sorts tasks by priority (High -> Medium -> Low) and then by creation date (newest first)
  void _sortTasks() {
    _filteredTasks.sort((a, b) {
      final priorityComparison = priorityRank(a.priority).compareTo(priorityRank(b.priority));
      if (priorityComparison != 0) {
        return priorityComparison;
      }
      return b.createdAt.compareTo(a.createdAt); // Newest first
    });
  }

  /// Adds a new task with the current input
  void _addTask() {
    final taskName = _taskController.text.trim();
    if (taskName.isEmpty) return;

    final newTask = Task(
      id: _uuid.v4(),
      name: taskName,
      priority: _selectedPriority,
      category: _selectedCategory,
      dueDate: _selectedDueDate,
      notes: _notesController.text.trim(),
    );

    setState(() {
      _allTasks.add(newTask);
      _applyFilters();
      _taskController.clear();
      _notesController.clear();
      _selectedPriority = Priority.medium;
      _selectedCategory = TaskCategory.other;
      _selectedDueDate = null;
      _showAddTaskExpanded = false;
      _addTaskAnimationController.reverse();
    });

    _saveTasks();
    
    // Show success animation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Task "${newTask.name}" added successfully!'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Toggles the completion status of a task
  void _toggleTaskCompletion(int index) {
    final task = _filteredTasks[index];
    final taskIndex = _allTasks.indexWhere((t) => t.id == task.id);
    
    setState(() {
      _allTasks[taskIndex].isDone = !_allTasks[taskIndex].isDone;
      _allTasks[taskIndex].completedAt = _allTasks[taskIndex].isDone ? DateTime.now() : null;
      _applyFilters();
    });
    _saveTasks();
  }

  /// Changes the priority of a task
  void _changeTaskPriority(int index, Priority newPriority) {
    final task = _filteredTasks[index];
    final taskIndex = _allTasks.indexWhere((t) => t.id == task.id);
    
    setState(() {
      _allTasks[taskIndex].priority = newPriority;
      _applyFilters();
    });
    _saveTasks();
  }

  /// Deletes a task with undo functionality
  void _deleteTask(int index) {
    final task = _filteredTasks[index];
    final taskIndex = _allTasks.indexWhere((t) => t.id == task.id);
    
    setState(() {
      _recentlyDeletedTask = _allTasks[taskIndex];
      _recentlyDeletedIndex = taskIndex;
      _allTasks.removeAt(taskIndex);
      _applyFilters();
    });
    _saveTasks();

    // Show snackbar with undo option
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Task "${_recentlyDeletedTask!.name}" deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: _undoDelete,
        ),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  /// Restores the recently deleted task
  void _undoDelete() {
    if (_recentlyDeletedTask != null && _recentlyDeletedIndex != null) {
      setState(() {
        _allTasks.insert(_recentlyDeletedIndex!, _recentlyDeletedTask!);
        _applyFilters();
        _recentlyDeletedTask = null;
        _recentlyDeletedIndex = null;
      });
      _saveTasks();
    }
  }

  /// Clears all completed tasks
  void _clearCompleted() {
    setState(() {
      _allTasks.removeWhere((task) => task.isDone);
      _applyFilters();
    });
    _saveTasks();
  }

  /// Toggles the expanded add task form
  void _toggleAddTaskExpanded() {
    setState(() {
      _showAddTaskExpanded = !_showAddTaskExpanded;
      if (_showAddTaskExpanded) {
        _addTaskAnimationController.forward();
      } else {
        _addTaskAnimationController.reverse();
      }
    });
  }

  /// Toggles the statistics panel
  void _toggleStatistics() {
    setState(() {
      _showStatistics = !_showStatistics;
      if (_showStatistics) {
        _statisticsAnimationController.forward();
      } else {
        _statisticsAnimationController.reverse();
      }
    });
  }

  /// Clears all filters
  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
      _filterPriority = null;
      _filterCategory = null;
      _showCompletedOnly = false;
      _showOverdueOnly = false;
      _showDueTodayOnly = false;
      _applyFilters();
    });
  }

  /// Exports tasks to clipboard as JSON
  void _exportTasks() {
    final tasksJson = _allTasks.map((task) => task.toJson()).toList();
    final jsonString = tasksJson.toString();
    
    Clipboard.setData(ClipboardData(text: jsonString));
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Tasks exported to clipboard!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  /// Builds the statistics panel
  Widget _buildStatisticsPanel(TaskStatistics stats, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Task Statistics',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Tasks', 
                  stats.totalTasks.toString(), 
                  Icons.task_alt, 
                  theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  'Completed', 
                  stats.completedTasks.toString(), 
                  Icons.check_circle, 
                  Colors.green,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  'Completion Rate', 
                  '${stats.completionRate.toStringAsFixed(1)}%', 
                  Icons.trending_up, 
                  Colors.blue,
                ),
              ),
            ],
          ),
          if (stats.overdueTasks > 0) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.warning, color: Colors.red.shade700),
                  const SizedBox(width: 8),
                  Text(
                    '${stats.overdueTasks} overdue task${stats.overdueTasks == 1 ? '' : 's'}',
                    style: TextStyle(
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// Builds a statistics card
  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  /// Builds the search and filter section
  Widget _buildSearchAndFilters(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          // Search bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search tasks...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
          ),
          const SizedBox(height: 12),
          // Filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip(
                  'High Priority',
                  _filterPriority == Priority.high,
                  () => setState(() {
                    _filterPriority = _filterPriority == Priority.high ? null : Priority.high;
                    _applyFilters();
                  }),
                  Colors.red,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'Completed',
                  _showCompletedOnly,
                  () => setState(() {
                    _showCompletedOnly = !_showCompletedOnly;
                    _applyFilters();
                  }),
                  Colors.green,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'Overdue',
                  _showOverdueOnly,
                  () => setState(() {
                    _showOverdueOnly = !_showOverdueOnly;
                    _applyFilters();
                  }),
                  Colors.orange,
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'Due Today',
                  _showDueTodayOnly,
                  () => setState(() {
                    _showDueTodayOnly = !_showDueTodayOnly;
                    _applyFilters();
                  }),
                  Colors.blue,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a filter chip
  Widget _buildFilterChip(String label, bool selected, VoidCallback onTap, Color color) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: color.withOpacity(0.2),
      checkmarkColor: color,
      side: BorderSide(color: selected ? color : Colors.transparent),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final statistics = TaskStatistics.fromTasks(_allTasks);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Enhanced Task Manager'),
        actions: [
          // Statistics button
          IconButton(
            icon: Icon(_showStatistics ? Icons.analytics : Icons.analytics_outlined),
            onPressed: _toggleStatistics,
            tooltip: 'Statistics',
          ),
          // Search button
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // Focus on search field
              if (!_showStatistics) {
                _toggleStatistics();
              }
            },
            tooltip: 'Search Tasks',
          ),
          // Theme toggle switch
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isDarkMode ? Icons.light_mode : Icons.dark_mode,
                size: 20,
              ),
              Switch(
                value: isDarkMode,
                onChanged: (_) => widget.onThemeToggle(),
              ),
            ],
          ),
          // Overflow menu
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'clear_completed':
                  _clearCompleted();
                  break;
                case 'clear_filters':
                  _clearFilters();
                  break;
                case 'export_tasks':
                  _exportTasks();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear_completed',
                child: Row(
                  children: [
                    Icon(Icons.clear_all),
                    SizedBox(width: 8),
                    Text('Clear Completed'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear_filters',
                child: Row(
                  children: [
                    Icon(Icons.filter_alt_off),
                    SizedBox(width: 8),
                    Text('Clear Filters'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export_tasks',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 8),
                    Text('Export Tasks'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Statistics panel (collapsible)
          AnimatedBuilder(
            animation: _statisticsAnimationController,
            builder: (context, child) {
              return SizeTransition(
                sizeFactor: _statisticsAnimationController,
                child: _buildStatisticsPanel(statistics, theme),
              );
            },
          ),
          
          // Search and filters
          _buildSearchAndFilters(theme),
          
          // Add task section
          _buildAddTaskSection(theme),
          
          // Tasks list
          Expanded(
            child: _filteredTasks.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: _filteredTasks.length,
                    itemBuilder: (context, index) {
                      final task = _filteredTasks[index];
                      return _buildTaskTile(task, index);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _toggleAddTaskExpanded,
        icon: Icon(_showAddTaskExpanded ? Icons.remove : Icons.add),
        label: Text(_showAddTaskExpanded ? 'Cancel' : 'Add Task'),
      ),
    );
  }

  /// Builds the enhanced add task section
  Widget _buildAddTaskSection(ThemeData theme) {
    return AnimatedBuilder(
      animation: _addTaskAnimationController,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              // Basic task input
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _taskController,
                      decoration: const InputDecoration(
                        hintText: 'Enter a task...',
                        labelText: 'New Task',
                      ),
                      onSubmitted: (_) => _addTask(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _taskController.text.trim().isEmpty ? null : _addTask,
                    child: const Text('Add'),
                  ),
                ],
              ),
              
              // Expanded options
              SizeTransition(
                sizeFactor: _addTaskAnimationController,
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    // Priority and category selectors
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<Priority>(
                            value: _selectedPriority,
                            decoration: const InputDecoration(
                              labelText: 'Priority',
                              border: OutlineInputBorder(),
                            ),
                            items: Priority.values.map((priority) {
                              return DropdownMenuItem(
                                value: priority,
                                child: Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: Color(priority.colorValue),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(priority.displayName),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedPriority = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<TaskCategory>(
                            value: _selectedCategory,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              border: OutlineInputBorder(),
                            ),
                            items: TaskCategory.values.map((category) {
                              return DropdownMenuItem(
                                value: category,
                                child: Row(
                                  children: [
                                    Icon(
                                      IconData(category.iconCodePoint, fontFamily: 'MaterialIcons'),
                                      color: Color(category.colorValue),
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(category.displayName),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _selectedCategory = value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Due date selector
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: _selectDueDate,
                            icon: const Icon(Icons.calendar_today),
                            label: Text(
                              _selectedDueDate == null
                                  ? 'Set Due Date (Optional)'
                                  : 'Due: ${_selectedDueDate!.day}/${_selectedDueDate!.month}/${_selectedDueDate!.year}',
                            ),
                          ),
                        ),
                        if (_selectedDueDate != null) ...[
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: () => setState(() => _selectedDueDate = null),
                            icon: const Icon(Icons.clear),
                            tooltip: 'Clear due date',
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Notes field
                    TextField(
                      controller: _notesController,
                      decoration: const InputDecoration(
                        labelText: 'Notes (Optional)',
                        border: OutlineInputBorder(),
                        hintText: 'Add additional details...',
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Shows date picker for due date
  Future<void> _selectDueDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null) {
      setState(() {
        _selectedDueDate = picked;
      });
    }
  }

  /// Builds the empty state widget when no tasks exist
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_alt,
            size: 64,
            color: Theme.of(context).colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            'No tasks yet',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add a task above to get started',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a task list tile with enhanced information
  Widget _buildTaskTile(Task task, int index) {
    final theme = Theme.of(context);
    
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: Checkbox(
          value: task.isDone,
          onChanged: (_) => _toggleTaskCompletion(index),
        ),
        title: Text(
          task.name,
          style: TextStyle(
            decoration: task.isDone ? TextDecoration.lineThrough : null,
            color: task.isDone 
                ? theme.colorScheme.outline 
                : theme.colorScheme.onSurface,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Priority and category chips
            Row(
              children: [
                _buildPriorityChip(task.priority),
                const SizedBox(width: 8),
                _buildCategoryChip(task.category),
                if (task.isOverdue) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.red.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'OVERDUE',
                      style: TextStyle(
                        color: Colors.red.shade800,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ] else if (task.isDueToday) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'DUE TODAY',
                      style: TextStyle(
                        color: Colors.orange.shade800,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            // Due date and notes
            if (task.dueDate != null || task.notes.isNotEmpty) ...[
              const SizedBox(height: 4),
              if (task.dueDate != null)
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Due: ${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
                      style: TextStyle(
                        fontSize: 12,
                        color: theme.colorScheme.outline,
                      ),
                    ),
                  ],
                ),
              if (task.notes.isNotEmpty) ...[
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.note,
                      size: 14,
                      color: theme.colorScheme.outline,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        task.notes,
                        style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.outline,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Priority changer
            PopupMenuButton<Priority>(
              icon: const Icon(Icons.more_vert),
              onSelected: (Priority newPriority) {
                _changeTaskPriority(index, newPriority);
              },
              itemBuilder: (context) => Priority.values.map((priority) {
                return PopupMenuItem<Priority>(
                  value: priority,
                  child: Row(
                    children: [
                      _getPriorityIcon(priority),
                      const SizedBox(width: 8),
                      Text('Set ${priority.displayName}'),
                      if (priority == task.priority) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.check, size: 16),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
            // Delete button
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteTask(index),
            ),
          ],
        ),
      ),
    );
  }

  /// Builds a priority chip widget with enhanced styling
  Widget _buildPriorityChip(Priority priority) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Color(priority.colorValue).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Color(priority.colorValue).withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: Color(priority.colorValue),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            priority.displayName,
            style: TextStyle(
              color: Color(priority.colorValue),
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Builds a category chip widget
  Widget _buildCategoryChip(TaskCategory category) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Color(category.colorValue).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Color(category.colorValue).withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            IconData(category.iconCodePoint, fontFamily: 'MaterialIcons'),
            color: Color(category.colorValue),
            size: 10,
          ),
          const SizedBox(width: 4),
          Text(
            category.displayName,
            style: TextStyle(
              color: Color(category.colorValue),
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  /// Gets the appropriate icon for a priority level
  Widget _getPriorityIcon(Priority priority) {
    IconData iconData;
    Color iconColor;
    
    switch (priority) {
      case Priority.high:
        iconData = Icons.priority_high;
        iconColor = Colors.red;
        break;
      case Priority.medium:
        iconData = Icons.remove;
        iconColor = Colors.orange;
        break;
      case Priority.low:
        iconData = Icons.low_priority;
        iconColor = Colors.green;
        break;
    }

    return Icon(iconData, color: iconColor, size: 16);
  }
}