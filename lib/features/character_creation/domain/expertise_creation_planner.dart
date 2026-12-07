import 'dart:math' as math;

import '../../characters/domain/expertise_known_progression.dart';
import 'character_creation_draft.dart';
import 'class_catalog.dart';

/// Résultat de [ExpertiseCreationPlanner.plan] pour `ExpertiseStepScreen`
/// (Groupe C, ticket Project #7 PR 5/6,
/// `docs/spec-choix-classe-avances.md` section 3).
class ExpertiseCreationPlan {
  const ExpertiseCreationPlan({
    required this.quota,
    required this.allowsThievesToolsSubstitution,
    required this.candidateSkillNames,
    required this.roguishClassLevel,
    required this.bardClassLevel,
  });

  /// Quota combiné EFFECTIF (plafonné au nombre de candidats disponibles,
  /// substitution outils de voleur incluse — même règle que
  /// `ExpertiseStepSelection.effectiveQuota`) — 0 si aucun déclenchement
  /// concerné par cette étape (`ExpertiseStepScreen` n'est alors jamais
  /// poussé).
  final int quota;

  /// `true` si le Roublard atteint le niveau 6 dans ce build ET que
  /// l'édition verrouille 2014 (RAW : substitution Roublard uniquement,
  /// jamais pour le Barde, jamais en 2024 — voir
  /// `ExpertiseKnownProgression.allowsThievesToolsSubstitution`).
  final bool allowsThievesToolsSubstitution;

  /// Compétences déjà maîtrisées du personnage (toutes sources), MOINS
  /// celles déjà promues en Expertise plus tôt dans le parcours (niveau 1
  /// du Roublard, `draft.expertiseSkillChoices` — RAW doc Groupe C :
  /// "exclusion cumulative, pas juste par classe").
  final List<String> candidateSkillNames;

  /// Niveau FINAL du Roublard dans le build, `null` s'il n'y est pas —
  /// pour la persistance (`character_class_options.level`).
  final int? roguishClassLevel;

  /// Niveau FINAL du Barde dans le build, `null` s'il n'y est pas — pour la
  /// persistance.
  final int? bardClassLevel;
}

/// Calcule le quota combiné/le pool de candidats du Groupe C — ticket
/// Project #7 PR 5/6.
///
/// Déclenchements couverts (RAW doc Groupe C, `edition` toujours traité
/// comme `'2014'` — D280, le projet verrouille cette édition) :
/// - Roublard niveau >= 6 : +2 (le niveau 1 est déjà couvert par
///   `ClassChoiceStepScreen`, hors périmètre de cette planification).
/// - Barde niveau >= 3 : +2 ; niveau >= 10 : +2 supplémentaires (jusqu'à 4).
///
/// Les deux déclenchements piochent dans le MÊME pool global (RAW : pas de
/// notion "par classe") — voir [ExpertiseCreationPlan.candidateSkillNames].
abstract final class ExpertiseCreationPlanner {
  /// `classes.id` du Roublard/Barde — mêmes noms que
  /// `ExpertiseKnownProgression.roguishClassName`/`.bardClassName`.
  static int _rogueQuotaAt(int level) => level >= 6 ? 2 : 0;

  static int _bardQuotaAt(int level) {
    var total = 0;
    if (level >= 3) total += 2;
    if (level >= 10) total += 2;
    return total;
  }

  static ExpertiseCreationPlan plan({
    required CharacterCreationDraft draft,
    required ClassCatalog classCatalog,
    required List<String> allProficientSkillNames,
  }) {
    final allClasses = <({String className, int level})>[
      if (draft.classId != null)
        (
          className: _nameOf(classCatalog, draft.classId!),
          level: draft.primaryClassLevel,
        ),
      for (final entry in draft.additionalClasses)
        (className: _nameOf(classCatalog, entry.classId), level: entry.level),
    ];

    var rawQuota = 0;
    var allowsThievesTools = false;
    int? roguishLevel;
    int? bardLevel;
    for (final entry in allClasses) {
      if (entry.className == ExpertiseKnownProgression.roguishClassName) {
        rawQuota += _rogueQuotaAt(entry.level);
        if (entry.level >= 6) {
          allowsThievesTools = true;
          roguishLevel = entry.level;
        }
      } else if (entry.className == ExpertiseKnownProgression.bardClassName) {
        final bardQuota = _bardQuotaAt(entry.level);
        rawQuota += bardQuota;
        if (bardQuota > 0) bardLevel = entry.level;
      }
    }

    final alreadyExpertise = <String>{...draft.expertiseSkillChoices};
    final candidates = [
      for (final name in allProficientSkillNames)
        if (!alreadyExpertise.contains(name)) name,
    ];

    final availableOptionsCount =
        candidates.length + (allowsThievesTools ? 1 : 0);
    final quota = math.min(rawQuota, availableOptionsCount);

    return ExpertiseCreationPlan(
      quota: quota,
      allowsThievesToolsSubstitution: allowsThievesTools,
      candidateSkillNames: candidates,
      roguishClassLevel: roguishLevel,
      bardClassLevel: bardLevel,
    );
  }

  static String _nameOf(ClassCatalog catalog, int classId) {
    for (final option in catalog.classes) {
      if (option.id == classId) return option.name;
    }
    return 'Classe #$classId';
  }
}
