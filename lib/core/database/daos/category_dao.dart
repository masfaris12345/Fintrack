import 'package:drift/drift.dart';
import '../app_database.dart';
import '../tables/categories_table.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoryDao extends DatabaseAccessor<AppDatabase> with _$CategoryDaoMixin {
  CategoryDao(super.db);

  Stream<List<CategoryRow>> watchAll() =>
      (select(categories)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();

  Stream<List<CategoryRow>> watchByType(String type) =>
      (select(categories)
            ..where((t) => t.type.equals(type))
            ..orderBy([(t) => OrderingTerm.asc(t.name)]))
          .watch();

  Future<List<CategoryRow>> getAll() => select(categories).get();

  Future<CategoryRow?> getById(String id) =>
      (select(categories)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> upsert(CategoriesCompanion entry) =>
      into(categories).insertOnConflictUpdate(entry);

  Future<void> deleteById(String id) =>
      (delete(categories)..where((t) => t.id.equals(id))).go();
}
