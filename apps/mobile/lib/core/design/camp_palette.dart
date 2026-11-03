import 'package:flutter/material.dart';

class CampColorOption {
  const CampColorOption({
    required this.id,
    required this.name,
    required this.color,
  });

  final String id;
  final String name;
  final Color color;
}

abstract final class CampPalette {
  static const options = <CampColorOption>[
    CampColorOption(id: 'lagoon', name: 'Lagon', color: Color(0xFF35C8FF)),
    CampColorOption(
      id: 'electric_blue',
      name: 'Bleu électrique',
      color: Color(0xFF4D8DFF),
    ),
    CampColorOption(id: 'jade', name: 'Jade', color: Color(0xFF54D6A4)),
    CampColorOption(id: 'violet', name: 'Violet', color: Color(0xFFC084FC)),
    CampColorOption(id: 'rose', name: 'Rose', color: Color(0xFFFF74B8)),
    CampColorOption(id: 'coral', name: 'Corail', color: Color(0xFFFF7474)),
    CampColorOption(
      id: 'turquoise',
      name: 'Turquoise',
      color: Color(0xFF35D6C1),
    ),
    CampColorOption(id: 'citron', name: 'Citron', color: Color(0xFFC3E86D)),
  ];

  static CampColorOption? optionFor(String? id) {
    for (final option in options) {
      if (option.id == id) return option;
    }
    return null;
  }

  static Color colorFor(String? id, {required Color fallback}) =>
      optionFor(id)?.color ?? fallback;
}
