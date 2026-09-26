import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/category_model.dart';
import '../data/repositories/category_repository.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository();
});

class CategoryNotifier extends StateNotifier<List<CategoryModel>> {
  final CategoryRepository _repo;

  CategoryNotifier(this._repo) : super([]) {
    loadCategories();
  }

  Future<void> loadCategories() async {
    final categories = await _repo.getAllCategories();
    state = categories;
  }

  Future<void> addCategory(CategoryModel category) async {
    await _repo.insertCategory(category);
    await loadCategories();
  }

  Future<void> deleteCategory(String id) async {
    await _repo.deleteCategory(id);
    await loadCategories();
  }
}

final categoryProvider = StateNotifierProvider<CategoryNotifier, List<CategoryModel>>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return CategoryNotifier(repo);
});

final expenseCategoriesProvider = Provider<List<CategoryModel>>((ref) {
  final all = ref.watch(categoryProvider);
  return all.where((c) => c.type == CategoryType.expense).toList();
});

final incomeCategoriesProvider = Provider<List<CategoryModel>>((ref) {
  final all = ref.watch(categoryProvider);
  return all.where((c) => c.type == CategoryType.income).toList();
});
