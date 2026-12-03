import 'package:flutter_test/flutter_test.dart';
import 'package:fintrack/core/utils/finance_calculator.dart';
import 'package:fintrack/features/budgets/domain/budget.dart';
import 'package:fintrack/features/transactions/domain/transaction.dart';

TransactionEntity _tx({
  required String id,
  required String type,
  required double amount,
  required String categoryId,
  DateTime? date,
}) {
  final d = date ?? DateTime(2026, 1, 10);
  return TransactionEntity(
    id: id,
    title: 't',
    amount: amount,
    type: type,
    categoryId: categoryId,
    date: d,
    note: '',
    createdAt: d,
  );
}

void main() {
  group('FinanceCalculator', () {
    final txs = [
      _tx(id: '1', type: 'income', amount: 1000, categoryId: 'c1'),
      _tx(id: '2', type: 'income', amount: 500, categoryId: 'c2'),
      _tx(id: '3', type: 'expense', amount: 200, categoryId: 'c3'),
      _tx(id: '4', type: 'expense', amount: 100, categoryId: 'c3', date: DateTime(2026, 1, 15)),
      _tx(id: '5', type: 'expense', amount: 50, categoryId: 'c4', date: DateTime(2026, 2, 1)),
    ];

    test('totalIncome sums income', () {
      expect(FinanceCalculator.totalIncome(txs), 1500);
    });

    test('totalExpense sums expense', () {
      expect(FinanceCalculator.totalExpense(txs), 350);
    });

    test('balance is income-expense', () {
      expect(FinanceCalculator.balance(txs), 1150);
    });

    test('expenseForCategory filters by category and month', () {
      final spent = FinanceCalculator.expenseForCategory(txs, 'c3', year: 2026, month: 1);
      expect(spent, 300);
    });

    test('budget progress and status', () {
      final b = Budget(id: 'b1', categoryId: 'c3', amount: 300, month: 1, year: 2026, createdAt: DateTime(2026));
      expect(FinanceCalculator.budgetSpent(b, txs), 300);
      expect(FinanceCalculator.budgetProgress(b, txs), 1.0);
      expect(FinanceCalculator.budgetStatus(0.5), 'Aman');
      expect(FinanceCalculator.budgetStatus(0.8), 'Mendekati batas');
      expect(FinanceCalculator.budgetStatus(1.1), 'Melebihi batas');
    });
  });
}
