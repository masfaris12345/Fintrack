import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/features/transactions/domain/transaction.dart';

List<TransactionEntity> filterTxs(
  List<TransactionEntity> txs, {
  String query = '',
  String typeFilter = 'all',
  String? categoryFilter,
}) {
  return txs.where((t) {
    if (query.isNotEmpty) {
      final hay = '${t.title} ${t.note}'.toLowerCase();
      if (!hay.contains(query)) return false;
    }
    if (typeFilter != 'all' && t.type != typeFilter) return false;
    if (categoryFilter != null && t.categoryId != categoryFilter) return false;
    return true;
  }).toList();
}

void main() {
  test('filters by type and query', () {
    final txs = [
      TransactionEntity(id: '1', title: 'Gaji', amount: 100, type: 'income', categoryId: 'c1', date: DateTime(2026), note: '', createdAt: DateTime(2026)),
      TransactionEntity(id: '2', title: 'Makan', amount: 50, type: 'expense', categoryId: 'c2', date: DateTime(2026), note: '', createdAt: DateTime(2026)),
    ];
    expect(filterTxs(txs, typeFilter: 'income').length, 1);
    expect(filterTxs(txs, query: 'mak').single.id, '2');
    expect(filterTxs(txs, categoryFilter: 'c2').single.id, '2');
  });
}
