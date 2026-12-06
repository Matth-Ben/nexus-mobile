import '../../../core/rules/class_spellcasting_rule.dart';
import '../../characters/domain/prepared_spells_limit.dart';
import '../../characters/domain/spell_slot_progression.dart';
import '../../characters/domain/spells_known_progression.dart';
import 'ability_score_rules.dart';
import 'character_creation_draft.dart';
import 'class_catalog.dart';

/// Un élément de la boucle généralisée "Sorts" pour une classe lanceuse
/// "non-pacte" (lanceur complet ou demi-lanceur, `docs/regles-creation
/// -niveau-n.md` section 5) — ticket Project #7 PR 2/6,
/// `docs/spec-creation-niveau-n.md` sections 5-6. L'Occultiste n'est JAMAIS
/// représenté par cette classe, voir [WarlockSpellcastingLoopItem].
class SpellcastingLoopItem {
  const SpellcastingLoopItem({
    required this.isPrimary,
    required this.additionalIndex,
    required this.classId,
    required this.className,
    required this.classLevel,
    required this.subclassId,
    required this.isPreparedCaster,
    required this.cantripQuota,
    required this.spellQuota,
    required this.maxCastableSpellLevel,
  });

  final bool isPrimary;

  /// Index dans `CharacterCreationDraft.additionalClasses`, `null` si
  /// [isPrimary].
  final int? additionalIndex;

  final int classId;
  final String className;

  /// Niveau DANS [classId] (pas le niveau total du personnage).
  final int classLevel;

  final int? subclassId;

  /// Libellé de section "PRÉPARABLES" (`true`) plutôt que "CONNUS"
  /// (`false`) — RAW doc section 6 : Clerc/Druide/Paladin/Artificier
  /// préparent, TOUS les autres (dont le Magicien, décision du chef de
  /// projet du 04/12/2026, spec visuelle section 15 point 2 : grimoire seul
  /// à la création, traité comme "connu") sont "connus" pour cette boucle.
  final bool isPreparedCaster;

  /// Quota de sorts mineurs (0 si cette classe n'a RAW aucun cantrip à ce
  /// niveau, ex. Paladin).
  final int cantripQuota;

  /// Quota de sorts de niveau >= 1, PARTAGÉ sur tous les onglets de niveau
  /// de sort visibles (voir [maxCastableSpellLevel]) — jamais un quota par
  /// niveau de sort individuel, voir `domain/class_spell_selection.dart`
  /// pour le rationale RAW complet.
  final int spellQuota;

  /// Plus haut niveau de sort castable (0 à 9), calculé UNE SEULE FOIS pour
  /// TOUTE la boucle (partagé entre toutes les classes lanceuses
  /// "non-pacte" du build, RAW doc section 5.1 — jamais recalculé par
  /// classe individuellement, qui donnerait un résultat RAW-faux dès 2
  /// classes lanceuses ou plus).
  final int maxCastableSpellLevel;
}

/// Équivalent [SpellcastingLoopItem] pour l'Occultiste (magie de pacte,
/// toujours à part — RAW doc section 5.1/5.4).
class WarlockSpellcastingLoopItem {
  const WarlockSpellcastingLoopItem({
    required this.isPrimary,
    required this.additionalIndex,
    required this.classId,
    required this.classLevel,
    required this.subclassId,
    required this.cantripQuota,
    required this.spellQuota,
    required this.maxCastableSpellLevel,
    required this.showPactChoice,
  });

  final bool isPrimary;
  final int? additionalIndex;
  final int classId;
  final int classLevel;

  /// Patron déjà choisi (sous-classe de l'Occultiste, boucle "Sous-classe" —
  /// RAW doc section 3, toujours au niveau 1) — `null` tant qu'il n'est pas
  /// encore choisi. Permet de résoudre les sorts de la liste ÉTENDUE de ce
  /// patron (`creationSpellCatalogProvider`), **limitée au niveau de sort 1**
  /// (dette signalée dans le rapport de la tâche qui a introduit ce champ :
  /// `creationSpellCatalogProvider`/`PatronExtendedSpells.merge` plafonnent
  /// `maxSpellLevel` à 1 en dur, valable pour un Occultiste niveau 1
  /// uniquement — un Occultiste créé directement à un niveau supérieur ne
  /// verra donc pas les sorts étendus de patron au-delà du niveau de sort 1).
  final int? subclassId;

