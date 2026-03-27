import 'package:flutter/foundation.dart';
import '../../data/models/task.dart';
import '../../data/repositories/task_repository.dart';

enum TaskFilter { all, active, completed }

enum TaskSort { createdAt, dueDate, title }

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repository = TaskRepository();

  List<Task> _tasks = [];
  TaskFilter _filter = TaskFilter.all;
  TaskSort _sort = TaskSort.createdAt;
  String? _selectedCategoryId;
  String _searchQuery = '';

  List<Task> get tasks => _getFilteredAndSortedTasks();
  List<Task> get allTasks => _tasks;
  TaskFilter get filter => _filter;
  TaskSort get sort => _sort;
  String? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;

  int get activeCount => _tasks.where((t) => !t.isCompleted).length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;

  TaskProvider() {
    loadTasks();
  }

  void loadTasks() {
    _tasks = _repository.getAllTasks();
    notifyListeners();
  }

  List<Task> _getFilteredAndSortedTasks() {
    List<Task> result = List.from(_tasks);

    // Apply category filter
    if (_selectedCategoryId != null) {
      result = result
          .where((t) => t.categoryId == _selectedCategoryId)
          .toList();
    }

    // Apply status filter
    switch (_filter) {
      case TaskFilter.active:
        result = result.where((t) => !t.isCompleted).toList();
        break;
      case TaskFilter.completed:
        result = result.where((t) => t.isCompleted).toList();
        break;
      case TaskFilter.all:
        break;
    }

    // Apply search
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result
          .where(
            (t) =>
                t.title.toLowerCase().contains(query) ||
                t.description.toLowerCase().contains(query),
          )
          .toList();
    }

    // Apply sorting
    switch (_sort) {
      case TaskSort.createdAt:
        result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        break;
      case TaskSort.dueDate:
        result.sort((a, b) {
          if (a.dueDate == null && b.dueDate == null) return 0;
          if (a.dueDate == null) return 1;
          if (b.dueDate == null) return -1;
          return a.dueDate!.compareTo(b.dueDate!);
        });
        break;
      case TaskSort.title:
        result.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
    }

    return result;
  }

  Future<void> addTask({
    required String title,
    String description = '',
    String? categoryId,
    DateTime? dueDate,
  }) async {
    await _repository.createTask(
      title: title,
      description: description,
      categoryId: categoryId,
      dueDate: dueDate,
    );
    loadTasks();
  }

  Future<void> updateTask(Task task) async {
    await _repository.updateTask(task);
    loadTasks();
  }

  Future<void> deleteTask(String id) async {
    await _repository.deleteTask(id);
    loadTasks();
  }

  Future<void> toggleTaskCompletion(String id) async {
    await _repository.toggleTaskCompletion(id);
    loadTasks();
  }

  void setFilter(TaskFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  void setSort(TaskSort sort) {
    _sort = sort;
    notifyListeners();
  }

  void setSelectedCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void clearFilters() {
    _filter = TaskFilter.all;
    _selectedCategoryId = null;
    _searchQuery = '';
    notifyListeners();
  }
}
