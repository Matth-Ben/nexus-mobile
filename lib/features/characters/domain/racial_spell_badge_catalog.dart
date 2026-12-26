/// Un sort rattaché à un trait racial JSONB (`races.traits`/
/// `subraces.traits`, voir `RacialSpellBadgeCatalog`), à un niveau TOTAL de
/// personnage donné — même grandeur que
/// `domain/racial_innate_spell_grant.dart::RacialInnateSpellGrant`, dupliqué
/// ici en plus léger (pas de `spellId`, inutile pour un simple badge
/// d'affichage) plutôt que réutilisé : cette table est codée en dur, jamais
/// résolue depuis `racial_innate_spells` à l'exécution (voir la doc de
/// classe de [RacialSpellBadgeCatalog]).
class RacialSpellBadgeSpellRef {
  const RacialSpellBadgeSpellRef({
    required this.name,
    required this.characterLevel,
    this.fromLineage = false,
  });

  /// Nom déjà traduit (FR) du sort — cette table est codée en dur en
  /// français comme le reste du contenu statique de ce dépôt (voir
  /// `domain/lineage_choice_catalog.dart`/`domain/feat_tag.dart` pour le
  /// même précédent), aucune traduction EN pour l'instant.
  final String name;

  final int characterLevel;

  /// Pour une référence lue sur la fiche (ticket Nexus #384, voir
  /// `RacialSpellBadgeResolver.sheetInnateSpellRefs`) : `true` si la ligne
  /// `racial_innate_spells` du sort vient de la lignée du personnage.
  final bool fromLineage;
}

/// Sorts de la fiche qu'une règle ajoute à ses [RacialSpellBadgeRule.spells]
/// (ticket Nexus #384) — voir [RacialSpellBadgeRule.sheetSpells].
enum RacialSpellBadgeSheetSource {
  /// Aucun : seuls les sorts codés de la règle.
  none,

  /// Sorts innés de la LIGNÉE du personnage présents sur la fiche (« Legs
  /// fiélon » 2024 : le legs choisi détermine les sorts).
  lineage,

  /// Tous les sorts innés raciaux présents sur la fiche (ligne commune et
  /// lignée : « Legs infernal » 2014, Thaumaturgie + legs 2014).
  all,
}

/// Une règle de rattachement "trait JSONB -> sort(s) inné(s) racial(aux)",
/// voir [RacialSpellBadgeCatalog].
class RacialSpellBadgeRule {
  const RacialSpellBadgeRule({
    required this.raceId,
    required this.traitName,
    this.spells = const [],
    this.lineageId,
    this.sheetSpells = RacialSpellBadgeSheetSource.none,
  });

  /// `races.id` — jamais `subraces.id` (voir [RacialSpellBadgeResolver],
  /// qui compare à `CharacterDetail.raceId`, jamais `subraceId`) : les 4
  /// races de l'univers fini confirmé par `dev-sql-api` (Drakéide, Génasi,
  /// Elfe 2024, Tieffelin 2024) portent toutes leur trait à sorts innés sur
  /// la race de base, jamais sur une sous-race précise.
  final int raceId;

  /// `race_lineages.id`, `null` si cette règle s'applique quelle que soit la
  /// lignée du personnage (ou qu'il n'en a pas) — voir
  /// `racial_innate_spell_repository.dart` pour la même distinction
  /// `lineage_id IS NULL` (toujours incluse) vs lignée précise.
  final int? lineageId;

  /// Nom EXACT (comparé après `trim()`/minuscule, voir
  /// [RacialSpellBadgeResolver]) du trait JSONB qui porte ces sorts —
  /// `races.traits[].name`/`subraces.traits[].name`, ex. "Legs infernal"
  /// pour le Tieffelin.
  final String traitName;

  final List<RacialSpellBadgeSpellRef> spells;

  /// Sorts lus sur la fiche ajoutés à [spells] (ticket Nexus #384) : les
  /// sorts innés raciaux réellement accordés au personnage (lignes
  /// `racial_innate_spells` de sa race et de sa lignée, voir
  /// `RacialInnateSpellTraits`), sans jamais coder en dur un
  /// `race_lineages.id` (différent d'un environnement à l'autre) ni
  /// dupliquer ici les sorts des legs. Un sort pas encore acquis n'est pas
  /// sur la fiche, donc jamais dans le badge.
  final RacialSpellBadgeSheetSource sheetSpells;
}

