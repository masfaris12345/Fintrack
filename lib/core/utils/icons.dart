import 'package:flutter/material.dart';

class AppIcons {
  static const Map<String, IconData> map = {
    'salary': Icons.account_balance_wallet_rounded,
    'business': Icons.storefront_rounded,
    'investment': Icons.trending_up_rounded,
    'gift': Icons.card_giftcard_rounded,
    'other_income': Icons.add_circle_outline_rounded,
    'food': Icons.restaurant_rounded,
    'transportation': Icons.directions_car_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'entertainment': Icons.movie_rounded,
    'bills': Icons.receipt_long_rounded,
    'healthcare': Icons.local_hospital_rounded,
    'education': Icons.school_rounded,
    'other_expense': Icons.remove_circle_outline_rounded,
    'category': Icons.category_rounded,
  };

  static IconData fromKey(String key) => map[key] ?? Icons.category_rounded;

  static const List<String> availableKeys = [
    'salary',
    'business',
    'investment',
    'gift',
    'other_income',
    'food',
    'transportation',
    'shopping',
    'entertainment',
    'bills',
    'healthcare',
    'education',
    'other_expense',
    'category',
  ];
}
