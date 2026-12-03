import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:fintrack/core/utils/formatters.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  test('currency formats IDR', () {
    final out = Formatters.currency(1500000);
    expect(out.contains('1.500.000') || out.contains('1,500,000'), true);
    expect(out.contains('Rp'), true);
  });

  test('csvDate formats yyyy-MM-dd', () {
    expect(Formatters.csvDate(DateTime(2026, 5, 3)), '2026-05-03');
  });

  test('compactCurrency formats millions', () {
    expect(Formatters.compactCurrency(1500000).contains('Jt'), true);
  });
}
