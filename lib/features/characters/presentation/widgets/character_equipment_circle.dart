import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/dashed_border_painter.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/equipment_radial_resolver.dart';
import '../../domain/inventory_category_rules.dart';
import '../../domain/weapon_attack_profile.dart';
import '../../domain/weapon_damage_badge_formatter.dart';

/// Côté d'un cercle d'équipement (66×66) — DOIT rester synchronisé avec
/// `character_radial_vitals_hub.dart::_kAbilityCircleSize` (même valeur,
/// 66 : pixel-exacte des DEUX maquettes source, `FicheV2Multi5.dc.html.html
/// :159` ET `V3Equip.dc.html:71` — vérifié identique entre les 2, voir le
/// rapport du ticket Project #7 #370) : [CharacterRadialVitalsHub] centre
/// chaque élément d'[CharacterRadialVitalsHub.outerCircles] en soustrayant
/// la MOITIÉ de cette même constante à chaque position, le cercle doit donc
/// faire exactement cette taille pour que la géométrie des 6 positions
/// reste pixel-exacte. Dupliquée (pas importée de
/// `character_radial_vitals_hub.dart`, où elle est privée) plutôt qu'extraite
/// dans un fichier de constantes partagé — décision technique de ce ticket
/// (voir son rapport pour le rationale : minimiser les changements sur le
/// fichier déjà recetté pixel par pixel de l'onglet "Personnage"), signalée
/// plutôt que tranchée en silence.
const double kEquipmentCircleSize = 66;

/// Un des 6 cercles de la poupée d'équipement radiale de l'onglet "Équip."
/// (`CharacterEquipmentRadialHub`, ticket Project #7 #370) — rendu seul
/// depuis un [EquipmentRadialCircle] déjà résolu par
/// [EquipmentRadialResolver.resolve] (aucune lecture directe de
/// [CharacterDetail] ici, cette couche ne fait que de l'affichage).
///
/// Même gabarit visuel que `_AbilityCircle` de `character_radial_vitals_hub
/// .dart` (cercle 66×66, `AppShadows.abilityCircle`, pastille pilule
/// superposée au bord bas) mais un contenu différent : un libellé FIXE
/// au-dessus de l'icône (sauf pour [EquipmentRadialSlotKind.accessory], où
/// le libellé dépend de l'harmonisation — voir [_labelFor]) plutôt
/// qu'icône+abréviation+score, et une seule pastille de statistique/nom
/// plutôt qu'un modificateur signé.
///
/// Purement informatif (ticket #370, hors périmètre "harmonisation
/// enrichie" #379) : AUCUN geste de tap, contrairement à `_AbilityCircle`
/// (qui ouvre `showDiceRollSheet`) — décision technique de ce ticket, non
/// demandée explicitement par la spec #366 mais cohérente avec son
/// "n'affiche que l'état actuel" (voir le rapport de ce ticket).
class CharacterEquipmentCircle extends StatelessWidget {
  const CharacterEquipmentCircle({
    required this.circle,
    required this.abilityScores,
    required this.weaponProficiencyNames,
    required this.proficiencyBonus,
    this.attackProfile = WeaponAttackProfile.none,
    super.key,
  });

  final EquipmentRadialCircle circle;

  /// Voir `WeaponAttackProfile.fromDetail` (ticket Project #7 #378) — même
  /// modificateur de dégâts que la carte « Armes équipées ».
  final WeaponAttackProfile attackProfile;

  /// Voir `CharacterDetail.abilityScores` — nécessaire au calcul du
  /// modificateur de dégâts affiché sous
  /// [EquipmentRadialSlotKind.principalWeapon] (voir
  /// [WeaponAttackCalculator.statsFor]), ignoré pour les 3 autres natures de
  /// cercle.
  final Map<String, int> abilityScores;

  /// Voir `CharacterDetail.weaponProficiencyNames`.
  final List<String> weaponProficiencyNames;

