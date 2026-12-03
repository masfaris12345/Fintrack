import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fintrack/core/database/database_provider.dart';
import 'package:fintrack/features/transactions/data/transaction_repository.dart';
import 'package:fintrack/features/transactions/domain/transaction.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.watch(databaseProvider));
});

final transactionsProvider = StreamProvider<List<TransactionEntity>>((ref) {
  return ref.watch(transactionRepositoryProvider).watchAll();
});
