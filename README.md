# Task Manager - Flutter setState Demo

A complete Flutter task management application built using StatefulWidget and setState for state management. This app demonstrates proper Flutter state management practices, data persistence, and Material Design 3 theming.

## Features

### Core Functionality
- ✅ **Add Tasks**: Create new tasks with custom names and priority levels
- ✅ **Task Completion**: Toggle task completion status with checkboxes
- ✅ **Priority Management**: Set and change task priorities (High, Medium, Low)
- ✅ **Task Deletion**: Remove tasks with undo functionality
- ✅ **Smart Sorting**: Tasks sorted by priority, then by creation date (newest first)
- ✅ **Persistence**: All tasks and settings survive app restarts
- ✅ **Theme Switching**: Toggle between light and dark modes

### Graduate Extras Implemented
- ✅ **Priority Selector**: Choose priority when adding new tasks
- ✅ **Priority Display**: Visual priority indicators with colored chips
- ✅ **Priority Sorting**: High → Medium → Low priority ordering
- ✅ **Priority Editing**: Change task priority after creation

### User Experience Enhancements
- 🎨 **Material Design 3**: Modern, accessible UI with proper contrast
- 🌙 **Dark Mode Support**: Persistent theme selection
- 📱 **Responsive Design**: Works on various screen sizes
- ⚡ **Smart Input**: Add button disabled when input is empty
- 🔄 **Undo Delete**: Restore accidentally deleted tasks
- 📭 **Empty State**: Helpful message when no tasks exist
- 🏷️ **Clear Completed**: Bulk remove finished tasks

## Technical Architecture

### State Management
- **StatefulWidget**: All screens use StatefulWidget with setState
- **No External Libraries**: Pure Flutter state management
- **Immediate UI Updates**: All interactions trigger instant re-renders

### Data Persistence
The app uses `shared_preferences` for local storage:

```dart
// Storage keys
- "prefs_tasks_json": JSON string array of all tasks
- "prefs_theme_mode": "light", "dark", or "system"
```

**How it works:**
1. Tasks are serialized to JSON and stored as a string array
2. Theme preference is stored as a simple string
3. Data is loaded on app start and saved after every change
4. Graceful error handling for corrupted data

### Theming System
- **Material Design 3**: Uses the latest Material Design tokens
- **Dynamic Colors**: Seed color generates consistent color schemes
- **Theme Persistence**: User's choice remembered across app launches
- **System Integration**: Respects system theme by default

```dart
// Theme switching logic
ThemeMode.light ↔ ThemeMode.dark
```

### Data Model
```dart
class Task {
  final String id;        // UUID for unique identification
  String name;           // User-provided task description
  bool isDone;           // Completion status
  Priority priority;     // High, Medium, or Low
  DateTime createdAt;    // For sorting newest first
}
```

### Sorting Algorithm
Tasks are sorted using a two-tier system:
1. **Primary**: By priority rank (High=0, Medium=1, Low=2)
2. **Secondary**: By creation date (newest first within same priority)

```dart
tasks.sort((a, b) {
  final byPriority = priorityRank(a.priority).compareTo(priorityRank(b.priority));
  return byPriority != 0 ? byPriority : b.createdAt.compareTo(a.createdAt);
});
```

## Project Structure

```
lib/
├── main.dart                    # App entry point with theme management
├── models/
│   └── task.dart               # Task model with Priority enum
├── services/
│   └── task_store.dart         # SharedPreferences persistence layer
└── screens/
    └── task_list_screen.dart   # Main task management UI

test/
└── task_serialization_test.dart # Unit tests for data model
```

## Building the App

### Development Build
```bash
flutter clean
flutter pub get
flutter run
```

### Release APK
```bash
flutter clean
flutter pub get
flutter build apk --release
```

The release APK will be available at:
`build/app/outputs/flutter-apk/app-release.apk`

### Release iOS (if on macOS)
```bash
flutter clean
flutter pub get
flutter build ios --release
```

## Testing

Run the included unit tests:
```bash
flutter test
```

The tests verify:
- Task serialization/deserialization
- Priority enum functionality
- Sorting algorithm correctness
- Default value behavior

## Demo Usage

1. **Adding Tasks**: 
   - Type task name in the text field
   - Select priority from dropdown (defaults to Medium)
   - Tap "Add" or press Enter

2. **Managing Tasks**:
   - Tap checkbox to toggle completion
   - Tap ⋮ menu to change priority
   - Tap delete icon to remove (with undo option)

3. **Theme Switching**:
   - Use the switch in the app bar
   - Choice persists across app restarts

4. **Bulk Actions**:
   - Use overflow menu (⋮) to clear all completed tasks

## Dependencies

```yaml
dependencies:
  flutter: sdk
  cupertino_icons: ^1.0.2      # iOS-style icons
  shared_preferences: ^2.3.2   # Local data persistence
  uuid: ^4.5.1                 # Unique ID generation

dev_dependencies:
  flutter_test: sdk
  flutter_lints: ^2.0.0        # Code quality linting
```

## Acceptance Criteria Checklist

✅ Users can add tasks with a name and priority  
✅ Toggling checkbox updates completion state immediately  
✅ Deleting removes the row and persists the change  
✅ Changing priority updates the label and list order  
✅ Tasks and theme survive app restarts  
✅ Tasks are sorted High → Medium → Low  
✅ UI uses setState and no external state management  
✅ Add button disabled when input is empty  
✅ SnackBar with Undo action on delete  
✅ Empty state helper when no tasks exist  

## Performance Considerations

- **Efficient Sorting**: O(n log n) sort only when needed
- **Minimal Rebuilds**: setState only updates necessary UI parts
- **Lazy Loading**: ListView.builder for scalable task lists
- **Memory Management**: Proper disposal of controllers and notifiers

## Accessibility

- **Semantic Labels**: Proper accessibility descriptions
- **Keyboard Navigation**: Full keyboard support
- **Color Contrast**: WCAG AA compliant color schemes
- **Touch Targets**: Minimum 44px touch areas

## Future Enhancements

Potential features for future versions:
- Task categories/tags
- Due dates and reminders
- Task search and filtering
- Data export/import
- Task sharing
- Subtasks and dependencies

---

**Built with Flutter 3.1+ and Dart null safety**  
**State Management: StatefulWidget + setState**  
**UI Framework: Material Design 3**