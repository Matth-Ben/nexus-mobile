import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/dashed_border_painter.dart';
import '../../../../core/widgets/sheet_auto_stack.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/sheet_split_row.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/proficiency_bonus.dart';
import '../../domain/weapon_attack_calculator.dart';
import '../../domain/weapon_attack_profile.dart';
import '../../domain/weapon_damage_badge_formatter.dart';
import '../../domain/weapon_slot.dart';
import '../item_glyphs.dart';

/// Ce que la barre affiche du set inactif, voir
/// [CharacterInactiveWeaponSetRow._contentOf].
typedef _BarContent = ({SheetGlyph glyph, String name, String? damage});

/// Barre du set d'armes INACTIF de l'onglet « Équip. »
/// (`V3Equip.dc.html:115-123`, tickets Project #7 #370 et #416).
///
/// L'emplacement « Arme principale » de la poupée radiale
/// (`CharacterEquipmentRadialHub`) montre toujours le set
/// [WeaponSlot.principal] ; cette barre montre le set qui n'est pas
/// `CharacterDetail.activeWeaponSlot`, avec « Échanger » pour le rendre actif.
///
/// Hauteur 44, rayon 20 : rond de 32 au glyphe de l'arme, libellé, nom et
/// dégâts, bouton de 26 dont la zone de tap fait 44 de haut sans agrandir la
/// barre ([TapTargetExtender]). Toucher la barre hors du bouton ne fait rien.
/// En grande police, ou quand un nom coupé n'a plus assez de place
/// ([SheetAutoStack]), le nom passe sur deux lignes au plus, les dégâts et le
/// bouton dessous, et la barre grandit.
///
/// [onSwap] est le callback de `CharacterEquippedWeaponsCard.onSetActiveSlot`
/// (`CharacterRepository.setActiveWeaponSlot`), un seul chemin d'écriture.
/// `null` (vue partagée/MJ en lecture seule) : barre sans bouton.
class CharacterInactiveWeaponSetRow extends StatelessWidget {
  const CharacterInactiveWeaponSetRow({
    required this.detail,
    this.onSwap,
    super.key,
  });

  final CharacterDetail detail;
  final ValueChanged<WeaponSlot>? onSwap;

  /// Écart entre le nom et « · 1d8+2 » : une espace du nom (12/700).
  static const double _damageGap = 3.43;

  /// Écart entre le rond, les textes et le bouton.
  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final inactiveSlot = detail.activeWeaponSlot == WeaponSlot.principal
        ? WeaponSlot.secondary
        : WeaponSlot.principal;
    final weapons = [
      for (final item in detail.inventory)
        if (item.equipped &&
            item.isWeapon &&
            (item.weaponSlot ?? WeaponSlot.principal) == inactiveSlot)
          item,
    ];
    final label = inactiveSlot == WeaponSlot.principal
        ? l10n.characterInactiveWeaponSetRowPrincipalLabel
        : l10n.characterInactiveWeaponSetRowSecondaryLabel;
    final content = _contentOf(weapons, l10n);
    final onSwap = this.onSwap;
    final swap = onSwap == null
        ? null
        : _SwapAction(label: label, onTap: () => onSwap(inactiveSlot));

