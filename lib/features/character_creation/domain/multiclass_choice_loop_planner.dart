import 'character_creation_draft.dart';
import 'class_catalog.dart';
import 'class_choice_rules.dart';
import 'subclass_choice_catalog.dart';
import 'subclass_choice_option.dart';

/// Nature d'un élément de la boucle généralisée "Sous-classe"/"Choix nommé"
/// — `docs/spec-creation-niveau-n.md` section 3, ticket Project #7 PR 2/6.
enum MulticlassChoiceKind { subclass, namedChoice }

/// Un élément EN ATTENTE de la boucle "Sous-classe"/"Choix nommé" — une
/// classe du build qui doit encore résoudre son choix de sous-classe (seuil
/// atteint, `subclasses.available_from_level`, RAW doc section 3) ou son
/// choix nommé de niveau 1 (Style de combat du Guerrier/Ennemi juré du
/// Rôdeur, `domain/class_choice_rules.dart::ClassChoiceKind`).
///
/// [isPrimary]/[additionalIndex] identifient où écrire la réponse dans le
/// brouillon : `CharacterCreationDraft.subclassId`/`classFeatureChoiceValue`/
/// `subclassFeatureChoiceValue` pour la classe de départ, ou
/// `ClassLevelEntry` correspondante de `additionalClasses` sinon — voir
/// `presentation/multiclass_choice_loop_screen.dart`.
class MulticlassChoiceItem {
  const MulticlassChoiceItem({
    required this.isPrimary,
    required this.additionalIndex,
    required this.classId,
    required this.className,
    required this.classLevel,
    required this.kind,
    this.subclassOptions = const [],
    this.namedChoiceKind,
  });

  final bool isPrimary;

  /// Index dans `CharacterCreationDraft.additionalClasses`, `null` si
  /// [isPrimary].
  final int? additionalIndex;

  final int classId;
  final String className;

  /// Niveau DANS [classId] (pas le niveau total du personnage).
  final int classLevel;

  final MulticlassChoiceKind kind;

  /// Options de sous-classe candidates — uniquement pour
  /// [MulticlassChoiceKind.subclass], vide sinon.
  final List<SubclassChoiceOption> subclassOptions;

  /// `null` sauf pour [MulticlassChoiceKind.namedChoice].
  final ClassChoiceKind? namedChoiceKind;
}

/// Calcule la liste, ordonnée (classe de départ d'abord si concernée, puis
/// les classes additionnelles dans l'ordre de
/// `CharacterCreationDraft.additionalClasses`), des choix de sous-classe/nommés
/// encore EN ATTENTE pour le build complet — ticket Project #7 PR 2/6,
/// `docs/spec-creation-niveau-n.md` section 3.
///
/// Garde-fous RAW appliqués (voir `docs/regles-creation-niveau-n.md` section
/// 3) :
/// - Sous-classe : vérifiée classe par classe, jamais sur le niveau total —
///   [MulticlassChoiceItem] de type [MulticlassChoiceKind.subclass] produit
///   seulement si `classLevel >= seuil` ET qu'aucune sous-classe n'est
///   encore choisie pour cette classe.
/// - Choix nommé : UNIQUEMENT pour les classes ADDITIONNELLES — celui de la
///   classe de départ (si Guerrier/Rôdeur) est toujours déjà résolu PLUS TÔT
///   dans l'assistant (`ClassChoiceStepScreen`, atteinte directement depuis
///   `ClassStepScreen._submit`, inconditionnel du niveau puisque ce choix se
///   fait RAW dès le niveau 1) — ne JAMAIS re-proposer ce choix ici pour la
///   classe de départ, qui ne doit jamais apparaître avec
///   [MulticlassChoiceKind.namedChoice].
///
/// **Hors périmètre, signalé au chef de projet** (voir le rapport de la
/// tâche qui a introduit cette fonction) : l'Expertise du Roublard
/// (`ClassChoiceKind.expertise`) n'est PAS couverte par ce planificateur
/// pour une classe additionnelle — sa liste de compétences candidates
/// dépend de la résolution complète des maîtrises (choix de compétences de
/// classe + historique + race + maîtrises réduites de multiclassage,
/// `MulticlassProficiencies`), non encore généralisée pour ce cas. Un
/// Roublard additionnel n'obtient donc pas encore son Expertise à la
/// création directe.
abstract final class MulticlassChoiceLoopPlanner {
  static List<MulticlassChoiceItem> plan({
    required CharacterCreationDraft draft,
    required ClassCatalog classCatalog,
    required SubclassChoiceCatalog anyLevelSubclassCatalog,
  }) {
    final items = <MulticlassChoiceItem>[];

    final primaryClassId = draft.classId;
    if (primaryClassId != null) {
      final threshold = anyLevelSubclassCatalog.availableFromLevelFor(
        primaryClassId,
      );
      if (threshold != null &&
          draft.primaryClassLevel >= threshold &&
          draft.subclassId == null) {
        items.add(
          MulticlassChoiceItem(
            isPrimary: true,
            additionalIndex: null,
            classId: primaryClassId,
            className: _nameOf(classCatalog, primaryClassId),
            classLevel: draft.primaryClassLevel,
            kind: MulticlassChoiceKind.subclass,
            subclassOptions:
                anyLevelSubclassCatalog.optionsFor(primaryClassId) ?? const [],
          ),
        );
      }
      // Jamais de choix nommé en attente pour la classe de départ : voir la
      // doc de classe.
    }

    for (var index = 0; index < draft.additionalClasses.length; index++) {
      final entry = draft.additionalClasses[index];
      final className = _nameOf(classCatalog, entry.classId);

      final threshold = anyLevelSubclassCatalog.availableFromLevelFor(
        entry.classId,
      );
      if (threshold != null &&
          entry.level >= threshold &&
          entry.subclassId == null) {
        items.add(
          MulticlassChoiceItem(
            isPrimary: false,
            additionalIndex: index,
            classId: entry.classId,
            className: className,
            classLevel: entry.level,
            kind: MulticlassChoiceKind.subclass,
            subclassOptions:
                anyLevelSubclassCatalog.optionsFor(entry.classId) ?? const [],
          ),
        );
      }

      final namedKind = ClassChoiceRules.kindFor(entry.classId);
      if (namedKind != null && entry.classFeatureChoiceValue == null) {
        items.add(
          MulticlassChoiceItem(
            isPrimary: false,
            additionalIndex: index,
            classId: entry.classId,
            className: className,
            classLevel: entry.level,
            kind: MulticlassChoiceKind.namedChoice,
            namedChoiceKind: namedKind,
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
