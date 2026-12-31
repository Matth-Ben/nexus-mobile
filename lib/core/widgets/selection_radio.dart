import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Bouton radio 20×20 du design système : bordure `wood.light` neutre à l'état
/// non sélectionné ; fond `gold-end`, bordure `wood.dark` et coche blanche
/// centrée à l'état sélectionné.
///
/// Dessin seul : l'état et le geste sont à la ligne qui le porte, comme pour
/// `SelectionCheckbox`.
class SelectionRadio extends StatelessWidget {
  const SelectionRadio({required this.selected, super.key});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? AppColors.goldEnd : Colors.transparent,
        border: Border.all(
          color: selected ? AppColors.woodDark : AppColors.woodLight,
          width: 2,
        ),
      ),
      child: selected
          ? const Icon(Icons.check, size: 14, color: Colors.white)
          : null,
    );
  }
}
