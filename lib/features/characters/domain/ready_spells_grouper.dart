import '../../../core/rules/spell_status.dart';
import 'character_detail.dart';
import 'character_spell_entry.dart';
import 'spell_status_formatter.dart';
import 'spells_by_level_grouper.dart';
import 'spellcasting_stats.dart';

/// Un groupe de sorts "prêts" (voir [ReadySpellsGrouper.group]) rattaché à
/// une classe lanceuse — [stats] `null` seulement pour le groupe de secours
/// [ReadySpellsGrouper.unassignedGroup] (sort multiclassé dont l'origine
/// n'a pas pu être déterminée, voir sa documentation).
class ReadySpellsGroup {
  const ReadySpellsGroup({required this.stats, required this.levels});

  final SpellcastingStats? stats;

  /// Sorts "prêts" de ce groupe, déjà répartis par niveau
  /// ([SpellsByLevelGrouper.group], niveaux croissants, mineurs en premier).
  final List<SpellLevelGroup> levels;

  bool get isEmpty => levels.isEmpty;
}

/// Regroupe les sorts "prêts à lancer" d'un personnage par classe de
/// lancement, pour la carte "SORTS PRÊTS" de l'onglet "Personnage"
/// (`presentation/widgets/character_ready_spells_card.dart`, ticket
/// Project #7 #369).
///
/// Un sort est "prêt" s'il peut être lancé PAR SA ROUTE ORDINAIRE (classe) —
/// [SpellStatusFormatter.canCast] — à l'exclusion des sorts PUREMENT innés
/// ([CharacterSpellEntry.status] == [SpellStatus.innate], aucune ligne
/// ordinaire concurrente) : un sort inné racial n'a pas de classe de
/// lancement, donc pas de DD/bonus d'attaque calculable par
/// [SpellcastingStatsCalculator] (voir sa documentation) — l'afficher ici
/// lui prêterait à tort le DD/l'attaque d'une classe qui ne le concerne pas.
/// Un sort à DOUBLE route (D43, `docs/dette-technique.md` : inné ET connu/
/// préparé) N'EST PAS exclu : son [CharacterSpellEntry.status] vaut déjà le
/// statut ordinaire (voir [CharacterSpellEntry.hasInnateRoute]), donc il
/// suit sa route ordinaire normalement ici.
abstract final class ReadySpellsGrouper {
  /// `true` si au moins une classe du personnage lance des sorts — condition
  /// d'affichage de la carte entière (masquée pour un personnage non
  /// lanceur, jamais affichée vide, spec `direction-artistique` du ticket
  /// #369).
  static bool hasAnyCasterClass(CharacterDetail detail) =>
      detail.spellcastingStatsByClass.isNotEmpty;

  /// Sorts "prêts" (voir la doc de classe), sans distinction de classe.
  static List<CharacterSpellEntry> _readySpells(CharacterDetail detail) => [
    for (final spell in detail.spells)
      if (spell.status != SpellStatus.innate &&
          SpellStatusFormatter.canCast(spell))
        spell,
  ];

  /// Un groupe par classe lanceuse du personnage (voir
  /// [CharacterDetail.spellcastingStatsByClass]), chacun avec son propre DD/
  /// bonus d'attaque et SES sorts prêts — jamais un total fusionné (RAW 5e,
  /// même raisonnement que [SpellcastingStatsCalculator]).
  ///
  /// **Une seule classe lanceuse** (l'immense majorité des personnages) :
  /// TOUS les sorts prêts du personnage lui sont rattachés, sans filtrer par
  /// [CharacterSpellEntry.sourceClassIds] — même précédent que
  /// `PreparedSpellsLimit.limitsByClass` (comportement historique mono-
  /// classe inchangé, aucune ambiguïté possible avec une seule classe
  /// candidate).
  ///
  /// **Plusieurs classes lanceuses** (multiclassage, ex. Magicien/
  /// Occultiste) : chaque sort prêt est ventilé vers la ou les classes dont
  /// [CharacterSpellEntry.sourceClassIds] contient l'identifiant (un sort
  /// dont l'origine désigne plusieurs classes lanceuses du personnage compte
  /// dans chacune, même convention que `PreparedSpellsLimit.limitsByClass`).
  /// Un sort SANS origine connue n'est PAS silencieusement masqué (à la
  /// différence du décompte de limite de préparation, où un sous-compte est
  /// acceptable) : il reste visible via [unassignedGroup], un groupe de
  /// secours SANS DD/bonus d'attaque (`stats: null`) plutôt que de lui
  /// prêter à tort celui d'une classe précise — décision prise sans spec
  /// explicite du ticket #369 (sort multiclassé d'origine inconnue, cas
  /// résiduel attendu rare : donnée antérieure au chantier de ventilation
  /// par classe, voir `CharacterSpellEntry.sourceClassIds`), à confirmer si
  /// jugé visible en pratique.
  static List<ReadySpellsGroup> group(CharacterDetail detail) {
    final casterStats = detail.spellcastingStatsByClass;
    if (casterStats.isEmpty) return const [];

    final readySpells = _readySpells(detail);

    if (casterStats.length == 1) {
      return [
        ReadySpellsGroup(
          stats: casterStats.single,
          levels: SpellsByLevelGrouper.group(readySpells),
        ),
      ];
    }

    final groups = <ReadySpellsGroup>[];
    final assignedSpellIds = <int>{};
    for (final stats in casterStats) {
      final classKey = stats.classId.toString();
      final classSpells = [
        for (final spell in readySpells)
          if (spell.sourceClassIds
              .map((id) => id.toString())
              .contains(classKey))
            spell,
      ];
      assignedSpellIds.addAll(classSpells.map((spell) => spell.id));
      groups.add(
        ReadySpellsGroup(
          stats: stats,
          levels: SpellsByLevelGrouper.group(classSpells),
        ),
      );
    }

    final unassigned = [
      for (final spell in readySpells)
        if (!assignedSpellIds.contains(spell.id)) spell,
    ];
    if (unassigned.isNotEmpty) {
      groups.add(
        ReadySpellsGroup(
          stats: null,
          levels: SpellsByLevelGrouper.group(unassigned),
        ),
      );
    }
    return groups;
  }
}
