import 'package:flutter/material.dart';

enum CategoryType { expense, income }

class Category {
  final int id;
  final String name;
  final String icon;
  final String color;
  final bool isDefault;
  final int? userId;
  final CategoryType type;

  const Category({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.isDefault,
    this.userId,
    this.type = CategoryType.expense,
  });

  Category copyWith({
    String? name,
    String? icon,
    String? color,
    CategoryType? type,
  }) => Category(
    id: id,
    name: name ?? this.name,
    icon: icon ?? this.icon,
    color: color ?? this.color,
    isDefault: isDefault,
    userId: userId,
    type: type ?? this.type,
  );
}

const Map<String, IconData> kCategoryIcons = {
  'restaurant': Icons.restaurant,
  'directions_bus': Icons.directions_bus,
  'school': Icons.school,
  'sports_esports': Icons.sports_esports,
  'coffee': Icons.coffee,
  'favorite': Icons.favorite,
  'checkroom': Icons.checkroom,
  'account_balance_wallet': Icons.account_balance_wallet,
  'share': Icons.share,
  'shield': Icons.shield,
  'lightbulb': Icons.lightbulb,
  'shopping_bag': Icons.shopping_bag,
};

const List<String> kCategoryColors = [
  '#003F87',
  '#C8102E',
  '#0F8B3E',
  '#B8860B',
  '#5B3FB8',
  '#0D6E5A',
  '#BE185D',
  '#0EA5E9',
];
