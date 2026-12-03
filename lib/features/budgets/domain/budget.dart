import 'package:fintrack/features/categories/domain/category.dart';

class Budget {
  final String id;
  final String categoryId;
  final double amount;
  final int month;
  final int year;
  final DateTime createdAt;
  final Category? category;

  const Budget({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.month,
    required this.year,
    required this.createdAt,
    this.category,
  });
}
