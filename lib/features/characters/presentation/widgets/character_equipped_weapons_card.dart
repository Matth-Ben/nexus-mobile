import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/accent_icon_badge.dart';
import '../../../../core/widgets/dice_type_badge.dart';
import '../../../../core/widgets/sheet_action_row.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_inventory_item.dart';
import '../../domain/dice_notation_parser.dart';
import '../../domain/inventory_category_rules.dart';
import '../../domain/signed_modifier_formatter.dart';
import '../../domain/weapon_attack_calculator.dart';
import '../../domain/weapon_attack_profile.dart';
import '../../domain/weapon_attack_situation.dart';
import '../../domain/weapon_slot.dart';
import '../../domain/weight_formatter.dart';
import 'item_info_panel.dart';
import 'weapon_attack_sheet.dart';

/// Carte « ARMES ÉQUIPÉES » de l'onglet « Personnage » — même gabarit que
/// `CharacterPactWeaponCard`/les autres cartes de ce dossier.
///
/// L'appelant filtre en amont [weapons] depuis `CharacterDetail.inventory`
/// (`item.isWeapon && item.equipped`) : cette carte se contente
/// d'afficher la liste déjà résolue, sans logique d'écriture (équiper/
/// déséquiper/harmoniser reste une action de l'onglet "Inventaire"
/// uniquement).
///
/// Affichage simplifié par arme : nom, bonus d'attaque (`+n`) et dégâts avec
/// le modificateur de caractéristique déjà intégré (ex. "1d8+3 tranchant"),
/// tous deux tirés de [WeaponAttackCalculator.statsFor] — propriétés et
/// portée ne sont pas affichées sur cette ligne compacte, seulement portées
/// par son libellé sémantique et par le panneau "Infos".
///
/// Interactions (ticket Project #7 #378) : un appui sur la ligne ouvre la
/// feuille de jet d'attaque ([showWeaponAttackSheet]) dès que le calcul est
/// connu (Filet compris) ; le bouton ⓘ en bout de ligne ouvre le panneau
/// "Infos" ([showItemInfoPanel], `readOnly: true`). Une arme sans données
/// garde l'ancien comportement : la ligne ouvre le panneau, sans ⓘ. Aucune
/// action d'écriture depuis cette carte, y compris en vue partagée.
///
/// Regroupée en deux sous-sections "SET PRINCIPAL"/"SET SECONDAIRE" (voir
/// `domain/weapon_slot.dart::WeaponSlot`) plutôt qu'une liste plate — un
/// [CharacterInventoryItem.weaponSlot] à `null` est traité comme principal
/// (ne devrait pas arriver après le backfill de la migration qui a
/// introduit `weapon_slot`, mais évite qu'une arme équipée disparaisse
/// silencieusement de la carte si jamais). Un groupe vide affiche un texte
/// discret ("Aucune arme dans ce set.") plutôt que d'être masqué, pour que
/// le joueur voie qu'il a de la place — sauf si aucune arme n'est équipée du
/// tout, auquel cas c'est l'état vide global ([_EmptyWeapons]) qui s'affiche
/// à la place des deux sous-sections.
///
/// Aucune puce "Maîtrisée"/"Arme magique" sur la ligne (contrairement à
/// `CharacterPactWeaponCard`) : le statut de maîtrise et le bonus magique
/// de chaque arme sont calculés ([WeaponAttackStats.proficiency],
/// [WeaponAttackStats.magicBonus]) mais affichés dans la feuille de jet
/// d'attaque ; la ligne ne montre que « Maîtrise non évaluée » quand elle
/// est inconnue. [weaponProficiencyNames] (voir
/// `CharacterDetail.weaponProficiencyNames`) sert au calcul, jamais affiché
/// tel quel ici.
class CharacterEquippedWeaponsCard extends StatelessWidget {
  const CharacterEquippedWeaponsCard({
    required this.weapons,
    required this.abilityScores,
    required this.proficiencyBonus,
    required this.weaponProficiencyNames,
    required this.activeSlot,
    this.onTapViewBag,
    this.onSetActiveSlot,
    this.infusedItemNames = const {},
    this.attackProfile = WeaponAttackProfile.none,
    this.attackSituation = WeaponAttackSituation.none,
    super.key,
  });

