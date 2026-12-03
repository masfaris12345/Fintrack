import 'package:drift/drift.dart';
import 'package:fintrack/core/database/app_database.dart';
import 'package:fintrack/features/categories/domain/category.dart';

class CategoryRepository {
  final AppDatabase db;
  CategoryRepository(this.db);

  Stream<List<Category>> watchAll() =>
      db.categoryDao.watchAll().map((rows) => rows.map(_map).toList());

  Stream<List<Category>> watchByType(String type) =>
      db.categoryDao.watchByType(type).map((rows) => rows.map(_map).toList());

  Future<List<Category>> getAll() async =>
      (await db.categoryDao.getAll()).map(_map).toList();

  Future<Category?> getById(String id) async {
    final row = await db.categoryDao.getById(id);
    return row == null ? null : _map(row);
  }

  Future<void> save(Category c) async {
    await db.categoryDao.upsert(CategoriesCompanion.insert(
      id: c.id,
      name: c.name,
      iconKey: c.iconKey,
      colorValue: c.colorValue,
      type: c.type,
      isDefault: Value(c.isDefault),
      createdAt: c.createdAt,
    ));
  }

  Future<String?> delete(String id) async {
    final txCount = await db.transactionDao.countByCategory(id);
    final budgetCount = await db.budgetDao.countByCategory(id);
    if (txCount > 0 || budgetCount > 0) {
      return 'Kategori masih digunakan oleh $txCount transaksi dan $budgetCount anggaran.';
    }
    final row = await db.categoryDao.getById(id);
    if (row?.isDefault == true) {
      return 'Kategori bawaan tidak dapat dihapus.';
    }
    await db.categoryDao.deleteById(id);
    return null;
  }

  Category _map(CategoryRow r) => Category(
        id: r.id,
        name: r.name,
        iconKey: r.iconKey,
        colorValue: r.colorValue,
        type: r.type,
        isDefault: r.isDefault,
        createdAt: r.createdAt,
      );
}
