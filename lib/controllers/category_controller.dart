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
  // ── Expense ────────────────────────────────────────────────────────────────
  const CategoryModel(id: 'food',         name: 'Food & Dining',        iconName: 'restaurant',             colorHex: 0xFFFF7A59, type: TransactionType.expense),
  const CategoryModel(id: 'groceries',    name: 'Groceries',            iconName: 'local_grocery_store',    colorHex: 0xFF34D399, type: TransactionType.expense),
  const CategoryModel(id: 'rent',         name: 'Rent & Utilities',     iconName: 'home',                   colorHex: 0xFF6366F1, type: TransactionType.expense),
  const CategoryModel(id: 'transport',    name: 'Transport & Fuel',     iconName: 'directions_car',         colorHex: 0xFF3B82F6, type: TransactionType.expense),
  const CategoryModel(id: 'shopping',     name: 'Shopping & Apparel',   iconName: 'shopping_bag',           colorHex: 0xFFEC4899, type: TransactionType.expense),
  const CategoryModel(id: 'entertainment',name: 'Entertainment',        iconName: 'movie',                  colorHex: 0xFF8B5CF6, type: TransactionType.expense),
  const CategoryModel(id: 'gadgets',      name: 'Gadgets & Electronics',iconName: 'devices',                colorHex: 0xFF0EA5E9, type: TransactionType.expense),
  const CategoryModel(id: 'health',       name: 'Health & Medical',     iconName: 'local_hospital',         colorHex: 0xFFF43F5E, type: TransactionType.expense),
  const CategoryModel(id: 'education',    name: 'Education & Books',    iconName: 'school',                 colorHex: 0xFFF59E0B, type: TransactionType.expense),
  const CategoryModel(id: 'travel',       name: 'Travel & Vacation',    iconName: 'flight',                 colorHex: 0xFF14B8A6, type: TransactionType.expense),
  const CategoryModel(id: 'emi',          name: 'EMIs & Loans',         iconName: 'account_balance',        colorHex: 0xFFEF4444, type: TransactionType.expense),
  const CategoryModel(id: 'personal',     name: 'Personal Care',        iconName: 'spa',                    colorHex: 0xFFD946EF, type: TransactionType.expense),
  const CategoryModel(id: 'misc',         name: 'Miscellaneous',        iconName: 'category',               colorHex: 0xFF94A3B8, type: TransactionType.expense),

  // ── Income ─────────────────────────────────────────────────────────────────
  const CategoryModel(id: 'salary',       name: 'Salary & Income',      iconName: 'account_balance_wallet', colorHex: 0xFF00F5A0, type: TransactionType.income),
  const CategoryModel(id: 'freelance',    name: 'Freelance & Side Hustle',iconName: 'work',                 colorHex: 0xFF10B981, type: TransactionType.income),
  const CategoryModel(id: 'investment',   name: 'Investment Returns',   iconName: 'trending_up',            colorHex: 0xFF06B6D4, type: TransactionType.income),
  const CategoryModel(id: 'rental',       name: 'Rental Income',        iconName: 'apartment',              colorHex: 0xFF818CF8, type: TransactionType.income),
  const CategoryModel(id: 'business',     name: 'Business Revenue',     iconName: 'storefront',             colorHex: 0xFFFBBF24, type: TransactionType.income),
  const CategoryModel(id: 'gift',         name: 'Gift & Cashback',      iconName: 'card_giftcard',          colorHex: 0xFFF472B6, type: TransactionType.income),
  const CategoryModel(id: 'other_income', name: 'Other Income',         iconName: 'attach_money',           colorHex: 0xFFA3E635, type: TransactionType.income),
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
    } else {
      // Seed any newly-added default categories that don't yet exist in the box.
      final existingIds = categories.map((c) => c.id).toSet();
      for (final cat in defaultCategories) {
        if (!existingIds.contains(cat.id)) {
          await _repository.saveCategory(cat);
        }
      }
    }
    state = await _repository.getAllCategories();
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
