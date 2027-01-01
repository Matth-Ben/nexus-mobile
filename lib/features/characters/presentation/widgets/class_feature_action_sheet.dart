import 'package:flutter/material.dart';

import '../../../../core/widgets/sheet_menu_row.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_class_feature.dart';
import '../../domain/class_feature_usage_formatter.dart';
import 'class_feature_info_panel.dart';

/// Callback d'exécution de l'action "Utiliser" une aptitude de classe à
/// usage limité — délègue toute la logique d'écriture (optimiste + réseau +
/// message) à l'appelant, voir
/// `character_detail_screen.dart::_useClassFeature`.
typedef UseClassFeatureCallback = void Function(CharacterClassFeature feature);

/// Ouvre la sheet "Actions d'aptitude" (tap sur une ligne d'aptitude à usage
/// limité de la carte "APTITUDES DE CLASSE",
/// `character_class_features_card.dart::_FeatureRow`) — [SheetWindow] et
/// [SheetMenu], comme `showPortraitUploadSheet` : deux actions, "Infos" (ouvre
/// [showClassFeatureInfoPanel]) et "Utiliser" (appelle directement
/// [onUseFeature], pas de sheet de choix intermédiaire — un seul coût
/// possible, contrairement au lancer de sort). Contrairement à l'onglet
/// "Sorts" (`spell_action_sheet.dart`, dont la sheet intermédiaire a été
/// retirée au profit d'un accès direct au panneau "Infos"), cette
/// intermédiaire est conservée ici : pas de retour utilisateur demandant le
/// même raccourci pour les aptitudes de classe.
Future<void> showClassFeatureActionSheet(
  BuildContext context, {
  required CharacterClassFeature feature,
  required UseClassFeatureCallback onUseFeature,
}) async {
  final action = await showSheetWindow<_FeatureSheetAction>(
    context,
    builder: (sheetContext) => _FeatureActionSheetContent(feature: feature),
  );
  if (action == null || !context.mounted) return;

  switch (action) {
    case _FeatureSheetAction.info:
      await showClassFeatureInfoPanel(
        context,
        feature: feature,
        onUseFeature: onUseFeature,
      );
    case _FeatureSheetAction.use:
      onUseFeature(feature);
  }
}

enum _FeatureSheetAction { info, use }

class _FeatureActionSheetContent extends StatelessWidget {
  const _FeatureActionSheetContent({required this.feature});

  final CharacterClassFeature feature;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    // Aptitude jamais encore utilisée (`character_feature_uses` sans ligne
    // pour elle) : aucune utilisation encore consommée, même repli que
    // `ClassFeatureUsageFormatter.format`.
    final remaining = feature.usesRemaining ?? feature.usesMax!;
    final exhausted = remaining <= 0;

    return SheetWindow(
      title: feature.name,
      subtitle: ClassFeatureUsageFormatter.format(feature),
      content: SheetMenu(
        children: [
          SheetMenuRow(
            icon: Icons.info_outline,
            label: l10n.classFeatureActionSheetInfoLabel,
            onTap: () => Navigator.of(context).pop(_FeatureSheetAction.info),
          ),
          SheetMenuRow(
            icon: Icons.bolt_outlined,
            label: l10n.classFeatureActionSheetUseLabel,
            enabled: !exhausted,
            trailingText: exhausted
                ? l10n.classFeatureActionSheetExhaustedLabel
                : null,
            onTap: () => Navigator.of(context).pop(_FeatureSheetAction.use),
          ),
        ],
      ),
    );
  }
}
