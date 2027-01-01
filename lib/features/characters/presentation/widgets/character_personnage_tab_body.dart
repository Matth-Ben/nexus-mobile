import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/tap_target_extender.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/armor_proficiency_rules.dart';
import '../../domain/armor_slot_rules.dart';
import '../../domain/character_detail.dart';
import '../../domain/proficiency_bonus.dart';
import '../../domain/saving_throw_calculator.dart';
import '../../domain/weapon_attack_profile.dart';
import '../../domain/weapon_attack_situation.dart';
import '../../domain/weapon_slot.dart';
import 'character_adventures_card.dart';
import 'character_class_pills_row.dart';
import 'character_classes_sheet.dart';
import 'character_equipped_weapons_card.dart';
import 'character_pact_weapon_card.dart';
import 'character_radial_vitals_hub.dart';
import 'character_ready_spells_card.dart';
import 'character_rest_and_conditions_row.dart';
import 'character_saving_throws_card.dart';
import 'character_stat_pills_row.dart';
import 'dice_roll_sheet.dart';
import 'spell_action_sheet.dart';

/// Contenu de l'onglet "Personnage" — composite radial (ticket Project #7
/// #340) : identité/PV/caractéristiques ([CharacterRadialVitalsHub]), rangée
/// de statistiques ([CharacterStatPillsRow]), ligne Repos/États
/// ([CharacterRestAndConditionsRow]), jets de sauvegarde
/// ([CharacterSavingThrowsCard]), armes équipées
/// ([CharacterEquippedWeaponsCard]), arme de pacte ([CharacterPactWeaponCard],
/// si Pacte de la lame), sorts prêts ([CharacterReadySpellsCard], si contenu) et
/// aventures ([CharacterAdventuresCard], si contenu).
///
/// Extrait en composant public (ticket Project #7 #361) : seul point de
/// vérité désormais pour cet onglet, réutilisé À L'IDENTIQUE (hors
/// interactions d'écriture) par la fiche authentifiée
/// (`character_detail_screen.dart`) ET la vue partagée/MJ en lecture seule
/// d'un AUTRE joueur (`shared_character_view_screen.dart`) — plus de risque
/// de redivergence entre les deux systèmes d'affichage.
///
/// Callbacks d'ÉCRITURE rendus nullables ([onTapLevelUp],
/// [onTapToggleInspiration], [onTapAdjustArmorClass], [onChangePactWeapon],
/// [onCastSpell]/[onTogglePrepared] pour les sorts prêts, et via
/// [CharacterRestAndConditionsRow] [onTapRest]/[onTapConditions]) :
/// `null` en vue partagée/MJ, où aucune de ces actions ne doit être
/// accessible (décision de Matthias du 17/12/2026). Callbacks de LECTURE/
/// CONSULTATION toujours câblés dans les deux contextes : le jet de dé des
/// cercles de caractéristiques/jets de sauvegarde (internes à
/// [CharacterRadialVitalsHub]/[CharacterSavingThrowsCard], aucune écriture en
/// base) et [onTapInitiative] (porté par [CharacterStatPillsRow]) restent
/// donc TOUJOURS actifs, y compris en vue partagée — un MJ ou un coéquipier
/// peut lancer un jet à la place du joueur.
///
/// [onTapPortrait]/[onTapAdjustHp] restent des [VoidCallback] non-nullables
/// (pas de changement de signature par rapport à [CharacterRadialVitalsHub],
/// voir sa documentation de classe) : la vue partagée/MJ passe simplement un
/// no-op pour [onTapPortrait] (pas de zoom portrait en lecture seule, hors
/// périmètre) et [hpActionsDisabled] à `true` pour désactiver la pastille PV
/// (même mécanisme que la fiche authentifiée pendant un repos en cours).
class CharacterPersonnageTabBody extends StatelessWidget {
  const CharacterPersonnageTabBody({
    required this.vitalsDetail,
    required this.onTapPortrait,
    required this.onTapAdjustHp,
    required this.hpActionsDisabled,
    required this.onTapEquipment,
    required this.onTapHistory,
    required this.onTapManageSpells,
    this.onTapLevelUp,
    this.onTapToggleInspiration,
    this.onTapConditions,
    this.onTapAdjustArmorClass,
    this.onTapRest,
    this.onChangePactWeapon,
    this.onSetActiveWeaponSlot,
    this.pactWeaponActionsDisabled = false,
    this.onCastSpell,
    this.onTogglePrepared,
    this.spellActionsDisabled = false,
    this.readOnly = false,
    super.key,
  });

