import 'package:freezed_annotation/freezed_annotation.dart';

import 'subclass_choice_option.dart';

part 'subclass_choice_catalog.freezed.dart';

/// Sous-classes à choisir dès le niveau 1, par `classes.id`.
///
/// Une classe est « concernée » si elle porte, aux données, une aptitude de
/// niveau 1 `class_features.choice_type = 'sous_classe'` (voir
/// `SubclassChoiceRowMapper`) : elle est alors une clé de
/// [optionsByClassId], même si sa liste d'options est vide (cas défensif :
/// données incomplètes). Aucune classe n'est désignée par son nom.
@freezed
abstract class SubclassChoiceCatalog with _$SubclassChoiceCatalog {
  const SubclassChoiceCatalog._();

  const factory SubclassChoiceCatalog({
    required Map<int, List<SubclassChoiceOption>> optionsByClassId,

    /// Niveau de déverrouillage de la sous-classe (`subclasses
    /// .available_from_level`, RAW doc section 3), par `classes.id` — rempli
    /// UNIQUEMENT par `SubclassChoiceRepository.fetchSubclassChoices` (any
    /// level, ticket Project #7 PR 2/6), vide pour le catalogue "niveau 1
    /// uniquement" historique (`fetchLevelOneSubclassChoices`), qui n'en a
    /// jamais eu besoin (son seul usage, `ClassStepScreen`/
    /// `SubclassStepScreen`, ne concerne que le niveau 1 par construction).
    @Default(<int, int>{}) Map<int, int> availableFromLevelByClassId,
  }) = _SubclassChoiceCatalog;

  /// `true` si [classId] choisit sa sous-classe au niveau 1.
  bool isConcerned(int classId) => optionsByClassId.containsKey(classId);

  /// Seuil de déverrouillage de la sous-classe de [classId], `null` si cette
  /// classe n'est pas dans [availableFromLevelByClassId] (catalogue "niveau 1
  /// uniquement", ou classe non concernée par un choix de sous-classe).
  int? availableFromLevelFor(int classId) =>
      availableFromLevelByClassId[classId];

  /// Options de [classId] ; `null` si la classe n'est pas concernée, liste
  /// éventuellement vide si elle l'est mais qu'aucune sous-classe n'existe.
  List<SubclassChoiceOption>? optionsFor(int classId) =>
      optionsByClassId[classId];

  /// Nom de la sous-classe [subclassId] de [classId], `null` si introuvable.
  String? nameOf({required int classId, required int subclassId}) {
    final options = optionsByClassId[classId];
    if (options == null) return null;
    for (final option in options) {
      if (option.id == subclassId) return option.name;
    }
    return null;
  }
}
