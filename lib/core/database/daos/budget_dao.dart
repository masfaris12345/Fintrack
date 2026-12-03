import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/budgets_table.dart';
import '../tables/categories_table.dart';

part 'budget_dao.g.dart';

class BudgetWithCategory {
  final BudgetRow budget;
  final CategoryRow category;
  const BudgetWithCategory(this.budget, this.category);
}

@DriftAccessor(tables: [Budgets, Categories])
class BudgetDao extends DatabaseAccessor<AppDatabase> with _$BudgetDaoMixin {
  BudgetDao(super.db);

  Stream<List<BudgetWithCategory>> watchByMonth(int year, int month) {
    final q = select(budgets).join([
      innerJoin(categories, categories.id.equalsExp(budgets.categoryId)),
    ])
      ..where(budgets.year.equals(year) & budgets.month.equals(month));
    return q.watch().map((rows) => rows
        .map((r) => BudgetWithCategory(
              r.readTable(budgets),
              r.readTable(categories),
            ))
        .toList());
  }

  Future<BudgetRow?> getByCategoryMonth(String categoryId, int year, int month) {
    return (select(budgets)
          ..where((b) =>
              b.categoryId.equals(categoryId) &
              b.year.equals(year) &
              b.month.equals(month)))
        .getSingleOrNull();
  }

  Future<void> upsert(BudgetsCompanion entry) =>
      into(budgets).insertOnConflictUpdate(entry);

  Future<void> deleteById(String id) =>
      (delete(budgets)..where((t) => t.id.equals(id))).go();

  Future<int> countByCategory(String categoryId) async {
    final countExp = budgets.id.count();
    final q = selectOnly(budgets)
      ..addColumns([countExp])
      ..where(budgets.categoryId.equals(categoryId));
    final row = await q.getSingle();
    return row.read(countExp) ?? 0;
  }
}