  /// État PV/conditions optimiste local déjà fusionné (voir
  /// `character_detail_screen.dart::_CharacterDetailScreenState._effectiveDetail`
  /// côté fiche authentifiée ; la fiche serveur brute côté vue partagée/MJ,
  /// aucun état optimiste local n'existe pour la fiche d'un autre joueur) —
  /// utilisé pour TOUT le contenu de cet onglet depuis le composite radial
  /// (ticket Project #7 #340), qui mêle désormais identité/PV/
  /// caractéristiques/états dans un seul widget.
  final CharacterDetail vitalsDetail;

  final VoidCallback onTapPortrait;
  final VoidCallback onTapAdjustHp;

  /// Ouvre la feuille "Classes & niveaux" puis déclenche la montée de niveau
  /// (voir `showCharacterClassesSheet`) — `null` en vue partagée/MJ : le
  /// bouton "MONTER DE NIVEAU" n'est alors pas rendu dans cette feuille (voir
  /// sa documentation de classe), mais l'ouverture de la feuille elle-même
  /// (tap sur la bulle de niveau/`CharacterClassPillsRow`) reste TOUJOURS
  /// active — une pure consultation.
  final VoidCallback? onTapLevelUp;

  /// Tuile "Inspiration" (`CharacterStatPillsRow`) — `null` en vue
  /// partagée/MJ (écriture `setInspiration`, voir
  /// `character_detail_screen.dart::_toggleInspiration`).
  final VoidCallback? onTapToggleInspiration;

  /// Zone d'état (P6) — voir `CharacterRestAndConditionsRow.onTapConditions`.
  /// `null` en vue partagée/MJ (écriture des conditions d'un autre
  /// personnage).
  final VoidCallback? onTapConditions;

  /// Tuile "CA" (`CharacterStatPillsRow`) — ouvre
  /// `armor_class_bonus_sheet.dart` côté fiche authentifiée. `null` en vue
  /// partagée/MJ (écriture `setArmorClassBonus`).
  final VoidCallback? onTapAdjustArmorClass;

  /// Voir `CharacterRestAndConditionsRow.onTapRest`. `null` en vue
  /// partagée/MJ (aucune feuille de repos à ouvrir pour la fiche d'un autre
  /// joueur) — grise visuellement `RestButton` sans le retirer.
  final VoidCallback? onTapRest;

  /// Voir `character_detail_screen.dart::_CharacterDetailScreenState._isApplyingRest`
  /// côté fiche authentifiée ; `true` en permanence côté vue partagée/MJ
  /// (aucun ajustement PV possible pour la fiche d'un autre joueur).
  final bool hpActionsDisabled;

  /// Ouvre la feuille de choix de la forme de l'arme de pacte (Pacte de la
  /// lame) — `null` en vue partagée/MJ : combiné à [readOnly] propagé à
  /// `CharacterPactWeaponCard`, le bouton "Choisir une forme"/"Changer de
  /// forme" n'est alors pas rendu du tout (voir sa documentation de classe).
  final VoidCallback? onChangePactWeapon;

  /// Lien "Prendre en main" de [CharacterEquippedWeaponsCard] (ticket
  /// Project #7 #369) — voir `CharacterEquippedWeaponsCard.onSetActiveSlot`,
  /// même callback partagé que le futur bouton "Échanger" de l'onglet
  /// "Équip.". `null` masque le lien (vue partagée/MJ en lecture seule,
  /// même convention que [onChangePactWeapon]) ; le badge "EN MAIN", lui,
  /// reste TOUJOURS affiché (pure information, voir
  /// `CharacterEquippedWeaponsCard.activeSlot`).
  final ValueChanged<WeaponSlot>? onSetActiveWeaponSlot;

  /// Voir `character_detail_screen.dart::_CharacterDetailScreenState._isWritingInventory`
  /// — même verrou que l'onglet "Inventaire" côté fiche authentifiée (dont la
  /// carte « Arme de pacte » est issue), pas un nouveau garde-fou dédié. Sans
  /// effet en vue partagée/MJ ([readOnly]).
  final bool pactWeaponActionsDisabled;

