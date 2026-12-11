import 'package:flutter/material.dart';

/// Les 3 onglets de l'écran "Groupe" — Membres/Butin voir
/// `docs/cahier-des-charges/12-partage-et-groupes.md` section 2.2 ; Notes
/// (carnet personnel pendant la partie) ajouté le 16/09/2026, demande
/// utilisateur hors cahier des charges.
///
/// [icon] est réintroduite le 11/12/2026 : la navigation entre onglets
/// repasse d'un `SegmentedTabBar<GroupTab>` (simple soulignement sous un
/// libellé texte, sans icône, posé juste sous `WoodBackHeader`) à une
/// `BottomTabBar<GroupTab>` (`core/widgets/bottom_tab_bar.dart`, barre à
/// icônes en pied d'écran, même composant que la fiche personnage) — voir
/// `group_screen.dart`. Les icônes reprennent celles déjà utilisées ailleurs
/// dans l'app pour ces mêmes concepts (`group_list_screen.dart`,
/// `group_treasure_tab_body.dart`, `group_notes_tab_body.dart`). `headerTitle`
/// ne redevient pas utile pour autant : le header de `group_screen.dart`
/// affiche toujours le nom du groupe, jamais un titre dépendant de l'onglet
/// actif (décision confirmée par l'agent direction-artistique).
enum GroupTab {
  members(label: 'Membres', icon: Icons.groups_outlined),
  treasure(label: 'Butin', icon: Icons.inventory_2_outlined),
  notes(label: 'Notes', icon: Icons.edit_note_outlined);

  const GroupTab({required this.label, required this.icon});

  final String label;
  final IconData icon;
}
