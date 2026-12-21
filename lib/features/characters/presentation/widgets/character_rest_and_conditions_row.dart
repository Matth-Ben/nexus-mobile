import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/condition_type.dart';
import 'condition_chips.dart';
import 'history_button.dart';
import 'rest_button.dart';

/// Ligne unique "Repos" + "État" de l'onglet "Personnage" (ticket Project
/// #7, correctif visuel recettage #340) — remplace les deux anciens enfants
/// pleine largeur du `ListView` (`ConditionsScrollStrip` puis `_RestButton`,
/// chacun sur sa propre ligne) par une seule `Row`.
///
/// Comportement UNIFIÉ, IDENTIQUE quel que soit le nombre de conditions
/// actives (0, 1, 2+) — ticket Project #7 #358 (demande de Matthias du
/// 16/12/2026), qui annule les 3 branchements introduits aux tickets
/// #340/#350/#354 : la largeur de "Repos" changeait visuellement selon le
/// nombre de conditions (`Expanded` à 0/1 condition, 74dp fixe à 2+), et le
/// cas "exactement 1 condition" avait son propre style de chip/bouton "+"
/// ([ConditionSoloChip]/[ConditionsAddFixedButton], retirés par ce ticket,
/// plus aucun appelant) — deux incohérences que Matthias a signalées
/// explicitement, aucune maquette retravaillée ne les justifiant :
/// - "Repos" ([RestButton]) : TOUJOURS largeur fixe 74dp, suivi du
///   séparateur vertical 1dp [AppColors.dividerMuted].
/// - États actifs : TOUJOURS [ConditionsScrollStrip] (bande défilante de
///   [ConditionDotChip], chevron conditionnel — voir sa documentation de
///   classe) dans un `Flexible` (PAS `Expanded`, voir plus bas).
/// - Bouton "+" : TOUJOURS [ConditionsAddSquareButton] (bordure pointillée
///   violette), placé APRÈS la bande.
///
/// `Flexible` (PAS `Expanded`) sur [ConditionsScrollStrip] : c'est LE
/// changement qui résout la demande de Matthias ("le bouton + doit rester
/// collé aux états et pas rester à droite") — `Expanded` (équivalent CSS
/// `flex:1`) étire TOUJOURS son enfant à toute la largeur restante, ce qui
/// plaquait systématiquement le bouton "+" (placé juste après dans cette
/// `Row`) contre le bord droit de la carte, peu importe le nombre de
/// conditions. `Flexible` (par défaut `FlexFit.loose`, équivalent CSS
/// `flex:0 1 auto`) laisse la bande épouser sa largeur naturelle quand il y
/// a de la place : le bouton "+" se retrouve alors juste après le dernier
/// état visible, l'espace libre restant après lui (jamais avant) — la bande
/// ne se laisse comprimer, avec chevron de débordement, que si le total
/// (Repos + bande + bouton) dépasse la largeur disponible.
///
/// Cas 0 condition : décision de Matthias (16/12/2026) qui annule celle du
/// 12/12/2026 (largeur `Expanded` réservée à ce cas) — aucune maquette
/// actuelle ne le montre plus différemment du cas 2+. [ConditionsScrollStrip]
/// n'affiche plus rien (ni pastille ni texte "+ État") quand la liste est
/// vide : décision assumée par `dev-flutter` faute de maquette dédiée à ce
/// cas précis (voir sa documentation de classe), pour éviter le doublon
/// visuel avec [ConditionsAddSquareButton], seul porteur de l'affordance
/// d'ajout désormais.
///
/// Extrait en composant public (ticket Project #7 #361) : seul point de
/// vérité désormais pour l'onglet "Personnage" authentifié
/// (`character_detail_screen.dart`) ET la vue partagée/MJ en lecture seule
/// d'un AUTRE joueur (`shared_character_view_screen.dart`), qui composait
/// jusque-là encore l'ancien système de cartes séparées — plus de risque de
/// redivergence future entre les deux.
///
/// [onTapHistory] (ticket Project #7 #368, chantier "Fiche V3") : bouton
/// "Histoire" ([HistoryButton]) ajouté après [RestButton] — voir sa
/// documentation de classe pour le rationale complet. Non-nullable,
/// contrairement à [onTapRest]/[onTapConditions] : TOUJOURS actif, y compris
/// en vue partagée/MJ.
///
/// [onTapConditions] pilote À LA FOIS [ConditionsScrollStrip.onTap] ET la
/// présence/absence de [ConditionsAddSquareButton] — un seul paramètre, pas
/// deux drapeaux indépendants qui pourraient diverger. `null` (vue
/// partagée/MJ, aucune écriture possible sur les conditions d'un autre
/// personnage) : [ConditionsScrollStrip] reste affichée mais sans chevron ni
/// zone de tap (défilement au doigt natif conservé, voir sa documentation de
/// classe), et [ConditionsAddSquareButton] est ABSENT — pas un no-op : son
/// `onPressed` est non-nullable et il n'a aucun état visuel désactivé,
/// contrairement à [RestButton] (`onPressed: null` grise déjà visuellement
/// le bouton, voir sa documentation de classe) — un no-op laisserait un
/// bouton "+" actif à l'œil qui ne fait rien. Le `SizedBox` de séparation
/// avant ce bouton est retiré avec lui, pour éviter un espace vide
/// incohérent en bout de ligne.
class CharacterRestAndConditionsRow extends StatelessWidget {
  const CharacterRestAndConditionsRow({
    required this.conditions,
    required this.onTapConditions,
    required this.onTapRest,
    required this.onTapHistory,
    super.key,
  });

  final List<ConditionType> conditions;

  /// Voir la documentation de classe — `null` en vue partagée/MJ en lecture
  /// seule.
  final VoidCallback? onTapConditions;

  /// `null` grise visuellement [RestButton] (voir sa documentation de
  /// classe) sans le retirer — un repos reste un geste de consultation de la
  /// fiche (ouvre une feuille), jamais une écriture en lui-même tant qu'il
  /// n'est pas confirmé, mais ce bouton est désactivé pendant qu'un autre
  /// repos est déjà en cours d'application ([hpActionsDisabled] côté
  /// `character_detail_screen.dart`) ou en vue partagée/MJ (aucune feuille
  /// de repos à ouvrir pour la fiche d'un autre joueur).
  final VoidCallback? onTapRest;

  /// Voir la documentation de classe — jamais `null`.
  final VoidCallback onTapHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final restButton = RestButton(
      label: l10n.characterVitalsCardRestButton,
      onPressed: onTapRest,
    );
    final historyButton = HistoryButton(
      label: l10n.characterDetailHistoryButtonLabel,
      onPressed: onTapHistory,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(width: 74, child: restButton),
        const SizedBox(width: AppSpacing.xs),
        SizedBox(width: 74, child: historyButton),
        const SizedBox(width: AppSpacing.xs),
        Container(
          width: 1,
          height: 22,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          color: AppColors.dividerMuted,
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: ConditionsScrollStrip(
            conditions: conditions,
            onTap: onTapConditions,
          ),
        ),
        if (onTapConditions != null) ...[
          const SizedBox(width: AppSpacing.xs),
          ConditionsAddSquareButton(onPressed: onTapConditions!),
        ],
      ],
    );
  }
}