  /// Lien « Équipement › » de `CharacterEquippedWeaponsCard` (ticket #416) :
  /// ouvre l'onglet « Équip. » (voir `CharacterDetailTab`), dans les deux
  /// contextes : une pure navigation de consultation, jamais une écriture.
  final VoidCallback onTapEquipment;

  /// Bouton "Histoire" (`HistoryButton`, ticket Project #7 #368, chantier
  /// "Fiche V3") de `CharacterRestAndConditionsRow`, à côté du bouton
  /// "Repos" — ouvre `showCharacterStoryScreen`
  /// (`character_story_screen.dart`). Contrairement aux callbacks d'ÉCRITURE
  /// ci-dessus, non-nullable : TOUJOURS câblé, dans les deux contextes
  /// (authentifié ET vue partagée/MJ en lecture seule), l'Histoire d'un
  /// personnage restant consultable en lecture seule comme elle l'était déjà
  /// avant ce chantier (ancien onglet "Histoire" de `CharacterDetailTab`).
  final VoidCallback onTapHistory;

  /// Lien "Gérer ›" de [CharacterReadySpellsCard] (ticket Project #7 #369) —
  /// bascule l'onglet actif sur "Sorts" (voir [CharacterDetailTab]), dans
  /// les deux contextes : même convention que [onTapEquipment]/[onTapHistory],
  /// une pure navigation de consultation, jamais une écriture.
  final VoidCallback onTapManageSpells;

  /// Bouton doré et panneau « Infos » de [CharacterReadySpellsCard] (ticket
  /// Project #7 #420) : mêmes callbacks et même verrou que
  /// `CharacterSpellsTabBody`. `null` en vue partagée/MJ : aucun lancer.
  final CastSpellCallback? onCastSpell;
  final ToggleSpellFlagCallback? onTogglePrepared;
  final bool spellActionsDisabled;

  /// `true` en vue partagée/MJ de la fiche d'UN AUTRE joueur (ticket Project
  /// #7 #361) — propagé à `CharacterPactWeaponCard`/`CharacterAdventuresCard`
  /// (masque leurs boutons d'écriture respectifs, voir leur documentation de
  /// classe respective).
  final bool readOnly;

  void _openClassesSheet(BuildContext context) {
    showCharacterClassesSheet(
      context,
      detail: vitalsDetail,
      onTapLevelUp: onTapLevelUp,
    );
  }

