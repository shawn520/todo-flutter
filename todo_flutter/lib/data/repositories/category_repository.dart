import 'package:uuid/uuid.dart';
import '../models/category.dart';
import '../services/hive_service.dart';

class CategoryRepository {
  final _uuid = const Uuid();

  List<Category> getAllCategories() {
    return HiveService.categoryBox.values.toList();
  }

  Category? getCategory(String id) {
    return HiveService.categoryBox.get(id);
  }

  Future<Category> createCategory({
    required String name,
    required int color,
  }) async {
    final category = Category(
      id: _uuid.v4(),
      name: name,
      color: color,
      createdAt: DateTime.now(),
    );
    await HiveService.categoryBox.put(category.id, category);
    return category;
  }

  Future<Category> updateCategory(Category category) async {
    await HiveService.categoryBox.put(category.id, category);
    return category;
  }

  Future<void> deleteCategory(String id) async {
    await HiveService.categoryBox.delete(id);
  }
}
