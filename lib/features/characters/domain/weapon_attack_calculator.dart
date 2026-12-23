import 'dart:math' as math;

import '../../character_creation/domain/ability_score_rules.dart';
import 'character_inventory_item.dart';
import 'custom_item_enrichment.dart';
import 'dice_notation_parser.dart';
import 'dice_roller.dart';
import 'french_name_singularizer.dart';
import 'pact_weapon_rules.dart';
import 'weapon_attack_profile.dart';
import 'weapon_proficiency_category_rules.dart';

/// Calcul pur du bonus d'attaque (`+n` ajouté au d20 pour toucher) et du
/// modificateur de dégâts (`+n` ajouté au(x) dé(s) de dégâts) d'une arme —
/// même gabarit que `armor_class_calculator.dart::ArmorClassCalculator`/
/// `weapon_slot_rules.dart::WeaponSlotRules`.
///
/// Règles 5e couvertes :
/// - Attaque = d20 + modificateur de caractéristique + bonus de maîtrise (si
///   le personnage est compétent avec cette arme, voir [isProficient]).
/// - Dégâts = dé(s) de l'arme + le MÊME modificateur de caractéristique,
///   jamais le bonus de maîtrise (voir [abilityModifierFor], réutilisé tel
///   quel par les deux calculs — pas de fonction "damageModifier" séparée).
/// - Caractéristique utilisée (voir [_abilityChoice], Arts martiaux
///   seulement sans armure ni bouclier) : Dextérité pour
///   une arme à distance (propriété « munitions(...) ») et pour le Filet
///   (E5, ticket Project #7 #378), le meilleur de Force et Dextérité pour une
///   arme « finesse » (y compris le Dard), Force pour une arme de corps à
///   corps sans « finesse » (y compris « lancer »/thrown, ex. javeline,
///   hachette) — sauf Arts martiaux du Moine (E2, [WeaponAttackProfile
///   .monkLevel]) : le meilleur des deux avec une arme de moine (Épée
///   courte, ou arme courante de corps à corps sans « à deux mains » ni
///   « lourde »).
/// - Style Archerie (E4, [WeaponAttackProfile.hasArchery]) : +2 à
///   l'attaque (jamais aux dégâts) d'une arme à distance — propriété
///   « munitions », Dard ou Filet ; jamais une arme de corps à corps lancée
///   (dague, javeline...).
/// - Infusions d'Artificier posées sur l'arme (E3,
///   [WeaponAttackProfile.infusedItemNames]) : Arme améliorée +1 (+2 dès
///   Artificier niveau 10), Arme radieuse/rayonnante +1, Arme
///   boomerang/de retour +1, Tir répété +1, à l'attaque ET aux dégâts, comme
///   un bonus magique.
///
/// Armes personnalisées (P7 PR 2b, [statsFor]) : en plus de ce qui précède,
/// le bonus magique (`custom_magic_bonus`, 0..3) s'ajoute à l'attaque ET aux
/// dégâts (jamais la maîtrise aux dégâts), suspendu si l'objet requiert
/// l'harmonisation sans l'être ; la caractéristique suit `custom_weapon_range`
/// (Force au corps à corps ET quand la portée n'est pas précisée, Dextérité à
/// distance) sauf propriété « munitions » (Dextérité) ou « finesse » (la
/// meilleure des deux) ; la maîtrise se déduit de `custom_weapon_category`
/// seule (jamais du nom, texte libre) et reste **non évaluée** si elle n'est
/// pas renseignée.
///
/// Non couvert (aucune donnée disponible côté catalogue, `items.rarity`
/// toujours vide, vérifié) : bonus d'enchantement d'une arme magique du
/// **catalogue** (+1/+2) — uniquement le modificateur de caractéristique
/// standard est calculable pour elles aujourd'hui.
abstract final class WeaponAttackCalculator {
  /// `true` si le personnage est compétent avec l'arme [weaponName], d'après
  /// [proficiencyTokens] (`CharacterDetail.weaponProficiencyNames` : tokens
  /// de catégorie 'courantes'/'martiales' et/ou noms d'armes spécifiques,
  /// parfois au pluriel, ex. « épées courtes »).
  ///
  /// [weaponProperties] (déjà normalisées via [PactWeaponRules.normalize] en
  /// interne) : toujours compétent sans condition si elles contiennent
  /// « naturelle » (griffes/cornes/sabots..., voir
  /// `character_creation/domain/race_option.dart::RaceOption
  /// .naturalWeaponItemId`) — on est toujours compétent avec ses propres
  /// armes naturelles, indépendamment des maîtrises d'armes réelles du
  /// personnage ([proficiencyTokens]). Vide par défaut : aucun appelant
  /// existant avant l'introduction de ce paramètre n'a besoin de ce
  /// comportement spécial.
  ///
  /// [weaponCategory] (`'courante'`/`'guerre'`/`null`,
  /// `weapon_properties.weapon_category` — voir
  /// `CharacterInventoryWeaponProperties.weaponCategory`) : décision de
  /// Matthias du 03/12/2026 (ticket Project #7 « Nexus : objets filtrés par
  /// édition et armes classées par donnée », volet 2b) — quand renseigné,
  /// prend le pas sur [WeaponProficiencyCategoryRules] (nom français) pour
  /// les tokens `'courantes'`/`'martiales'`, afin qu'une arme 2024 renommée
  /// garde son bonus de maîtrise même si son nom ne correspond plus à la
  /// liste codée en dur. `null` par défaut : retombe sur le nom, inchangé —
  /// c'est le seul cas d'une arme personnalisée au nom libre, sans ligne
  /// catalogue (voir `weapon_attack_calculator_characterization_test.dart`,
  /// groupe « arme personnalisée au nom libre »), jamais deviné autrement.
  static bool isProficient({
    required String weaponName,
    required List<String> proficiencyTokens,
    List<String> weaponProperties = const <String>[],
    String? weaponCategory,
  }) {
    if (weaponProperties.any(
      (property) => PactWeaponRules.normalize(property) == 'naturelle',
    )) {
      return true;
    }

    final normalizedWeaponName = FrenchNameSingularizer.singularize(
      PactWeaponRules.normalize(weaponName),
    );

    for (final token in proficiencyTokens) {
      final normalizedToken = PactWeaponRules.normalize(token);
      if (FrenchNameSingularizer.singularize(normalizedToken) ==
          normalizedWeaponName) {
        return true;
      }

      if (normalizedToken == 'courantes' &&
          _isCommon(weaponName: weaponName, weaponCategory: weaponCategory)) {
        return true;
      }

      if (normalizedToken == 'martiales' &&
          _isMartial(weaponName: weaponName, weaponCategory: weaponCategory)) {
        return true;
      }
    }

    return false;
  }

