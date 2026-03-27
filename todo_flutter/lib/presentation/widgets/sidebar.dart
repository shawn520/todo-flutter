import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../data/models/category.dart' as models;
import '../providers/task_provider.dart';
import '../providers/category_provider.dart';
import '../providers/theme_provider.dart';
import 'category_dialog.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      width: 250,
      color: colorScheme.surfaceContainerLow,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: colorScheme.primary, size: 28),
                const SizedBox(width: 8),
                Text(
                  'Todo List',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Filter section
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                // All tasks
                _buildFilterItem(
                  context,
                  icon: Icons.list_alt,
                  label: 'All Tasks',
                  filter: TaskFilter.all,
                  colorScheme: colorScheme,
                ),
                _buildFilterItem(
                  context,
                  icon: Icons.radio_button_unchecked,
                  label: 'Active',
                  filter: TaskFilter.active,
                  colorScheme: colorScheme,
                ),
                _buildFilterItem(
                  context,
                  icon: Icons.check_circle_outline,
                  label: 'Completed',
                  filter: TaskFilter.completed,
                  colorScheme: colorScheme,
                ),

                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 8),

                // Categories header
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Categories',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add, size: 20),
                        onPressed: () => _showCategoryDialog(context),
                        tooltip: 'Add Category',
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                ),

                // Category list
                Consumer<CategoryProvider>(
                  builder: (context, categoryProvider, _) {
                    final categories = categoryProvider.categories;
                    if (categories.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          'No categories yet',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withValues(alpha: 0.5),
                          ),
                        ),
                      );
                    }

                    return Column(
                      children: categories.map((category) {
                        return _buildCategoryItem(
                          context,
                          category,
                          colorScheme,
                        );
                      }).toList(),
                    );
                  },
                ),
              ],
            ),
          ),

          // Footer with theme toggle
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Consumer<ThemeProvider>(
                  builder: (context, themeProvider, _) {
                    return IconButton(
                      icon: Icon(
                        themeProvider.themeMode == ThemeMode.dark
                            ? Icons.light_mode
                            : Icons.dark_mode,
                      ),
                      onPressed: themeProvider.toggleTheme,
                      tooltip: 'Toggle theme',
                    );
                  },
                ),
                Consumer<TaskProvider>(
                  builder: (context, taskProvider, _) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(
                        '${taskProvider.activeCount} active',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.5),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required TaskFilter filter,
    required ColorScheme colorScheme,
  }) {
    final taskProvider = context.watch<TaskProvider>();
    final isSelected =
        taskProvider.filter == filter &&
        taskProvider.selectedCategoryId == null;

    return ListTile(
      leading: Icon(icon, color: isSelected ? colorScheme.primary : null),
      title: Text(
        label,
        style: TextStyle(
          color: isSelected ? colorScheme.primary : null,
          fontWeight: isSelected ? FontWeight.bold : null,
        ),
      ),
      selected: isSelected,
      selectedTileColor: colorScheme.primaryContainer.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onTap: () {
        taskProvider.setFilter(filter);
        taskProvider.setSelectedCategory(null);
      },
    );
  }

  Widget _buildCategoryItem(
    BuildContext context,
    models.Category category,
    ColorScheme colorScheme,
  ) {
    final taskProvider = context.watch<TaskProvider>();
    final isSelected = taskProvider.selectedCategoryId == category.id;
    final taskCount = taskProvider.allTasks
        .where((t) => t.categoryId == category.id)
        .length;

    return ListTile(
      leading: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: Color(category.color),
          shape: BoxShape.circle,
        ),
      ),
      title: Text(
        category.name,
        style: TextStyle(
          color: isSelected ? colorScheme.primary : null,
          fontWeight: isSelected ? FontWeight.bold : null,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$taskCount',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 18),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, size: 18),
                    SizedBox(width: 8),
                    Text('Edit'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, size: 18),
                    SizedBox(width: 8),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'edit') {
                _showCategoryDialog(context, category: category);
              } else if (value == 'delete') {
                _confirmDeleteCategory(context, category);
              }
            },
          ),
        ],
      ),
      selected: isSelected,
      selectedTileColor: colorScheme.primaryContainer.withValues(alpha: 0.3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      onTap: () {
        taskProvider.setSelectedCategory(category.id);
        taskProvider.setFilter(TaskFilter.all);
      },
    );
  }

  void _showCategoryDialog(BuildContext context, {models.Category? category}) {
    showDialog(
      context: context,
      builder: (context) => CategoryDialog(category: category),
    );
  }

  void _confirmDeleteCategory(BuildContext context, models.Category category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete "${category.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              context.read<CategoryProvider>().deleteCategory(category.id);
              // Also clear this category from tasks
              final taskProvider = context.read<TaskProvider>();
              if (taskProvider.selectedCategoryId == category.id) {
                taskProvider.setSelectedCategory(null);
              }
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