  /// `SpellsKnownProgression.cantripsKnownByLevel['Occultiste']`.
  final int cantripQuota;

  /// `SpellsKnownProgression.spellsKnownByLevel['Occultiste']` — sorts
  /// "connus" (Arcanes mystiques), jamais "préparables" (l'Occultiste
  /// prépare RAW comme un lanceur "connu", voir
  /// `core/rules/class_spellcasting_rule.dart`).
  final int spellQuota;

  /// Niveau des charges de pacte (`SpellSlotProgression.pactMagicFor`), 0 si
  /// hors plage 1-20 (défensif).
  final int maxCastableSpellLevel;

  /// `true` dès le niveau 3 (Faveur de pacte, `class_features.choice_type =
  /// 'pacte'`) — onglet "Pacte" additionnel du sélecteur, voir
  /// `docs/spec-creation-niveau-n.md` section 5-6.
  final bool showPactChoice;
}

/// Résultat complet de [MulticlassSpellcastingLoopPlanner.plan] : les
/// classes lanceuses "non-pacte" du build (ordonnées classe de départ
/// d'abord, puis les classes additionnelles dans l'ordre de
/// `CharacterCreationDraft.additionalClasses`), PLUS l'Occultiste à part
/// s'il est présent.
typedef MulticlassSpellcastingLoop = ({
  List<SpellcastingLoopItem> casters,
  WarlockSpellcastingLoopItem? warlock,
});

