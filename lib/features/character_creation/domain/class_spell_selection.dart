import 'package:freezed_annotation/freezed_annotation.dart';

part 'class_spell_selection.freezed.dart';

/// Sorts choisis pour UNE classe lanceuse de sorts "non-pacte" du build, à la
/// boucle généralisée "Sorts" (`docs/spec-creation-niveau-n.md` sections 5-6,
/// ticket Project #7 PR 2/6) — clé de
/// `CharacterCreationDraft.multiclassSpellSelections` : `classes.id` de la
/// classe concernée (classe de départ ou additionnelle, les deux rangées
/// dans la même carte, voir la doc de ce champ).
///
/// Utilisé UNIQUEMENT quand `CharacterCreationDraft.totalLevel > 1` — un
/// personnage mono-classe de niveau 1 (cas majoritaire) continue d'utiliser
/// EXCLUSIVEMENT `CharacterCreationDraft.classCantripChoices`/
/// `classLevelOneSpellChoices` (comportement strictement inchangé, voir
/// `docs/spec-creation-niveau-n.md` section 8 et
/// `presentation/spells_step_screen.dart`).
///
/// [spells] est une liste PLATE couvrant tous les niveaux de sort
/// disponibles pour cette classe à son niveau — PAS un sous-ensemble par
/// niveau de sort individuel : RAW 5e, le quota de sorts connus/préparés
/// d'une classe (`docs/regles-creation-niveau-n.md` section 6) est un seul
/// total partagé sur l'ensemble des niveaux de sort castables, jamais
/// réparti niveau par niveau (déjà le choix retenu par la montée de niveau
/// généralisée, `features/characters/presentation/level_up_screen.dart
/// ::_SpellSelectionTab.spells`, reconduit ici pour la même raison RAW,
/// signalé dans le rapport de la tâche qui a introduit ce fichier : ni la
/// RAW doc ni la spec visuelle de ce ticket ne tranchaient explicitement ce
/// point).
@freezed
abstract class ClassSpellSelection with _$ClassSpellSelection {
  const factory ClassSpellSelection({
    /// Sorts mineurs ("cantrips") choisis, noms affichés — même convention
    /// noms-plutôt-qu'ids que `CharacterCreationDraft.classSkillChoices`.
    @Default(<String>[]) List<String> cantrips,

    /// Sorts de niveau >= 1 choisis, TOUS niveaux confondus (voir la doc de
    /// classe) — noms affichés.
    @Default(<String>[]) List<String> spells,
  }) = _ClassSpellSelection;
}
