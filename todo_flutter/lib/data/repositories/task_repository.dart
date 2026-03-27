import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../services/hive_service.dart';

class TaskRepository {
  final _uuid = const Uuid();

  List<Task> getAllTasks() {
    return HiveService.taskBox.values.toList();
  }

  Task? getTask(String id) {
    return HiveService.taskBox.get(id);
  }

  Future<Task> createTask({
    required String title,
    String description = '',
    String? categoryId,
    DateTime? dueDate,
  }) async {
    final now = DateTime.now();
    final task = Task(
      id: _uuid.v4(),
      title: title,
      description: description,
      categoryId: categoryId,
      createdAt: now,
      updatedAt: now,
      dueDate: dueDate,
    );
    await HiveService.taskBox.put(task.id, task);
    return task;
  }

  Future<Task> updateTask(Task task) async {
    final updatedTask = task.copyWith(updatedAt: DateTime.now());
    await HiveService.taskBox.put(updatedTask.id, updatedTask);
    return updatedTask;
  }

  Future<void> deleteTask(String id) async {
    await HiveService.taskBox.delete(id);
  }

  Future<void> toggleTaskCompletion(String id) async {
    final task = HiveService.taskBox.get(id);
    if (task != null) {
      task.isCompleted = !task.isCompleted;
      task.updatedAt = DateTime.now();
      await task.save();
    }
  }

  List<Task> getTasksByCategory(String categoryId) {
    return HiveService.taskBox.values
        .where((task) => task.categoryId == categoryId)
        .toList();
  }

  List<Task> getActiveTasks() {
    return HiveService.taskBox.values
        .where((task) => !task.isCompleted)
        .toList();
  }

  List<Task> getCompletedTasks() {
    return HiveService.taskBox.values
        .where((task) => task.isCompleted)
        .toList();
  }

  List<Task> searchTasks(String query) {
    final lowercaseQuery = query.toLowerCase();
    return HiveService.taskBox.values
        .where(
          (task) =>
              task.title.toLowerCase().contains(lowercaseQuery) ||
              task.description.toLowerCase().contains(lowercaseQuery),
        )
        .toList();
  }
}