/// Calcule la boucle généralisée "Sorts" du build complet — ticket
/// Project #7 PR 2/6, `docs/spec-creation-niveau-n.md` sections 5-6 et
/// `docs/regles-creation-niveau-n.md` sections 5-6.
///
/// **Point critique RAW, déjà signalé dans les deux docs** : utilise
/// IMPÉRATIVEMENT `SpellsKnownProgression`/`PreparedSpellsLimit` (valables à
/// tout niveau), jamais `domain/spellcasting_rules.dart` (valable
/// SEULEMENT au niveau 1) — voir la doc de classe de ce dernier fichier.
abstract final class MulticlassSpellcastingLoopPlanner {
  static MulticlassSpellcastingLoop plan({
    required CharacterCreationDraft draft,
    required ClassCatalog classCatalog,
    required Map<String, int> finalAbilityScores,
  }) {
    final allClasses =
        <
          ({
            bool isPrimary,
            int? additionalIndex,
            int classId,
            String className,
            int level,
            int? subclassId,
          })
        >[
          if (draft.classId != null)
            (
              isPrimary: true,
              additionalIndex: null,
              classId: draft.classId!,
              className: _nameOf(classCatalog, draft.classId!),
              level: draft.primaryClassLevel,
              subclassId: draft.subclassId,
            ),
          for (var i = 0; i < draft.additionalClasses.length; i++)
            (
              isPrimary: false,
              additionalIndex: i,
              classId: draft.additionalClasses[i].classId,
              className: _nameOf(
                classCatalog,
                draft.additionalClasses[i].classId,
              ),
              level: draft.additionalClasses[i].level,
              subclassId: draft.additionalClasses[i].subclassId,
            ),
        ];

    // Niveau de lanceur castable partagé (RAW doc section 5.1) : calculé UNE
    // SEULE FOIS sur TOUTES les classes lanceuses "non-pacte" du build,
    // jamais par classe individuellement.
    final nonPactCasters = [
      for (final entry in allClasses)
        if (SpellSlotProgression.isNonPactCasterClass(entry.className))
          (className: entry.className, level: entry.level),
    ];
    final sharedTotals = SpellSlotProgression.totalsForClasses(nonPactCasters);
    final maxCastableSpellLevel = SpellSlotProgression.maxCastableSpellLevel(
      sharedTotals,
    );

    final casters = <SpellcastingLoopItem>[];
    WarlockSpellcastingLoopItem? warlock;

    for (final entry in allClasses) {
      final rule = ClassSpellcastingRegistry.ruleForFrenchName(entry.className);
      if (rule.casterType == CasterType.pact) {
        final pact = SpellSlotProgression.pactMagicFor(entry.level);
        warlock = WarlockSpellcastingLoopItem(
          isPrimary: entry.isPrimary,
          additionalIndex: entry.additionalIndex,
          classId: entry.classId,
          classLevel: entry.level,
          subclassId: entry.subclassId,
          cantripQuota:
              SpellsKnownProgression.cantripsKnownByLevel[entry
                  .className]?[entry.level] ??
              0,
          spellQuota:
              SpellsKnownProgression.spellsKnownByLevel[entry.className]?[entry
                  .level] ??
              0,
          maxCastableSpellLevel: pact?.slotLevel ?? 0,
          showPactChoice: entry.level >= 3,
        );
        continue;
      }
      if (!rule.isCaster) continue;

      // Décision du chef de projet (04/12/2026, spec visuelle section 15
      // point 2) : le Magicien est traité comme "connu" (grimoire seul) à
      // la création, pas "préparable" — bien que [rule.preparesSpells]
      // vaille `true` pour lui (RAW en jeu, inchangé par ailleurs).
      final isMagicien = entry.className == 'Magicien';
      final isPreparedCaster = rule.preparesSpells && !isMagicien;

      int cantripQuota;
      int spellQuota;
      if (isPreparedCaster) {
        cantripQuota =
            SpellsKnownProgression.cantripsKnownByLevel[entry.className]?[entry
                .level] ??
            0;
        final abilityKey = rule.spellcastingAbilityKey;
        final abilityModifier = abilityKey == null
            ? 0
            : AbilityScoreRules.abilityModifier(
                finalAbilityScores[abilityKey] ?? 10,
              );
        spellQuota =
            PreparedSpellsLimit.limitFor(
              className: entry.className,
              classLevel: entry.level,
              abilityModifier: abilityModifier,
            ) ??
            0;
        // Garde-fou RAW : `PreparedSpellsLimit.limitFor` plancher à 1 dès
        // qu'un lanceur PRÉPARE (ex. Paladin/Rôdeur demi-lanceurs), même à
        // un niveau de classe où il n'a RAW ENCORE AUCUN emplacement de
        // sort (Paladin/Rôdeur niveau 1, RAW : aucun sort avant le niveau
        // 2) — ce plancher n'est RAW valide que pour un lanceur qui CASTE
        // déjà au moins un niveau de sort À SON PROPRE NIVEAU DE CLASSE.
        // [maxCastableSpellLevel] (partagé/combiné, RAW doc section 5.1)
        // n'est PAS la bonne source ici : RAW, les sorts connus/préparés de
        // CHAQUE classe se calculent "comme si elle était seule", à SON
        // PROPRE niveau (RAW doc section 6) — utiliser la valeur partagée
        // ferait apparaître à tort un quota pour un demi-lanceur niveau 1
        // (ex. Paladin) dès qu'une AUTRE classe lanceuse du build contribue
        // des emplacements. On recalcule donc le plus haut niveau de sort
        // castable STANDALONE de cette classe, à son propre niveau.
        final ownMaxCastableLevel = SpellSlotProgression.maxCastableSpellLevel(
          SpellSlotProgression.slotsForLevel(entry.className, entry.level),
        );
        if (ownMaxCastableLevel == 0) spellQuota = 0;
      } else {
        cantripQuota =
            SpellsKnownProgression.cantripsKnownByLevel[entry.className]?[entry
                .level] ??
            0;
        spellQuota =
            SpellsKnownProgression.spellsKnownByLevel[entry.className]?[entry
                .level] ??
            0;
      }

      // Rien à proposer pour cette classe à ce niveau (ex. Paladin/Rôdeur
      // niveau 1, RAW : aucun cantrip ni aucun sort avant le niveau 2) :
      // jamais d'itération vide dans la boucle, même convention que les
      // étapes "sautées silencieusement" ailleurs dans ce module.
      if (cantripQuota == 0 && spellQuota == 0) continue;

      casters.add(
        SpellcastingLoopItem(
          isPrimary: entry.isPrimary,
          additionalIndex: entry.additionalIndex,
          classId: entry.classId,
          className: entry.className,
          classLevel: entry.level,
          subclassId: entry.subclassId,
          isPreparedCaster: isPreparedCaster,
          cantripQuota: cantripQuota,
          spellQuota: spellQuota,
          maxCastableSpellLevel: maxCastableSpellLevel,
        ),
      );
    }

    return (casters: casters, warlock: warlock);
  }

  static String _nameOf(ClassCatalog catalog, int classId) {
    for (final option in catalog.classes) {
      if (option.id == classId) return option.name;
    }
    return 'Classe #$classId';
  }
}
