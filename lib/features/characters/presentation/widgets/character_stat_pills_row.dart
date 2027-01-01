import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/stat_tile.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/signed_modifier_formatter.dart';
import '../../domain/speed_converter.dart';

/// Rangée "VIT. / CA / INIT. / INSP." en tête de l'onglet
/// "Personnage", juste sous la carte d'identité — voir
/// `docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md` section "Onglet
/// Personnage" et la maquette "Fiche — Personnage"
/// (`09-maquettes-captures.md`). Composant "Tuile de statistique" du design
/// système (section 4), 4 tuiles de largeur égale plutôt que défilables
/// (contrairement à `CharacterInventoryStatBoxesRow`, qui peut compter
/// jusqu'à 6 entrées) : toujours exactement 4 ici. Libellés abrégés
/// (demande utilisateur du 2026-09-24) pour tenir à 4 par rangée.
///
/// Réutilisée telle quelle par `SharedCharacterViewScreen` (vue en lecture
/// seule) avec [onTapInspiration]/[onTapArmorClass] à `null` — voir leur
/// documentation respective.
///
/// Libellés en mots complets ("VITESSE"/"CA"/"INITIATIVE"/"INSPIRATION",
/// ticket Project #7 #350, point 4 : valeur pixel-exacte du fichier source
/// de la maquette, `FicheV2.dc.html.html:41/45/49/53`) — contre les
/// abréviations ("VIT."/"INIT."/"INSP.") introduites par erreur au ticket
/// #340 (demande utilisateur du 2026-09-24, elle-même fondée sur une
/// lecture erronée de la maquette, jamais son fichier source) et jamais
/// corrigées depuis. Voir [StatTile] (tuile partagée de la Fiche V3 depuis
/// le ticket Project #7 #416 : hauteur fixe 44, écart 8) pour le filet de
/// sécurité `FittedBox` qui absorbe le risque de débordement à grande
/// échelle de police que ce changement (mots plus longs) ne peut
/// qu'aggraver.
class CharacterStatPillsRow extends StatelessWidget {
  const CharacterStatPillsRow({
    required this.speed,
    required this.armorClass,
    required this.armorClassBonus,
    required this.initiative,
    required this.inspiration,
    this.onTapInspiration,
    this.onTapInitiative,
    this.onTapArmorClass,
    super.key,
  });

  /// Vitesse de déplacement en PIEDS (`CharacterDetail.speed`, convertie en
  /// mètres à l'affichage par `SpeedConverter`), `null` si
  /// la race n'a pas pu être résolue — affiche un tiret plutôt qu'une
  /// fausse valeur.
  final int? speed;

  /// `CharacterDetail.armorClass`, déjà calculé par l'appelant (valeur RAW,
  /// sans [armorClassBonus]).
  final int armorClass;

  /// `CharacterDetail.armorClassBonus` — ajustement manuel persistant, voir
  /// sa documentation de classe. Additionné à [armorClass] pour la valeur
  /// affichée sur la tuile ; son signe est en plus affiché à part (suffixe
  /// `+N`/`−N`), uniquement si non nul — voir [StatTile.valueSuffix].
  final int armorClassBonus;

  /// Bonus d'initiative (modificateur de Dextérité, D&D 5e), déjà calculé
  /// par l'appelant.
  final int initiative;

  /// Lance un jet d'initiative au tap — `null` désactive le tap.
  final VoidCallback? onTapInitiative;

  /// `CharacterDetail.inspiration`.
  final bool inspiration;

  /// Bascule le jeton d'Inspiration au tap sur cette tuile — `null` désactive
  /// le tap (vue en lecture seule) sans changer son rendu.
  final VoidCallback? onTapInspiration;

  /// Ouvre la feuille d'ajustement de CA (`armor_class_bonus_sheet.dart`) au
  /// tap sur la tuile "CA" — `null` désactive le tap (vue en lecture seule,
  /// `SharedCharacterViewScreen`) sans changer son rendu, même convention
  /// que [onTapInspiration]/[onTapInitiative].
  final VoidCallback? onTapArmorClass;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: StatTile(
            label: l10n.characterStatPillsSpeedLabel,
            value: speed != null
                ? l10n.characterStatPillsSpeedValue(
                    SpeedConverter.feetToMetres(speed!),
                  )
                : '—',
          ),
        ),
        const SizedBox(width: AppSpacing.statTileGap),
        Expanded(
          child: StatTile(
            label: l10n.characterStatPillsArmorClassLabel,
            value: '${armorClass + armorClassBonus}',
            valueSuffix: armorClassBonus != 0
                ? SignedModifierFormatter.format(armorClassBonus)
                : null,
            onTap: onTapArmorClass,
          ),
        ),
        const SizedBox(width: AppSpacing.statTileGap),
        Expanded(
          child: StatTile(
            label: l10n.characterStatPillsInitiativeLabel,
            value: SignedModifierFormatter.format(initiative),
            onTap: onTapInitiative,
          ),
        ),
        const SizedBox(width: AppSpacing.statTileGap),
        Expanded(
          child: StatTile(
            label: l10n.characterStatPillsInspirationLabel,
            value: inspiration ? '✓' : '—',
            valueGlyph: inspiration ? SheetGlyph.check : null,
            // Or sur crème (~2,4:1) : dérogation AA assumée, décision A de
            // Matthias du 29/12/2026 (dette D405), voir [StatTileVariant].
            variant: inspiration
                ? StatTileVariant.emphasized
                : StatTileVariant.standard,
            onTap: onTapInspiration,
          ),
        ),
      ],
    );
  }
}
