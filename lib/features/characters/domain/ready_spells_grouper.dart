import '../../../core/rules/spell_status.dart';
import 'character_detail.dart';
import 'character_spell_entry.dart';
import 'racial_innate_spell_traits.dart';
import 'racial_spell_badge_catalog.dart';
import 'spell_status_formatter.dart';
import 'spells_by_level_grouper.dart';
import 'spellcasting_stats.dart';

/// Un groupe de sorts "prêts" (voir [ReadySpellsGrouper.group]) :
/// - rattaché à une classe lanceuse : [stats] non nul ;
/// - groupe de secours d'un multiclassé (sorts d'origine inconnue, voir
///   [ReadySpellsGrouper.group]) : [stats] `null` ;
/// - « Legs fiélon » du Tieffelin 2024 ([isFiendishLegacy]) : [stats] `null`,
///   DD/attaque raciaux dans [legacySpellcasting].
class ReadySpellsGroup {
  const ReadySpellsGroup({required this.stats, required this.levels})
    : isFiendishLegacy = false,
      legacySpellcasting = null;

  const ReadySpellsGroup.fiendishLegacy({
    required this.legacySpellcasting,
    required this.levels,
  }) : isFiendishLegacy = true,
       stats = null;

  final SpellcastingStats? stats;

  /// `true` pour le groupe des sorts du Legs fiélon (Tieffelin 2024).
  final bool isFiendishLegacy;

  /// DD/attaque du Legs fiélon, avec la caractéristique d'incantation
  /// raciale (une seule pour tout le legs) — `null` si elle reste à choisir,
  /// et toujours `null` hors [isFiendishLegacy].
  final InnateSpellcasting? legacySpellcasting;

  /// Sorts "prêts" de ce groupe, déjà répartis par niveau
  /// ([SpellsByLevelGrouper.group], niveaux croissants, mineurs en premier).
  final List<SpellLevelGroup> levels;

  bool get isEmpty => levels.isEmpty;
}

/// Regroupe les sorts "prêts à lancer" d'un personnage par classe de
/// lancement, puis ceux du Legs fiélon (Tieffelin 2024) dans un groupe à
/// part, pour la carte "SORTS PRÊTS" de l'onglet "Personnage"
/// (`presentation/widgets/character_ready_spells_card.dart`, tickets
/// Project #7 #369 et Nexus #403).
///
/// **Groupes de classe** : un sort est "prêt" s'il peut être lancé PAR SA
/// ROUTE ORDINAIRE (classe) — [SpellStatusFormatter.canCast] — à l'exclusion
/// des sorts PUREMENT innés ([CharacterSpellEntry.status] ==
/// [SpellStatus.innate], aucune ligne ordinaire concurrente) : un sort inné
/// racial n'a pas de classe de lancement, le ranger dans un groupe de classe
/// lui prêterait à tort le DD/l'attaque d'une classe qui ne le concerne pas.
/// Un sort à DOUBLE route (D43, `docs/dette-technique.md` : inné ET connu/
/// préparé) N'EST PAS exclu : son [CharacterSpellEntry.status] vaut déjà le
/// statut ordinaire (voir [CharacterSpellEntry.hasInnateRoute]), donc il
/// suit sa route ordinaire normalement ici.
///
/// **Groupe « Legs fiélon »** ([isFiendishLegacySpell]) : les sorts du legs
/// 2024 sont toujours préparés (RAW 2024), avec la caractéristique
/// d'incantation raciale. Pas de doublon (ticket Nexus #405) : un sort du
/// legs aussi prêt par une classe ne figure que dans le groupe de la classe ;
/// celui qui irait dans le groupe de secours sans DD reste ici. Les autres
/// sorts innés (Thaumaturgie, legs 2014, Drow, Génasi, Gnome...) ne figurent
/// pas sur la carte.
abstract final class ReadySpellsGrouper {
  /// `true` si au moins une classe du personnage lance des sorts.
  static bool hasAnyCasterClass(CharacterDetail detail) =>
      detail.spellcastingStatsByClass.isNotEmpty;

  /// Condition d'affichage de la carte entière : au moins une classe
  /// lanceuse (carte affichée même sans sort prêt, avec son message vide),
  /// OU au moins un sort du Legs fiélon (ex. Guerrier Tieffelin 2024).
  /// Masquée pour tout autre personnage non lanceur (spec
  /// `direction-artistique` des tickets #369 et Nexus #403).
  static bool hasContent(CharacterDetail detail) =>
      hasAnyCasterClass(detail) ||
      detail.spells.any((spell) => isFiendishLegacySpell(detail, spell));