  /// `true` si l'arme [weaponName] est courante — par [weaponCategory]
  /// (donnée, voir [isProficient]) si renseignée, sinon par nom
  /// ([WeaponProficiencyCategoryRules], seule source pour une arme sans
  /// ligne catalogue).
  static bool _isCommon({
    required String weaponName,
    required String? weaponCategory,
  }) {
    if (weaponCategory != null) {
      return weaponCategory == CustomWeaponCategories.common;
    }
    return WeaponProficiencyCategoryRules.isCommon(weaponName);
  }

  /// Même principe que [_isCommon], pour les armes de guerre.
  static bool _isMartial({
    required String weaponName,
    required String? weaponCategory,
  }) {
    if (weaponCategory != null) {
      return weaponCategory == CustomWeaponCategories.martial;
    }
    return WeaponProficiencyCategoryRules.isMartial(weaponName);
  }

  /// Maîtrise d'une arme **personnalisée** d'après sa catégorie
  /// ([weaponCategory] : `courante`/`guerre`, `null` = non renseignée). Mêmes
  /// jetons de catégorie que [isProficient] ('courantes' -> courante,
  /// 'martiales' -> de guerre) ; `unknown` si la catégorie est absente
  /// (jamais devinée). Le nom de l'objet n'est pas comparé (texte libre).
  static WeaponProficiencyStatus customProficiency({
    required String? weaponCategory,
    required List<String> proficiencyTokens,
    List<String> weaponProperties = const <String>[],
  }) {
    if (weaponProperties.any(
      (property) => PactWeaponRules.normalize(property) == 'naturelle',
    )) {
      return WeaponProficiencyStatus.proficient;
    }
    final expectedToken = switch (weaponCategory) {
      CustomWeaponCategories.common => 'courantes',
      CustomWeaponCategories.martial => 'martiales',
      _ => null,
    };
    if (expectedToken == null) return WeaponProficiencyStatus.unknown;
    final proficient = proficiencyTokens.any(
      (token) => PactWeaponRules.normalize(token) == expectedToken,
    );
    return proficient
        ? WeaponProficiencyStatus.proficient
        : WeaponProficiencyStatus.notProficient;
  }

