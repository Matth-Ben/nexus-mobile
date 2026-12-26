import 'character_spell_entry.dart';
import 'racial_innate_spell_traits.dart';
import 'racial_spellcasting_ability.dart';

/// Rattache [RacialInnateSpellTraits] aux sorts innés d'une fiche (pure,
/// testable sans réseau) — appelée par
/// `SupabaseCharacterRepository._mapCharacterDetailPayload`.
abstract final class RacialInnateSpellAnnotator {
  /// [spells] avec [CharacterSpellEntry.racialInnate] renseigné pour chaque
  /// sort doté d'une route innée ([CharacterSpellEntry.hasInnateRoute]) et
  /// présent dans [traitsBySpellId] ; la caractéristique effective est
  /// résolue par [RacialSpellcastingAbility.effective] puis le DD/l'attaque
  /// calculés depuis [abilityScores]/[proficiencyBonus]. Un sort sans route
  /// innée ou absent de [traitsBySpellId] est rendu tel quel.
  static List<CharacterSpellEntry> annotate(
    List<CharacterSpellEntry> spells, {
    required Map<int, RacialInnateSpellTraits> traitsBySpellId,
    required String? storedAbility,
    required String edition,
    required Map<String, int> abilityScores,
    required int proficiencyBonus,
  }) {
    if (traitsBySpellId.isEmpty) return spells;
    final offersChoice = RacialSpellcastingAbility.choiceOptions(
      traitsBySpellId.values.map((traits) => traits.abilityRule),
    ).isNotEmpty;
    return [
      for (final spell in spells)
        if (spell.hasInnateRoute && traitsBySpellId[spell.id] != null)
          spell.copyWithRacialInnate(
            _resolve(
              traitsBySpellId[spell.id]!,
              storedAbility: storedAbility,
              offersChoice: offersChoice,
              edition: edition,
              abilityScores: abilityScores,
              proficiencyBonus: proficiencyBonus,
            ),
          )
        else
          spell,
    ];
  }

  static RacialInnateSpellTraits _resolve(
    RacialInnateSpellTraits traits, {
    required String? storedAbility,
    required bool offersChoice,
    required String edition,
    required Map<String, int> abilityScores,
    required int proficiencyBonus,
  }) {
    final abilityKey = RacialSpellcastingAbility.effective(
      stored: storedAbility,
      rule: traits.abilityRule,
      characterOffersChoice: offersChoice,
      edition: edition,
    );
    return traits.withSpellcasting(
      abilityKey == null
          ? null
          : InnateSpellcasting.compute(
              abilityKey: abilityKey,
              abilityScores: abilityScores,
              proficiencyBonus: proficiencyBonus,
            ),
    );
  }
}
