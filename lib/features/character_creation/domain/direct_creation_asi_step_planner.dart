import 'character_creation_draft.dart';
import 'class_catalog.dart';
import 'direct_creation_asi_calculator.dart';

/// Une carte de l'écran "Dons & augmentations" — ticket Project #7 PR 3/6,
/// `docs/spec-creation-niveau-n.md` section 4. Contrairement à la boucle
/// "Sous-classe"/"Choix nommé" (PR 2/6, une itération poussée à la fois),
/// TOUTES les cartes sont affichées simultanément sur un seul écran
/// défilant — voir `presentation/asi_step_screen.dart`.
class AsiCardItem {
  const AsiCardItem({
    required this.cardKey,
    required this.classId,
    required this.className,
    required this.classLevel,
  });

  /// Clé de `CharacterCreationDraft.asiCardSelections` pour cette carte —
  /// `'$classId:$classLevel'`, unique dans tout le build puisqu'une classe
  /// n'apparaît jamais deux fois (classe de départ OU additionnelle, jamais
  /// les deux) et qu'un même seuil ASI n'est jamais compté deux fois pour
  /// une même classe (`DirectCreationAsiCalculator.thresholdsForClassLevel`).
  final String cardKey;

  final int classId;
  final String className;

  /// Seuil ASI atteint (4, 8, 12, 16 ou 19, voir
  /// `LevelUpBlockRules.abilityScoreImprovementLevels`) — PAS le niveau
  /// final du personnage ni même le niveau final dans [classId], c'est bien
  /// le niveau DE CETTE AUGMENTATION précise qui est affiché sur le titre de
  /// carte ("Augmentation n°{index} — {className} (niveau {classLevel})",
  /// spec visuelle section 4).
  final int classLevel;
}

/// Calcule la liste ORDONNÉE des cartes "Dons & augmentations" du build
/// complet — ticket Project #7 PR 3/6, `docs/regles-creation-niveau-n.md`
/// section 4 et `docs/spec-creation-niveau-n.md` section 4.
///
/// Ordre : classe de départ d'abord (si elle a au moins un seuil ASI
/// atteint), puis les classes additionnelles dans l'ordre de
/// `CharacterCreationDraft.additionalClasses` — même convention que
/// `MulticlassChoiceLoopPlanner`/`MulticlassSpellcastingLoopPlanner`. Au
/// sein d'une même classe, les seuils sont dans l'ordre croissant (4 avant
/// 8, etc.) — voir [DirectCreationAsiCalculator.thresholdsForClassLevel].
///
/// Section 0 de la RAW doc : aucun ordre chronologique entre les N niveaux
/// n'est nécessaire, donc aucune ambiguïté sur "quel seuil arrive en
/// premier" entre deux classes différentes — l'ordre choisi ici (classe de
/// départ, puis additionnelles) est purement un choix de présentation,
/// jamais une contrainte RAW.
///
/// Liste vide si aucune classe du build n'atteint de seuil ASI (mono-classe
/// niveau < 4, ou multiclassage dont aucune classe n'atteint 4) — l'étape
/// "Dons & augmentations" est alors sautée silencieusement, voir
/// `presentation/ability_score_step_screen.dart::_submit`.
abstract final class DirectCreationAsiStepPlanner {
  static List<AsiCardItem> plan({
    required CharacterCreationDraft draft,
    required ClassCatalog classCatalog,
  }) {
    final allClasses = <({int classId, String className, int level})>[
      if (draft.classId != null)
        (
          classId: draft.classId!,
          className: _nameOf(classCatalog, draft.classId!),
          level: draft.primaryClassLevel,
        ),
      for (final entry in draft.additionalClasses)
        (
          classId: entry.classId,
          className: _nameOf(classCatalog, entry.classId),
          level: entry.level,
        ),
    ];

    final items = <AsiCardItem>[];
    for (final entry in allClasses) {
      for (final threshold
          in DirectCreationAsiCalculator.thresholdsForClassLevel(entry.level)) {
        items.add(
          AsiCardItem(
            cardKey: '${entry.classId}:$threshold',
            classId: entry.classId,
            className: entry.className,
            classLevel: threshold,
          ),
        );
      }
    }
    return items;
  }

  static String _nameOf(ClassCatalog catalog, int classId) {
    for (final option in catalog.classes) {
      if (option.id == classId) return option.name;
    }
    return 'Classe #$classId';
  }
}
