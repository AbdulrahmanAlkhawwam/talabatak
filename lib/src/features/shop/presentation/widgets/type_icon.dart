import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// An icon for a shop type. Types come from the server without pictures,
/// so the icon is picked from words in the name, with a store as fallback.
IconData shopTypeIcon(String name) {
  final n = name.toLowerCase();
  const icons = {
    'fast': LucideIcons.hamburger,
    'burger': LucideIcons.hamburger,
    'sweet': LucideIcons.cake,
    'dessert': LucideIcons.cake,
    'sushi': LucideIcons.fish,
    'pizza': LucideIcons.pizza,
    'grill': LucideIcons.flame,
    'drink': LucideIcons.coffee,
    'coffee': LucideIcons.coffee,
    'juice': LucideIcons.cupSoda,
    'grocer': LucideIcons.shoppingBasket,
  };
  for (final entry in icons.entries) {
    if (n.contains(entry.key)) return entry.value;
  }
  return LucideIcons.store;
}
