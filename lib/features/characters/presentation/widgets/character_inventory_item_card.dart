import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/accent_icon_badge.dart';
import '../../../../core/widgets/dashed_border_painter.dart';
import '../../../../core/widgets/dice_type_badge.dart';
import '../../../../core/widgets/magic_bonus_badge.dart';
import '../../../../core/widgets/not_proficient_badge.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/custom_item_enrichment.dart';
import '../../domain/dice_notation_parser.dart';
import '../../domain/inventory_category_rules.dart';
import '../../domain/weight_formatter.dart';
import '../custom_item_labels.dart';

/// Une carte de l'onglet "Inventaire" — badge de catégorie, nom (précédé
/// d'une petite icône `Icons.link` doré si [CharacterInventoryItem.isAttuned]
/// — voir `item_info_panel.dart::_ToggleAttunedLink` pour la bascule), sous-
/// titre "{catégorie} · x{quantité}", et le poids à droite (l'état équipé
/// est porté par l'en-tête de section, ticket Project #7 #377).
///
/// Cliquable : ouvre la sheet d'actions "Infos"/"Utiliser"/"Équiper-
/// Déséquiper"/"Retirer" (`item_action_sheet.dart::showItemActionSheet`) —
/// voir [onTap], `null` désactive le tap (verrou `actionsDisabled` de tout
/// l'onglet, `character_inventory_tab_body.dart`) sans changer le rendu au
/// repos, même convention que `_SpellRow`/`_FeatureRow` côté sorts/aptitudes.
class CharacterInventoryItemCard extends StatelessWidget {
  const CharacterInventoryItemCard({
    required this.item,
    this.onTap,
    this.notProficient = false,
    this.infusionName,
    super.key,
  });

  final CharacterInventoryItem item;

  /// `true` pour une armure ou un bouclier que le personnage ne maîtrise pas
  /// (`domain/armor_proficiency_rules.dart`, P10/F16) : pastille
  /// [NotProficientBadge] à côté du nom, équipé ou non. Purement informatif.
  final bool notProficient;

