import 'package:flutter/material.dart';

import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../l10n/app_localizations.dart';
import 'character_name_tag_row.dart';

/// Carte "LANGUES CONNUES" du volet Compétences (`V3Apt.dc.html:188-197`,
/// ticket Project #7 #417) : une seule ligne "Parlées", puces non cliquables.
///
/// L'appelant ne monte pas cette carte quand [names] est vide (voir
/// `character_skills_tab_body.dart`).
class CharacterLanguagesCard extends StatelessWidget {
  const CharacterLanguagesCard({required this.names, super.key});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetCard(
      title: l10n.characterLanguagesCardTitle,
      padding: SheetCardPadding.tight,
      child: CharacterNameTagRow(
        glyph: SheetGlyph.scroll,
        label: l10n.characterLanguagesCardSpokenLabel,
        names: names,
        showDivider: false,
      ),
    );
  }
}
