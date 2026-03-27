import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../providers/category_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/sidebar.dart';
import '../widgets/task_card.dart';
import '../widgets/task_dialog.dart';
import '../widgets/custom_title_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyN, control: true): () =>
            _showAddTaskDialog(),
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): () =>
            _searchFocusNode.requestFocus(),
        const SingleActivator(
          LogicalKeyboardKey.keyD,
          control: true,
          shift: true,
        ): () {
          context.read<ThemeProvider>().toggleTheme();
        },
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          body: Row(
            children: [
              // Sidebar
              const Sidebar(),
              const VerticalDivider(width: 1),
              // Main content
              Expanded(
                child: Column(
                  children: [
                    // Custom title bar
                    const CustomTitleBar(title: 'Todo List'),
                    // App bar
                    _buildAppBar(context),
                    // Task list
                    Expanded(child: _buildTaskList(context)),
                  ],
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showAddTaskDialog,
            icon: const Icon(Icons.add),
            label: const Text('New Task'),
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // Title
          Consumer<TaskProvider>(
            builder: (context, taskProvider, _) {
              String title = 'All Tasks';
              if (taskProvider.selectedCategoryId != null) {
                final category = context
                    .read<CategoryProvider>()
                    .getCategoryById(taskProvider.selectedCategoryId);
                title = category?.name ?? 'Tasks';
              } else {
                switch (taskProvider.filter) {
                  case TaskFilter.active:
                    title = 'Active Tasks';
                    break;
                  case TaskFilter.completed:
                    title = 'Completed Tasks';
                    break;
                  case TaskFilter.all:
                    title = 'All Tasks';
                    break;
                }
              }
              return Text(
                title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
          const Spacer(),
          // Search field
          SizedBox(
            width: 250,
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<TaskProvider>().setSearchQuery('');
                        },
                      )
                    : null,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
              onChanged: (value) {
                context.read<TaskProvider>().setSearchQuery(value);
              },
            ),
          ),
          const SizedBox(width: 16),
          // Sort dropdown
          Consumer<TaskProvider>(
            builder: (context, taskProvider, _) {
              return PopupMenuButton<TaskSort>(
                icon: const Icon(Icons.sort),
                tooltip: 'Sort by',
                initialValue: taskProvider.sort,
                onSelected: (sort) {
                  taskProvider.setSort(sort);
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: TaskSort.createdAt,
                    child: Text('Date created'),
                  ),
                  const PopupMenuItem(
                    value: TaskSort.dueDate,
                    child: Text('Due date'),
                  ),
                  const PopupMenuItem(
                    value: TaskSort.title,
                    child: Text('Title'),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList(BuildContext context) {
    return Consumer2<TaskProvider, CategoryProvider>(
      builder: (context, taskProvider, categoryProvider, _) {
        final tasks = taskProvider.tasks;

        if (tasks.isEmpty) {
          return _buildEmptyState(context, taskProvider);
        }

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 80),
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index];
            final category = categoryProvider.getCategoryById(task.categoryId);

            return TaskCard(
              task: task,
              category: category,
              onToggle: () => taskProvider.toggleTaskCompletion(task.id),
              onEdit: () => _showEditTaskDialog(task),
              onDelete: () => _confirmDeleteTask(context, task),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, TaskProvider taskProvider) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    String message;
    IconData icon;

    if (taskProvider.searchQuery.isNotEmpty) {
      message = 'No tasks found for "${taskProvider.searchQuery}"';
      icon = Icons.search_off;
    } else if (taskProvider.selectedCategoryId != null) {
      message = 'No tasks in this category';
      icon = Icons.folder_open;
    } else if (taskProvider.filter == TaskFilter.active) {
      message = 'No active tasks';
      icon = Icons.check_circle_outline;
    } else if (taskProvider.filter == TaskFilter.completed) {
      message = 'No completed tasks';
      icon = Icons.task_alt;
    } else {
      message = 'No tasks yet.\nClick the button below to add one!';
      icon = Icons.add_task;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: colorScheme.onSurface.withValues(alpha: 0.3),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog() {
    showDialog(context: context, builder: (context) => const TaskDialog());
  }

  void _showEditTaskDialog(task) {
    showDialog(
      context: context,
      builder: (context) => TaskDialog(task: task),
    );
  }

  void _confirmDeleteTask(BuildContext context, task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<TaskProvider>().deleteTask(task.id);
              Navigator.of(context).pop();
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
