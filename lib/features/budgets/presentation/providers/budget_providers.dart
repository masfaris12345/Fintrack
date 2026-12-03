import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:fintrack/core/database/database_provider.dart';
import 'package:fintrack/features/budgets/data/budget_repository.dart';
import 'package:fintrack/features/budgets/domain/budget.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository(ref.watch(databaseProvider));
});

final selectedBudgetMonthProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month);
});

final budgetsForMonthProvider = StreamProvider<List<Budget>>((ref) {
  final month = ref.watch(selectedBudgetMonthProvider);
  return ref.watch(budgetRepositoryProvider).watchByMonth(month.year, month.month);
});
