import '../datasources/local_data_source.dart';
import '../models/category_model.dart';
import 'i_category_repository.dart';

class CategoryRepository implements ICategoryRepository {
  final LocalDataSource _localDataSource;

  const CategoryRepository(this._localDataSource);

  @override
  Future<List<CategoryModel>> getAllCategories() async {
    return _localDataSource.getAllCategories();
  }

  @override
  Future<void> saveCategory(CategoryModel category) async {
    await _localDataSource.saveCategory(category);
  }
}
