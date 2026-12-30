import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/sheet_glyph.dart';
import '../domain/character_inventory_item.dart';
import '../domain/custom_item_enrichment.dart';
import '../domain/weapon_attack_calculator.dart';

/// Glyphe d'une arme (ticket Project #7 #416) : arbalète pour une arme à
/// distance ([WeaponAttackStats.isRanged]), marteau sinon, y compris sans
/// données de combat ([stats] nul).
SheetGlyph weaponGlyphOf(WeaponAttackStats? stats) =>
    (stats?.isRanged ?? false) ? SheetGlyph.crossbow : SheetGlyph.hammer;

/// Type d'un objet dans une ligne du Sac : couleur et dessin de sa tuile, clé
/// de son libellé (`characterInventoryRowCategory`), ticket Project #7 #416.
///
/// Table propre à la Fiche V3 (`V3Sac.dc.html`), à côté de
/// `InventoryCategoryRules` que le butin de groupe, le catalogue et
/// l'équipement porté gardent. La base ne distingue ni munitions, ni anneau,
/// ni bottes : leurs icônes et libellés de la planche ne sont pas reproduits,
/// et surtout pas devinés d'après le nom.
enum InventoryRowKind {
  /// Glyphe selon [weaponGlyphOf].
  weapon('arme', AppColors.accentBrick),
  armor('armure', AppColors.accentBlue, glyph: SheetGlyph.tunic),

  /// Même libellé que l'armure (`V3Sac.dc.html:80`).
  shield('armure', AppColors.accentBlue, glyph: SheetGlyph.shield),
  consumable('consommable', AppColors.accentTeal, glyph: SheetGlyph.potion),
  treasure('tresor', AppColors.accentRose, icon: Icons.diamond),
  tool('outil', AppColors.accentTeal, glyph: SheetGlyph.tool),
  general('equipement_general', AppColors.woodMedium, glyph: SheetGlyph.bag),
  magic('objet_magique', AppColors.accentViolet, icon: Icons.auto_awesome),
  mount('monture_vehicule', AppColors.woodLight, icon: Icons.pets),

  /// Objet personnalisé « Objet magique ou autre ».
  customOther('personnalise', AppColors.accentViolet, icon: Icons.auto_awesome),

  /// Objet personnalisé sans type reconnu (`FicheInventaire.dc.html:119`).
  customUnknown('personnalise', AppColors.placeholder, icon: Icons.add),

  /// Objet du catalogue de catégorie inconnue.
  unknown('inconnu', AppColors.textMuted, icon: Icons.inventory_2_outlined);

  const InventoryRowKind(this.labelKey, this.color, {this.glyph, this.icon});

  factory InventoryRowKind.of(CharacterInventoryItem item) {
    if (item.isWeapon) return weapon;
    final category = item.customCategoryKey ?? item.category;
    if (category == 'armure') return armor;
    if (category == 'bouclier') return shield;
    if (item.isTreasure) return treasure;
    if (item.consumable) return consumable;
    if (item.isCustom) {
      return item.customKind == CustomItemKinds.other
          ? customOther
          : customUnknown;
    }
    return switch (category) {
      'outil' => tool,
      'equipement_general' => general,
      'objet_magique' => magic,
      'monture_vehicule' => mount,
      _ => unknown,
    };
  }

  final String labelKey;
  final Color color;
  final SheetGlyph? glyph;
  final IconData? icon;
}
