import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../l10n/app_localizations.dart';
import 'character_name_tag_chip.dart';

/// Carte compacte "MAÎTRISES D'OUTILS" de l'onglet "Compétences" : le nom
/// des outils dont le personnage est compétent, sans bonus associé (les
/// outils n'ont pas de bonus chiffré simple en 5e — dépend du test demandé
/// par le MJ) — voir `docs/cahier-des-charges/04-fonctionnalites-app-mobile.md`,
/// section "Onglet Compétences".
///
/// N'affiche rien tant que [names] est vide — appelant responsable de ne pas
/// monter cette carte dans ce cas (voir `character_skills_tab_body.dart`).
class CharacterToolProficienciesCard extends StatelessWidget {
  const CharacterToolProficienciesCard({required this.names, super.key});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetCard(
      title: l10n.characterToolProficienciesCardTitle,
      padding: SheetCardPadding.grid,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.chipGap,
            runSpacing: AppSpacing.chipGap,
            children: [
              for (final name in names) CharacterNameTagChip(name: name),
            ],
          ),
        ],
      ),
    );
  }
}
