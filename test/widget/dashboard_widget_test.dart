import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/app/theme/app_theme.dart';
import 'package:fintrack/core/database/app_database.dart';
import 'package:fintrack/core/database/database_provider.dart';
import 'package:fintrack/features/dashboard/presentation/pages/dashboard_page.dart';

void main() {
  testWidgets('Dashboard shows empty state', (tester) async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(theme: AppTheme.light(), home: const DashboardPage()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Selamat datang di FinTrack'), findsOneWidget);
    expect(find.text('Tambah Transaksi'), findsOneWidget);
  });
}
