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
  ///
  /// Pour une [edition] 2014, [RacialInnateSpellTraits.castableWithSlot] est
  /// toujours faux : lancer un sort inné racial avec un emplacement est une
  /// règle 2024, or un Tieffelin 2014 créé avant #384 peut porter le legs
  /// 2024 « Infernal » (`racial_innate_spells` est lue sans filtre
  /// d'édition). Il garde son lancer gratuit 1/repos long.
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
    final editionTraits = edition == '2014'
        ? traits.withoutSlotCasting()
        : traits;
    return editionTraits.withSpellcasting(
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
