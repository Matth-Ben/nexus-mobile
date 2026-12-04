import 'package:freezed_annotation/freezed_annotation.dart';

part 'class_level_entry.freezed.dart';

/// Une classe ajoutée au-delà de la classe de départ, à la nouvelle étape
/// "Niveau" de l'assistant de création (bouton "+ Ajouter une classe" —
/// `docs/spec-creation-niveau-n.md` section 2) — ticket Project #7 "Créer des
/// personnages de niveau supérieur à 1".
///
/// La classe de départ elle-même n'est JAMAIS représentée par cette classe :
/// elle reste portée par les champs existants de
/// `domain/character_creation_draft.dart` (`classId`/`subclassId`/
/// `classFeatureChoiceValue`/`subclassFeatureChoiceValue`/
/// `primaryClassLevel`) — voir `CharacterCreationDraft.additionalClasses`,
/// qui ne contient donc jamais la classe `is_primary`.
///
/// Fondations uniquement (voir le ticket) : pas encore de sous-classe/choix
/// nommé/sorts propres à CETTE classe — ces champs rejoindront ce modèle
/// quand la boucle "Sous-classe"/"Choix nommé"/"Sorts" sera généralisée au
/// multiclassage (hors périmètre de cette itération, voir le rapport de
/// tâche).
@freezed
abstract class ClassLevelEntry with _$ClassLevelEntry {
  const factory ClassLevelEntry({
    /// `classes.id` de cette classe additionnelle.
    required int classId,

    /// Niveau DANS cette classe (1 à `CharacterCreationDraft.totalLevel`).
    required int level,
  }) = _ClassLevelEntry;
}