  final List<CharacterInventoryItem> weapons;

  /// Bouclier équipé, armure non maîtrisée et états actifs (ticket Project #7
  /// #378, voir `WeaponAttackSituation.fromDetail`) — transmis tel quel à la
  /// feuille de jet d'attaque ouverte au tap sur une arme. Neutre par défaut.
  final WeaponAttackSituation attackSituation;

  /// Styles de combat, Arts martiaux, infusions (ticket Project #7 #378,
  /// voir `WeaponAttackProfile.fromDetail`) — transmis tel quel à
  /// [WeaponAttackCalculator.statsFor] pour chaque arme. Neutre par défaut.
  final WeaponAttackProfile attackProfile;

  /// `{inventory_id: nom de l'infusion}` pour chaque arme équipée qui porte
  /// actuellement une infusion active (Artificier, ticket Project #7 #375 —
  /// lève D93) — `CharacterDetail.knownInfusions`, déjà résolu par
  /// l'appelant (`character_personnage_tab_body.dart`). Vide par défaut :
  /// aucune ligne supplémentaire pour l'immense majorité des personnages.
  /// Critère d'acceptation "affichée sur Perso/Apt./Sac" : voir aussi
  /// `character_inventory_item_card.dart` pour l'onglet "Sac".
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

  /// Voir `CharacterDetail.activeWeaponSlot` (ticket Project #7 #369) — le
  /// set actuellement "en main" : porte le badge "EN MAIN" (teal) de
  /// [_WeaponSlotSection], l'autre portant le lien "Prendre en main" (voir
  /// [onSetActiveSlot]). Toujours rendu, même en vue partagée/MJ en lecture
  /// seule (pure information, pas une action).
  final WeaponSlot activeSlot;

  /// Lien "Voir le sac ›" à côté du titre — navigation additive vers
  /// l'onglet "Inventaire" (ticket Project #7 #340, spec visuelle
  /// direction-artistique : vu sur la maquette "Fiche V2"). `null` masque le
  /// lien sans rien changer d'autre — comportement inchangé pour
  /// `shared_character_view_screen.dart`, qui ne passe jamais ce paramètre
  /// (pas d'onglet "Inventaire" sur cet écran en lecture seule).
  final VoidCallback? onTapViewBag;

  /// Lien "Prendre en main" du set INACTIF (ticket Project #7 #369) — même
  /// callback partagé que le futur bouton "Échanger" de l'onglet "Équip."
  /// (ticket #370, pas encore livré), voir `CharacterRepository
  /// .setActiveWeaponSlot`. `null` masque le lien (vue partagée/MJ en
  /// lecture seule, même convention que les autres callbacks d'écriture de
  /// `character_personnage_tab_body.dart`) : le set inactif n'affiche alors
  /// plus rien à droite de son titre, seul le badge "EN MAIN" du set actif
  /// reste visible (pure information).
  final ValueChanged<WeaponSlot>? onSetActiveSlot;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
        // Aucune ombre (ticket Project #7 #348, point 6) : la maquette ne
        // porte pas de `box-shadow` sur cette carte — l'ancienne
        // `shadow.element-pop` (ticket #346, point 11) lui avait été
        // appliquée à tort, depuis une capture d'écran de la maquette.
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.characterEquippedWeaponsCardTitle,
                  style: AppTypography.body(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (onTapViewBag != null)
                _ViewBagLink(onTap: onTapViewBag!, l10n: l10n),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (weapons.isEmpty)
            const _EmptyWeapons()
          else ...[
            _WeaponSlotSection(
              title: l10n.characterEquippedWeaponsCardPrimarySetTitle,
              slot: WeaponSlot.principal,
              isActive: activeSlot == WeaponSlot.principal,
              onSetActiveSlot: onSetActiveSlot,
              weapons: [
                for (final weapon in weapons)
                  if (weapon.weaponSlot != WeaponSlot.secondary) weapon,
              ],
              abilityScores: abilityScores,
              proficiencyBonus: proficiencyBonus,
              weaponProficiencyNames: weaponProficiencyNames,
              infusedItemNames: infusedItemNames,
              attackProfile: attackProfile,
              attackSituation: attackSituation,
            ),
            const SizedBox(height: AppSpacing.sm),
            const SheetActionDivider(),
            const SizedBox(height: AppSpacing.sm),
            _WeaponSlotSection(
              title: l10n.characterEquippedWeaponsCardSecondarySetTitle,
              slot: WeaponSlot.secondary,
              isActive: activeSlot == WeaponSlot.secondary,
              onSetActiveSlot: onSetActiveSlot,
              weapons: [
                for (final weapon in weapons)
                  if (weapon.weaponSlot == WeaponSlot.secondary) weapon,
              ],
              abilityScores: abilityScores,
              proficiencyBonus: proficiencyBonus,
              weaponProficiencyNames: weaponProficiencyNames,
              infusedItemNames: infusedItemNames,
              attackProfile: attackProfile,
              attackSituation: attackSituation,
            ),
          ],
        ],
      ),
    );
  }
}

