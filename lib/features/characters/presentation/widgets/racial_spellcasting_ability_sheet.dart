import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../core/widgets/selectable_option_tile.dart';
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
}) => showModalBottomSheet<String>(
  context: context,
  backgroundColor: AppColors.parchmentCard,
  isScrollControlled: true,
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
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.racialSpellcastingAbilitySheetTitle,
              style: AppTypography.body(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.racialSpellcastingAbilitySheetSubtitle,
              style: AppTypography.body(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final key in widget.options) ...[
              SelectableOptionTile(
                key: ValueKey('racialAbilityOption-$key'),
                title: racialSpellcastingAbilityLabel(l10n, key),
                selected: _selected == key,
                onTap: () => setState(() => _selected = key),
              ),
              if (key != widget.options.last)
                const SizedBox(height: AppSpacing.xs),
            ],
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: l10n.racialSpellcastingAbilityCancelButton,
                    surface: SecondaryButtonSurface.parchment,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: PrimaryButton(
                    label: l10n.racialSpellcastingAbilityConfirmButton,
                    onPressed: _selected == null
                        ? null
                        : () => Navigator.of(context).pop(_selected),
                  ),
                ),
              ],
            ),
          ],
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