  /// Attaque et dégâts complets de [item] (arme du catalogue ou objet
  /// personnalisé de type arme, voir [CharacterInventoryItem.isWeapon]), ou
  /// `null` si ce n'est pas une arme, ou une arme sans dé de dégâts connu —
  /// sauf le Filet, qui n'inflige aucun dégât (RAW) mais garde un jet
  /// d'attaque : stat « attaque seule » ([WeaponAttackStats.isAttackOnly]).
  ///
  /// [profile] : styles de combat, niveaux de Moine/Artificier et infusions
  /// du personnage (voir [WeaponAttackProfile]) — neutre par défaut.
  ///
  /// Le bonus magique n'est lu que pour une arme personnalisée
  /// (`custom_magic_bonus`, suspendu sans harmonisation requise) : aucune
  /// donnée d'enchantement pour une arme du catalogue (voir la documentation
  /// de classe).
  static WeaponAttackStats? statsFor({
    required CharacterInventoryItem item,
    required Map<String, int> abilityScores,
    required List<String> proficiencyTokens,
    required int proficiencyBonus,
    WeaponAttackProfile profile = WeaponAttackProfile.none,
  }) {
    final weapon = item.weaponProperties;
    if (!item.isWeapon || weapon == null) return null;
    final isNet = _isNet(item.name);
    final damageDice = weapon.damageDice;
    if (damageDice == null && !isNet) return null;

    final properties = weapon.properties;
    final normalized = [
      for (final property in properties) PactWeaponRules.normalize(property),
    ];
    final weaponRange = item.isCustom ? item.customWeaponRange : null;
    final isRanged =
        normalized.any((property) => property.startsWith('munitions')) ||
        isNet ||
        _isDart(item.name) ||
        weaponRange == CustomWeaponRanges.ranged;
    final isHeavy = normalized.contains('lourde');
    final isTwoHanded = normalized.any(
      (property) => property == 'a deux mains' || property == 'deux mains',
    );
    final isLight = normalized.contains('legere');
    final isThrown = normalized.any(
      (property) => property.startsWith('lancer'),
    );

    final monkWeapon =
        profile.hasMartialArts &&
        _isMonkWeapon(
          item: item,
          isRanged: isRanged,
          isHeavy: isHeavy,
          isTwoHanded: isTwoHanded,
          isLight: isLight,
          weaponCategory: weapon.weaponCategory,
          edition2024: profile.is2024,
        );
    final choice = _abilityChoice(
      normalizedProperties: normalized,
      weaponRange: weaponRange,
      isNet: isNet,
      martialArts: monkWeapon,
    );
    final abilityModifier = _modifierOf(choice, abilityScores);

    final WeaponProficiencyStatus proficiency;
    if (item.isCustom) {
      proficiency = customProficiency(
        weaponCategory: item.customWeaponCategory,
        proficiencyTokens: proficiencyTokens,
        weaponProperties: properties,
      );
    } else {
      proficiency =
          isProficient(
            weaponName: item.name,
            proficiencyTokens: proficiencyTokens,
            weaponProperties: properties,
            weaponCategory: weapon.weaponCategory,
          )
          ? WeaponProficiencyStatus.proficient
          : WeaponProficiencyStatus.notProficient;
    }
    final proficiencyApplied = proficiency == WeaponProficiencyStatus.proficient
        ? proficiencyBonus
        : 0;

    final magicSuspended = item.isCustom && item.isMagicBonusSuspended;
    final magic = item.isCustom && !magicSuspended ? item.magicBonus : 0;

    final infusionName = profile.infusedItemNames[item.id];
    final infusionBonus = infusionName == null
        ? 0
        : infusionBonusFor(
            infusionName,
            artificerLevel: profile.artificerLevel,
          );

    final archery = isRanged && profile.hasArchery ? archeryBonus : 0;

    final parsedDice = damageDice == null
        ? null
        : DiceNotationParser.parse(damageDice);
    final fixedDamage = parsedDice == null && damageDice != null
        ? int.tryParse(damageDice.trim())
        : null;

    return WeaponAttackStats(
      attackBonus:
          abilityModifier +
          proficiencyApplied +
          magic +
          infusionBonus +
          archery,
      damageModifier: abilityModifier + magic + infusionBonus,
      magicBonus: magic,
      magicBonusSuspended: magicSuspended,
      suspendedMagicBonus: magicSuspended ? item.magicBonus : 0,
      proficiency: proficiency,
      rangeUnspecified:
          item.isCustom &&
          item.customWeaponRange == null &&
          !choice.best &&
          choice.ability == WeaponAttackAbility.strength,
      ability: _resolvedAbility(choice, abilityScores),
      abilityModifier: abilityModifier,
      abilityReason: _effectiveReason(choice, abilityScores),
      proficiencyBonusApplied: proficiencyApplied,
      infusionName: infusionBonus == 0 ? null : infusionName,
      infusionBonus: infusionBonus,
      archeryBonus: archery,
      damageDice: parsedDice,
      fixedDamage: fixedDamage,
      versatileDice: _versatileDice(normalized),
      damageType: weapon.damageType,
      isRanged: isRanged,
      isThrown: isThrown,
      isHeavy: isHeavy,
      isLight: isLight,
      isNet: isNet,
      offHandEligible: isLight && !isRanged,
      hasTwoWeaponFighting: profile.hasTwoWeaponFighting,
    );
  }

