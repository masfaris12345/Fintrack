import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/categories_table.dart';
import '../tables/transactions_table.dart';

part 'transaction_dao.g.dart';

class TransactionWithCategory {
  final TransactionRow transaction;
  final CategoryRow category;
  const TransactionWithCategory(this.transaction, this.category);
}

@DriftAccessor(tables: [Transactions, Categories])
class TransactionDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionDaoMixin {
  TransactionDao(super.db);

  Stream<List<TransactionWithCategory>> watchAllWithCategory() {
    final q = select(transactions).join([
      innerJoin(categories, categories.id.equalsExp(transactions.categoryId)),
    ])
      ..orderBy([
        OrderingTerm.desc(transactions.date),
        OrderingTerm.desc(transactions.createdAt),
      ]);
    return q.watch().map((rows) => rows
        .map((r) => TransactionWithCategory(
              r.readTable(transactions),
              r.readTable(categories),
            ))
        .toList());
  }

  Stream<List<TransactionRow>> watchAll() =>
      (select(transactions)..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();

  Future<TransactionRow?> getById(String id) =>
      (select(transactions)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> upsert(TransactionsCompanion entry) =>
      into(transactions).insertOnConflictUpdate(entry);

  Future<void> deleteById(String id) =>
      (delete(transactions)..where((t) => t.id.equals(id))).go();

  Future<int> countByCategory(String categoryId) async {
    final countExp = transactions.id.count();
    final q = selectOnly(transactions)
      ..addColumns([countExp])
      ..where(transactions.categoryId.equals(categoryId));
    final row = await q.getSingle();
    return row.read(countExp) ?? 0;
  }

  Stream<List<TransactionRow>> watchByMonth(int year, int month) {
    final start = DateTime(year, month, 1);
    final end = DateTime(year, month + 1, 1);
    return (select(transactions)
          ..where((t) =>
              t.date.isBiggerOrEqualValue(start) & t.date.isSmallerThanValue(end)))
        .watch();
  }
}