  /// Voir `ProficiencyBonusRules.forTotalLevel`, calculé une seule fois par
  /// l'appelant (même convention que `CharacterEquippedWeaponsCard`).
  final int proficiencyBonus;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final item = circle.item;
    final isAttuned = item?.isAttuned ?? false;
    final isAccessory = circle.kind == EquipmentRadialSlotKind.accessory;
    final isHarmonized = isAccessory && isAttuned;
    // Ticket Nexus #379 (spec C3) : harmonisation invalide -> libellé
    // « INVALIDE », bordure et pastille `accentBrick`.
    final isInvalid = isHarmonized && (item?.attunementInvalid ?? false);
    final harmonizedAccent = isInvalid
        ? AppColors.accentBrick
        : AppColors.accentViolet;
    final harmonizedAccentDark = isInvalid
        ? AppColors.accentBrick
        : AppColors.accentVioletDark;

    final label = isInvalid
        ? l10n.attunementInvalidPill
        : _labelFor(l10n, circle.kind, isHarmonized: isHarmonized);
    final pillText = item == null
        ? l10n.characterEquipmentRadialCircleEmptyPillValue
        : _pillTextFor(item, l10n);

    final borderColor = item == null
        ? AppColors.gaugeTrackBorder
        : (isHarmonized ? harmonizedAccent : AppColors.woodLight);
    final iconColor = item == null
        ? AppColors.gaugeTrackBorder
        : (isHarmonized ? harmonizedAccentDark : AppColors.textSecondary);
    final pillBackground = item == null
        ? AppColors.parchmentBg
        : (isInvalid
              ? AppColors.alertBannerBackground
              : isHarmonized
              ? AppColors.conditionAccentBackground
              : AppColors.parchmentCardAlt);
    final pillBorderColor = item == null
        ? AppColors.gaugeTrackBorder
        : (isHarmonized ? harmonizedAccent : AppColors.woodLight);
    final pillTextColor = item == null
        ? AppColors.textMuted
        : (isHarmonized
              ? harmonizedAccentDark
              : AppColors.abilityModifierPillText);

    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.topCenter,
      children: [
        SizedBox(
          width: kEquipmentCircleSize,
          height: kEquipmentCircleSize,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (item == null)
                CustomPaint(
                  painter: DashedBorderPainter(
                    color: borderColor,
                    strokeWidth: AppBorders.card,
                    shape: BoxShape.circle,
                  ),
                )
              else
                DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.parchmentCard,
                    border: Border.all(
                      color: borderColor,
                      width: AppBorders.card,
                    ),
                    boxShadow: AppShadows.abilityCircle,
                  ),
                ),
              Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          style: AppTypography.body(
                            fontSize: 7,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textSecondary,
                          ).copyWith(letterSpacing: 0.2),
                        ),
                        const SizedBox(height: 3),
                        Icon(
                          item == null
                              ? Icons.add
                              : _iconFor(circle.kind, isHarmonized),
                          size: item == null ? 20 : 24,
                          color: iconColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: -8,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 84),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              height: 18,
              decoration: BoxDecoration(
                color: pillBackground,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: pillBorderColor, width: 1.5),
              ),
              // `widthFactor: 1` (ticket Project #7 #416, `V3Equip.dc.html
              // :76-111`) : la pastille prend la largeur de son texte. Sans
              // lui, `Center` s'étirait à toute la largeur permise (84) sous
              // les contraintes lâches du `Positioned`. [maxWidth] 84 reste
              // le garde-fou d'un nom long (ellipse).
              child: Center(
                widthFactor: 1,
                child: Text(
                  pillText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: pillTextColor,
                  ),
                ),
              ),
            ),
          ),
        ),
        // Badge de dépassement "+N" (ticket #366 point 1 : "3e cercle
        // seulement, jamais un 4e cercle") — même recette visuelle que
        // `_TemporaryHpBadge` de `character_radial_vitals_hub.dart`
        // (dupliquée, même rationale que [kEquipmentCircleSize] ci-dessus),
        // positionnée en coin plutôt qu'inline (contexte différent : un
        // badge de dépassement sur un cercle, pas un badge PV temp. dans une
        // pastille).
        if (circle.overflowCount > 0)
          Positioned(
            top: -2,
            right: -6,
            child: Semantics(
              label: l10n.characterEquipmentRadialCircleOverflowSemantics(
                3 + circle.overflowCount,
              ),
              child: ExcludeSemantics(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.accentBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '+${circle.overflowCount}',
                    style: AppTypography.body(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textOnWood,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  static String _labelFor(
    AppLocalizations l10n,
    EquipmentRadialSlotKind kind, {
    required bool isHarmonized,
  }) => switch (kind) {
    EquipmentRadialSlotKind.principalWeapon =>
      l10n.characterEquipmentRadialCirclePrincipalWeaponLabel,
    EquipmentRadialSlotKind.armor =>
      l10n.characterEquipmentRadialCircleArmorLabel,
    EquipmentRadialSlotKind.shield =>
      l10n.characterEquipmentRadialCircleShieldLabel,
    // Décision de Matthias du 21/12/2026 (épic #365 point 8) : "ACCESSOIRE"
    // par défaut, "HARMONISÉ" UNIQUEMENT si réellement harmonisé — jamais
    // l'inverse (erreur de contenu de la maquette source, corrigée par cette
    // décision, y compris pour un cercle VIDE : voir [_labelFor]'s seul
    // appelant, qui ne passe jamais `isHarmonized: true` pour un cercle
    // vide puisque `isAttuned` est alors toujours `false`).
    EquipmentRadialSlotKind.accessory =>
      isHarmonized
          ? l10n.characterEquipmentRadialCircleAttunedLabel
          : l10n.characterEquipmentRadialCircleAccessoryLabel,
  };

  static IconData _iconFor(EquipmentRadialSlotKind kind, bool isHarmonized) =>
      switch (kind) {
        EquipmentRadialSlotKind.principalWeapon =>
          InventoryCategoryRules.iconFor('arme'),
        EquipmentRadialSlotKind.armor => InventoryCategoryRules.iconFor(
          'armure',
        ),
        EquipmentRadialSlotKind.shield => InventoryCategoryRules.iconFor(
          'bouclier',
        ),
        // Aucune icône par type d'accessoire (décision de Matthias du
        // 21/12/2026 : "n'importe quel accessoire", pas de taxonomie) —
        // même icône générique "objet magique" pour tous, harmonisé ou non.
        EquipmentRadialSlotKind.accessory => InventoryCategoryRules.iconFor(
          'objet_magique',
        ),
      };

  /// Texte de la pastille pour un [item] non nul — dépend de la nature du
  /// cercle (voir [circle].kind) :
  /// - [EquipmentRadialSlotKind.principalWeapon] : dé(s) de dégâts + le
  ///   MÊME modificateur que `WeaponAttackCalculator.statsFor` applique à
  ///   l'attaque (voir [CharacterEquippedWeaponsCard]), SANS le type de
  ///   dégâts (pastille compacte, valeur pixel-exacte de la maquette
  ///   source : "1d8+4", jamais "1d8+4 contondant"). Repli sur le nom de
  ///   l'arme si elle n'a pas de dé de dégâts connu (ex. arme personnalisée
  ///   "Objet simple" mal typée — ne devrait pas arriver pour une arme).
  /// - [EquipmentRadialSlotKind.armor] : "CA {acBase}" — la CA DE BASE de
  ///   l'armure seule (le modificateur de Dextérité, lui, est déjà reflété
  ///   dans la tuile "CA" de [CharacterEquipmentSummaryRow], jamais
  ///   dupliqué ici).
  /// - [EquipmentRadialSlotKind.shield] : "+{acBase} CA" — le bonus du
  ///   bouclier (toujours positif en pratique, voir la doc de classe de
  ///   `CharacterInventoryArmorProperties.acBase`).
  /// - [EquipmentRadialSlotKind.accessory] : le nom de l'objet (aucune
  ///   statistique unique ne les caractérise tous, contrairement aux 3
  ///   emplacements fixes ci-dessus).
  String _pillTextFor(CharacterInventoryItem item, AppLocalizations l10n) {
    switch (circle.kind) {
      case EquipmentRadialSlotKind.principalWeapon:
        return WeaponDamageBadgeFormatter.format(
              item: item,
              abilityScores: abilityScores,
              weaponProficiencyNames: weaponProficiencyNames,
              proficiencyBonus: proficiencyBonus,
              profile: attackProfile,
            ) ??
            item.name;
      case EquipmentRadialSlotKind.armor:
        final acBase = item.armorProperties?.acBase;
        return acBase == null
            ? item.name
            : l10n.characterEquipmentRadialCircleArmorPillValue(acBase);
      case EquipmentRadialSlotKind.shield:
        final acBase = item.armorProperties?.acBase;
        return acBase == null
            ? item.name
            : l10n.characterEquipmentRadialCircleShieldPillValue(acBase);
      case EquipmentRadialSlotKind.accessory:
        return item.name;
    }
  }
}
