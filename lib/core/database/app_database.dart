import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/app_settings_table.dart';
import 'tables/budgets_table.dart';
import 'tables/categories_table.dart';
import 'tables/transactions_table.dart';
import 'daos/budget_dao.dart';
import 'daos/category_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/transaction_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Categories, Transactions, Budgets, AppSettings],
  daos: [CategoryDao, TransactionDao, BudgetDao, SettingsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _seedDefaultCategories();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          if (details.wasCreated) return;
          // Ensure defaults exist for migrated/partial DBs.
          final count = await (select(categories)..limit(1)).get();
          if (count.isEmpty) {
            await _seedDefaultCategories();
          }
        },
      );

  Future<void> _seedDefaultCategories() async {
    final now = DateTime.now();
    final defaults = <CategoriesCompanion>[
      _cat('cat_salary', 'Gaji', 'salary', 0xFF10B981, 'income', now),
      _cat('cat_business', 'Bisnis', 'business', 0xFF059669, 'income', now),
      _cat('cat_investment', 'Investasi', 'investment', 0xFF34D399, 'income', now),
      _cat('cat_gift', 'Hadiah', 'gift', 0xFF6EE7B7, 'income', now),
      _cat('cat_other_income', 'Pemasukan Lain', 'other_income', 0xFF047857, 'income', now),
      _cat('cat_food', 'Makanan', 'food', 0xFFEF4444, 'expense', now),
      _cat('cat_transport', 'Transportasi', 'transportation', 0xFFF97316, 'expense', now),
      _cat('cat_shopping', 'Belanja', 'shopping', 0xFF8B5CF6, 'expense', now),
      _cat('cat_entertainment', 'Hiburan', 'entertainment', 0xFFEC4899, 'expense', now),
      _cat('cat_bills', 'Tagihan', 'bills', 0xFF6366F1, 'expense', now),
      _cat('cat_healthcare', 'Kesehatan', 'healthcare', 0xFF14B8A6, 'expense', now),
      _cat('cat_education', 'Pendidikan', 'education', 0xFF3B82F6, 'expense', now),
      _cat('cat_other_expense', 'Pengeluaran Lain', 'other_expense', 0xFF64748B, 'expense', now),
    ];
    await batch((b) {
      b.insertAll(categories, defaults, mode: InsertMode.insertOrIgnore);
    });
  }

  CategoriesCompanion _cat(
    String id,
    String name,
    String iconKey,
    int color,
    String type,
    DateTime now,
  ) {
    return CategoriesCompanion.insert(
      id: id,
      name: name,
      iconKey: iconKey,
      colorValue: color,
      type: type,
      isDefault: const Value(true),
      createdAt: now,
    );
  }

  Future<void> clearAllData() async {
    await transaction(() async {
      await delete(transactions).go();
      await delete(budgets).go();
      await delete(categories).go();
      await delete(appSettings).go();
      await _seedDefaultCategories();
    });
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'fintrack.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
