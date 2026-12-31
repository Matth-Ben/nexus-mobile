import 'package:flutter/material.dart';

import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../l10n/app_localizations.dart';
import 'character_name_tag_row.dart';

/// Carte "MAÎTRISES" du volet Compétences (`V3Apt.dc.html:170-187`, ticket
/// Project #7 #417) : une ligne armures, une ligne armes, une ligne outils.
///
/// Armures et armes : jetons fusionnés et dédupliqués sur toutes les classes du
/// personnage (multiclassage inclus, RAW 5e : une maîtrise n'est jamais retirée
/// une fois acquise) — voir
/// `data/character_detail_row_mapper.dart::mergeArmorProficiencyNames` et
/// `::mergeWeaponProficiencyNames`. Outils : le nom seul, sans bonus associé
/// (il dépend du test demandé par le MJ, voir
/// `docs/cahier-des-charges/04-fonctionnalites-app-mobile.md`, section "Onglet
/// Compétences").
///
/// Une ligne sans donnée n'est pas affichée. Si les trois listes sont vides,
/// l'appelant ne monte pas la carte (voir `character_skills_tab_body.dart`).
class CharacterProficienciesCard extends StatelessWidget {
  const CharacterProficienciesCard({
    required this.armorNames,
    required this.weaponNames,
    required this.toolNames,
    required this.onTapArmor,
    required this.onTapWeapon,
    super.key,
  });

  final List<String> armorNames;
  final List<String> weaponNames;
  final List<String> toolNames;

  /// Tap sur une puce d'armure ou d'arme, avec le jeton tel que reçu (sans la
  /// majuscule d'affichage) : ouvre son panneau "Infos"
  /// (`showProficiencyDetailPanel`). Câblé par l'appelant : cette carte n'a rien
  /// à connaître de Riverpod ni du panneau. Les outils n'en ont pas.
  final ValueChanged<String> onTapArmor;
  final ValueChanged<String> onTapWeapon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final rows = [
      (
        SheetGlyph.tunic,
        l10n.characterProficienciesCardArmorLabel,
        armorNames,
        onTapArmor,
      ),
      (
        SheetGlyph.sword,
        l10n.characterProficienciesCardWeaponsLabel,
        weaponNames,
        onTapWeapon,
      ),
      (
        SheetGlyph.tool,
        l10n.characterProficienciesCardToolsLabel,
        toolNames,
        null,
      ),
    ].where((row) => row.$3.isNotEmpty).toList();
    return SheetCard(
      title: l10n.characterProficienciesCardTitle,
      padding: SheetCardPadding.tight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (index, (glyph, label, names, onTap)) in rows.indexed)
            CharacterNameTagRow(
              glyph: glyph,
              label: label,
              names: names,
              onTapName: onTap,
              showDivider: index < rows.length - 1,
            ),
        ],
      ),
    );
  }
}