  /// Bouclier équipé, sa part de la CA affichée et sa maîtrise (évaluée sur la
  /// fiche du propriétaire seulement, comme l'onglet « Sac »).
  List<EquippedShield> _equippedShields() {
    final items = [
      for (final item in vitalsDetail.inventory)
        if (item.equipped && ArmorSlotRules.slotOf(item) == ArmorSlot.shield)
          item,
    ];
    if (items.isEmpty) return const [];
    final armorClass = vitalsDetail.armorClassBreakdown;
    final proficiencies = readOnly
        ? null
        : ArmorProficiencyProfile.fromDetail(vitalsDetail);
    return [
      for (final item in items)
        (
          item: item,
          armorClassBonus: armorClass.shieldBonusOf(item.id),
          notProficient:
              proficiencies != null &&
              ArmorProficiencyRules.isNotProficient(item, proficiencies),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final proficiencyBonus = ProficiencyBonusRules.forTotalLevel(
      vitalsDetail.totalLevel,
    );
    final savingThrows = SavingThrowCalculator.computeAll(
      abilityScores: vitalsDetail.abilityScores,
      proficientAbilities: vitalsDetail.primarySavingThrowProficiencies,
      proficiencyBonus: proficiencyBonus,
    );

    // Blocs dont la zone de toucher dépasse le dessin.
    final head = [
      if (vitalsDetail.classes.length > 1)
        CharacterClassPillsRow(
          classes: vitalsDetail.classes,
          onTap: () => _openClassesSheet(context),
        ),
      CharacterStatPillsRow(
        speed: vitalsDetail.speed,
        armorClass: vitalsDetail.armorClass,
        armorClassBonus: vitalsDetail.armorClassBonus,
        initiative: vitalsDetail.initiative,
        inspiration: vitalsDetail.inspiration,
        onTapInspiration: onTapToggleInspiration,
        onTapInitiative: () => showDiceRollSheet(
          context,
          label: AppLocalizations.of(context)!.characterDetailInitiativeLabel,
          modifier: vitalsDetail.initiative,
        ),
        onTapArmorClass: onTapAdjustArmorClass,
      ),
      CharacterRadialVitalsHub(
        detail: vitalsDetail,
        onTapPortrait: onTapPortrait,
        onTapAdjustHp: onTapAdjustHp,
        onTapClasses: () => _openClassesSheet(context),
        hpActionsDisabled: hpActionsDisabled,
      ),
      CharacterRestAndConditionsRow(
        conditions: vitalsDetail.conditions,
        onTapConditions: onTapConditions,
        onTapRest: hpActionsDisabled ? null : onTapRest,
        onTapHistory: onTapHistory,
      ),
      CharacterSavingThrowsCard(results: savingThrows),
    ];
    final cards = [
      CharacterEquippedWeaponsCard(
        weapons: vitalsDetail.inventory
            .where((i) => i.isWeapon && i.equipped)
            .toList(),
        shields: _equippedShields(),
        abilityScores: vitalsDetail.abilityScores,
        proficiencyBonus: proficiencyBonus,
        weaponProficiencyNames: vitalsDetail.weaponProficiencyNames,
        activeSlot: vitalsDetail.activeWeaponSlot,
        onSetActiveSlot: onSetActiveWeaponSlot,
        onTapEquipment: onTapEquipment,
        // Ticket Project #7 #375 (lève D93) : critère d'acceptation
        // "affichée sur Perso/Apt./Sac" — voir aussi
        // `character_inventory_item_card.dart` (onglet "Sac").
        infusedItemNames: {
          for (final infusion in vitalsDetail.knownInfusions)
            if (infusion.assignedInventoryItemId != null)
              infusion.assignedInventoryItemId!: infusion.name,
        },
        attackProfile: WeaponAttackProfile.fromDetail(vitalsDetail),
        // Ticket Project #7 #378 : bouclier, états actifs et armure non
        // maîtrisée (fiche du propriétaire seulement, comme l'onglet Sac)
        // pour la feuille de jet d'attaque.
        attackSituation: WeaponAttackSituation.fromDetail(
          vitalsDetail,
          evaluateArmorProficiency: !readOnly,
        ),
      ),
      if (vitalsDetail.hasBladePact)
        CharacterPactWeaponCard(
          weapon: vitalsDetail.pactWeapon,
          hasCursedBlade: vitalsDetail.hasCursedBladeSubclass,
          onChangeForm: pactWeaponActionsDisabled ? null : onChangePactWeapon,
          readOnly: readOnly,
        ),
      if (CharacterReadySpellsCard.hasContent(vitalsDetail))
        CharacterReadySpellsCard(
          detail: vitalsDetail,
          onTapManage: onTapManageSpells,
          onCastSpell: onCastSpell,
          onTogglePrepared: onTogglePrepared,
          actionsDisabled: spellActionsDisabled,
        ),
      // `CharacterAppearanceCard` (7 champs Sexe/Âge/Taille/Poids/Yeux/
      // Peau/Cheveux) n'est plus insérée ici depuis le recettage
      // direction-artistique du 13/09 — absente de la maquette actuelle de
      // cet onglet. Réintégrée dans l'onglet "Histoire" à la place (voir
      // `character_story_tab_body.dart`), pas perdue pour le propriétaire :
      // seul ce point d'insertion précis, propre à l'onglet "Personnage",
      // est retiré.
      if (CharacterAdventuresCard.hasContent(vitalsDetail))
        CharacterAdventuresCard(detail: vitalsDetail, readOnly: readOnly),
    ];

    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.pageBottom),
      children: [
        // Hôte commun, marges et écarts compris : classes, pastille de PV,
        // Repos, Histoire, états et « + », plus petits que 44, prennent leur
        // zone de toucher autour d'eux.
        TapTargetHost(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageSide,
              AppSpacing.pageTop,
              AppSpacing.pageSide,
              AppSpacing.blockGap,
            ),
            child: _blocks(head),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageSide),
          child: _blocks(cards),
        ),
      ],
    );
  }

  static Widget _blocks(List<Widget> blocks) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.blockGap,
    children: blocks,
  );
}
