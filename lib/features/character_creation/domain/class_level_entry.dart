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
/// PR 2/6 du ticket Project #7 : la boucle "Sous-classe"/"Choix nommé" est
/// désormais généralisée au multiclassage
/// (`presentation/multiclass_choice_loop_screen.dart`), ce qui nécessite de
/// stocker, PAR classe additionnelle, les trois choix auparavant portés
/// uniquement par les champs "classe de départ" de
/// `CharacterCreationDraft` (`subclassId`/`classFeatureChoiceValue`/
/// `subclassFeatureChoiceValue`) — annoncé par le commentaire d'origine de
/// cette classe (voir l'historique Git).
///
/// La classe de départ elle-même continue d'utiliser EXCLUSIVEMENT les
/// champs `CharacterCreationDraft.subclassId`/`classFeatureChoiceValue`/
/// `subclassFeatureChoiceValue` (jamais ces trois champs-ci, même si la
/// classe de départ est aussi représentée ailleurs) : voir
/// `CharacterCreationDraft.additionalClasses`.
///
/// Les sorts (sections 5-6 de `docs/spec-creation-niveau-n.md`) restent
/// PAR CONTRE hors de ce modèle : voir
/// `CharacterCreationDraft.multiclassSpellSelections`, qui couvre TOUTES les
/// classes du build (de départ et additionnelles) de façon uniforme plutôt
/// que de dupliquer un champ ici pour les seules classes additionnelles —
/// rationale détaillé sur ce champ.
@freezed
abstract class ClassLevelEntry with _$ClassLevelEntry {
  const factory ClassLevelEntry({
    /// `classes.id` de cette classe additionnelle.
    required int classId,

    /// Niveau DANS cette classe (1 à `CharacterCreationDraft.totalLevel`).
    required int level,

    /// Sous-classe choisie pour CETTE classe additionnelle (`subclasses.id`),
    /// résolue par la boucle généralisée dès que [level] atteint le seuil de
    /// déverrouillage de cette classe (`subclasses.available_from_level`,
    /// RAW doc section 3) — `null` tant que non choisie, ou si cette classe
    /// n'a pas encore atteint son seuil.
    int? subclassId,

    /// Choix nommé de niveau 1 propre à CETTE classe additionnelle (Style de
    /// combat du Guerrier/Ennemi juré du Rôdeur — voir
    /// `domain/class_choice_rules.dart::ClassChoiceKind`), résolu par la
    /// boucle généralisée. `null` tant que non choisi, ou si cette classe
    /// n'a pas de choix nommé de niveau 1 (voir
    /// `ClassChoiceRules.kindFor`).
    String? classFeatureChoiceValue,

    /// Second choix de niveau 1 propre à la SOUS-CLASSE de [subclassId] (ex.
    /// type de dragon pour l'Ancêtre draconique du Lignage draconique de
    /// l'Ensorceleur), résolu par la boucle généralisée. `null` tant que non
    /// choisi, ou si [subclassId] n'a pas de second choix.
    String? subclassFeatureChoiceValue,
  }) = _ClassLevelEntry;
}
