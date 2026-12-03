import 'package:drift/drift.dart';
import 'package:fintrack/core/database/app_database.dart';
import 'package:fintrack/features/categories/domain/category.dart';
import 'package:fintrack/features/transactions/domain/transaction.dart';

class TransactionRepository {
  final AppDatabase db;
  TransactionRepository(this.db);

  Stream<List<TransactionEntity>> watchAll() {
    return db.transactionDao.watchAllWithCategory().map((rows) => rows.map((r) {
          final c = r.category;
          return TransactionEntity(
            id: r.transaction.id,
            title: r.transaction.title,
            amount: r.transaction.amount,
            type: r.transaction.type,
            categoryId: r.transaction.categoryId,
            date: r.transaction.date,
            note: r.transaction.note,
            createdAt: r.transaction.createdAt,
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

  Future<TransactionEntity?> getById(String id) async {
    final row = await db.transactionDao.getById(id);
    if (row == null) return null;
    final cat = await db.categoryDao.getById(row.categoryId);
    return TransactionEntity(
      id: row.id,
      title: row.title,
      amount: row.amount,
      type: row.type,
      categoryId: row.categoryId,
      date: row.date,
      note: row.note,
      createdAt: row.createdAt,
      category: cat == null
          ? null
          : Category(
              id: cat.id,
              name: cat.name,
              iconKey: cat.iconKey,
              colorValue: cat.colorValue,
              type: cat.type,
              isDefault: cat.isDefault,
              createdAt: cat.createdAt,
            ),
    );
  }

  Future<void> save(TransactionEntity t) async {
    await db.transactionDao.upsert(TransactionsCompanion.insert(
      id: t.id,
      title: t.title,
      amount: t.amount,
      type: t.type,
      categoryId: t.categoryId,
      date: t.date,
      note: Value(t.note),
      createdAt: t.createdAt,
    ));
  }

  Future<void> delete(String id) => db.transactionDao.deleteById(id);
}
