import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../l10n/app_localizations.dart';
import 'character_name_tag_chip.dart';

/// Carte compacte "MAÎTRISES D'ARMES" de l'onglet "Compétences" : les tokens
/// de maîtrise d'armes fusionnés/dédupliqués sur toutes les classes du
/// personnage (multiclassage inclus, RAW 5e : une maîtrise n'est jamais
/// retirée une fois acquise) — voir
/// `data/character_detail_row_mapper.dart::mergeWeaponProficiencyNames` pour
/// l'algorithme de fusion.
///
/// Même patron visuel que `CharacterToolProficienciesCard`/
/// `CharacterLanguagesCard` — dupliqué plutôt que factorisé en un widget
/// générique, choix d'architecture délibérément laissé hors de ce chantier
/// (limiter le risque de régression sur les cartes existantes).
///
/// N'affiche rien tant que [names] est vide — appelant responsable de ne pas
/// monter cette carte dans ce cas (voir `character_skills_tab_body.dart`).
class CharacterWeaponProficienciesCard extends StatelessWidget {
  const CharacterWeaponProficienciesCard({
    required this.names,
    required this.onTapToken,
    super.key,
  });

  final List<String> names;

  /// Tap sur une chip — ouvre le panneau "Infos" du token (voir
  /// `showProficiencyDetailPanel`, `ProficiencyTokenKind.weapon`). Câblé par
  /// l'appelant (`character_skills_tab_body.dart`) plutôt qu'importé
  /// directement ici : ce widget n'a besoin de rien connaître de Riverpod ni
  /// du panneau, même rationale que `onUseFeature` de
  /// `CharacterClassFeaturesCard`.
  final void Function(String token) onTapToken;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetCard(
      title: l10n.characterWeaponProficienciesCardTitle,
      padding: SheetCardPadding.grid,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.chipGap,
            runSpacing: AppSpacing.chipGap,
            children: [
              for (final name in names)
                CharacterNameTagChip(name: name, onTap: () => onTapToken(name)),
            ],
          ),
        ],
      ),
    );
  }
}
