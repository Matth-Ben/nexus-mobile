import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_badge.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/sheet_list_row.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/signed_modifier_formatter.dart';
import '../../domain/weapon_attack_calculator.dart';
import '../../domain/weapon_attack_profile.dart';
import '../../domain/weapon_attack_situation.dart';
import '../../domain/weapon_damage_badge_formatter.dart';
import '../../domain/weapon_slot.dart';
import '../../domain/weight_formatter.dart';
import '../item_glyphs.dart';
import 'item_info_panel.dart';
import 'weapon_attack_sheet.dart';

/// Bouclier équipé affiché par [CharacterEquippedWeaponsCard], résolu par
/// l'appelant : `armorClassBonus` est sa part de la CA affichée
/// (`CharacterDetail.armorClassBreakdown`), `null` si elle est inconnue (pas
/// de pastille).
typedef EquippedShield = ({
  CharacterInventoryItem item,
  int? armorClassBonus,
  bool notProficient,
});

/// Carte « ARMES ÉQUIPÉES » de l'onglet « Personnage »
/// (`V3Perso.dc.html:158-189`, ticket Project #7 #416).
///
/// L'appelant filtre en amont [weapons] (`item.isWeapon && item.equipped`) et
/// [shields] : la carte affiche la liste résolue, sans logique d'écriture.
///
/// Deux groupes, « SET PRINCIPAL » puis « SET SECONDAIRE » : l'ordre ne change
/// jamais, seul « EN MAIN » se déplace. Une arme sans
/// [CharacterInventoryItem.weaponSlot] est traitée comme principale, pour ne
/// jamais disparaître de la carte. Le bouclier est rangé à la fin du set
/// **actif** : il compte dans la CA quel que soit le set. Un set vide affiche
/// « Aucune arme dans ce set. » ; sans arme ni bouclier, l'état vide global
/// remplace les deux groupes.
///
/// Interactions, identiques en lecture seule (aucune n'écrit) :
/// - toucher la ligne d'une arme ouvre la feuille de jet d'attaque
///   ([showWeaponAttackSheet]), Filet compris ;
/// - toucher sa tuile ouvre le détail ([showItemInfoPanel], `readOnly: true`),
///   seul moyen depuis cet onglet (décision de Matthias du 30/12/2026) ;
/// - toucher un bouclier, ou une arme sans données de combat, ouvre le détail.
///
/// Propriétés et portée de lancer ne sont pas à l'écran : elles restent dans
/// le libellé lu et dans le détail.
class CharacterEquippedWeaponsCard extends StatelessWidget {
  const CharacterEquippedWeaponsCard({
    required this.weapons,
    required this.abilityScores,
    required this.proficiencyBonus,
    required this.weaponProficiencyNames,
    required this.activeSlot,
    this.shields = const [],
    this.onTapEquipment,
    this.onSetActiveSlot,
    this.infusedItemNames = const {},
    this.attackProfile = WeaponAttackProfile.none,
    this.attackSituation = WeaponAttackSituation.none,
    super.key,
  });

  final List<CharacterInventoryItem> weapons;

  /// Bouclier équipé (deux au plus, sur une fiche ancienne).
  final List<EquippedShield> shields;

  /// Bouclier équipé, armure non maîtrisée et états actifs (ticket Project #7
  /// #378, voir `WeaponAttackSituation.fromDetail`) — transmis tel quel à la
  /// feuille de jet d'attaque ouverte au tap sur une arme. Neutre par défaut.
  final WeaponAttackSituation attackSituation;

  /// Styles de combat, Arts martiaux, infusions (ticket Project #7 #378,
  /// voir `WeaponAttackProfile.fromDetail`) — transmis tel quel à
  /// [WeaponAttackCalculator.statsFor] pour chaque arme. Neutre par défaut.
  final WeaponAttackProfile attackProfile;

  /// `{inventory_id: nom de l'infusion}` des objets équipés qui portent une
  /// infusion active (Artificier, ticket Project #7 #375) : mini-badge
  /// « Infusion » au titre, nom dans la feuille de jet, le détail et le
  /// libellé lu. Vide par défaut.
  final Map<String, String> infusedItemNames;

  /// Voir `CharacterDetail.abilityScores` — utilisé par
  /// [WeaponAttackCalculator] pour dériver le modificateur de caractéristique
  /// de chaque arme.
  final Map<String, int> abilityScores;

  /// Bonus de maîtrise du personnage (`ProficiencyBonusRules.forTotalLevel`,
  /// calculé une seule fois par l'appelant) — appliqué au bonus d'attaque
  /// d'une arme maîtrisée.
  final int proficiencyBonus;

