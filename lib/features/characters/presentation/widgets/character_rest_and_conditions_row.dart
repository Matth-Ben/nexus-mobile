import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/condition_type.dart';
import 'action_chip_button.dart';
import 'condition_chips.dart';
import 'history_button.dart';
import 'rest_button.dart';

/// Ligne « Repos », « Histoire », états et « + » de l'onglet « Perso »
/// (`V3Perso.dc.html:118-125`, tickets Project #7 #340, #358 et #420) :
/// éléments de 30 séparés de 6, un filet avant les états.
///
/// Le « + » reste collé au dernier état (demande de Matthias du 16/12/2026) :
/// les états gardent leur largeur naturelle, et défilent quand ils ne tiennent
/// pas ([ConditionsScrollStrip]). Si le premier n'a pas la place d'être entier,
/// états et « + » passent sur une deuxième ligne, sans le filet.
///
/// Vue partagée ([onTapConditions] nul) : pas de « + » ni de geste sur les
/// états ; sans état, rien ne suit « Histoire », pas même le filet.
///
/// Les zones de toucher de 44 débordent dans les écarts de la page : il faut un
/// `TapTargetHost` autour.
class CharacterRestAndConditionsRow extends StatelessWidget {
  const CharacterRestAndConditionsRow({
    required this.conditions,
    required this.onTapConditions,
    required this.onTapRest,
    required this.onTapHistory,
    super.key,
  });

  final List<ConditionType> conditions;

  /// Ouvre le choix des états, depuis la bande et depuis le « + ». `null` en
  /// vue partagée/MJ.
  final VoidCallback? onTapConditions;

  /// `null` : bouton atténué, pendant un repos ou en vue partagée/MJ.
  final VoidCallback? onTapRest;

  /// Toujours actif, y compris en vue partagée/MJ.
  final VoidCallback onTapHistory;

  /// Écart entre deux éléments, et entre les deux lignes.
  static const double _gap = 6;

  /// Filet de 1, avec 1 de marge de chaque côté.
  static const double _dividerWidth = 3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final restLabel = l10n.characterVitalsCardRestButton;
    final historyLabel = l10n.characterDetailHistoryButtonLabel;
    final actions = [
      RestButton(label: restLabel, onPressed: onTapRest),
      HistoryButton(label: historyLabel, onPressed: onTapHistory),
    ];

    final onTapConditions = this.onTapConditions;
    final editable = onTapConditions != null;
    final states = [
      if (conditions.isNotEmpty)
        Flexible(
          child: ConditionsScrollStrip(
            conditions: conditions,
            onTap: onTapConditions,
          ),
        ),
      if (editable) ConditionsAddSquareButton(onPressed: onTapConditions),
    ];
    // À la ligne si les deux boutons ne tiennent pas côte à côte.
    final actionsLine = Wrap(
      spacing: _gap,
      runSpacing: _gap,
      children: actions,
    );
    if (states.isEmpty) return actionsLine;

    final minWidth =
        ActionChipButton.widthOf(context, restLabel) +
        _gap +
        ActionChipButton.widthOf(context, historyLabel) +
        _gap +
        _dividerWidth +
        (conditions.isEmpty
            ? 0
            : _gap +
                  ConditionsScrollStrip.minWidthOf(
                    context,
                    conditions,
                    editable: editable,
                  )) +
        (editable ? _gap + ConditionsAddSquareButton.size.width : 0);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (minWidth <= constraints.maxWidth) {
          return Row(
            spacing: _gap,
            children: [
              ...actions,
              Container(
                width: 1,
                height: 22,
                margin: const EdgeInsets.symmetric(horizontal: 1),
                color: AppColors.dividerMuted,
              ),
              ...states,
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          spacing: _gap,
          children: [
            actionsLine,
            Row(spacing: _gap, children: states),
          ],
        );
      },
    );
  }
}
