import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../core/widgets/selectable_option_tile.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../l10n/app_localizations.dart';

/// Libellé localisé d'une clé de caractéristique d'incantation raciale
/// ('int'/'wis'/'cha', voir `RacialSpellcastingAbility.choosableKeys`) —
/// partagé avec l'écran « Lignée » de la création.
String racialSpellcastingAbilityLabel(AppLocalizations l10n, String key) =>
    switch (key) {
      'int' => l10n.racialSpellcastingAbilityInt,
      'wis' => l10n.racialSpellcastingAbilityWis,
      'cha' => l10n.racialSpellcastingAbilityCha,
      _ => key,
    };

/// Sheet de choix de la caractéristique d'incantation des sorts innés
/// raciaux (ticket Nexus #384) — même gabarit que la sheet de choix
/// d'emplacement (`spell_action_sheet.dart`) : titre, sous-titre, une
/// [SelectableOptionTile] par option, Annuler/Valider. Renvoie la clé
/// choisie, `null` si annulée.
Future<String?> showRacialSpellcastingAbilitySheet(
  BuildContext context, {
  required List<String> options,
}) => showSheetWindow<String>(
  context,
  builder: (sheetContext) => _RacialSpellcastingAbilitySheet(options: options),
);

class _RacialSpellcastingAbilitySheet extends StatefulWidget {
  const _RacialSpellcastingAbilitySheet({required this.options});

  final List<String> options;

  @override
  State<_RacialSpellcastingAbilitySheet> createState() =>
      _RacialSpellcastingAbilitySheetState();
}

class _RacialSpellcastingAbilitySheetState
    extends State<_RacialSpellcastingAbilitySheet> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetWindow(
      title: l10n.racialSpellcastingAbilitySheetTitle,
      subtitle: l10n.racialSpellcastingAbilitySheetSubtitle,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xs,
        children: [
          for (final key in widget.options)
            SelectableOptionTile(
              key: ValueKey('racialAbilityOption-$key'),
              title: racialSpellcastingAbilityLabel(l10n, key),
              selected: _selected == key,
              onTap: () => setState(() => _selected = key),
            ),
        ],
      ),
      footer: SheetFooter(
        left: SheetButton(
          label: l10n.racialSpellcastingAbilityCancelButton,
          role: SheetButtonRole.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        right: SheetButton(
          label: l10n.racialSpellcastingAbilityConfirmButton,
          role: SheetButtonRole.primary,
          onPressed: _selected == null
              ? null
              : () => Navigator.of(context).pop(_selected),
        ),
      ),
    );
  }
}

/// Bandeau de l'onglet « Sorts » d'un personnage qui doit encore choisir
/// la caractéristique d'incantation de ses sorts innés raciaux
/// (`CharacterDetail.needsRacialSpellcastingAbilityChoice`) : [InfoBanner]
/// existant suivi d'un bouton secondaire « Choisir ».
class RacialSpellcastingAbilityBanner extends StatelessWidget {
  const RacialSpellcastingAbilityBanner({
    required this.onChoose,
    this.enabled = true,
    super.key,
  });

  final VoidCallback onChoose;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InfoBanner(
          icon: Icons.auto_awesome,
          message: l10n.racialSpellcastingAbilityBannerMessage,
        ),
        const SizedBox(height: AppSpacing.xs),
        SecondaryButton(
          key: const ValueKey('racialAbilityChooseButton'),
          label: l10n.racialSpellcastingAbilityChooseButton,
          surface: SecondaryButtonSurface.parchment,
          onPressed: enabled ? onChoose : null,
        ),
      ],
    );
  }
}
