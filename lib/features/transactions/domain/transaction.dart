import 'package:fintrack/features/categories/domain/category.dart';

class TransactionEntity {
  final String id;
  final String title;
  final double amount;
  final String type; // income | expense
  final String categoryId;
  final DateTime date;
  final String note;
  final DateTime createdAt;
  final Category? category;

  const TransactionEntity({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    required this.date,
    required this.note,
    required this.createdAt,
    this.category,
  });
}