  /// Bonus du style de combat Archerie (attaque d'une arme à distance).
  static const int archeryBonus = 2;

  /// Bonus d'attaque ET de dégâts d'une infusion d'Artificier posée sur une
  /// arme (E3, ticket Project #7 #378), d'après son nom (FR du catalogue
  /// DeepCore — « Arme radieuse », « Arme boomerang » — ou variantes de
  /// traduction « Arme rayonnante »/« Arme de retour », et noms anglais) ; 0
  /// pour toute autre infusion (ex. « Défense améliorée », qui ne s'applique
  /// pas à une arme). Arme améliorée : +2 à partir du niveau 10
  /// d'Artificier ([artificerLevel]), +1 avant.
  static int infusionBonusFor(
    String infusionName, {
    required int artificerLevel,
  }) {
    final key = PactWeaponRules.normalize(infusionName);
    if (_enhancedWeaponInfusions.contains(key)) {
      return artificerLevel >= 10 ? 2 : 1;
    }
    if (_plusOneWeaponInfusions.contains(key)) return 1;
    return 0;
  }

  static const Set<String> _enhancedWeaponInfusions = {
    'arme amelioree',
    'enhanced weapon',
  };

  static const Set<String> _plusOneWeaponInfusions = {
    'arme radieuse',
    'arme rayonnante',
    'radiant weapon',
    'arme boomerang',
    'arme de retour',
    'returning weapon',
    'tir repete',
    'repeating shot',
  };