  /// Voir `CharacterDetail.weaponProficiencyNames`.
  final List<String> weaponProficiencyNames;

  /// Voir `CharacterDetail.activeWeaponSlot` (ticket Project #7 #369) : le set
  /// « en main », qui porte le badge « EN MAIN » et le bouclier. Affiché aussi
  /// en lecture seule (pure information).
  final WeaponSlot activeSlot;

  /// Lien « Équipement › » vers l'onglet « Équip. », pure navigation. `null`
  /// masque le lien.
  final VoidCallback? onTapEquipment;

  /// Lien « Prendre en main » du set inactif (ticket Project #7 #369), même
  /// callback que « Échanger » de l'onglet « Équip. », voir
  /// `CharacterRepository.setActiveWeaponSlot`. `null` masque le lien (vue
  /// partagée/MJ en lecture seule).
  final ValueChanged<WeaponSlot>? onSetActiveSlot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return SheetCard(
      title: l10n.characterEquippedWeaponsCardTitle,
      trailing: onTapEquipment == null
          ? null
          : SheetCardLink(
              label: l10n.characterEquippedWeaponsCardEquipmentLink,
              onTap: onTapEquipment,
            ),
      child: weapons.isEmpty && shields.isEmpty
          ? const _EmptyWeapons()
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final slot in WeaponSlot.values)
                  ..._setChildren(slot, l10n),
              ],
            ),
    );
  }

  /// Libellé du set [slot] puis ses lignes. Seule la toute dernière ligne de
  /// la carte (set secondaire) n'a pas de filet.
  List<Widget> _setChildren(WeaponSlot slot, AppLocalizations l10n) {
    final isActive = slot == activeSlot;
    final setWeapons = [
      for (final weapon in weapons)
        if ((weapon.weaponSlot ?? WeaponSlot.principal) == slot) weapon,
    ];
    final setShields = isActive ? shields : const <EquippedShield>[];
    final count = setWeapons.length + setShields.length;
    bool showDivider(int index) =>
        slot == WeaponSlot.principal || index < count - 1;
    final onSetActiveSlot = this.onSetActiveSlot;

    return [
      SheetCardGroupLabel(
        switch (slot) {
          WeaponSlot.principal =>
            l10n.characterEquippedWeaponsCardPrimarySetTitle,
          WeaponSlot.secondary =>
            l10n.characterEquippedWeaponsCardSecondarySetTitle,
        },
        first: slot == WeaponSlot.principal,
        trailing: isActive
            ? SheetBadge(
                l10n.characterEquippedWeaponsCardActiveSlotBadge,
                variant: SheetBadgeVariant.teal,
              )
            : onSetActiveSlot == null
            ? null
            : _TakeInHandLink(onTap: () => onSetActiveSlot(slot)),
      ),
      if (count == 0)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Text(
            l10n.characterEquippedWeaponsCardEmptySetMessage,
            style: AppTypography.rowSubtitle,
          ),
        ),
      for (final (index, weapon) in setWeapons.indexed)
        _WeaponRow(
          weapon,
          abilityScores: abilityScores,
          proficiencyBonus: proficiencyBonus,
          weaponProficiencyNames: weaponProficiencyNames,
          infusionName: infusedItemNames[weapon.id],
          attackProfile: attackProfile,
          attackSituation: attackSituation,
          showDivider: showDivider(index),
        ),
      for (final (index, shield) in setShields.indexed)
        _ShieldRow(
          shield,
          infusionName: infusedItemNames[shield.item.id],
          showDivider: showDivider(setWeapons.length + index),
        ),
    ];
  }
}

/// Lien « Prendre en main » du set inactif (`V3Perso.dc.html:180`) — voir
/// [CharacterEquippedWeaponsCard.onSetActiveSlot]. Sans marge visible, zone de
/// tap étendue à 44×44 là où rien de cliquable n'est dessiné
/// ([TapTargetExtender]), et qui mord de [_overlap] sur les lignes voisines : un
/// geste fait en plein combat (arbitrage du 30/12/2026). Hors de portée : les
/// pastilles voisines, et le lien « Équipement › » de l'en-tête quand le set
/// secondaire est en main (le lien le plus proche du doigt l'emporte).
class _TakeInHandLink extends StatelessWidget {
  const _TakeInHandLink({required this.onTap});

