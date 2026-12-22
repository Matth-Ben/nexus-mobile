import '../../character_creation/domain/ability_score_rules.dart';

/// Dérivation du plafond de concurrence de "Bricolage magique" (aptitude de
/// classe Artificier, niveau 1, ticket Project #7 #374 — chantier "Fiche
/// V3") : le nombre d'objets portant une propriété de Bricolage magique
/// ACTIVE simultanément est plafonné au modificateur d'Intelligence COURANT
/// du personnage, minimum 1 — RAW confirmée par l'agent `regles-dnd`
/// (21/12/2026) : la maquette source affichait à tort "1/4", valeur
/// correcte seulement pour un modificateur de +4. Ce n'est pas une
/// recharge par repos (voir `data/character_repository.dart::applyRest`,
/// qui ne lit/écrit jamais `character_magical_tinkering_properties`) mais
/// un plafond de concurrence pur : au-delà, le plus ancien effet actif
/// s'éteint automatiquement (voir
/// `domain/magical_tinkering_property.dart::MagicalTinkeringState
/// .oldestInventoryItemId`).
///
/// Recalculé à chaque affichage depuis le score d'Intelligence effectif du
/// personnage (`CharacterDetail.abilityScores['int']`) — jamais une valeur
/// stockée figée, pour ne pas désynchroniser si l'Intelligence change
/// (amélioration de caractéristiques, objet magique...).
///
/// Réutilise `AbilityScoreRules.abilityModifier` tel quel plutôt que de le
/// dupliquer — même convention déjà actée par
/// `domain/saving_throw_calculator.dart`/`domain/skill_bonus_calculator.dart`
/// pour ce même utilitaire pur sans état.
abstract final class MagicalTinkeringCap {
  /// Plafond actuel pour un score d'Intelligence [intelligenceScore] donné
  /// (`CharacterDetail.abilityScores['int'] ?? 10` côté appelant, même
  /// repli défensif qu'ailleurs dans ce dépôt pour une caractéristique
  /// absente).
  static int capFor(int intelligenceScore) {
    final modifier = AbilityScoreRules.abilityModifier(intelligenceScore);
    return modifier < 1 ? 1 : modifier;
  }
}
