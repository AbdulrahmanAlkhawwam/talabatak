import 'package:flutter/material.dart';

/// An icon for a shop type. Types come from the server without pictures,
/// so the icon is picked from words in the name, with a store as fallback.
IconData shopTypeIcon(String name) {
  final n = name.toLowerCase();
  const icons = {
    'fast': Icons.lunch_dining_rounded,
    'burger': Icons.lunch_dining_rounded,
    'sweet': Icons.cake_rounded,
    'dessert': Icons.cake_rounded,
    'sushi': Icons.set_meal_rounded,
    'pizza': Icons.local_pizza_rounded,
    'grill': Icons.outdoor_grill_rounded,
    'drink': Icons.local_cafe_rounded,
    'coffee': Icons.local_cafe_rounded,
    'juice': Icons.local_drink_rounded,
    'grocer': Icons.local_grocery_store_rounded,
  };
  for (final entry in icons.entries) {
    if (n.contains(entry.key)) return entry.value;
  }
  return Icons.storefront_rounded;
}
