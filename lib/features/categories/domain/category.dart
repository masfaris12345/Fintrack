class Category {
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final String type; // income | expense
  final bool isDefault;
  final DateTime createdAt;

  const Category({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.type,
    required this.isDefault,
    required this.createdAt,
  });
}