    return TapTargetHost(
      child: Container(
        padding: EdgeInsets.fromLTRB(4, 4, swap == null ? 12 : 6, 4),
        decoration: BoxDecoration(
          color: AppColors.parchmentCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppColors.woodLight,
            width: AppBorders.card,
          ),
        ),
        child: SheetAutoStack(
          builder: (stacked) => _layout(
            stacked: stacked,
            label: label,
            content: content,
            isEmpty: weapons.isEmpty,
            swap: swap,
          ),
        ),
      ),
    );
  }

  Widget _layout({
    required bool stacked,
    required String label,
    required _BarContent content,
    required bool isEmpty,
    required Widget? swap,
  }) {
    final nameText = SheetAutoStackTitle(
      child: Text(
        content.name,
        maxLines: stacked ? 2 : 1,
        overflow: TextOverflow.ellipsis,
        style: isEmpty
            ? AppTypography.weaponBarName.copyWith(color: AppColors.textMuted)
            : AppTypography.weaponBarName,
      ),
    );
    final damage = content.damage;
    final damageText = damage == null
        ? null
        : SheetAutoStackAside(
            gap: _damageGap,
            child: Text(
              '· $damage',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              semanticsLabel: damage,
              style: AppTypography.weaponBarDamage,
            ),
          );
    // Un seul élément pour un lecteur d'écran, distinct du bouton.
    final texts = Semantics(
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppTypography.weaponBarLabel),
          if (damageText == null || stacked) ...[
            nameText,
            ?damageText,
          ] else
            SheetSplitRow(
              packed: true,
              alignBaselines: true,
              gap: _damageGap,
              priority: SheetSplitPriority.end,
              start: nameText,
              end: damageText,
            ),
        ],
      ),
    );
    final button = swap == null
        ? null
        : SheetAutoStackAside(gap: _gap, child: swap);
    return Row(
      crossAxisAlignment: stacked
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      spacing: _gap,
      children: [
        SheetAutoStackAside(
          gap: _gap,
          child: _WeaponDisc(glyph: content.glyph, isEmpty: isEmpty),
        ),
        Expanded(
          child: stacked && button != null
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  spacing: 4,
                  children: [
                    texts,
                    Align(alignment: Alignment.centerRight, child: button),
                  ],
                )
              : texts,
        ),
        if (!stacked) ?button,
      ],
    );
  }

  /// Glyphe, nom et dégâts affichés : set vide, une arme, ou plusieurs (glyphe
  /// de la première, sans dégâts).
  _BarContent _contentOf(
    List<CharacterInventoryItem> weapons,
    AppLocalizations l10n,
  ) {
    if (weapons.isEmpty) {
      return (
        glyph: SheetGlyph.hammer,
        name: l10n.characterInactiveWeaponSetRowEmptyValue,
        damage: null,
      );
    }
    final weapon = weapons.first;
    final attackProfile = WeaponAttackProfile.fromDetail(detail);
    final proficiencyBonus = ProficiencyBonusRules.forTotalLevel(
      detail.totalLevel,
    );
    final glyph = weaponGlyphOf(
      WeaponAttackCalculator.statsFor(
        item: weapon,
        abilityScores: detail.abilityScores,
        proficiencyTokens: detail.weaponProficiencyNames,
        proficiencyBonus: proficiencyBonus,
        profile: attackProfile,
      ),
    );
    if (weapons.length > 1) {
      return (
        glyph: glyph,
        name: l10n.characterInactiveWeaponSetRowMultipleValue(weapons.length),
        damage: null,
      );
    }
    return (
      glyph: glyph,
      name: weapon.name,
      damage: WeaponDamageBadgeFormatter.format(
        item: weapon,
        abilityScores: detail.abilityScores,
        weaponProficiencyNames: detail.weaponProficiencyNames,
        proficiencyBonus: proficiencyBonus,
        profile: attackProfile,
      ),
    );
  }
}

/// Rond de 32 au glyphe de l'arme ; bordure pointillée et sans fond si le set
/// est vide.
class _WeaponDisc extends StatelessWidget {
  const _WeaponDisc({required this.glyph, required this.isEmpty});

  final SheetGlyph glyph;
  final bool isEmpty;

  static const double _borderWidth = 1.5;

  @override
  Widget build(BuildContext context) {
    final icon = Center(
      child: SheetGlyphIcon(
        glyph,
        color: isEmpty ? AppColors.placeholder : AppColors.textSecondary,
      ),
    );
    return SizedBox.square(
      dimension: 32,
      child: isEmpty
          // Trait centré sur le bord peint : rentré d'une demi-épaisseur.
          ? Padding(
              padding: const EdgeInsets.all(_borderWidth / 2),
              child: CustomPaint(
                painter: const DashedBorderPainter(
                  color: AppColors.placeholder,
                  shape: BoxShape.circle,
                ),
                child: icon,
              ),
            )
          : DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.parchmentCardAlt,
                border: Border.all(
                  color: AppColors.woodLight,
                  width: _borderWidth,
                ),
              ),
              child: icon,
            ),
    );
  }
}

/// Bouton « Échanger » : 26 de haut, il ne grandit qu'avec la police.
class _SwapAction extends StatelessWidget {
  const _SwapAction({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final radius = BorderRadius.circular(13);
    return TapTargetExtender(
      // `onTap` sur le nœud : `excludeSemantics` masque celui de l'`InkWell`,
      // le bouton serait annoncé sans action.
      child: Semantics(
        container: true,
        button: true,
        label: l10n.characterInactiveWeaponSetRowSwapSemantics(label),
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          color: AppColors.parchmentCardAlt,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: const BorderSide(color: AppColors.woodLight, width: 1.5),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 26),
              child: Padding(
                // 11 de marge et 1,5 de bordure par côté.
                padding: const EdgeInsets.symmetric(
                  horizontal: 12.5,
                  vertical: 3.5,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 5,
                  children: [
                    const SheetGlyphIcon(
                      SheetGlyph.swap,
                      size: 12,
                      color: AppColors.textSecondary,
                    ),
                    Flexible(
                      child: Text(
                        l10n.characterInactiveWeaponSetRowSwapAction,
                        style: AppTypography.filterChip,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
