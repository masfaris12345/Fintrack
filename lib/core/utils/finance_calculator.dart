import 'package:fintrack/features/budgets/domain/budget.dart';
import 'package:fintrack/features/transactions/domain/transaction.dart';

class FinanceCalculator {
  static double totalIncome(Iterable<TransactionEntity> txs) => txs
      .where((t) => t.type == 'income')
      .fold(0.0, (s, t) => s + t.amount);

  static double totalExpense(Iterable<TransactionEntity> txs) => txs
      .where((t) => t.type == 'expense')
      .fold(0.0, (s, t) => s + t.amount);

  static double balance(Iterable<TransactionEntity> txs) =>
      totalIncome(txs) - totalExpense(txs);

  static double expenseForCategory(
    Iterable<TransactionEntity> txs,
    String categoryId, {
    required int year,
    required int month,
  }) {
    return txs
        .where((t) =>
            t.type == 'expense' &&
            t.categoryId == categoryId &&
            t.date.year == year &&
            t.date.month == month)
        .fold(0.0, (s, t) => s + t.amount);
  }

  static double budgetSpent(Budget budget, Iterable<TransactionEntity> txs) =>
      expenseForCategory(txs, budget.categoryId,
          year: budget.year, month: budget.month);

  static double budgetProgress(Budget budget, Iterable<TransactionEntity> txs) {
    if (budget.amount <= 0) return 0;
    return budgetSpent(budget, txs) / budget.amount;
  }

  static String budgetStatus(double progress) {
    if (progress > 1) return 'Melebihi batas';
    if (progress >= 0.8) return 'Mendekati batas';
    return 'Aman';
  }
}
