import 'package:fintrack/core/database/app_database.dart';
import 'package:fintrack/features/budgets/domain/budget.dart';
import 'package:fintrack/features/categories/domain/category.dart';

class BudgetRepository {
  final AppDatabase db;
  BudgetRepository(this.db);

  Stream<List<Budget>> watchByMonth(int year, int month) {
    return db.budgetDao.watchByMonth(year, month).map((rows) => rows.map((r) {
          final c = r.category;
          return Budget(
            id: r.budget.id,
            categoryId: r.budget.categoryId,
            amount: r.budget.amount,
            month: r.budget.month,
            year: r.budget.year,
            createdAt: r.budget.createdAt,
            category: Category(
              id: c.id,
              name: c.name,
              iconKey: c.iconKey,
              colorValue: c.colorValue,
              type: c.type,
              isDefault: c.isDefault,
              createdAt: c.createdAt,
            ),
          );
        }).toList());
  }

  Future<void> save(Budget b) async {
    await db.budgetDao.upsert(BudgetsCompanion.insert(
      id: b.id,
      categoryId: b.categoryId,
      amount: b.amount,
      month: b.month,
      year: b.year,
      createdAt: b.createdAt,
    ));
  }

  Future<void> delete(String id) => db.budgetDao.deleteById(id);
}
