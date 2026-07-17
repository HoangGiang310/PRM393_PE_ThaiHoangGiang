import 'package:flutter/foundation.dart';
import '../models/category_model.dart';
import '../services/category_service.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryService _service = CategoryService();

  List<CategoryModel> categories = [];
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadCategories(String userId) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();
    try {
      categories = await _service.fetchCategories(userId);
    } catch (e) {
      errorMessage = 'Failed to load categories: $e';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addCategory({
    required String userId,
    required String name,
    required String icon,
  }) async {
    try {
      final created = await _service.createCategory(
        userId: userId,
        name: name,
        icon: icon,
      );
      categories = [...categories, created];
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = 'Failed to create category: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> editCategory(CategoryModel category) async {
    try {
      final updated = await _service.updateCategory(category);
      categories = categories
          .map((c) => c.id == updated.id ? updated : c)
          .toList();
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = 'Failed to update category: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> removeCategory({
    required String categoryId,
    required String userId,
  }) async {
    try {
      await _service.deleteCategory(categoryId: categoryId, userId: userId);
      categories = categories.where((c) => c.id != categoryId).toList();
      notifyListeners();
      return true;
    } catch (e) {
      errorMessage = 'Failed to delete category: $e';
      notifyListeners();
      return false;
    }
  }
}
