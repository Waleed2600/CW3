import 'package:flutter/material.dart';
import 'screens/task_list_screen.dart';
import 'services/task_store.dart';

void main() async {
  // Ensure Flutter bindings are initialized before calling async methods
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load saved theme mode
  final taskStore = TaskStore();
  final savedThemeMode = await taskStore.loadThemeMode();
  
  runApp(TaskManagerApp(initialThemeMode: savedThemeMode));
}

/// Main application widget
class TaskManagerApp extends StatefulWidget {
  final ThemeMode initialThemeMode;
  
  const TaskManagerApp({
    required this.initialThemeMode,
    Key? key,
  }) : super(key: key);

  @override
  State<TaskManagerApp> createState() => _TaskManagerAppState();
}

class _TaskManagerAppState extends State<TaskManagerApp> {
  late ValueNotifier<ThemeMode> _themeModeNotifier;
  final TaskStore _taskStore = TaskStore();

  @override
  void initState() {
    super.initState();
    _themeModeNotifier = ValueNotifier(widget.initialThemeMode);
  }

  @override
  void dispose() {
    _themeModeNotifier.dispose();
    super.dispose();
  }

  /// Toggles between light and dark theme
  void _toggleTheme() {
    final newMode = _themeModeNotifier.value == ThemeMode.light 
        ? ThemeMode.dark 
        : ThemeMode.light;
    
    setState(() {
      _themeModeNotifier.value = newMode;
    });
    
    // Persist theme choice
    _taskStore.saveThemeMode(newMode);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _themeModeNotifier,
      builder: (context, themeMode, child) {
        return MaterialApp(
          title: 'Task Manager',
          theme: _lightTheme,
          darkTheme: _darkTheme,
          themeMode: themeMode,
          home: TaskListScreen(onThemeToggle: _toggleTheme),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

/// Light theme configuration
final ThemeData _lightTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.blue,
    brightness: Brightness.light,
  ),
  appBarTheme: const AppBarTheme(
    centerTitle: true,
    elevation: 2,
  ),
  cardTheme: const CardThemeData(
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  ),
);

/// Dark theme configuration
final ThemeData _darkTheme = ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Colors.blue,
    brightness: Brightness.dark,
  ),
  appBarTheme: const AppBarTheme(
    centerTitle: true,
    elevation: 2,
  ),
  cardTheme: const CardThemeData(
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
  ),
);