  /// Formule de dégâts d'une arme selon les options de la feuille de jet
  /// d'attaque (ticket Project #7 #378), ou `null` si [stats] n'a ni dé ni
  /// dégâts fixes (Filet : attaque seule) :
  /// - [twoHanded] : dé « polyvalente(…) » au lieu du dé de base — ignoré
  ///   pour une arme non polyvalente.
  /// - [offHand] : attaque bonus de la main secondaire (arme de corps à
  ///   corps légère, [WeaponAttackStats.offHandEligible], ignoré sinon) —
  ///   modificateur de caractéristique retiré s'il est positif, sauf style
  ///   Combat à deux armes ; un modificateur négatif reste ; bonus magique et
  ///   d'infusion conservés.
  /// - [critical] : nombre de dés doublé, modificateurs une seule fois ;
  ///   jamais de doublement pour des dégâts fixes (Sarbacane « 1 »).
  ///
  /// Jamais le bonus de maîtrise ni Archerie aux dégâts.
  static WeaponDamageFormula? damageFormula(
    WeaponAttackStats stats, {
    bool twoHanded = false,
    bool offHand = false,
    bool critical = false,
  }) {
    final twoHandedApplied = twoHanded && stats.versatileDice != null;
    final dice = twoHandedApplied ? stats.versatileDice : stats.damageDice;
    final fixed = stats.fixedDamage;
    if (dice == null && fixed == null) return null;

    final offHandApplied = offHand && stats.offHandEligible;
    final dropsAbility =
        offHandApplied &&
        !stats.hasTwoWeaponFighting &&
        stats.abilityModifier > 0;
    final modifier =
        (dropsAbility ? 0 : stats.abilityModifier) +
        stats.magicBonus +
        stats.infusionBonus;

    if (dice == null) {
      return WeaponDamageFormula(
        modifier: modifier,
        fixedDamage: fixed,
        damageType: stats.damageType,
        offHand: offHandApplied,
      );
    }
    return WeaponDamageFormula(
      diceCount: critical ? dice.count * 2 : dice.count,
      diceSides: dice.sides,
      modifier: modifier,
      damageType: stats.damageType,
      diceDoubled: critical,
      twoHanded: twoHandedApplied,
      offHand: offHandApplied,
    );
  }

  /// Modificateur de caractéristique applicable à une arme dont les
  /// propriétés sont [weaponProperties] — voir [_abilityChoice]. Score
  /// par défaut de 10 (modificateur nul) si absent de [abilityScores], même
  /// repli que `ArmorClassCalculator`. Réutilisé tel quel pour le bonus
  /// d'attaque ([attackBonus]) et le modificateur de dégâts (un seul calcul,
  /// pas deux fonctions distinctes).
  ///
  /// [weaponName] : seul le Filet en dépend (Dextérité, E5) ; sans nom, une
  /// arme sans « munitions » ni « finesse » reste en Force. N'applique pas
  /// Arts martiaux (voir [statsFor] et [WeaponAttackProfile]).
  static int abilityModifierFor({
    required List<String> weaponProperties,
    required Map<String, int> abilityScores,
    String? weaponRange,
    String? weaponName,
  }) {
    return _modifierOf(
      _abilityChoice(
        normalizedProperties: [
          for (final property in weaponProperties)
            PactWeaponRules.normalize(property),
        ],
        weaponRange: weaponRange,
        isNet: weaponName != null && _isNet(weaponName),
        martialArts: false,
      ),
      abilityScores,
    );
  }

  /// Bonus d'attaque complet (`+n` ajouté au d20 pour toucher) : modificateur
  /// de caractéristique ([abilityModifierFor]) plus [proficiencyBonus] si le
  /// personnage est compétent avec cette arme ([isProficient]), sinon le
  /// modificateur seul. Version réduite de [statsFor] (ni style de combat,
  /// ni Arts martiaux, ni infusion).
  ///
  /// [weaponCategory] : voir [isProficient], simplement transmis tel quel.
  static int attackBonus({
    required String weaponName,
    required List<String> weaponProperties,
    required Map<String, int> abilityScores,
    required List<String> proficiencyTokens,
    required int proficiencyBonus,
    String? weaponCategory,
  }) {
    final abilityModifier = abilityModifierFor(
      weaponProperties: weaponProperties,
      abilityScores: abilityScores,
      weaponName: weaponName,
    );
    final proficient = isProficient(
      weaponName: weaponName,
      proficiencyTokens: proficiencyTokens,
      weaponProperties: weaponProperties,
      weaponCategory: weaponCategory,
    );
    return abilityModifier + (proficient ? proficiencyBonus : 0);
  }

