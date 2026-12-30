import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../l10n/app_localizations.dart';
import 'character_name_tag_chip.dart';

/// Carte compacte "LANGUES CONNUES" de l'onglet "Compétences" — même gabarit
/// visuel que `CharacterToolProficienciesCard` (même carte de card, même
/// chip `CharacterNameTagChip` partagé — voir sa documentation de classe
/// pour le rationale de ce partage, exception à la convention habituelle de
/// duplication systématique de ce dépôt).
///
/// N'affiche rien tant que [names] est vide — appelant responsable de ne pas
/// monter cette carte dans ce cas (voir `character_skills_tab_body.dart`).
class CharacterLanguagesCard extends StatelessWidget {
  const CharacterLanguagesCard({required this.names, super.key});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetCard(
      title: l10n.characterLanguagesCardTitle,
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
