import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';

/// Les 5 onglets de la fiche personnage — voir
/// `docs/cahier-des-charges/05-ux-navigation.md`. Les 5 ont désormais un
/// contenu réel ([character]/[skills]/[spells]/[inventory]/[story]).
///
/// [label]/[headerTitle] sont des méthodes (pas des champs `const`, chantier
/// "traduction de l'app" Phase B, lot "Characters — fiche
/// (identité/statistiques)") — un enum `const` ne peut pas porter de texte
/// résolu via `AppLocalizations.of(context)`, qui a besoin d'un
/// `BuildContext` au moment de l'appel : voir le "pattern liste localisée en
/// fonction `(l10n) => [...]`" déjà utilisé ailleurs dans ce dépôt pour le
/// même problème sur des listes de catalogue.
///
/// Le pied de fiche lui-même (barre d'onglets à icônes) n'est plus porté par
/// ce fichier : depuis le 11/12/2026, il est rendu via le composant partagé
/// générique `BottomTabBar<CharacterDetailTab>`
/// (`core/widgets/bottom_tab_bar.dart`), construit à partir de [icon] et
/// [label] à l'appel (`character_detail_screen.dart`/
/// `shared_character_view_screen.dart`) — voir la doc de classe de
/// `BottomTabBar` pour les valeurs visuelles (reprises à l'identique de
/// l'ancienne `CharacterDetailTabBar` de ce fichier).
enum CharacterDetailTab {
  character(Icons.person),
  skills(Icons.star_outline),
  spells(Icons.auto_fix_high_outlined),
  inventory(Icons.backpack_outlined),
  story(Icons.description_outlined);

  const CharacterDetailTab(this.icon);

  final IconData icon;

  /// Libellé affiché dans le pied de fiche (`BottomTabBar<CharacterDetailTab>`,
  /// voir `core/widgets/bottom_tab_bar.dart`), déjà en majuscules.
  String label(AppLocalizations l10n) => switch (this) {
    CharacterDetailTab.character => l10n.characterDetailTabCharacterLabel,
    CharacterDetailTab.skills => l10n.characterDetailTabSkillsLabel,
    CharacterDetailTab.spells => l10n.characterDetailTabSpellsLabel,
    CharacterDetailTab.inventory => l10n.characterDetailTabInventoryLabel,
    CharacterDetailTab.story => l10n.characterDetailTabStoryLabel,
  };

  /// Titre affiché dans `WoodBackHeader` en tête de la fiche personnage
  /// quand cet onglet est actif — voir `09-maquettes-captures.md`.
  String headerTitle(AppLocalizations l10n) => switch (this) {
    CharacterDetailTab.character => l10n.characterDetailTabCharacterTitle,
    CharacterDetailTab.skills => l10n.characterDetailTabSkillsTitle,
    CharacterDetailTab.spells => l10n.characterDetailTabSpellsTitle,
    CharacterDetailTab.inventory => l10n.characterDetailTabInventoryTitle,
    CharacterDetailTab.story => l10n.characterDetailTabStoryTitle,
  };
}
