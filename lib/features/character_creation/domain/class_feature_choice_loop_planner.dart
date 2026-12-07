import 'character_creation_draft.dart';
import 'class_catalog.dart';
import 'class_feature_mechanic.dart';
import 'subclass_choice_catalog.dart';

/// Un élément de la boucle généralisée "Groupe A" (Manœuvres/Tirs
/// arcaniques/Runes/Disciplines élémentaires/Métamagie/Infusions) — ticket
/// Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 1.
///
/// [isPrimary]/[additionalIndex] identifient où écrire la réponse dans le
/// brouillon (`CharacterCreationDraft.classFeatureOptionChoices`, clé
/// [classId] — même convention que `MulticlassChoiceItem`).
class ClassFeatureLoopItem {
  const ClassFeatureLoopItem({
    required this.isPrimary,
    required this.additionalIndex,
    required this.classId,
    required this.className,
    required this.classLevel,
    required this.subclassId,
    required this.definition,
    required this.quota,
  });

  final bool isPrimary;

  /// Index dans `CharacterCreationDraft.additionalClasses`, `null` si
  /// [isPrimary].
  final int? additionalIndex;

  final int classId;
  final String className;

  /// Niveau FINAL de [classId] dans le build (pas le palier RAW où la
  /// mécanique apparaît pour la première fois) — voir
  /// [ClassFeatureMechanics.totalAtLevel].
  final int classLevel;

  /// Sous-classe choisie de [classId], nécessaire pour filtrer le
  /// catalogue par `subclass_id` pour une mécanique de sous-classe —
  /// `null` pour une aptitude de CLASSE ([definition.isClassAptitude]).
  final int? subclassId;

  final ClassFeatureMechanicDefinition definition;

  /// `ClassFeatureMechanics.totalAtLevel(definition.kind, classLevel)` —
  /// toujours strictement positif (un quota nul n'est jamais ajouté à la
  /// liste, voir [ClassFeatureChoiceLoopPlanner.plan]).
  final int quota;
}

/// Calcule la liste, ordonnée (classe de départ d'abord, puis les classes
/// additionnelles dans l'ordre de `CharacterCreationDraft.additionalClasses`
/// — même convention que `MulticlassChoiceLoopPlanner`/
/// `MulticlassSpellcastingLoopPlanner`), des itérations du Groupe A pour le
/// build complet — ticket Project #7 PR 5/6.
///
/// Une classe du build déclenche au plus UNE itération (RAW doc section 1 :
/// chaque sous-classe/classe concernée n'a jamais deux de ces 6 mécaniques
/// simultanément) — voir [ClassFeatureMechanics.matchFor].
///
/// Liste vide si aucune classe du build ne déclenche l'une des 6 mécaniques
/// (cas majoritaire) : `ClassFeatureChoiceLoopScreen` n'est alors jamais
/// poussé, voir `presentation/multiclass_choice_loop_screen.dart::_submit`.
abstract final class ClassFeatureChoiceLoopPlanner {
  static List<ClassFeatureLoopItem> plan({
    required CharacterCreationDraft draft,
    required ClassCatalog classCatalog,
    required SubclassChoiceCatalog anyLevelSubclassCatalog,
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

    final items = <ClassFeatureLoopItem>[];
    for (final entry in allClasses) {
      final subclassName = entry.subclassId == null
          ? null
          : anyLevelSubclassCatalog.nameOf(
              classId: entry.classId,
              subclassId: entry.subclassId!,
            );
      final definition = ClassFeatureMechanics.matchFor(
        className: entry.className,
        subclassName: subclassName,
      );
      if (definition == null) continue;

      final quota = ClassFeatureMechanics.totalAtLevel(
        definition.kind,
        entry.level,
      );
      if (quota <= 0) continue;

      items.add(
        ClassFeatureLoopItem(
          isPrimary: entry.isPrimary,
          additionalIndex: entry.additionalIndex,
          classId: entry.classId,
          className: entry.className,
          classLevel: entry.level,
          subclassId: definition.isClassAptitude ? null : entry.subclassId,
          definition: definition,
          quota: quota,
        ),
      );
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
