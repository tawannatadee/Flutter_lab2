// Interactive CLI entrypoint for Task Manager
import 'dart:io';

import 'package:task_manager/task.dart';
import 'package:task_manager/task_manager.dart';
import 'package:task_manager/storage.dart';

Future<void> main(List<String> arguments) async {
  final manager = TaskManager();
  final storage = TaskStorage('tasks.json');

  print('Welcome to Task Manager (interactive)');

  // Load existing tasks on start
  final loaded = await storage.loadTasks();
  if (loaded.isNotEmpty) {
    manager.replaceAll(loaded);
    print('Loaded ${loaded.length} tasks.');
  } else {
    print('No saved tasks found. Start with an empty list.');
  }

  while (true) {
    print('\n=== Menu ===');
    print('1) Add Task');
    print('2) Update Task');
    print('3) Find Tasks by Title');
    print('4) Delete Task');
    print('5) Save Tasks to JSON');
    print('6) Load Tasks from JSON');
    print('0) Quit');
    stdout.write('Choose an option: ');
    final choice = stdin.readLineSync();
    if (choice == null) break;

    switch (choice.trim()) {
      case '1':
        await _handleAdd(manager);
        break;
      case '2':
        await _handleUpdate(manager);
        break;
      case '3':
        _handleFind(manager);
        break;
      case '4':
        _handleDelete(manager);
        break;
      case '5':
        await storage.saveTasks(manager.allTasks);
        break;
      case '6':
        final reloaded = await storage.loadTasks();
        manager.replaceAll(reloaded);
        break;
      case '0':
      case 'q':
      case 'Q':
        print('Goodbye');
        return;
      default:
        print('Unknown option');
    }
  }
}

Future<void> _handleAdd(TaskManager manager) async {
  stdout.write('Enter id: ');
  final id = stdin.readLineSync()?.trim() ?? '';
  if (id.isEmpty) {
    print('Id cannot be empty');
    return;
  }

  stdout.write('Enter title: ');
  final title = stdin.readLineSync()?.trim() ?? '';
  if (title.isEmpty) {
    print('Title cannot be empty');
    return;
  }

  stdout.write('Enter description (optional): ');
  final desc = stdin.readLineSync()?.trim() ?? '';

  stdout.write('Enter due date (YYYY-MM-DD) or leave blank: ');
  final dueRaw = stdin.readLineSync()?.trim();
  DateTime? due;
  if (dueRaw != null && dueRaw.isNotEmpty) {
    try {
      due = DateTime.parse(dueRaw);
    } catch (_) {
      print('Invalid date format, ignoring due date');
    }
  }

  final added = manager.addTask(
    Task(id: id, title: title, description: desc, dueDate: due),
  );
  print(added ? 'Task added' : 'Task id already exists');
}

Future<void> _handleUpdate(TaskManager manager) async {
  stdout.write('Enter id of task to update: ');
  final id = stdin.readLineSync()?.trim() ?? '';
  final task = manager.findTaskById(id);
  if (task == null) {
    print('Task not found');
    return;
  }

  print('Leave field blank to keep current value');
  stdout.write('Title [${task.title}]: ');
  final title = stdin.readLineSync();
  stdout.write('Description [${task.description}]: ');
  final desc = stdin.readLineSync();
  stdout.write(
    'Due date (${task.dueDate?.toIso8601String() ?? 'none'}) (YYYY-MM-DD): ',
  );
  final dueRaw = stdin.readLineSync();
  stdout.write('Completed? (y/N): ');
  final compRaw = stdin.readLineSync();

  DateTime? due;
  if (dueRaw != null && dueRaw.trim().isNotEmpty) {
    try {
      due = DateTime.parse(dueRaw.trim());
    } catch (_) {
      print('Invalid date format, skipping due date update');
    }
  }

  bool? isCompleted;
  if (compRaw != null && compRaw.trim().isNotEmpty) {
    final c = compRaw.trim().toLowerCase();
    if (c == 'y' || c == 'yes') isCompleted = true;
    if (c == 'n' || c == 'no') isCompleted = false;
  }

  final updated = manager.updateTask(
    id,
    title: (title != null && title.trim().isNotEmpty) ? title.trim() : null,
    description: (desc != null && desc.trim().isNotEmpty) ? desc.trim() : null,
    dueDate: due,
    isCompleted: isCompleted,
  );
  print(updated ? 'Task updated' : 'Update failed');
}

void _handleFind(TaskManager manager) {
  stdout.write('Enter title query: ');
  final q = stdin.readLineSync()?.trim() ?? '';
  if (q.isEmpty) {
    print('Query empty');
    return;
  }
  final results = manager.findTasksByTitle(q);
  if (results.isEmpty) {
    print('No tasks found');
    return;
  }
  print('\n--- Results ---');
  for (var t in results) {
    print(t);
  }
}

void _handleDelete(TaskManager manager) {
  stdout.write('Enter id to delete: ');
  final id = stdin.readLineSync()?.trim() ?? '';
  if (id.isEmpty) {
    print('Id empty');
    return;
  }
  final ok = manager.removeTask(id);
  print(ok ? 'Task removed' : 'Task not found');
}
