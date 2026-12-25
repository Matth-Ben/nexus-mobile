import '../domain/racial_innate_spell_grant.dart';
import '../domain/racial_innate_spell_traits.dart';

/// Mapping pur entre les lignes brutes `racial_innate_spells`/`translations`
/// et [RacialInnateSpellGrant] — voir `racial_innate_spell_repository.dart`.
abstract final class RacialInnateSpellRowMapper {
  /// Identifiants de sorts des lignes [rows] (`spell_id`), en `String` pour
  /// interroger `translations` (`entity_id` est `text`) — même principe que
  /// `PactWeaponRowMapper.collectIds`. Une ligne sans `spell_id` est ignorée.
  static Set<String> collectSpellIds(List<Map<String, dynamic>> rows) => {
    for (final row in rows)
      if (row['spell_id'] != null) row['spell_id'].toString(),
  };

  /// Convertit [rows] (déjà filtrées côté requête sur `race_id`/
  /// `lineage_id IS NULL`/`spell_id IS NOT NULL`/`character_level <=` le
  /// niveau max demandé, voir [RacialInnateSpellRepository.fetchApplicableGrants])
  /// en [RacialInnateSpellGrant], triés par [RacialInnateSpellGrant
  /// .characterLevel] croissant.
  ///
  /// Filtre ici la dernière condition que la requête ne peut pas exprimer
  /// proprement (`subrace_id IS NULL OR subrace_id = :subraceId`) : une ligne
  /// dont `subrace_id` est non nul et différent de [subraceId] est ignorée —
  /// une ligne sans `subrace_id` (race entière) est toujours conservée.
  ///
  /// Ignore aussi silencieusement une ligne dont `spell_id`/`character_level`
  /// n'est pas numérique, ou dont le nom du sort n'a pas pu être résolu via
  /// [names] (sort introuvable dans le catalogue de cet environnement) — même
  /// discipline défensive que `PatronExtendedSpellRowMapper.parse`.
  static List<RacialInnateSpellGrant> parse({
    required List<Map<String, dynamic>> rows,
    required int? subraceId,
    required Map<String, String> names,
  }) {
    final grants = <RacialInnateSpellGrant>[];
    for (final row in rows) {
      final spellId = row['spell_id'];
      final characterLevel = row['character_level'];
      if (spellId is! num || characterLevel is! num) continue;

      final rowSubraceId = row['subrace_id'];
      if (rowSubraceId is num && rowSubraceId.toInt() != subraceId) continue;

      final name = names[spellId.toInt().toString()];
      if (name == null) continue;

      grants.add(
        RacialInnateSpellGrant(
          spellId: spellId.toInt(),
          spellName: name,
          characterLevel: characterLevel.toInt(),
          castAtSpellLevel: castAtSpellLevelOf(row),
          castableWithSlot: castableWithSlotOf(row),
          abilityRule: abilityRuleOf(row),
        ),
      );
    }
    grants.sort((a, b) => a.characterLevel.compareTo(b.characterLevel));
    return grants;
  }

  /// `cast_at_spell_level` de [row], `null` si absent (base DeepCore
  /// antérieure à `20261225090000`, cache ancien) ou hors 1..9.
  static int? castAtSpellLevelOf(Map<String, dynamic> row) {
    final value = row['cast_at_spell_level'];
    if (value is! num) return null;
    final level = value.toInt();
    return level >= 1 && level <= 9 ? level : null;
  }

  /// `castable_with_slot` de [row], `false` si absent (même tolérance que
  /// [castAtSpellLevelOf]).
  static bool castableWithSlotOf(Map<String, dynamic> row) =>
      row['castable_with_slot'] == true;

  /// `ability_used_for_dc` de [row], `null` si absent ou vide.
  static String? abilityRuleOf(Map<String, dynamic> row) {
    final value = row['ability_used_for_dc'];
    return value is String && value.trim().isNotEmpty ? value.trim() : null;
  }

  /// [RacialInnateSpellTraits] par `spell_id` des lignes [rows] (fiche
  /// personnage, ticket Nexus #384 — lues par `selectRacialInnateSpellRows`,
  /// déjà filtrées race/lignée) : même filtre de sous-race que [parse], une
  /// ligne sans `spell_id` numérique ignorée, deux lignes du même sort
  /// fusionnées ([RacialInnateSpellTraits.merge]). Sans aucun palier de
  /// niveau : seul un sort déjà présent sur la fiche est annoté.
  static Map<int, RacialInnateSpellTraits> parseTraitsBySpellId({
    required List<Map<String, dynamic>> rows,
    required int? subraceId,
  }) {
    final traits = <int, RacialInnateSpellTraits>{};
    for (final row in rows) {
      final spellId = row['spell_id'];
      if (spellId is! num) continue;
      final rowSubraceId = row['subrace_id'];
      if (rowSubraceId is num && rowSubraceId.toInt() != subraceId) continue;
      final next = RacialInnateSpellTraits(
        castAtSpellLevel: castAtSpellLevelOf(row),
        castableWithSlot: castableWithSlotOf(row),
        fromLineage: row['lineage_id'] is num,
        abilityRule: abilityRuleOf(row),
      );
      final id = spellId.toInt();
      final previous = traits[id];
      traits[id] = previous == null ? next : previous.merge(next);
    }
    return traits;
  }
}