  /// Nom de l'infusion (Artificier) actuellement posée sur [item]
  /// (`CharacterDetail.knownInfusions`, résolu par l'appelant via
  /// `assignedInventoryItemId == item.id`) — ticket Project #7 #375, lève
  /// D93. `null` : aucune ligne supplémentaire (immense majorité des
  /// objets), comportement inchangé.
  final String? infusionName;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dice = item.weaponProperties?.damageDice != null
        ? DiceNotationParser.parse(item.weaponProperties!.damageDice!)
        : null;
    // Police très agrandie : poids sous le nom plutôt qu'à sa droite, où il
    // écraserait la colonne du nom (V3-1).
    final stacked = MediaQuery.textScalerOf(context).scale(14) / 14 >= 1.5;
    // Arme personnalisée enrichie (P7) : « Arme · tranchant · x1 ». Tout autre
    // objet (catalogue, objet simple, ancien objet) garde « {catégorie} · x1 ».
    final customDamageType = item.weaponProperties?.damageType;
    // Armure/bouclier personnalisé : « Armure intermédiaire · CA 15 · x1 »,
    // « Bouclier · +2 CA · x1 » (seulement si la CA est renseignée).
    final customArmor = item.armorProperties;
    final subtitle = item.customKind == CustomItemKinds.weapon
        ? customDamageType != null
              ? l10n.inventoryCardSubtitleWeaponWithType(
                  customDamageTypeLabel(l10n, customDamageType).toLowerCase(),
                  item.quantity,
                )
              : l10n.inventoryCardSubtitleWeapon(item.quantity)
        : item.isCustomArmorOrShield && customArmor != null
        ? item.customKind == CustomItemKinds.shield
              ? l10n.inventoryCardSubtitleShield(
                  customArmor.acBase,
                  item.quantity,
                )
              : l10n.inventoryCardSubtitleArmor(
                  item.customArmorCategory ?? '',
                  customArmor.acBase,
                  item.quantity,
                )
        : l10n.characterInventoryItemCardSubtitle(
            // Objet du catalogue sans catégorie connue (entrée ancienne du
            // butin de groupe, décision 91) : libellé générique, jamais
            // « Objet personnalisé ».
            item.customCategoryKey == null &&
                    item.category == null &&
                    !item.isCustom
                ? InventoryCategoryRules.unknownCategoryLabel
                : InventoryCategoryRules.labelFor(
                    item.customCategoryKey ?? item.category,
                  ),
            item.quantity,
          );
    final attunementPending =
        item.effectiveRequiresAttunement && !item.isAttuned;
    // Ticket Nexus #379 (spec C1) : harmonisation invalide, jamais signalée
    // par la couleur seule (icône distincte, libellé lu, ligne de texte).
    final attunementInvalid = item.isAttuned && item.attunementInvalid;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: AppColors.parchmentCard,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.woodLight,
              width: AppBorders.card,
            ),
          ),
          child: Row(
            children: [
              _CategoryBadge(
                category: item.category,
                isCustom: item.isCustom,
                customKind: item.customKind,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // `Wrap` (V3-1) : le nom garde sa propre ligne et passe à
                    // la ligne au lieu d'être tronqué ; le badge de dé descend
                    // sous le nom quand la largeur manque (police agrandie).
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: 2,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (attunementInvalid) ...[
                              Semantics(
                                label: l10n.attunementInvalidCardSemantics,
                                container: true,
                                excludeSemantics: true,
                                child: const Icon(
                                  Icons.warning_amber_rounded,
                                  size: 14,
                                  color: AppColors.accentBrick,
                                ),
                              ),
                              const SizedBox(width: 2),
                            ] else if (item.isAttuned) ...[
                              const Icon(
                                Icons.link,
                                size: 12,
                                color: AppColors.goldEnd,
                              ),
                              const SizedBox(width: 2),
                            ] else if (attunementPending) ...[
                              Semantics(
                                label: l10n
                                    .inventoryCardAttunementPendingSemantics,
                                container: true,
                                excludeSemantics: true,
                                child: const Icon(
                                  Icons.link_off,
                                  size: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(width: 2),
                            ],
                            Flexible(
                              child: Text(
                                item.name,
                                style: AppTypography.body(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (dice != null)
                          DiceTypeBadge(
                            sides: dice.sides,
                            label: '${dice.count}d${dice.sides}',
                          ),
                        if (item.magicBonus > 0)
                          MagicBonusBadge(bonus: item.magicBonus),
                        if (notProficient) const NotProficientBadge(),
                      ],
                    ),
                    Text(
                      subtitle,
                      // La pastille est exclue de la sémantique : son sens
                      // complet est lu avec la ligne.
                      semanticsLabel: notProficient
                          ? '$subtitle, '
                                '${l10n.characterInventoryItemCardNotProficientSemantics}'
                          : null,
                      style: AppTypography.body(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                    if (attunementInvalid)
                      Text(
                        l10n.attunementInvalidCardLabel,
                        style: AppTypography.body(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentBrick,
                        ),
                      ),
                    // Ticket Project #7 #375 (lève D93) : ligne "Infusion :
                    // {nom}" sous le sous-titre, visible sur "Sac" (ce
                    // widget) comme demandé par le critère d'acceptation
                    // "Perso/Apt./Sac" — un `Text` simple plutôt qu'un badge
                    // (le nom d'infusion peut être long, contrairement aux
                    // badges courts déjà présents sur cette carte).
                    if (infusionName != null)
                      Text(
                        l10n.characterInventoryItemCardInfusedLabel(
                          infusionName!,
                        ),
                        style: AppTypography.body(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentVioletDark,
                        ),
                      ),
                    if (stacked)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _Trailing(item: item),
                      ),
                  ],
                ),
              ),
              if (!stacked) ...[
                const SizedBox(width: AppSpacing.sm),
                _Trailing(item: item),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Badge carré de catégorie (40×40, voir [AccentIconBadge]) — un cadre en
/// pointillés avec une icône "+" pour un objet personnalisé
/// ([CharacterInventoryItem.isCustom]), plutôt qu'une couleur cyclée
/// arbitraire : ce n'est pas "une catégorie de plus", mais l'absence de
/// catégorie (aucune ligne `items` du tout, voir `domain
/// /inventory_category_rules.dart`).
///
/// Objet du catalogue sans catégorie connue (entrée ancienne du butin de
/// groupe, décision 91) : badge générique `Icons.inventory_2_outlined` en
/// `textMuted`, jamais le cadre « objet personnalisé ».
///
/// Ticket Project #7 "Icônes par catégorie d'objet + catégories manquantes"
/// (11/12/2026) : un objet personnalisé garde **toujours** son cadre en
/// pointillés (signal "créé par le joueur"), mais son icône/couleur reflète
/// désormais son [customKind] quand il est reconnu
/// (`InventoryCategoryRules.iconFor`/`colorFor`) ; un `customKind` absent ou
/// non reconnu (objet personnalisé créé avant cet enrichissement) garde le
/// repli historique `Icons.add`/`textMuted`.
class _CategoryBadge extends StatelessWidget {
  const _CategoryBadge({
    required this.category,
    required this.isCustom,
    this.customKind,
  });

  final String? category;
  final bool isCustom;

  /// `CharacterInventoryItem.customKind` — ignoré si [isCustom] est faux.
  final String? customKind;

  static const double _size = 40;

  static const Set<String> _recognizedCustomKinds = {
    CustomItemKinds.weapon,
    CustomItemKinds.armor,
    CustomItemKinds.shield,
    CustomItemKinds.other,
    CustomItemKinds.consumable,
    CustomItemKinds.treasure,
  };

  @override
  Widget build(BuildContext context) {
    final category = this.category;
    if (category == null && !isCustom) {
      return const AccentIconBadge(
        icon: Icons.inventory_2_outlined,
        color: AppColors.textMuted,
      );
    }
    if (category == null) {
      final kind = customKind;
      final recognized = kind != null && _recognizedCustomKinds.contains(kind);
      return Container(
        width: _size,
        height: _size,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: CustomPaint(
          painter: const DashedBorderPainter(color: AppColors.textMuted),
          child: Center(
            child: recognized
                ? Icon(
                    InventoryCategoryRules.iconFor(kind),
                    size: 20,
                    color: InventoryCategoryRules.colorFor(kind),
                  )
                : const Icon(Icons.add, size: 20, color: AppColors.textMuted),
          ),
        ),
      );
    }

    return AccentIconBadge(
      icon: InventoryCategoryRules.iconFor(category),
      color: InventoryCategoryRules.colorFor(category),
    );
  }
}

class _Trailing extends StatelessWidget {
  const _Trailing({required this.item});

  final CharacterInventoryItem item;

  @override
  Widget build(BuildContext context) {
    // Toujours le poids, équipé ou non (ticket Project #7 #377) : l'ancien
    // badge "ÉQUIPÉ" est remplacé par l'en-tête de section "Équipé" de
    // l'onglet (`character_inventory_tab_body.dart`).
    final totalWeight = item.totalWeight;
    if (totalWeight == null) {
      // Poids inconnu (objet personnalisé, ou `items.weight` nul en base) —
      // voir la documentation de `CharacterInventoryItem.totalWeight` : rien
      // n'est affiché plutôt qu'un "0 kg" trompeur.
      return const SizedBox.shrink();
    }

    return Text(
      AppLocalizations.of(context)!.characterInventoryItemCardWeightValue(
        WeightFormatter.format(totalWeight),
      ),
      style: AppTypography.body(fontSize: 13, color: AppColors.textMuted),
    );
  }
}
