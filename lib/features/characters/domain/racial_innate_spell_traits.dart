import '../../character_creation/domain/ability_score_rules.dart';
import 'racial_spellcasting_ability.dart';

/// DD de sauvegarde et bonus d'attaque d'un sort inné racial, calculés avec
/// la caractéristique d'incantation raciale ([abilityKey], voir
/// [RacialSpellcastingAbility]) — même formule RAW que
/// `SpellcastingStatsCalculator.statsFor`, mais sans classe de lancement.
class InnateSpellcasting {
  const InnateSpellcasting({
    required this.abilityKey,
    required this.attackBonus,
    required this.saveDc,
  });

  /// Calcul depuis [abilityScores] et [proficiencyBonus].
  factory InnateSpellcasting.compute({
    required String abilityKey,
    required Map<String, int> abilityScores,
    required int proficiencyBonus,
  }) {
    final modifier = AbilityScoreRules.abilityModifier(
      abilityScores[abilityKey] ?? 10,
    );
    return InnateSpellcasting(
      abilityKey: abilityKey,
      attackBonus: proficiencyBonus + modifier,
      saveDc: 8 + proficiencyBonus + modifier,
    );
  }

  final String abilityKey;
  final int attackBonus;
  final int saveDc;
}

/// Ce que `racial_innate_spells` dit d'un sort inné racial du personnage
/// (ticket Nexus #384) — porté par `CharacterSpellEntry.racialInnate` pour
/// tout sort doté d'une route innée qui correspond à une ligne de sa race.
class RacialInnateSpellTraits {
  const RacialInnateSpellTraits({
    this.castAtSpellLevel,
    this.castableWithSlot = false,
    this.fromLineage = false,
    this.abilityRule,
    this.spellcasting,
  });

  /// « Lancé comme un sort de niveau N » — `null` = niveau de base du sort.
  final int? castAtSpellLevel;

  /// Lançable aussi avec un emplacement du niveau approprié (Legs fiélon
  /// 2024, sorts des niveaux 3 et 5) — voir
  /// `InnateSpellUsage.hasSlotRoute`. Toujours `false` sur la fiche d'un
  /// personnage 2014, voir [withoutSlotCasting].
  final bool castableWithSlot;

  /// `true` si la ligne vient de la lignée du personnage (`lineage_id` non
  /// nul), `false` pour une ligne commune à la race (Thaumaturgie du
  /// Tieffelin) — alimente le badge « Legs fiélon »
  /// (`RacialSpellBadgeCatalog`).
  final bool fromLineage;

  /// `ability_used_for_dc` brut, voir [RacialSpellcastingAbility].
  final String? abilityRule;

  /// DD/attaque avec la caractéristique effective, `null` si elle reste à
  /// choisir (voir [RacialSpellcastingAbility.needsChoice]) ou inconnue.
  final InnateSpellcasting? spellcasting;

  /// Fusion de deux lignes du même sort (ligne commune + ligne de lignée,
  /// ne devrait pas arriver avec les données actuelles) : la route la plus
  /// large l'emporte.
  RacialInnateSpellTraits merge(RacialInnateSpellTraits other) =>
      RacialInnateSpellTraits(
        castAtSpellLevel: switch ((castAtSpellLevel, other.castAtSpellLevel)) {
          (final int a, final int b) => a > b ? a : b,
          (final int a, null) => a,
          (null, final int b) => b,
          (null, null) => null,
        },
        castableWithSlot: castableWithSlot || other.castableWithSlot,
        fromLineage: fromLineage || other.fromLineage,
        abilityRule: RacialSpellcastingAbility.isChoice(other.abilityRule)
            ? other.abilityRule
            : abilityRule ?? other.abilityRule,
        spellcasting: spellcasting ?? other.spellcasting,
      );

  /// Copie sans lancer avec emplacement — personnage 2014, voir
  /// `RacialInnateSpellAnnotator.annotate`.
  RacialInnateSpellTraits withoutSlotCasting() => RacialInnateSpellTraits(
    castAtSpellLevel: castAtSpellLevel,
    fromLineage: fromLineage,
    abilityRule: abilityRule,
    spellcasting: spellcasting,
  );

  RacialInnateSpellTraits withSpellcasting(InnateSpellcasting? value) =>
      RacialInnateSpellTraits(
        castAtSpellLevel: castAtSpellLevel,
        castableWithSlot: castableWithSlot,
        fromLineage: fromLineage,
        abilityRule: abilityRule,
        spellcasting: value,
      );
}