  static const double _overlap = 11;

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return TapTargetExtender(
      overlap: _overlap,
      child: Semantics(
        container: true,
        button: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                const SheetGlyphIcon(
                  SheetGlyph.swap,
                  size: 12,
                  color: AppColors.textSecondary,
                ),
                Flexible(
                  child: Text(
                    l10n.characterEquippedWeaponsCardTakeInHandLink,
                    style: AppTypography.cardMeta.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mini-badge « Infusion » d'un titre. Muet pour un lecteur d'écran : le
/// libellé de la ligne donne le nom de l'infusion.
Widget? _infusionBadge(AppLocalizations l10n, String? infusionName) =>
    infusionName == null
    ? null
    : ExcludeSemantics(
        child: SheetBadge.magic(l10n.characterItemInfusionBadge),
      );

/// Ligne d'une arme (`V3Perso.dc.html:164-171`) : « +7 » et « 1d8+4 » à droite.
class _WeaponRow extends StatelessWidget {
  const _WeaponRow(
    this.item, {
    required this.abilityScores,
    required this.proficiencyBonus,
    required this.weaponProficiencyNames,
    required this.infusionName,
    required this.attackProfile,
    required this.attackSituation,
    required this.showDivider,
  });

  final CharacterInventoryItem item;
  final Map<String, int> abilityScores;
  final int proficiencyBonus;
  final List<String> weaponProficiencyNames;
  final String? infusionName;
  final WeaponAttackProfile attackProfile;
  final WeaponAttackSituation attackSituation;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final stats = WeaponAttackCalculator.statsFor(
      item: item,
      abilityScores: abilityScores,
      proficiencyTokens: weaponProficiencyNames,
      proficiencyBonus: proficiencyBonus,
      profile: attackProfile,
    );

    void openDetail() => showItemInfoPanel(
      context,
      item: item,
      onUseItem: (_) {},
      onToggleEquipped: (_) {},
      readOnly: true,
      weaponAttackBonus: stats?.attackBonus,
      weaponDamageModifier: stats?.damageModifier,
      weaponStats: stats,
      infusionName: infusionName,
    );

    final tile = SheetRowIconTile.glyph(
      glyph: weaponGlyphOf(stats),
      color: AppColors.accentBrick,
    );
    // Arme sans données de combat : rien à lancer, la ligne ouvre le détail.
    if (stats == null) {
      return SheetListRow(
        title: item.name,
        titleBadge: _infusionBadge(l10n, infusionName),
        subtitle: l10n.characterEquippedWeaponsCardUnknownWeaponSubtitle,
        leading: tile,
        showDivider: showDivider,
        onTap: openDetail,
        semanticsLabel: _semanticsLabel(l10n, null, null),
      );
    }

    final damage = WeaponDamageBadgeFormatter.format(
      item: item,
      abilityScores: abilityScores,
      weaponProficiencyNames: weaponProficiencyNames,
      proficiencyBonus: proficiencyBonus,
      profile: attackProfile,
    );
    return SheetListRow(
      title: item.name,
      titleBadge: _infusionBadge(l10n, infusionName),
      subtitle: _subtitle(l10n, stats),
      note: stats.proficiency == WeaponProficiencyStatus.unknown
          ? l10n.characterEquippedWeaponsCardProficiencyUnknown
          : null,
      noteColor: AppColors.textMuted,
      leading: tile,
      leadingAction: SheetRowLeadingAction(
        key: ValueKey('weaponInfoButton-${item.id}'),
        tooltip: l10n.characterEquippedWeaponsCardDetailsTooltip(item.name),
        onTap: openDetail,
      ),
      // Les pastilles sont dans le libellé de la ligne.
      trailing: [
        ExcludeSemantics(
          child: SheetBadge(
            SignedModifierFormatter.format(stats.attackBonus),
            variant: SheetBadgeVariant.strong,
          ),
        ),
        if (damage != null)
          ExcludeSemantics(
            child: SheetBadge(damage, variant: SheetBadgeVariant.filled),
          ),
      ],
      showDivider: showDivider,
      // Jamais bridé par une lecture seule : la feuille d'attaque n'écrit rien
      // (même principe que `RollDamageLink`).
      onTap: () => showWeaponAttackSheet(
        context,
        weaponName: item.name,
        stats: stats,
        situation: attackSituation,
        infusionName: infusionName,
      ),
      semanticsLabel: _semanticsLabel(l10n, stats, damage),
    );
  }

  /// « Corps à corps · contondant », « Distance 24 / 96 m · perforant ». Une
  /// arme de lancer reste au corps à corps, sa portée est dans le détail.
  String _subtitle(AppLocalizations l10n, WeaponAttackStats stats) {
    final weapon = item.weaponProperties;
    final reach = !stats.isRanged
        ? l10n.characterEquippedWeaponsCardMeleeSubtitle
        : switch ((weapon?.rangeNormal, weapon?.rangeMax)) {
            (null, _) => l10n.characterEquippedWeaponsCardRangedSubtitle,
            (final normal?, null) =>
              l10n.characterEquippedWeaponsCardRangedSubtitleValue(
                WeightFormatter.format(normal),
              ),
            (final normal?, final max?) =>
              l10n.characterEquippedWeaponsCardRangedSubtitleValueWithMax(
                WeightFormatter.format(normal),
                WeightFormatter.format(max),
              ),
          };
    return [reach, ?stats.damageType].join(' · ');
  }

  /// Libellé lu : attaque, dégâts, propriétés, portée, infusion et anomalie,
  /// y compris ce que la ligne ne montre pas.
  String _semanticsLabel(
    AppLocalizations l10n,
    WeaponAttackStats? stats,
    String? damage,
  ) {
    final weapon = item.weaponProperties;
    final label = StringBuffer(
      stats == null
          ? l10n.characterEquippedWeaponsCardSemanticsLabel(item.name)
          : l10n.characterEquippedWeaponsCardAttackRollSemantics(
              item.name,
              SignedModifierFormatter.format(stats.attackBonus),
            ),
    );
    if (damage != null) {
      label.write(', ${[damage, ?stats?.damageType].join(' ')}');
    }
    final properties = weapon?.properties ?? const <String>[];
    if (properties.isNotEmpty) label.write(', ${properties.join(', ')}');
    if (weapon?.rangeNormal case final normal?) {
      final max = weapon?.rangeMax;
      label.write(
        l10n.characterEquippedWeaponsCardSemanticsRangeSuffix(
          max == null
              ? l10n.characterEquippedWeaponsCardRangeValue(
                  WeightFormatter.format(normal),
                )
              : l10n.characterEquippedWeaponsCardRangeValueWithMax(
                  WeightFormatter.format(normal),
                  WeightFormatter.format(max),
                ),
        ),
      );
    }
    if (infusionName case final name?) {
      label.write(', ${l10n.characterInventoryItemCardInfusedLabel(name)}');
    }
    if (stats?.proficiency == WeaponProficiencyStatus.unknown) {
      label.write(', ${l10n.characterEquippedWeaponsCardProficiencyUnknown}');
    }
    return label.toString();
  }
}

/// Ligne du bouclier équipé (`V3Perso.dc.html:172-179`).
class _ShieldRow extends StatelessWidget {
  const _ShieldRow(
    this.shield, {
    required this.infusionName,
    required this.showDivider,
  });

  final EquippedShield shield;
  final String? infusionName;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final (:item, :armorClassBonus, :notProficient) = shield;
    final infusionName = this.infusionName;
    final subtitle = l10n.characterWornEquipmentCardShieldDescriptor;
    return SheetListRow(
      title: item.name,
      titleBadge: _infusionBadge(l10n, infusionName),
      subtitle: subtitle,
      note: notProficient
          ? l10n.characterInventoryItemCardNotProficientBadge
          : null,
      leading: const SheetRowIconTile.glyph(
        glyph: SheetGlyph.shield,
        color: AppColors.accentBlue,
      ),
      trailing: [
        if (armorClassBonus != null)
          SheetBadge(
            l10n.characterEquippedWeaponsCardShieldArmorClassBadge(
              SignedModifierFormatter.format(armorClassBonus),
            ),
          ),
      ],
      showDivider: showDivider,
      onTap: () => showItemInfoPanel(
        context,
        item: item,
        onUseItem: (_) {},
        onToggleEquipped: (_) {},
        readOnly: true,
        notProficient: notProficient,
        infusionName: infusionName,
      ),
      semanticsLabel: [
        item.name,
        subtitle,
        if (infusionName != null)
          l10n.characterInventoryItemCardInfusedLabel(infusionName),
        if (notProficient)
          l10n.characterInventoryItemCardNotProficientSemantics,
      ].join(', '),
    );
  }
}

/// Aucune arme ni bouclier équipé.
class _EmptyWeapons extends StatelessWidget {
  const _EmptyWeapons();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.characterEquippedWeaponsCardEmptyTitle,
            style: AppTypography.rowTitle,
          ),
          Text(
            l10n.characterEquippedWeaponsCardEmptyDescription,
            style: AppTypography.rowSubtitle,
          ),
        ],
      ),
    );
  }
}
