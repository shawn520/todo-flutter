import 'package:flutter/foundation.dart';
import '../../data/models/category.dart' as models;
import '../../data/repositories/category_repository.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryRepository _repository = CategoryRepository();

  List<models.Category> _categories = [];

  List<models.Category> get categories => _categories;

  CategoryProvider() {
    loadCategories();
  }

  void loadCategories() {
    _categories = _repository.getAllCategories();
    notifyListeners();
  }

  Future<models.Category> addCategory({
    required String name,
    required int color,
  }) async {
    final category = await _repository.createCategory(name: name, color: color);
    loadCategories();
    return category;
  }

  Future<void> updateCategory(models.Category category) async {
    await _repository.updateCategory(category);
    loadCategories();
  }

  Future<void> deleteCategory(String id) async {
    await _repository.deleteCategory(id);
    loadCategories();
  }

  models.Category? getCategoryById(String? id) {
    if (id == null) return null;
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