/// Table de correspondance statique "race (+ lignée) -> trait JSONB porteur
/// de sort(s) inné(s)" — direction-artistique (ticket #366) a tranché pour
/// ce mécanisme plutôt qu'une carte dédiée par ligne `racial_innate_spells`
/// (voir le ticket #371) : un trait racial JSONB n'a pas d'id stable, donc
/// pas d'autre moyen de le rattacher à ses sorts qu'un nom codé en dur ici.
///
/// **Univers fini confirmé par `dev-sql-api`** (ticket #366/#371) : seules 4
/// races ont un trait à sorts innés — Drakéide, Génasi, Elfe 2024, Tieffelin
/// 2024. Suite à une vérification directe en base (ticket #371, données
/// exactes communiquées par le chef de projet) :
/// - Tieffelin (`race_id = 9`), ticket Nexus #384 (verdict `regles-dnd` et
///   décisions de Matthias du 25/12/2026) : en 2014, trait "Legs infernal"
///   -> Thaumaturgie niveau 1, Représailles infernales niveau 3, Ténèbres
///   niveau 5 (legs 2014 propre, "Repli sinistre" du texte de base était une
///   erreur pour Représailles infernales) ; en 2024, trait "Présence
///   d'outre-monde" -> Thaumaturgie niveau 1 (ligne commune), et trait "Legs
///   fiélon" -> sorts du legs choisi déjà acquis, lus sur la fiche
///   ([RacialSpellBadgeRule.sheetSpells]). Le badge "Legs infernal" 2014 est
///   lui aussi lu sur la fiche (Thaumaturgie + legs 2014 réellement acquis),
///   pour ne jamais afficher un sort que le personnage n'a pas (ex. un
///   Tieffelin 2014 créé avant #384 avec le legs 2024 « Infernal »).
/// - Génasi (`race_id = 23`, même texte de trait en 2014 et 2024,
///   `traits_2024` NULL en base pour cette race) : un trait par sous-race,
///   chacun avec son propre nom — "Se mêler au vent" (sous-race Génasi de
///   l'air) -> "Lévitation" niveau 1 ; "Fusionner avec la pierre" (Génasi de
///   la terre) -> "Passage sans trace" niveau 1 ; "Atteindre le brasier"
///   (Génasi du feu) -> "Création de flamme" niveau 1 ET "Mains brûlantes"
///   niveau 3 (badge pluriel) ; "Appeler la vague" (Génasi de l'eau) ->
///   "Façonnage de l'eau" niveau 1 ET "Création ou destruction d'eau"
///   niveau 3 (badge pluriel). Ces 4 traits portent chacun un nom distinct
///   donc, même si la règle ne filtre que sur `race_id` (jamais sur la
///   sous-race, voir le commentaire de [RacialSpellBadgeRule.raceId]), ils
///   ne se chevauchent jamais entre sous-races.
/// - Elfe (`race_id = 2`) : seule la sous-race "Elfe noir (Drow)" porte un
///   trait à sorts innés, "Magie féerique drow" -> "Lueurs dansantes"
///   niveau 1, "Feu follet" niveau 3, "Ténèbres" niveau 5 (badge pluriel à 3
///   sorts). Les sous-races "Haut-elfe" et "Elfe des bois" n'ont
///   volontairement AUCUNE règle ici : confirmé en base, `spell_id` est
///   NULL pour le Haut-elfe (choix libre du joueur, rien à afficher en
///   badge) et `racial_innate_spells` ne contient aucune ligne du tout pour
///   l'Elfe des bois en 2014. Les "lignées elfiques" 2024
///   (Drow/Haut-elfe/Elfe des bois, via `lineage_id` plutôt que
///   `subrace_id`, portant par ex. Prestidigitation/Druidisme) sont
///   également ignorées ici volontairement : confirmé qu'aucun personnage
///   Elfe n'a aujourd'hui de `lineage_id` renseigné (l'écran "Lignée" de
///   `character_creation_repository.dart` n'est proposé qu'à
///   Drakéide/Tieffelin/Goliath) — ces lignes sont donc inatteignables par
///   un vrai personnage pour l'instant. Pas une dette à corriger, juste une
///   note pour un futur mainteneur si l'écran "Lignée" s'ouvrait un jour à
///   l'Elfe.
///
/// Drakéide reste **non codé** : ni le nom exact de son trait JSONB porteur
/// de sorts n'a pu être confirmé contre le contenu réel de la base par
/// cette tâche — un nom de trait deviné à tort risquerait de poser un badge
/// sur le MAUVAIS trait (faux positif explicitement interdit par la spec,
/// pire qu'une simple absence de badge). Signalé au chef de projet plutôt
/// que deviné : étendre [rules] une fois cette donnée confirmée (changement
/// d'une seule entrée, le mécanisme lui-même — [RacialSpellBadgeResolver],
/// fusion multi-règles, tri, troncature d'affichage — est déjà générique et
/// testé pour le cas pluriel).
abstract final class RacialSpellBadgeCatalog {
  /// `races.id` du Tieffelin (2014 et 2024 : même ligne), partagé avec
  /// `domain/ready_spells_grouper.dart` (groupe « Legs fiélon » de la carte
  /// « SORTS PRÊTS »).
  static const int tieffelinRaceId = 9;

