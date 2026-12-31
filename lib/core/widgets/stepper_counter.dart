import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'sheet_glyph.dart';
import 'sheet_round_button.dart';

/// "Compteur +/-" du design système
/// (`docs/cahier-des-charges/10-design-system.md` section 4, "Compteur
/// +/-") : boutons carrés 28×28px (`parchment.card-alt`, bordure 1.5px
/// `wood.light`) de part et d'autre d'une valeur numérique centrale en
/// `font.body` 800.
///
/// "Utilisé pour l'allocation de caractéristiques et les ajustements
/// rapides de quantité" — composant partagé (`core/widgets/`) dès sa
/// première utilisation (étape 4/9 "Caractéristiques") plutôt que propre à
/// cet écran, pour être réutilisé tel quel dans l'inventaire.
///
/// [StepperCounter.compact] : capsule des fenêtres de la Fiche V3.
class StepperCounter extends StatelessWidget {
  const StepperCounter({
    required this.value,
    required this.onIncrement,
    required this.onDecrement,
    this.decrementLabel = 'Diminuer',
    this.incrementLabel = 'Augmenter',
    super.key,
  }) : _isCompact = false;

  /// Capsule de 124×44 (ticket Project #7 #417), version claire de
  /// `V3DeLibre.dc.html:339` : ronds de 34 aux deux bouts, dont chacun répond
  /// sur 44×44. En grande police, la valeur grandit dans la place qui reste.
  const StepperCounter.compact({
    required this.value,
    required this.onIncrement,
    required this.onDecrement,
    required this.decrementLabel,
    required this.incrementLabel,
    super.key,
  }) : _isCompact = true;

  final bool _isCompact;

  /// Valeur affichée au centre.
  final int value;

  /// `null` désactive le bouton "+".
  final VoidCallback? onIncrement;

  /// `null` désactive le bouton "-".
  final VoidCallback? onDecrement;

  /// Libellé d'accessibilité du bouton "-" (défaut inchangé : « Diminuer »),
  /// à préciser quand plusieurs compteurs coexistent à l'écran.
  final String decrementLabel;

  /// Libellé d'accessibilité du bouton "+" (défaut inchangé : « Augmenter »).
  final String incrementLabel;

  @override
  Widget build(BuildContext context) {
    if (_isCompact) return _buildCompact();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StepperButton(
          icon: Icons.remove,
          onPressed: onDecrement,
          semanticLabel: decrementLabel,
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: AppTypography.body(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        StepperButton(
          icon: Icons.add,
          onPressed: onIncrement,
          semanticLabel: incrementLabel,
        ),
      ],
    );
  }

  static const Size _capsuleSize = Size(124, 44);

  Widget _buildCompact() {
    Widget button(SheetGlyph glyph, String label, VoidCallback? onPressed) =>
        SheetRoundButton(
          glyph: glyph,
          diameter: 34,
          glyphSize: 13,
          boxSize: _capsuleSize.height,
          semanticLabel: label,
          onPressed: onPressed,
        );
    // La bordure est peinte sous les boutons : ils vont jusqu'aux bords.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(_capsuleSize.height / 2),
        border: Border.all(color: AppColors.woodLight, width: 1.5),
      ),
      child: SizedBox.fromSize(
        size: _capsuleSize,
        child: Row(
          children: [
            button(SheetGlyph.minus, decrementLabel, onDecrement),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text('$value', style: AppTypography.compactStepperValue),
              ),
            ),
            button(SheetGlyph.plus, incrementLabel, onIncrement),
          ],
        ),
      ),
    );
  }
}

class StepperButton extends StatelessWidget {
  const StepperButton({
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;

  /// Taille minimale de la zone de tap imposée par le design système
  /// (section 7, Accessibilité : "Zones de tap ≥ 44×44px sur tous les
  /// éléments interactifs"). Le rendu visuel du bouton reste un carré
  /// 28×28px conforme au design système ; seule la zone de hit-test de
  /// l'[InkWell] est agrandie, via un padding invisible tout autour du
  /// carré visuel.
  static const double _tapTargetSize = 44;
  static const double _visualSize = 28;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;

    return Opacity(
      opacity: isEnabled ? 1 : 0.4,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: onPressed,
          child: SizedBox(
            width: _tapTargetSize,
            height: _tapTargetSize,
            child: Center(
              child: Container(
                width: _visualSize,
                height: _visualSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.parchmentCardAlt,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                  border: Border.all(color: AppColors.woodLight, width: 1.5),
                ),
                child: Icon(
                  icon,
                  size: 16,
                  color: AppColors.textSecondary,
                  semanticLabel: semanticLabel,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
