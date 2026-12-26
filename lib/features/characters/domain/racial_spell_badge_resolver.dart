import 'character_spell_entry.dart';
import 'racial_spell_badge_catalog.dart';

/// Résout, pour un trait racial JSONB donné (identifié par son [traitName],
/// `CharacterRacialTrait.name`) et la race/lignée d'un personnage, la liste
/// des noms de sorts innés à afficher en badge violet "Sort : {nom}"/
/// "Sorts : {nom1}, {nom2}…" sur `character_racial_traits_card.dart` — voir
/// la documentation de classe de `RacialSpellBadgeCatalog` pour le
/// mécanisme/les limites connues.
///
/// Pure (aucun accès réseau : [rules] est codée en dur, les sorts de lignée
/// `sheetInnateSpells` viennent de la fiche) — [rules]
/// surchargeable (défaut [RacialSpellBadgeCatalog.rules]) uniquement pour
/// les tests, qui ont besoin d'un cas à 2+ sorts (Tieffelin illustratif)
/// sans attendre que la vraie table soit complétée (voir le rapport de la
/// tâche qui a introduit ce fichier).
abstract final class RacialSpellBadgeResolver {
  static List<String>? resolve({
    required int? raceId,
    required int? lineageId,
    required String traitName,
    required int characterLevel,
    List<RacialSpellBadgeSpellRef> sheetInnateSpells = const [],
    List<RacialSpellBadgeRule> rules = RacialSpellBadgeCatalog.rules,
  }) {
    if (raceId == null) return null;
    final normalizedTraitName = traitName.trim().toLowerCase();
    if (normalizedTraitName.isEmpty) return null;

    final matchingRules = [
      for (final rule in rules)
        if (rule.raceId == raceId &&
            (rule.lineageId == null || rule.lineageId == lineageId) &&
            rule.traitName.trim().toLowerCase() == normalizedTraitName)
          rule,
    ];
    if (matchingRules.isEmpty) return null;

    // Ne garder que les sorts déjà acquis au niveau actuel du personnage
    // (ticket #371, correctif) — un sort accordé à un niveau ultérieur ne
    // doit jamais apparaître dans le badge avant que le personnage n'ait
    // atteint ce niveau.
    //
    // [sheetInnateSpells] (règle [RacialSpellBadgeRule.sheetSpells], ticket
    // Nexus #384) : sorts innés raciaux déjà présents sur la fiche, donc déjà
    // acquis — `characterLevel` y porte le niveau du sort, pour l'ordre
    // d'affichage.
    final spells = [
      for (final rule in matchingRules) ...[
        for (final spell in rule.spells)
          if (spell.characterLevel <= characterLevel) spell,
        for (final spell in sheetInnateSpells)
          if (switch (rule.sheetSpells) {
            RacialSpellBadgeSheetSource.none => false,
            RacialSpellBadgeSheetSource.lineage => spell.fromLineage,
            RacialSpellBadgeSheetSource.all => true,
          })
            spell,
      ],
    ]..sort((a, b) => a.characterLevel.compareTo(b.characterLevel));
    if (spells.isEmpty) return null;

    final names = <String>[];
    for (final spell in spells) {
      if (!names.contains(spell.name)) names.add(spell.name);
    }
    return names;
  }

  /// Sorts innés raciaux de [spells] (route innée et ligne
  /// `racial_innate_spells` connue, `CharacterSpellEntry.racialInnate`) en
  /// références de badge — `characterLevel` y porte le niveau du sort, pour
  /// l'ordre d'affichage (voir [resolve]), `fromLineage` l'origine de la
  /// ligne.
  static List<RacialSpellBadgeSpellRef> sheetInnateSpellRefs(
    List<CharacterSpellEntry> spells,
  ) => [
    for (final spell in spells)
      if (spell.hasInnateRoute && spell.racialInnate != null)
        RacialSpellBadgeSpellRef(
          name: spell.name,
          characterLevel: spell.level,
          fromLineage: spell.racialInnate!.fromLineage,
        ),
  ];
}
