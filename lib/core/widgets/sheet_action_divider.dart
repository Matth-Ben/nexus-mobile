import 'package:flutter/material.dart';

/// Séparateur 1px `#E0D2AB` entre deux lignes d'une carte ou d'une fiche. Dans
/// une fenêtre basse, voir plutôt `SheetMenu`.
class SheetActionDivider extends StatelessWidget {
  const SheetActionDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Divider(height: 1, thickness: 1, color: Color(0xFFE0D2AB));
  }
}
