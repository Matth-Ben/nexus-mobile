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
  });

  /// Nom déjà traduit (FR) du sort — cette table est codée en dur en
  /// français comme le reste du contenu statique de ce dépôt (voir
  /// `domain/lineage_choice_catalog.dart`/`domain/feat_tag.dart` pour le
  /// même précédent), aucune traduction EN pour l'instant.
  final String name;

  final int characterLevel;
}

/// Une règle de rattachement "trait JSONB -> sort(s) inné(s) racial(aux)",
/// voir [RacialSpellBadgeCatalog].
class RacialSpellBadgeRule {
  const RacialSpellBadgeRule({
    required this.raceId,
    required this.traitName,
    required this.spells,
    this.lineageId,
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
/// - Tieffelin (`race_id = 9`), trait "Legs infernal", sort "Thaumaturgie"
///   au niveau 1 — lignée (`lineage_id`) INDÉPENDANTE (`lineage_id IS NULL`
///   côté `racial_innate_spells` : accordée à tous les Tieffelins quel que
///   soit leur legs choisi) — donc sûre à coder en dur sans connaître la
///   lignée réellement choisie par le joueur. **Ne pas étendre pour le
///   moment** : une investigation séparée (ticket #384) a découvert que le
///   "Legs infernal" 2014 et les lignes "Infernal" en base ne correspondent
///   pas exactement ("Repli sinistre" niveau 3 dans le texte RAW 2014 contre
///   "Trait de feu"/"Représailles infernales" en base) — les 2 sorts
///   tardifs du Tieffelin restent donc non codés tant que #384 n'a pas
///   tranché.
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
  static const List<RacialSpellBadgeRule> rules = [
    RacialSpellBadgeRule(
      raceId: 9,
      traitName: 'Legs infernal',
      spells: [
        RacialSpellBadgeSpellRef(name: 'Thaumaturgie', characterLevel: 1),
      ],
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
