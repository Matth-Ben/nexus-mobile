import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';

/// Chip "nom seul" utilisé par les cartes compactes de l'onglet
/// "Compétences" (`CharacterToolProficienciesCard`/`CharacterLanguagesCard`).
///
/// Reprend telle quelle la recette déjà établie par `_QuotaBadge`
/// (`character_creation/presentation/skills_and_tools_step_screen.dart` et
/// `spells_step_screen.dart`, dupliquée à l'identique entre ces deux
/// écrans) : fond `parchmentCardAlt`, bordure fine, texte `w700` (valeurs
/// Fiche V3 depuis le ticket Project #7 #416, voir [build]) — signalé en
/// revue direction-artistique après que les deux premières versions de ce
/// chip (dans `characters/presentation/`) aient réinventé un pattern
/// légèrement différent (pas de bordure, texte `w400`, padding vertical plus
/// fin).
///
/// Partagé entre les deux cartes de `characters/presentation/widgets/`
/// plutôt que dupliqué une 3e fois : contrairement à la convention
/// habituelle de ce dépôt (un mapping/pattern dupliqué par écran, voir
/// `RaceRowMapper`), les deux cartes vivent dans le même dossier de la même
/// fonctionnalité et partagent exactement le même rôle visuel — dupliquer
/// encore aurait fait diverger silencieusement les deux cartes à la
/// prochaine retouche. `_QuotaBadge` (feature `character_creation`) reste,
/// lui, dupliqué entre ses deux écrans : pas dans le périmètre de cette
/// tâche de le faire pointer ici (cross-feature, à arbitrer séparément si
/// ça se reproduit une 3e fois côté création).
class CharacterNameTagChip extends StatelessWidget {
  const CharacterNameTagChip({required this.name, this.onTap, super.key});

  final String name;

  /// Tap optionnel (`null` par défaut, comportement visuel inchangé) —
  /// utilisé par `CharacterWeaponProficienciesCard`/
  /// `CharacterArmorProficienciesCard` pour ouvrir le panneau "Infos" d'un
  /// token de maîtrise (`proficiency_detail_panel.dart`).
  /// `CharacterToolProficienciesCard`/`CharacterLanguagesCard` ne le
  /// fournissent jamais et restent donc non interactives, rendu
  /// byte-identique à avant l'ajout de ce paramètre.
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
