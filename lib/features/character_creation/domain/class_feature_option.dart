/// Une option de l'une des 6 mécaniques du Groupe A (Manœuvres/Tirs
/// arcaniques/Runes/Disciplines élémentaires/Métamagie/Infusions) proposées
/// par [ClassFeatureChoiceLoopScreen] (ticket Project #7 PR 5/6,
/// `docs/spec-choix-classe-avances.md` section 1) — nom/description déjà
/// résolus via `translations` (`entity_type = 'class_option'`), voir
/// `data/character_creation_repository.dart::fetchClassFeatureOptionCatalog`.
///
/// Modèle UNIQUE pour les 6 mécaniques (contrairement à la montée de niveau
/// existante, qui garde un `LevelUpXxxOption` par mécanique — voir
/// `docs/spec-choix-classe-avances.md` section 0 : "seuls changent l'icône,
/// la couleur d'accent, le texte du titre de section et la source du
/// catalogue") : à la création, il n'y a jamais d'exclusion "déjà connu"
/// (aucun personnage en base encore), donc aucune des subtilités de lecture
/// par mécanique de `CharacterRepository` (résolution de
/// `class_features.choice_type`, filtre `class_id`/`subclass_id`...) n'a de
/// pertinence côté modèle — seule la REQUÊTE (déjà généralisée côté
/// repository) diffère.
///
/// Volontairement une classe simple (pas `freezed`), même précédent que
/// `LevelUpManeuverOption`/`LevelUpInfusionOption`/`LevelUpMetamagicOption`.
class ClassFeatureOption {
  const ClassFeatureOption({
    required this.id,
    required this.name,
    required this.description,
    this.extraText,
  });

  /// `class_options.id` (entier côté Supabase, gardé en [Object] — même
  /// convention que `LevelUpManeuverOption.id`).
  final Object id;

  final String name;

  final String description;

  /// Texte informatif complémentaire, purement affiché en `subtitle` en
  /// plus de [description] — `class_options.prerequisites->>'cost'`
  /// (Métamagie, coût en points de sorcellerie) ou `->>'text'` (Infusions,
  /// type de support d'objet requis), `null` pour les 4 autres mécaniques
  /// (Manœuvres/Tirs arcaniques/Runes/Disciplines élémentaires, qui n'ont
  /// jamais de prérequis/coût textuel pertinent — voir
  /// `docs/spec-choix-classe-avances.md` section 0).
  final String? extraText;
}
