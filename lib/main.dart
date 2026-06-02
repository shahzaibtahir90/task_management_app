import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

/// Root widget of the application
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const TaskManagerPage(),
    );
  }
}

/// Represents a single task with name and completion status
class Task {
  final String name;
  bool isCompleted;

  Task({required this.name, this.isCompleted = false});

  /// Convert Task to string format for storage: "name|||completed"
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

/// Task Manager Home Page - Stateful widget
class TaskManagerPage extends StatefulWidget {
  const TaskManagerPage({super.key});

  @override
  State<TaskManagerPage> createState() => _TaskManagerPageState();
}

class _TaskManagerPageState extends State<TaskManagerPage> {
  // List to store all tasks
  List<Task> _tasks = [];

  // TextEditingController for the input field
  final TextEditingController _taskController = TextEditingController();

  // Late initialization for SharedPreferences
  late SharedPreferences _prefs;

  // Key for storing tasks in SharedPreferences
  static const String _tasksKey = 'task_list';

  @override
  void initState() {
    super.initState();
    // Load tasks when app starts
    _loadTasks();
  }

  @override
  void dispose() {
    // Cleanup text controller
    _taskController.dispose();
    super.dispose();
  }

  /// Load tasks from SharedPreferences
  Future<void> _loadTasks() async {
    try {
      // Initialize SharedPreferences
      _prefs = await SharedPreferences.getInstance();

      // Get saved tasks list (default to empty if not found)
      final savedTasks = _prefs.getStringList(_tasksKey) ?? [];

      // Convert storage strings back to Task objects
      final loadedTasks = savedTasks
          .map((taskStr) => Task.fromStorageString(taskStr))
          .toList();

      // Update UI with loaded tasks
      setState(() {
        _tasks = loadedTasks;
      });
    } catch (e) {
      debugPrint('Error loading tasks: $e');
    }
  }

  /// Save tasks to SharedPreferences
  Future<void> _saveTasks() async {
    try {
      // Convert tasks to storage strings
      final taskStrings = _tasks.map((task) => task.toStorageString()).toList();

      // Save to SharedPreferences
      await _prefs.setStringList(_tasksKey, taskStrings);
    } catch (e) {
      debugPrint('Error saving tasks: $e');
    }
  }

  /// Add a new task
  void _addTask() {
    final taskName = _taskController.text.trim();

    // Validate input
    if (taskName.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a task')));
      return;
    }

    // Add new task
    setState(() {
      _tasks.add(Task(name: taskName));
    });

    // Save to persistent storage
    _saveTasks();

    // Clear input field
    _taskController.clear();
  }

  /// Delete a task by index
  void _deleteTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });

    // Save updated tasks
    _saveTasks();

    // Show confirmation
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Task deleted')));
  }

  /// Toggle task completion status
  void _toggleTaskComplete(int index) {
    setState(() {
      _tasks[index].isCompleted = !_tasks[index].isCompleted;
    });

    // Save updated tasks
    _saveTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Custom AppBar with title and add action button
      appBar: AppBar(
        title: const Text('Task Manager'),
        centerTitle: true,
        elevation: 2,
        actions: [
          // Add task button in AppBar
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Show dialog to add task
              _showAddTaskDialog();
            },
            tooltip: 'Add Task',
          ),
        ],
      ),
      body: _tasks.isEmpty
          ? // Empty state
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.checklist, size: 80, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  Text(
                    'No tasks yet!',
                    style: Theme.of(
                      context,
                    ).textTheme.headlineSmall?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + to add a new task',
                    style: Theme.of(
                      context,
                    ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                ],
              ),
            )
          : // Task list
            ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: ListTile(
                    // Checkbox to mark complete
                    leading: Checkbox(
                      value: task.isCompleted,
                      onChanged: (_) => _toggleTaskComplete(index),
                      activeColor: Colors.teal,
                    ),
                    // Task name (strikethrough if completed)
                    title: Text(
                      task.name,
                      style: TextStyle(
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: task.isCompleted ? Colors.grey : Colors.black,
                      ),
                    ),
                    // Delete button
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteTask(index),
                      tooltip: 'Delete task',
                    ),
                    // Visual feedback for completion
                    tileColor: task.isCompleted
                        ? Colors.green.withAlpha(20)
                        : Colors.transparent,
                  ),
                );
              },
            ),
      // Floating Action Button to add task (alternative to AppBar button)
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskDialog,
        tooltip: 'Add Task',
        child: const Icon(Icons.add),
      ),
    );
  }

  /// Show dialog to add new task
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
          // Add task on Enter key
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
}
