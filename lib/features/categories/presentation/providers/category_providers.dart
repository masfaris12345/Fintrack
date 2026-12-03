import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fintrack/core/database/database_provider.dart';
import 'package:fintrack/features/categories/data/category_repository.dart';
import 'package:fintrack/features/categories/domain/category.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(databaseProvider));
});

final categoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(categoryRepositoryProvider).watchAll();
});

final incomeCategoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(categoryRepositoryProvider).watchByType('income');
});

final expenseCategoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(categoryRepositoryProvider).watchByType('expense');
});
