import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/local_data_source.dart';
import '../data/models/category_model.dart';
import '../data/models/enums.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/i_category_repository.dart';

final categoryRepositoryProvider = Provider<ICategoryRepository>((ref) {
  return CategoryRepository(const LocalDataSource());
});

final defaultCategories = <CategoryModel>[
  const CategoryModel(
    id: 'food',
    name: 'Food & Dining',
    iconName: 'restaurant',
    colorHex: 0xFFFF7A59,
    type: TransactionType.expense,
  ),
  const CategoryModel(
    id: 'rent',
    name: 'Rent & Utilities',
    iconName: 'home',
    colorHex: 0xFF6366F1,
    type: TransactionType.expense,
  ),
  const CategoryModel(
    id: 'transport',
    name: 'Transport & Fuel',
    iconName: 'directions_car',
    colorHex: 0xFF3B82F6,
    type: TransactionType.expense,
  ),
  const CategoryModel(
    id: 'shopping',
    name: 'Shopping & Apparel',
    iconName: 'shopping_bag',
    colorHex: 0xFFEC4899,
    type: TransactionType.expense,
  ),
  const CategoryModel(
    id: 'entertainment',
    name: 'Entertainment',
    iconName: 'movie',
    colorHex: 0xFF8B5CF6,
    type: TransactionType.expense,
  ),
  const CategoryModel(
    id: 'salary',
    name: 'Salary & Income',
    iconName: 'account_balance_wallet',
    colorHex: 0xFF00F5A0,
    type: TransactionType.income,
  ),
  const CategoryModel(
    id: 'freelance',
    name: 'Freelance & Side Hustle',
    iconName: 'work',
    colorHex: 0xFF10B981,
    type: TransactionType.income,
  ),
  const CategoryModel(
    id: 'investment',
    name: 'Investment Returns',
    iconName: 'trending_up',
    colorHex: 0xFF06B6D4,
    type: TransactionType.income,
  ),
];

class CategoryController extends StateNotifier<List<CategoryModel>> {
  final ICategoryRepository _repository;

  CategoryController(this._repository) : super([]) {
    initCategories();
  }

  Future<void> initCategories() async {
    var categories = await _repository.getAllCategories();
    if (categories.isEmpty) {
      for (final cat in defaultCategories) {
        await _repository.saveCategory(cat);
      }
      categories = await _repository.getAllCategories();
    }
    state = categories;
  }

  Future<void> addCustomCategory(CategoryModel category) async {
    await _repository.saveCategory(category);
    state = await _repository.getAllCategories();
  }
}

final categoryControllerProvider =
    StateNotifierProvider<CategoryController, List<CategoryModel>>((ref) {
  final repo = ref.watch(categoryRepositoryProvider);
  return CategoryController(repo);
});
