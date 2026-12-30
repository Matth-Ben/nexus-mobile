import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../l10n/app_localizations.dart';
import 'character_name_tag_chip.dart';

/// Carte compacte "INVOCATIONS CONNUES" de l'onglet "Compétences" — même
/// gabarit visuel que `CharacterLanguagesCard`/`CharacterToolProficienciesCard`
/// (même chip `CharacterNameTagChip` partagé). Toujours vide pour un
/// personnage non Occultiste — voir `domain/character_detail.dart
/// ::knownInvocationNames`.
///
/// N'affiche rien tant que [names] est vide — appelant responsable de ne pas
/// monter cette carte dans ce cas (voir `character_skills_tab_body.dart`).
class CharacterInvocationsCard extends StatelessWidget {
  const CharacterInvocationsCard({required this.names, super.key});

  final List<String> names;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetCard(
      title: l10n.characterInvocationsCardTitle,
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
