# Task Management App

A comprehensive task management application built with Flutter. This app helps users organize, track, and manage their daily tasks with an intuitive interface. It features task completion tracking, persistent storage, and a beautiful Material 3 design.

## Overview

The Task Management App is an intermediate Flutter project that demonstrates advanced state management and object-oriented programming concepts including:
- Model/Class design with custom serialization
- Complex state management with StatefulWidget
- Task completion tracking with visual feedback
- Dialog-based input handling
- Card-based UI with Material 3
- Local data persistence using SharedPreferences
- Toggle functionality for task status

## Features

✨ **Core Features:**
- **Add Tasks**: Create new tasks using a dialog interface or AppBar button
- **Mark Complete**: Check off tasks to mark them as completed
- **Visual Feedback**: Completed tasks show strikethrough text and highlight
- **Delete Tasks**: Remove tasks with a delete button
- **Persistent Storage**: All tasks are saved locally and restored on app restart
- **Floating Action Button**: Quick access to add tasks
- **AppBar Integration**: Alternative method to add tasks from the top
- **Empty State**: User-friendly message when no tasks exist
- **Task Cards**: Beautiful card-based layout with Material Design
- **Input Validation**: Prevents adding empty tasks
- **Material 3 Design**: Modern, responsive UI with teal color scheme

## Project Structure

```
lib/
├── main.dart          # Application entry point and all UI logic
│   ├── MyApp         # Root widget
│   ├── Task          # Data model class
│   ├── TaskManagerPage
│   └── _TaskManagerPageState
```

```
test/
├── widget_test.dart   # Widget tests
```

## Getting Started

### Prerequisites
- Flutter SDK (latest version recommended)
- Dart SDK (comes with Flutter)
- An IDE (VS Code, Android Studio, or IntelliJ IDEA)

### Installation

1. **Navigate to the project directory:**
   ```bash
   cd task_management_app
   ```

2. **Get dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

### Running on Specific Platforms

- **Android**: `flutter run -d android`
- **iOS**: `flutter run -d ios`
- **Web**: `flutter run -d web`
- **Windows**: `flutter run -d windows`
- **macOS**: `flutter run -d macos`
- **Linux**: `flutter run -d linux`

## Dependencies

- `flutter/material.dart` - Flutter Material Design widgets
- `shared_preferences` - Local data persistence plugin

## Code Architecture

### Task Model
The `Task` class encapsulates task data and provides serialization methods:
```dart
class Task {
  final String name;
  bool isCompleted;

  Task({required this.name, this.isCompleted = false});

  /// Convert Task to string format for storage
  String toStorageString() {
    return '$name|||$isCompleted';
  }

  /// Create Task from storage string format
  factory Task.fromStorageString(String str) {
    final parts = str.split('|||');
    return Task(
      name: parts[0],
      isCompleted: parts.length > 1 ? parts[1] == 'true' : false,
    );
  }
}
```

### Key Features Implementation

**Adding a Task:**
```dart
void _addTask() {
  final taskName = _taskController.text.trim();

  if (taskName.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please enter a task'))
    );
    return;
  }

  setState(() {
    _tasks.add(Task(name: taskName));
  });

  _saveTasks();
  _taskController.clear();
}
```

**Toggling Task Completion:**
```dart
void _toggleTaskComplete(int index) {
  setState(() {
    _tasks[index].isCompleted = !_tasks[index].isCompleted;
  });
  _saveTasks();
}
```

**Persistent Storage:**
```dart
// Save tasks with serialization
Future<void> _saveTasks() async {
  final taskStrings = _tasks.map((task) => task.toStorageString()).toList();
  await _prefs.setStringList(_tasksKey, taskStrings);
}

// Load and deserialize tasks
Future<void> _loadTasks() async {
  final savedTasks = _prefs.getStringList(_tasksKey) ?? [];
  final loadedTasks = savedTasks
      .map((taskStr) => Task.fromStorageString(taskStr))
      .toList();
  setState(() {
    _tasks = loadedTasks;
  });
}
```

## User Interface Components

### Completed Task Visual Feedback
- **Strikethrough Text**: Text decoration removed after completion
- **Color Change**: Completed tasks show in grey
- **Card Highlight**: Background tinted green for completed tasks
- **Checkbox**: Visual indicator of completion status

### Dialog Interface
```dart
void _showAddTaskDialog() {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Add New Task'),
      content: TextField(
        controller: _taskController,
        decoration: const InputDecoration(
          hintText: 'Enter task name',
          border: OutlineInputBorder(),
        ),
        autofocus: true,
        onSubmitted: (_) {
          _addTask();
          Navigator.pop(context);
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            _addTask();
            Navigator.pop(context);
          },
          child: const Text('Add'),
        ),
      ],
    ),
  );
}
```

## User Interaction Flow

1. **Open App**: Tasks are loaded from persistent storage
2. **Add Task**: Tap FAB or AppBar + button to open dialog
3. **Enter Task**: Type task name and press Add or Enter key
4. **Mark Complete**: Tap checkbox to toggle completion status
5. **Delete Task**: Tap delete icon to remove task
6. **Persistence**: All changes saved automatically

## Key Learning Points

This project teaches:
1. **Object-Oriented Design**: Custom Task model with serialization
2. **Advanced State Management**: Complex state updates with multiple actions
3. **Data Serialization**: Converting objects to/from string format
4. **Dialog Boxes**: AlertDialog with custom content
5. **Checkboxes**: Toggle UI components with state
6. **Card Widgets**: Material Design cards with styling
7. **ListTile Customization**: Advanced ListTile with leading/trailing widgets
8. **Empty States**: Meaningful empty state UI
9. **Floating Action Buttons**: FAB integration and styling
10. **Error Handling**: Try-catch for data operations

## Future Enhancements

- Add task categories or tags
- Implement task priority levels
- Add due dates and notifications
- Task filtering and sorting
- Search functionality
- Edit task names
- Task history/archive
- Multiple task lists
- Cloud synchronization
- Dark mode support
- Recurring tasks
- Task notes/descriptions
- Undo/redo functionality
- Shared tasks with other users

## Testing

Run the test suite:
```bash
flutter test
```

## Build Release

Build for production:
```bash
# Android APK
flutter build apk

# iOS
flutter build ios

# Web
flutter build web

# Windows
flutter build windows

# macOS
flutter build macos

# Linux
flutter build linux
```

## Troubleshooting

### Tasks Not Loading
1. Verify `_loadTasks()` is called in `initState()`
2. Check SharedPreferences initialization
3. Run `flutter clean` and rebuild

### Dialog Issues
1. Ensure TextEditingController is properly disposed
2. Check for memory leaks in dialog handler
3. Verify proper Navigator.pop() calls

### Persistence Issues
1. Confirm `_saveTasks()` is called after state changes
2. Check for proper Task serialization/deserialization
3. Verify storage string format: `"name|||completed"`

### General Issues
1. Update Flutter: `flutter upgrade`
2. Clean build: `flutter clean`
3. Reinstall dependencies: `flutter pub get`

## Performance Tips

- Tasks list is efficiently rendered with ListView.builder
- State updates are batched in setState()
- Resource cleanup in dispose() method
- Efficient serialization format for storage

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Dart Documentation](https://dart.dev/guides)
- [Material Design](https://material.io/design)
- [SharedPreferences Package](https://pub.dev/packages/shared_preferences)
- [AlertDialog Documentation](https://docs.flutter.dev/cookbook/design/snackbars)
- [ListView Documentation](https://docs.flutter.dev/cookbook/lists/basic-list)

## Author

Created as part of Flutter Internship Projects

## License

This project is open source and available under the MIT License.