  /// Caractéristique d'une arme d'après ses propriétés déjà normalisées
  /// ([PactWeaponRules.normalize]) :
  /// 1. « munitions… » ou Filet ([isNet]) : Dextérité.
  /// 2. « finesse » : le meilleur de Force/Dextérité (raison « finesse »).
  /// 3. Arme de moine d'un Moine ([martialArts]) : le meilleur des deux
  ///    (raison « arts martiaux »).
  /// 4. Sinon [weaponRange] (`custom_weapon_range`, armes personnalisées
  ///    seulement) départage : `distance` -> Dextérité, `melee`/`null` ->
  ///    Force (y compris « lancer »/thrown sans « finesse »).
  static _AbilityChoice _abilityChoice({
    required List<String> normalizedProperties,
    required String? weaponRange,
    required bool isNet,
    required bool martialArts,
  }) {
    if (isNet ||
        normalizedProperties.any(
          (property) => property.startsWith('munitions'),
        )) {
      return const _AbilityChoice.fixed(WeaponAttackAbility.dexterity);
    }
    if (normalizedProperties.contains('finesse')) {
      return const _AbilityChoice.best(WeaponAbilityReason.finesse);
    }
    if (martialArts) {
      return const _AbilityChoice.best(WeaponAbilityReason.martialArts);
    }
    return weaponRange == CustomWeaponRanges.ranged
        ? const _AbilityChoice.fixed(WeaponAttackAbility.dexterity)
        : const _AbilityChoice.fixed(WeaponAttackAbility.strength);
  }

  static int _strMod(Map<String, int> scores) =>
      AbilityScoreRules.abilityModifier(scores['str'] ?? 10);

  static int _dexMod(Map<String, int> scores) =>
      AbilityScoreRules.abilityModifier(scores['dex'] ?? 10);

  /// Caractéristique retenue pour un choix « le meilleur des deux » :
  /// Dextérité à égalité (même convention qu'avant ce ticket).
  static WeaponAttackAbility _resolvedAbility(
    _AbilityChoice choice,
    Map<String, int> scores,
  ) {
    if (!choice.best) return choice.ability;
    return _strMod(scores) > _dexMod(scores)
        ? WeaponAttackAbility.strength
        : WeaponAttackAbility.dexterity;
  }

  static int _modifierOf(_AbilityChoice choice, Map<String, int> scores) =>
      switch (_resolvedAbility(choice, scores)) {
        WeaponAttackAbility.strength => _strMod(scores),
        WeaponAttackAbility.dexterity => _dexMod(scores),
      };

  /// Raison affichée à côté de la caractéristique : seulement quand le
  /// choix « le meilleur des deux » a réellement retenu la Dextérité (une
  /// Force retenue n'a pas besoin d'explication).
  static WeaponAbilityReason _effectiveReason(
    _AbilityChoice choice,
    Map<String, int> scores,
  ) {
    if (!choice.best) return WeaponAbilityReason.none;
    return _resolvedAbility(choice, scores) == WeaponAttackAbility.dexterity
        ? choice.reason
        : WeaponAbilityReason.none;
  }

  /// Arme de moine (Arts martiaux), selon l'édition (décision de Matthias
  /// du 23/12/2026) :
  /// - 2014 : Épée courte, ou arme courante de corps à corps sans « à deux
  ///   mains » ni « lourde ».
  /// - 2024 ([edition2024]) : toute arme courante de corps à corps, ou arme
  ///   de guerre de corps à corps « légère » (cimeterre, épée courte...).
  ///
  /// Une arme personnalisée n'est retenue que si sa catégorie ET sa portée
  /// (`melee`) sont explicitement renseignées — jamais devinées.
  static bool _isMonkWeapon({
    required CharacterInventoryItem item,
    required bool isRanged,
    required bool isHeavy,
    required bool isTwoHanded,
    required bool isLight,
    required String? weaponCategory,
    required bool edition2024,
  }) {
    if (isRanged) return false;
    if (edition2024) {
      if (item.isCustom) {
        if (item.customWeaponRange != CustomWeaponRanges.melee) return false;
        return item.customWeaponCategory == CustomWeaponCategories.common ||
            (item.customWeaponCategory == CustomWeaponCategories.martial &&
                isLight);
      }
      return _isCommon(weaponName: item.name, weaponCategory: weaponCategory) ||
          (isLight &&
              _isMartial(
                weaponName: item.name,
                weaponCategory: weaponCategory,
              ));
    }
    if (isHeavy || isTwoHanded) return false;
    if (item.isCustom) {
      return item.customWeaponCategory == CustomWeaponCategories.common &&
          item.customWeaponRange == CustomWeaponRanges.melee;
    }
    final singular = FrenchNameSingularizer.singularize(
      PactWeaponRules.normalize(item.name),
    );
    if (singular == 'epee courte') return true;
    return _isCommon(weaponName: item.name, weaponCategory: weaponCategory);
  }