/// Lien "Voir le sac ›" — voir [CharacterEquippedWeaponsCard.onTapViewBag].
/// Couleur [AppColors.textMuted] (ticket Project #7 #348, point 7) : `#8A5A34`
/// pixel-exact (`FicheV2.dc.html.html:172`), contre `accentTeal` (teal
/// accentué, ticket #346 — approximation depuis une capture d'écran). Même
/// valeur hexadécimale qu'[AppColors.woodLight], mais [textMuted] est le
/// token déjà réutilisé pour du texte secondaire/atténué dans ce même
/// fichier (voir `_Weapon`/`_EmptyWeapons`), jamais [woodLight] (réservé aux
/// bordures) — reprend donc le token sémantiquement le plus proche plutôt
/// que d'en introduire un nouveau.
class _ViewBagLink extends StatelessWidget {
  const _ViewBagLink({required this.onTap, required this.l10n});

  final VoidCallback onTap;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xs,
          ),
          child: Text(
            l10n.characterEquippedWeaponsCardViewBagLink,
            style: AppTypography.body(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}

/// Sous-section "SET PRINCIPAL"/"SET SECONDAIRE" — voir la documentation de
/// classe de [CharacterEquippedWeaponsCard].
class _WeaponSlotSection extends StatelessWidget {
  const _WeaponSlotSection({
    required this.title,
    required this.slot,
    required this.isActive,
    required this.weapons,
    required this.abilityScores,
    required this.proficiencyBonus,
    required this.weaponProficiencyNames,
    this.onSetActiveSlot,
    this.infusedItemNames = const {},
    this.attackProfile = WeaponAttackProfile.none,
    this.attackSituation = WeaponAttackSituation.none,
  });

  final String title;

  /// Le [WeaponSlot] de cette sous-section — voir
  /// [CharacterEquippedWeaponsCard.onSetActiveSlot].
  final WeaponSlot slot;

  /// `true` si [slot] est `CharacterDetail.activeWeaponSlot` — porte le
  /// badge "EN MAIN" (ticket Project #7 #369).
  final bool isActive;
  final List<CharacterInventoryItem> weapons;
  final Map<String, int> abilityScores;
  final int proficiencyBonus;
  final List<String> weaponProficiencyNames;
  final ValueChanged<WeaponSlot>? onSetActiveSlot;
  final Map<String, String> infusedItemNames;
  final WeaponAttackProfile attackProfile;
  final WeaponAttackSituation attackSituation;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // `Wrap` (pas `Row`, ticket Project #7 #369) : à grande taille de
        // police (x3,0/320 dp), le badge "EN MAIN"/lien "Prendre en main"
        // passe sur sa propre ligne plutôt que de faire déborder le titre
        // du set — débordement réel constaté par `qa-testeur`
        // (`custom_weapon_equipment_test.dart`, « x3.0 sur 320 dp : sans
        // débordement »), même traitement que `PreparedSpellsCounter`
        // (`spell_preparation_card.dart`) pour le même problème.
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.sm,
          children: [
            Text(
              title,
              style: AppTypography.body(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            if (isActive)
              _ActiveWeaponSlotBadge(l10n: l10n)
            else if (onSetActiveSlot != null)
              _TakeInHandLink(onTap: () => onSetActiveSlot!(slot), l10n: l10n),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (weapons.isEmpty)
          Text(
            AppLocalizations.of(context)!
                .characterEquippedWeaponsCardEmptySetMessage,
            style: AppTypography.body(fontSize: 12, color: AppColors.textMuted),
          )
        else
          for (var i = 0; i < weapons.length; i++) ...[
            _Weapon(
              weapons[i],
              abilityScores: abilityScores,
              proficiencyBonus: proficiencyBonus,
              weaponProficiencyNames: weaponProficiencyNames,
              infusionName: infusedItemNames[weapons[i].id],
              attackProfile: attackProfile,
              attackSituation: attackSituation,
            ),
            if (i < weapons.length - 1) ...[
              const SizedBox(height: AppSpacing.sm),
              const SheetActionDivider(),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
      ],
    );
  }
}

/// Badge "EN MAIN" du set d'armes actif (ticket Project #7 #369) — voir
/// [AppColors.activeSlotBadgeBackground]/[AppColors.activeSlotBadgeText]
/// pour la source de ces 2 tokens. Pure information, jamais une action (pas
/// d'`InkWell`) — affichée dans les deux contextes (fiche authentifiée ET
/// vue partagée/MJ en lecture seule).
class _ActiveWeaponSlotBadge extends StatelessWidget {
  const _ActiveWeaponSlotBadge({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.activeSlotBadgeBackground,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.accentTeal, width: 1),
      ),
      child: Text(
        l10n.characterEquippedWeaponsCardActiveSlotBadge,
        style: AppTypography.body(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: AppColors.activeSlotBadgeText,
        ),
      ),
    );
  }
}

/// Lien "Prendre en main" du set INACTIF — voir
/// [CharacterEquippedWeaponsCard.onSetActiveSlot].
class _TakeInHandLink extends StatelessWidget {
  const _TakeInHandLink({required this.onTap, required this.l10n});

  final VoidCallback onTap;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.swap_horiz,
                size: 14,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs / 2),
              Text(
                l10n.characterEquippedWeaponsCardTakeInHandLink,
                style: AppTypography.body(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Weapon extends StatelessWidget {
  const _Weapon(
    this.item, {
    required this.abilityScores,
    required this.proficiencyBonus,
    required this.weaponProficiencyNames,
    this.infusionName,
    this.attackProfile = WeaponAttackProfile.none,
    this.attackSituation = WeaponAttackSituation.none,
  });

  final CharacterInventoryItem item;
  final WeaponAttackProfile attackProfile;
  final WeaponAttackSituation attackSituation;
  final Map<String, int> abilityScores;
  final int proficiencyBonus;
  final List<String> weaponProficiencyNames;

  /// Nom de l'infusion active posée sur [item] (ticket Project #7 #375,
  /// lève D93), `null` si aucune — voir
  /// `CharacterEquippedWeaponsCard.infusedItemNames`.
  final String? infusionName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final weapon = item.weaponProperties;
    final damageDice = weapon?.damageDice;
    final dice = damageDice != null
        ? DiceNotationParser.parse(damageDice)
        : null;
    final damageType = weapon?.damageType;
    final properties = weapon?.properties ?? const <String>[];
    final rangeNormal = weapon?.rangeNormal;
    final rangeMax = weapon?.rangeMax;
    final range = rangeNormal != null
        ? rangeMax != null
              ? l10n.characterEquippedWeaponsCardRangeValueWithMax(
                  WeightFormatter.format(rangeNormal),
                  WeightFormatter.format(rangeMax),
                )
              : l10n.characterEquippedWeaponsCardRangeValue(
                  WeightFormatter.format(rangeNormal),
                )
        : null;

    final stats = WeaponAttackCalculator.statsFor(
      item: item,
      abilityScores: abilityScores,
      proficiencyTokens: weaponProficiencyNames,
      proficiencyBonus: proficiencyBonus,
      profile: attackProfile,
    );
    final attackBonus = stats?.attackBonus;
    final damageModifier = stats?.damageModifier;
    final damage = damageDice != null && damageType != null
        ? '$damageDice'
              '${damageModifier == null || damageModifier == 0 ? '' : SignedModifierFormatter.format(damageModifier)} '
              '$damageType'
        : null;

    // Ticket Project #7 #378 : une arme dont le calcul est connu (y compris
    // le Filet, attaque seule) ouvre la feuille de jet d'attaque ; le
    // panneau d'infos passe sur le bouton ⓘ. Sans données (`stats` nul) :
    // comportement d'avant, la ligne ouvre le panneau d'infos.
    final opensAttackSheet = stats != null;
    final semanticsLabel = StringBuffer(
      opensAttackSheet
          ? l10n.characterEquippedWeaponsCardAttackRollSemantics(
              item.name,
              SignedModifierFormatter.format(stats.attackBonus),
            )
          : l10n.characterEquippedWeaponsCardSemanticsLabel(item.name),
    );
    if (damage != null) semanticsLabel.write(', $damage');
    if (properties.isNotEmpty) {
      semanticsLabel.write(', ${properties.join(', ')}');
    }
    if (range != null) {
      semanticsLabel.write(
        l10n.characterEquippedWeaponsCardSemanticsRangeSuffix(range),
      );
    }
    final infusionName = this.infusionName;
    if (infusionName != null) {
      semanticsLabel.write(
        ', ${l10n.characterInventoryItemCardInfusedLabel(infusionName)}',
      );
    }

    void openInfoPanel() => showItemInfoPanel(
      context,
      item: item,
      onUseItem: (_) {},
      onToggleEquipped: (_) {},
      onToggleAttuned: (_) {},
      attunedCount: 0,
      readOnly: true,
      weaponAttackBonus: attackBonus,
      weaponDamageModifier: damageModifier,
      weaponStats: stats,
    );

    // Le bouton ⓘ est un nœud sémantique distinct : seule la ligne (pas la
    // ligne + ⓘ) exclut la sémantique de ses enfants.
    final row = Semantics(
      container: true,
      button: opensAttackSheet,
      excludeSemantics: true,
      label: semanticsLabel.toString(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          // Jamais bridé par une lecture seule : la feuille d'attaque n'écrit
          // rien (même principe que `RollDamageLink`).
          onTap: opensAttackSheet
              ? () => showWeaponAttackSheet(
                  context,
                  weaponName: item.name,
                  stats: stats,
                  situation: attackSituation,
                  infusionName: infusionName,
                )
              : openInfoPanel,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AccentIconBadge(
                  icon: InventoryCategoryRules.iconFor('arme'),
                  color: InventoryCategoryRules.colorFor('arme'),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.body(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (dice != null) ...[
                            const SizedBox(width: AppSpacing.xs),
                            DiceTypeBadge(
                              sides: dice.sides,
                              label: '${dice.count}d${dice.sides}',
                            ),
                          ],
                        ],
                      ),
                      if (attackBonus != null)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.characterEquippedWeaponsCardAttackLabel,
                              style: AppTypography.body(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              SignedModifierFormatter.format(attackBonus),
                              style: AppTypography.body(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      if (damage != null)
                        Text(
                          damage,
                          style: AppTypography.body(
                            fontSize: 13,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      if (stats?.proficiency == WeaponProficiencyStatus.unknown)
                        Text(
                          l10n.characterEquippedWeaponsCardProficiencyUnknown,
                          style: AppTypography.body(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      // Ticket Project #7 #375 (lève D93) : critère
                      // d'acceptation "affichée sur Perso/Apt./Sac" — voir
                      // aussi `character_inventory_item_card.dart` (onglet
                      // "Sac").
                      if (infusionName != null)
                        Text(
                          l10n.characterInventoryItemCardInfusedLabel(
                            infusionName,
                          ),
                          style: AppTypography.body(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accentVioletDark,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!opensAttackSheet) return row;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: row),
        // ⓘ en bout de ligne, aligné en haut : le panneau d'infos en lecture
        // seule (patron `CheckableOptionTile.onInfo`).
        SizedBox(
          width: 44,
          height: 44,
          child: IconButton(
            key: ValueKey('weaponInfoButton-${item.id}'),
            tooltip: l10n.characterEquippedWeaponsCardDetailsTooltip(item.name),
            padding: EdgeInsets.zero,
            onPressed: openInfoPanel,
            icon: const Icon(
              Icons.info_outline_rounded,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmptyWeapons extends StatelessWidget {
  const _EmptyWeapons();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.characterEquippedWeaponsCardEmptyTitle,
          style: AppTypography.body(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        Text(
          l10n.characterEquippedWeaponsCardEmptyDescription,
          style: AppTypography.body(fontSize: 12, color: AppColors.textMuted),
        ),
      ],
    );
  }
}
