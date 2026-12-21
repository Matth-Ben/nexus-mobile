import '../../../core/rules/class_spellcasting_rule.dart';
import '../../character_creation/domain/ability_score_rules.dart';
import 'character_detail_class_row.dart';

/// DD de sauvegarde et bonus d'attaque de sorts d'UNE classe lanceuse — voir
/// [SpellcastingStatsCalculator] pour le calcul RAW 5e (validé par
/// `regles-dnd` le 21/12/2026, ticket Project #7 #369) et
/// `presentation/widgets/character_ready_spells_card.dart` pour son premier
/// affichage (carte "SORTS PRÊTS" de l'onglet "Personnage").
///
/// Même gabarit que [ClassPreparedSpells]
/// (`domain/prepared_spells_limit.dart`) : un élément par classe lanceuse du
/// personnage, jamais une valeur unique agrégée pour tout le personnage — RAW
/// 5e, chaque classe de lancement calcule son DD/bonus d'attaque séparément
/// à partir de SA PROPRE caractéristique d'incantation (PHB, règles de
/// multiclassage). Un Magicien 3/Occultiste 2 a ainsi 2 DD et 2 bonus
/// d'attaque distincts et simultanés.
class SpellcastingStats {
  const SpellcastingStats({
    required this.classId,
    required this.className,
    required this.attackBonus,
    required this.saveDc,
  });

  /// `character_classes.class_id` de cette classe — même convention `Object`
  /// que [CharacterDetailClassRow.classId]/[ClassPreparedSpells.classId]
  /// (comparaisons toujours via `.toString()`).
  final Object classId;

  /// Nom de classe déjà traduit (`CharacterDetailClassRow.className`).
  final String className;

  /// Bonus de maîtrise + modificateur de la caractéristique d'incantation de
  /// cette classe.
  final int attackBonus;

  /// `8 + bonus de maîtrise + modificateur de la caractéristique
  /// d'incantation` de cette classe.
  final int saveDc;
}

/// Calcul du DD de sauvegarde/bonus d'attaque de sorts PAR CLASSE lanceuse —
/// voir [SpellcastingStats]. Mutualisé (demande explicite du ticket #369,
/// réutilisable par le futur onglet "Sorts" dédié, ticket #376) plutôt que
/// dupliqué : seule source de vérité pour ce calcul dans ce dépôt.
///
/// Un sort INNÉ racial (trait de race, indépendant de toute classe de
/// lancement — généralement Charisme, mais variable selon la race et non
/// modélisé par une caractéristique dédiée dans ce dépôt à ce jour, voir
/// `domain/innate_spell_usage.dart`) n'est JAMAIS couvert par ce calcul :
/// aucune classe ne lui correspond. `character_ready_spells_card.dart`
/// exclut donc les sorts purement innés de son affichage plutôt que de leur
/// prêter à tort le DD/l'attaque d'une classe de lancement qui ne les
/// concerne pas.
abstract final class SpellcastingStatsCalculator {
  /// DD/bonus d'attaque de [className], `null` si cette classe ne lance
  /// aucun sort ([ClassSpellcastingRule.spellcastingAbilityKey] absent —
  /// Barbare, Guerrier, Moine, Roublard, ou un nom non reconnu).
  static SpellcastingStats? statsFor({
    required Object classId,
    required String className,
    required Map<String, int> abilityScores,
    required int proficiencyBonus,
  }) {
    final abilityKey = ClassSpellcastingRegistry.ruleForFrenchName(className)
        .spellcastingAbilityKey;
    if (abilityKey == null) return null;
    final modifier = AbilityScoreRules.abilityModifier(
      abilityScores[abilityKey] ?? 10,
    );
    return SpellcastingStats(
      classId: classId,
      className: className,
      attackBonus: proficiencyBonus + modifier,
      saveDc: 8 + proficiencyBonus + modifier,
    );
  }

  /// DD/bonus d'attaque de TOUTES les classes lanceuses de [classes] — un
  /// élément par classe qui lance des sorts, liste vide si aucune. Classes
  /// non lanceuses silencieusement omises (voir [statsFor]).
  static List<SpellcastingStats> statsByClass({
    required List<CharacterDetailClassRow> classes,
    required Map<String, int> abilityScores,
    required int proficiencyBonus,
  }) => [
    for (final row in classes)
      ?statsFor(
        classId: row.classId,
        className: row.className,
        abilityScores: abilityScores,
        proficiencyBonus: proficiencyBonus,
      ),
  ];
}