  /// Dé « polyvalente(1d10) » (avec ou sans espace avant la parenthèse),
  /// `null` si l'arme n'est pas polyvalente.
  static ({int count, int sides})? _versatileDice(List<String> normalized) {
    for (final property in normalized) {
      if (!property.startsWith('polyvalente')) continue;
      final open = property.indexOf('(');
      if (open < 0) continue;
      return DiceNotationParser.parse(property.substring(open));
    }
    return null;
  }

  static bool _isNet(String weaponName) =>
      PactWeaponRules.normalize(weaponName) == 'filet';

  static bool _isDart(String weaponName) =>
      PactWeaponRules.normalize(weaponName) == 'dard';
}

/// Caractéristique retenue pour une arme.
enum WeaponAttackAbility { strength, dexterity }

/// Pourquoi la Dextérité a été retenue à la place de la Force pour une arme
/// de corps à corps : [none] (règle par défaut, ou Force retenue),
/// [finesse] (propriété finesse), [martialArts] (Arts martiaux du Moine).
enum WeaponAbilityReason { none, finesse, martialArts }

class _AbilityChoice {
  const _AbilityChoice.fixed(this.ability)
    : best = false,
      reason = WeaponAbilityReason.none;

  const _AbilityChoice.best(this.reason)
    : best = true,
      ability = WeaponAttackAbility.dexterity;

  /// Caractéristique fixe ; ignorée si [best].
  final WeaponAttackAbility ability;

  /// Le meilleur de Force/Dextérité.
  final bool best;
  final WeaponAbilityReason reason;
}

/// Maîtrise d'une arme : [unknown] = catégorie d'une arme personnalisée non
/// renseignée (aucun bonus de maîtrise ajouté, légende « maîtrise non
/// évaluée »).
enum WeaponProficiencyStatus { proficient, notProficient, unknown }

/// Résultat de [WeaponAttackCalculator.statsFor] : les totaux affichés
/// partout ([attackBonus], [damageModifier]) et leur détail (feuille de jet
/// d'attaque, ticket Project #7 #378).
class WeaponAttackStats {
  const WeaponAttackStats({
    required this.attackBonus,
    required this.damageModifier,
    this.magicBonus = 0,
    this.magicBonusSuspended = false,
    this.suspendedMagicBonus = 0,
    this.proficiency = WeaponProficiencyStatus.proficient,
    this.rangeUnspecified = false,
    this.ability = WeaponAttackAbility.strength,
    this.abilityModifier = 0,
    this.abilityReason = WeaponAbilityReason.none,
    this.proficiencyBonusApplied = 0,
    this.infusionName,
    this.infusionBonus = 0,
    this.archeryBonus = 0,
    this.damageDice,
    this.fixedDamage,
    this.versatileDice,
    this.damageType,
    this.isRanged = false,
    this.isThrown = false,
    this.isHeavy = false,
    this.isLight = false,
    this.isNet = false,
    this.offHandEligible = false,
    this.hasTwoWeaponFighting = false,
  });

  /// Bonus d'attaque complet : [abilityModifier] + [proficiencyBonusApplied]
  /// + [magicBonus] + [infusionBonus] + [archeryBonus].
  final int attackBonus;

  /// Modificateur de dégâts « une main, main principale » :
  /// [abilityModifier] + [magicBonus] + [infusionBonus] (voir
  /// [WeaponAttackCalculator.damageFormula] pour les autres cas).
  final int damageModifier;

  /// Bonus magique **appliqué** (0 s'il est suspendu).
  final int magicBonus;

  /// Bonus magique présent mais suspendu (harmonisation requise, non faite).
  final bool magicBonusSuspended;

  /// Valeur du bonus magique suspendu (« Bonus magique +1 inactif »), 0 si
  /// aucun.
  final int suspendedMagicBonus;

  final WeaponProficiencyStatus proficiency;