  static const List<RacialSpellBadgeRule> rules = [
    // Tieffelin 2014 (`races.traits`), ticket Nexus #384 : Thaumaturgie
    // commune + legs 2014 « Legs infernal » (DeepCore `20261225090000`),
    // lus sur la fiche.
    RacialSpellBadgeRule(
      raceId: tieffelinRaceId,
      traitName: 'Legs infernal',
      sheetSpells: RacialSpellBadgeSheetSource.all,
    ),
    // Tieffelin 2024 (`races.traits_2024`), ticket Nexus #384 : Thaumaturgie,
    // commune aux trois legs (ligne `lineage_id IS NULL`).
    RacialSpellBadgeRule(
      raceId: tieffelinRaceId,
      traitName: "Présence d'outre-monde",
      spells: [
        RacialSpellBadgeSpellRef(name: 'Thaumaturgie', characterLevel: 1),
      ],
    ),
    // Tieffelin 2024 : sorts du legs choisi, lus sur la fiche.
    RacialSpellBadgeRule(
      raceId: tieffelinRaceId,
      traitName: 'Legs fiélon',
      sheetSpells: RacialSpellBadgeSheetSource.lineage,
    ),
    RacialSpellBadgeRule(
      raceId: 23,
      traitName: 'Se mêler au vent',
      spells: [RacialSpellBadgeSpellRef(name: 'Lévitation', characterLevel: 1)],
    ),
    RacialSpellBadgeRule(
      raceId: 23,
      traitName: 'Fusionner avec la pierre',
      spells: [
        RacialSpellBadgeSpellRef(name: 'Passage sans trace', characterLevel: 1),
      ],
    ),
    RacialSpellBadgeRule(
      raceId: 23,
      traitName: 'Atteindre le brasier',
      spells: [
        RacialSpellBadgeSpellRef(name: 'Création de flamme', characterLevel: 1),
        RacialSpellBadgeSpellRef(name: 'Mains brûlantes', characterLevel: 3),
      ],
    ),
    RacialSpellBadgeRule(
      raceId: 23,
      traitName: 'Appeler la vague',
      spells: [
        RacialSpellBadgeSpellRef(name: "Façonnage de l'eau", characterLevel: 1),
        RacialSpellBadgeSpellRef(
          name: "Création ou destruction d'eau",
          characterLevel: 3,
        ),
      ],
    ),
    RacialSpellBadgeRule(
      raceId: 2,
      traitName: 'Magie féerique drow',
      spells: [
        RacialSpellBadgeSpellRef(name: 'Lueurs dansantes', characterLevel: 1),
        RacialSpellBadgeSpellRef(name: 'Feu follet', characterLevel: 3),
        RacialSpellBadgeSpellRef(name: 'Ténèbres', characterLevel: 5),
      ],
    ),
  ];
}
