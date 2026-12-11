import 'package:flutter/widgets.dart';

/// Remplace `FractionallySizedBox(heightFactor: ...)` pour le patron de
/// bottom sheet « gabarit B » du design système (`SheetHeaderBar` + contenu
/// défilant + pied de boutons, voir `10-design-system.md`) dès que ce
/// contenu comporte un champ de texte — corrige le bug clavier global
/// (ticket GitHub Project #7, signalé par Matthias le 11/12/2026) où le
/// clavier recouvrait le bas de la sheet sans la redimensionner.
///
/// `FractionallySizedBox(heightFactor: f)` seul calcule sa hauteur contre
/// celle de l'écran **entier**, fixée une fois pour toutes à l'ouverture de
/// la sheet : `ModalBottomSheetRoute` positionne toujours son contenu au ras
/// du bord physique bas de l'écran, quel que soit l'état du clavier (voir
/// `_RenderBottomSheetLayoutWithSizeListener._getPositionForChild` du SDK
/// Flutter — ni cette route ni `FractionallySizedBox` ne consultent
/// `MediaQuery.viewInsetsOf`). Une fois un champ focalisé, le clavier
/// chevauche donc systématiquement le bas de cette hauteur fixe — là où se
/// trouve justement le champ de texte dans ce gabarit (minLines/Expanded en
/// fin de colonne, ou pied de formulaire).
///
/// [KeyboardSafeSheetHeight] garde exactement la même hauteur que
/// `FractionallySizedBox(heightFactor: heightFactor)` tant que le clavier
/// est fermé (`viewInsets.bottom` nul) — remplacement direct des usages
/// existants, sans changement visuel clavier fermé. Clavier ouvert, il
/// ajoute `viewInsets.bottom` en padding bas invisible (qui absorbe la
/// différence entre le bas de cette hauteur et le haut réel du clavier) et
/// réduit au besoin la hauteur utile restante si l'espace au-dessus du
/// clavier ne suffit plus à loger [child] en entier — jamais au point de
/// passer sous une hauteur nulle.
class KeyboardSafeSheetHeight extends StatelessWidget {
  const KeyboardSafeSheetHeight({
    required this.heightFactor,
    required this.child,
    super.key,
  });

  /// Fraction de la hauteur de l'écran occupée par [child] quand le clavier
  /// est fermé — même sens que `FractionallySizedBox.heightFactor`, qu'il
  /// remplace ici.
  final double heightFactor;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final wantedHeight = screenHeight * heightFactor;
    // Ce qui reste visible au-dessus du clavier : la vraie limite haute de
    // [child], jamais dépassée même si [wantedHeight] (le calcul clavier
    // fermé) est plus grand.
    final usableHeight = (screenHeight - keyboardInset).clamp(
      0.0,
      screenHeight,
    );
    final contentHeight = wantedHeight < usableHeight
        ? wantedHeight
        : usableHeight;
    return SizedBox(
      height: contentHeight + keyboardInset,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboardInset),
        child: child,
      ),
    );
  }
}
