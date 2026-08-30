import '../models/category_model.dart';

abstract class ICategoryRepository {
  Future<List<CategoryModel>> getAllCategories();
  Future<void> saveCategory(CategoryModel category);
}