  /// `true` si [spell] est accordé à ce personnage par le Legs fiélon du
  /// Tieffelin 2024 : sorts des niveaux 3 et 5
  /// ([RacialInnateSpellTraits.castableWithSlot]) et sort mineur du legs
  /// (niveau 0 venu de la lignée, jamais Thaumaturgie, commune à la race).
  ///
  /// L'édition est testée en plus des données du sort : un Tieffelin 2014
  /// peut porter le legs 2024 « Infernal », qui ne suit pas pour autant la
  /// règle 2024.
  ///
  /// Testé sur [CharacterSpellEntry.hasInnateRoute], jamais sur
  /// [CharacterSpellEntry.status] (D43). Ni les usages restants ni les
  /// emplacements ne comptent : le sort reste préparé une fois dépensés.
  static bool isFiendishLegacySpell(
    CharacterDetail detail,
    CharacterSpellEntry spell,
  ) {
    if (detail.raceId != RacialSpellBadgeCatalog.tieffelinRaceId ||
        detail.edition == '2014' ||
        !spell.hasInnateRoute) {
      return false;
    }
    final racialInnate = spell.racialInnate;
    if (racialInnate == null) return false;
    return racialInnate.castableWithSlot ||
        (spell.level == 0 && racialInnate.fromLineage);
  }

  /// Sorts "prêts" par une route de classe (voir la doc de classe), sans
  /// distinction de classe.
  static List<CharacterSpellEntry> _readySpells(CharacterDetail detail) => [
    for (final spell in detail.spells)
      if (spell.status != SpellStatus.innate &&
          SpellStatusFormatter.canCast(spell))
        spell,
  ];

  /// Groupes de classe ([_classGroups]), puis en dernier le groupe « Legs
  /// fiélon » s'il lui reste au moins un sort — présent même sans classe
  /// lanceuse.
  static List<ReadySpellsGroup> group(CharacterDetail detail) {
    final classGroups = _classGroups(detail);
    return [...classGroups, ?_fiendishLegacyGroup(detail, classGroups)];
  }

  /// Sorts du legs absents des groupes de classe de [classGroups], `null`
  /// s'il n'en reste aucun.
  static ReadySpellsGroup? _fiendishLegacyGroup(
    CharacterDetail detail,
    List<ReadySpellsGroup> classGroups,
  ) {
    final classSpellIds = {
      for (final group in classGroups)
        if (group.stats != null)
          for (final level in group.levels)
            for (final spell in level.spells) spell.id,
    };
    final legacySpells = [
      for (final spell in detail.spells)
        if (isFiendishLegacySpell(detail, spell)) spell,
    ];
    final spells = [
      for (final spell in legacySpells)
        if (!classSpellIds.contains(spell.id)) spell,
    ];
    if (spells.isEmpty) return null;
    return ReadySpellsGroup.fiendishLegacy(
      // Une seule caractéristique d'incantation pour tout le legs : le
      // premier sort qui la porte suffit, même affiché dans une classe.
      legacySpellcasting: legacySpells
          .map((spell) => spell.racialInnate?.spellcasting)
          .nonNulls
          .firstOrNull,
      levels: SpellsByLevelGrouper.group(spells),
    );
  }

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
  /// acceptable) : il reste visible dans un groupe de secours, après ceux
  /// des classes, SANS DD/bonus d'attaque (`stats: null`) plutôt que de lui
  /// prêter à tort celui d'une classe précise — décision prise sans spec
  /// explicite du ticket #369. Deux cas : donnée antérieure au chantier de
  /// ventilation par classe, ou sort accordé par une sous-classe, dont
  /// [CharacterSpellEntry.sourceClassIds] ne porte pas l'origine (D399,
  /// `docs/dette-technique.md`). Un sort du legs ([isFiendishLegacySpell])
  /// n'y va jamais : il reste dans le groupe du legs, qui a son propre DD.
  static List<ReadySpellsGroup> _classGroups(CharacterDetail detail) {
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
        if (!assignedSpellIds.contains(spell.id) &&
            !isFiendishLegacySpell(detail, spell))
          spell,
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