  /// Portée d'une arme personnalisée non précisée : Force par défaut.
  final bool rangeUnspecified;

  /// Caractéristique retenue (la même à l'attaque et aux dégâts).
  final WeaponAttackAbility ability;

  /// Modificateur de [ability].
  final int abilityModifier;

  /// Raison d'une Dextérité retenue au corps à corps (finesse, arts
  /// martiaux), [WeaponAbilityReason.none] sinon.
  final WeaponAbilityReason abilityReason;

  /// Bonus de maîtrise effectivement ajouté (0 si non maîtrisé/inconnu).
  final int proficiencyBonusApplied;

  /// Infusion d'Artificier qui apporte un bonus à cette arme (`null` si
  /// aucune, ou si l'infusion posée n'en apporte pas).
  final String? infusionName;

  /// Bonus de [infusionName] (0 si aucun).
  final int infusionBonus;

  /// Bonus du style Archerie effectivement ajouté à l'attaque (0 ou 2).
  final int archeryBonus;

  /// Dé(s) de dégâts de base, `null` pour des dégâts fixes ou le Filet.
  final ({int count, int sides})? damageDice;

  /// Dégâts fixes (Sarbacane « 1 »), `null` sinon.
  final int? fixedDamage;

  /// Dé à deux mains d'une arme polyvalente, `null` sinon.
  final ({int count, int sides})? versatileDice;

  final String? damageType;

  /// Arme à distance (« munitions », Dard, Filet, arme personnalisée à
  /// distance) — jamais une arme de corps à corps lancée.
  final bool isRanged;

  /// Propriété « lancer » (arme de corps à corps lancée, Dard, Filet).
  final bool isThrown;

  /// Propriété « lourde ».
  final bool isHeavy;

  /// Propriété « légère ».
  final bool isLight;

  /// Filet : attaque seule, aucun jet de dégâts.
  final bool isNet;

  /// Arme de corps à corps légère : attaque bonus de la main secondaire
  /// possible.
  final bool offHandEligible;

  /// Style Combat à deux armes connu (modificateur conservé en main
  /// secondaire).
  final bool hasTwoWeaponFighting;

  /// Aucun jet ni total de dégâts (Filet).
  bool get isAttackOnly => damageDice == null && fixedDamage == null;
}

/// Formule de dégâts produite par [WeaponAttackCalculator.damageFormula].
class WeaponDamageFormula {
  const WeaponDamageFormula({
    required this.modifier,
    this.diceCount,
    this.diceSides,
    this.fixedDamage,
    this.damageType,
    this.diceDoubled = false,
    this.twoHanded = false,
    this.offHand = false,
  });

  /// Nombre de dés (`null` pour des dégâts fixes).
  final int? diceCount;

  /// Faces des dés (`null` pour des dégâts fixes).
  final int? diceSides;

  /// Modificateur total ajouté aux dés (une seule fois, même au critique).
  final int modifier;

  /// Dégâts fixes de l'arme avant modificateur (Sarbacane : 1).
  final int? fixedDamage;

  final String? damageType;

  /// Dés doublés (critique) — jamais pour des dégâts fixes.
  final bool diceDoubled;

  /// Dé à deux mains (polyvalente) appliqué.
  final bool twoHanded;

  /// Main secondaire appliquée.
  final bool offHand;

  bool get isFixed => diceCount == null;

  /// Notation « NdM » (`null` pour des dégâts fixes).
  String? get notation => isFixed ? null : '${diceCount}d$diceSides';

  /// Total de dégâts fixes, jamais sous 0 (décision de Matthias du
  /// 23/12/2026) — `null` si l'arme lance des dés.
  int? get fixedTotal {
    final fixed = fixedDamage;
    return fixed == null ? null : math.max(0, fixed + modifier);
  }

  /// Lancer à transmettre à `showDamageRollSheet`, `null` pour des dégâts
  /// fixes (rien à lancer).
  DamageRollSpec? get rollSpec {
    final count = diceCount;
    final sides = diceSides;
    if (count == null || sides == null) return null;
    return DamageRollSpec(
      count: count,
      sides: sides,
      modifier: modifier,
      damageType: damageType,
    );
  }
}
