import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';

/// Chip "nom seul" des cartes de l'onglet Aptitudes : maîtrises et langues
/// (`CharacterNameTagRow`), invocations, arme de pacte. Affiche [name] tel
/// quel.
///
/// `_QuotaBadge` (`character_creation`, dupliqué entre
/// `skills_and_tools_step_screen.dart` et `spells_step_screen.dart`) a le même
/// rôle dans l'assistant de création et reste à part.
class CharacterNameTagChip extends StatelessWidget {
  const CharacterNameTagChip({required this.name, this.onTap, super.key});

  final String name;

  /// `null` : puce non interactive (outil, langue). Sinon ouvre le détail du
  /// nom, ex. le panneau "Infos" d'une maîtrise d'arme ou d'armure
  /// (`proficiency_detail_panel.dart`).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // Puce de la Fiche V3 (`V3AptSuite.dc.html:181`, ticket Project #7
    // #416) : 10,5/700 [AppColors.textPrimary], fond
    // [AppColors.parchmentCardAlt], bordure 1 [AppColors.dividerMuted], rayon
    // [AppRadius.md] (5), padding 8×3 ; environ 20 dp de haut.
    final chip = Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.parchmentCardAlt,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.dividerMuted, width: 1),
      ),
      child: Text(name, style: AppTypography.nameTag),
    );

    final handler = onTap;
    if (handler == null) return chip;

    // Zone de tap de 44×44 sans agrandir le dessin (T13, Q2) :
    // [TapTargetExtender] garde la taille de layout de la puce (le `Wrap`
    // reste serré, 5 dp entre puces) et n'étend que le test de toucher ; la
    // carte hôte (`SheetCard`, [TapTargetHost]) accepte la zone gonflée même
    // hors des limites du `Wrap`. Remplace l'ancien `ConstrainedBox(minWidth:
    // 44, minHeight: 44)`, qui agrandissait la puce dans la mise en page.
    //
    // `excludeSemantics: true` + `onTap` porté directement par ce
    // `Semantics` (même patron que `DiceTypeBadge`) : un seul nœud, un seul
    // libellé explicite.
    final l10n = AppLocalizations.of(context)!;
    return TapTargetExtender(
      child: Semantics(
        button: true,
        label: l10n.characterNameTagChipSemanticLabel(name),
        onTap: handler,
        container: true,
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: handler,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: chip,
          ),
        ),
      ),
    );
  }
}
