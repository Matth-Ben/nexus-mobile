import '../../../core/rules/spell_status.dart';
import 'racial_innate_spell_traits.dart';
import 'spell_duration.dart';
import 'spell_grant_source.dart';

/// Un sort connu/préparé du personnage (onglet "Sorts", section "SORTS" —
/// `presentation/widgets/character_spells_section.dart`) — voir
/// `data/character_detail_row_mapper.dart`/`data/character_spell_row_mapper.dart`
/// pour la résolution depuis `character_spells`/`spells`/`translations`.
///
/// Volontairement une classe simple (pas `freezed`), même précédent que
/// `CharacterDetailClassRow`.
class CharacterSpellEntry {
  const CharacterSpellEntry({
    required this.id,
    required this.name,
    required this.level,
    required this.school,
    required this.status,
    this.castingTime = '',
    this.range = '',
    this.reactionTrigger,
    this.components = const {},
    this.duration = '',
    this.concentration = false,
    this.ritual = false,
    this.spellDuration = SpellDuration.unknown,
    this.description = '',
    this.grantSource,
    this.isPersisted = true,
    this.storedStatus,
    this.requiresPreparation = true,
    this.sourceClassIds = const {},
    this.innateUsesSpent = 0,
    bool? hasInnateRoute,
    this.racialInnate,
  }) : hasInnateRoute = hasInnateRoute ?? (status == SpellStatus.innate);

  final int id;
  final String name;

  /// 0 = sort mineur, 1 à 9 = niveau d'emplacement requis.
  final int level;

  /// `spells.school`, chaîne vide si non renseignée côté base.
  final String school;

  /// `character_spells.status` — voir `domain/spell_status_formatter.dart`
  /// pour sa mise en forme à l'affichage et les règles dérivées
  /// (éligibilité de "Lancer", bascule "Préparer").
  final SpellStatus status;

  /// `spells.casting_time`, chaîne vide si non renseigné — panneau "Infos"
  /// (`presentation/widgets/spell_info_panel.dart`).
  final String castingTime;

  /// `spells.range`, même convention que [castingTime].
  final String range;

  /// `spells.reaction_trigger`, `null` pour tout sort sans déclencheur
  /// documenté (y compris un sort qui n'est pas une réaction) — seuls
  /// quelques sorts à réaction l'ont (Bouclier, Chute de plumes, Contresort,
  /// Représailles infernales). Affiché par le panneau "Infos"
  /// (`presentation/widgets/spell_info_panel.dart`) dans une ligne
  /// conditionnelle juste après [castingTime], jamais dans les listes de
  /// sorts (ticket Project #7, `docs/spec-declencheur-reaction.md`). Même
  /// convention que [ritual] : `null`/absent plutôt qu'une chaîne vide,
  /// data du catalogue statique mise en cache comme [castingTime]/[range].
  final String? reactionTrigger;

  /// `spells.components` (jsonb `{verbal, somatic, material,
  /// material_desc}`) tel quel — voir
  /// `domain/spell_components_formatter.dart` pour sa mise en forme à
  /// l'affichage. Map vide si non renseigné côté base.
  final Map<String, dynamic> components;

  /// `spells.duration`, même convention que [castingTime].
  final String duration;

  /// `spells.concentration`.
  final bool concentration;

  /// `spells.ritual` : le sort peut se lancer en rituel (+10 min
  /// d'incantation, sans emplacement), sous réserve de
  /// `domain/ritual_casting.dart`. `false` quand la donnée est absente
  /// (cache hors ligne ancien, fiche partagée d'une version antérieure).
  final bool ritual;

  /// Durée structurée (`spells.duration_kind/value/unit`), distincte du
  /// texte localisé [duration] (affichage). [SpellDuration.unknown] quand la
  /// donnée est absente. Ne modifie jamais [castingTime] ni [duration].
  final SpellDuration spellDuration;

  /// `spells.description`, chaîne vide si non renseignée.
  final String description;

  /// Origine du sort s'il est accordé automatiquement par une sous-classe
  /// (`subclass_spells`, voir `domain/subclass_spell_grant_resolver.dart`),
  /// `null` pour un sort ordinaire. Un sort accordé est toujours préparé
  /// ([status] vaut alors 'préparé'), ne compte pas dans la limite de sorts
  /// préparés et ne peut pas être dé-préparé.
  ///
  /// Si le même sort est aussi présent dans `character_spells` (choisi
  /// normalement), il n'apparaît qu'une fois : cette entrée, marquée accordée
  /// ([isPersisted] `true`).
  final SpellGrantSource? grantSource;

  /// `false` pour un sort sans AUCUNE ligne `character_spells` (dérivé pur) :
  /// sort accordé par une sous-classe, ou sort de la liste de classe d'un
  /// lanceur à préparation jamais préparé (sa ligne est créée quand il est
  /// préparé). Pas de favori possible, et exclu des exports. `true` pour
  /// tout sort doté d'une ligne réelle.
  final bool isPersisted;

  /// Statut réellement stocké dans `character_spells.status`, quand il diffère
  /// de [status] (sort accordé : [status] vaut toujours [SpellStatus.prepared]
  /// alors que la ligne en base peut valoir [SpellStatus.known]). `null` =
  /// identique à [status]. Sert aux exports, fidèles aux données stockées.
  final SpellStatus? storedStatus;

  /// `false` si ce sort vient d'une classe à sorts connus (Barde,
  /// Ensorceleur, Occultiste, Rôdeur) : il se lance sans être préparé et n'a
  /// aucune notion de préparation, quel que soit [status] (y compris
  /// 'préparé', hérité d'une version où il fallait le « préparer » pour le
  /// lancer). Dérivé à la lecture des classes du personnage et de
  /// `character_spells.source_class_id`, jamais stocké — voir
  /// `PreparedSpellsLimit.spellRequiresPreparation`.
  ///
  /// `true` par défaut : c'est la règle historique (un sort 'connu' de
  /// niveau >= 1 attend d'être préparé). Sans effet sur un sort mineur, inné
  /// ou accordé par une sous-classe, dont les règles passent avant — voir
  /// `domain/spell_status_formatter.dart`.
  final bool requiresPreparation;

  /// `character_spells.source_class_id` des lignes de ce sort (voir
  /// `PreparedSpellsLimit.spellRequiresPreparation`, dont c'est déjà un
  /// paramètre), désormais aussi PORTÉ par l'entrée elle-même plutôt que
  /// seulement consommé transitoirement par le mapper — ajouté pour ventiler
  /// `preparedSpellCount`/la limite de préparation PAR CLASSE sur un
  /// personnage multiclassé avec plusieurs classes qui préparent (ex.
  /// Clerc/Paladin), voir `PreparedSpellsLimit.limitsByClass`. RAW, chaque
  /// classe calcule sa propre limite séparément (PHB, « Multiclassing —
  /// Spells Known and Prepared »), jamais un total fusionné — il faut donc
  /// savoir, par sort PRÉPARÉ, de quelle classe il relève.
  ///
  /// Ensemble, pas une valeur unique : un même sort peut avoir plusieurs
  /// lignes `character_spells` d'origines différentes (aucune contrainte
  /// d'unicité globale en base, voir la doc de
  /// `data/character_spell_row_mapper.dart::parseSourceClassIds`). Pour un
  /// sort de la liste complète d'un lanceur à préparation (Clerc/Druide/
  /// Paladin/Artificier) jamais encore préparé (aucune ligne
  /// `character_spells` réelle), contient malgré tout la ou les classes du
  /// personnage dont la liste complète inclut ce sort — voir
  /// `data/character_repository.dart::_fetchPreparedCasterClassListSpellRows`
  /// — pour qu'un sort jamais préparé reste attribuable avant même sa
  /// première préparation. Vide si l'origine est inconnue (donnée
  /// antérieure à ce chantier, ou sort d'une classe qui ne prépare pas) :
  /// un sort vide n'est alors compté dans AUCUNE classe par
  /// [PreparedSpellsLimit.limitsByClass] plutôt que doublé ou deviné.
  final Set<int> sourceClassIds;

  /// `character_spells.innate_uses_spent` : usages DÉPENSÉS depuis le dernier
  /// repos long, pour un sort inné de niveau >= 1 (lancé sans emplacement —
  /// voir `domain/innate_spell_usage.dart` pour la fréquence et les
  /// dérivés). 0 par défaut, et toujours 0 pour un sort sans ligne 'inné'.
  /// Sans signification pour tout autre sort (sort mineur inné compris : à
  /// volonté).
  final int innateUsesSpent;

  /// `true` si ce sort porte, EN PLUS de [status], une ligne
  /// `character_spells` distincte au statut 'inné' (D43 du registre de dette
  /// technique, `docs/dette-technique.md` : un sort à la fois inné — trait
  /// racial — et connu/préparé — classe — accorde RAW les deux routes de
  /// lancement indépendamment, aucune ne consommant l'autre). Détecté à la
  /// lecture par `data/character_spell_row_mapper.dart::parseInnateSpellIds`,
  /// indépendamment de [status] (qui retient toujours la ligne ordinaire
  /// quand les deux coexistent — voir `parseStatuses`, inchangé par ce
  /// champ).
  ///
  /// Par défaut (constructeur sans valeur explicite) : `status ==
  /// SpellStatus.innate`, le repli historique d'avant ce champ — exact pour
  /// tout mappeur qui ne connaît pas encore cette distinction (sort inné
  /// SEUL, sans ligne ordinaire concurrente — la quasi-totalité des cas) ou
  /// qui produit une entrée par ligne brute plutôt qu'une entrée fusionnée
  /// par sort (`character_sharing/domain/shared_character_mapper.dart`, qui
  /// n'a jamais ce bug de fusion : une ligne 'inné' y est déjà sa propre
  /// entrée). Seul `CharacterSpellRowMapper.toCharacterSpellEntries` a besoin
  /// de le surcharger explicitement à `true` pour un sort qui a perdu son
  /// statut 'inné' affiché au profit de la ligne ordinaire.
  ///
  /// Gouverne [InnateSpellUsage.isLimited] (badge « INNÉ », compteur
  /// d'usages, action de lancer gratuite) — jamais [status] seul, qui ne
  /// suffit plus à détecter la route innée une fois les deux lignes
  /// fusionnées en une seule entrée.
  final bool hasInnateRoute;

  /// Données de `racial_innate_spells` pour la route innée de ce sort
  /// (ticket Nexus #384) : « lancé comme un sort de niveau N », lancer
  /// possible avec un emplacement, caractéristique d'incantation raciale et
  /// DD/attaque. `null` pour un sort sans route innée, pour un sort inné
  /// sans ligne de race correspondante (import XML) et pour un cache écrit
  /// avant ce ticket — comportement historique dans ces cas.
  final RacialInnateSpellTraits? racialInnate;

  /// Copie avec [racialInnate] remplacé — voir
  /// `domain/racial_innate_spell_annotator.dart`.
  CharacterSpellEntry copyWithRacialInnate(RacialInnateSpellTraits? value) =>
      CharacterSpellEntry(
        id: id,
        name: name,
        level: level,
        school: school,
        status: status,
        castingTime: castingTime,
        range: range,
        reactionTrigger: reactionTrigger,
        components: components,
        duration: duration,
        concentration: concentration,
        ritual: ritual,
        spellDuration: spellDuration,
        description: description,
        grantSource: grantSource,
        isPersisted: isPersisted,
        storedStatus: storedStatus,
        requiresPreparation: requiresPreparation,
        sourceClassIds: sourceClassIds,
        innateUsesSpent: innateUsesSpent,
        hasInnateRoute: hasInnateRoute,
        racialInnate: value,
      );

  /// Copie avec l'état « préparé » superposé depuis la file hors
  /// ligne (T5a) — voir `SupabaseCharacterRepository._withPendingWrites`. Un
  /// sort accordé par une sous-classe reste préparé (seul [storedStatus] suit) ;
  /// un sort au statut inné n'est jamais modifié par une préparation (la
  /// ligne ordinaire n'existe pas : l'écriture serveur ne touche pas les
  /// lignes 'inné').
  CharacterSpellEntry copyWithPendingState({bool? prepared}) {
    SpellStatus? nextStatus;
    SpellStatus? nextStored = storedStatus;
    var nextPersisted = isPersisted;
    if (prepared != null && status != SpellStatus.innate) {
      final target = prepared ? SpellStatus.prepared : SpellStatus.known;
      if (grantSource != null) {
        nextStored = target;
      } else {
        nextStatus = target;
      }
      if (prepared) nextPersisted = true;
    }
    return CharacterSpellEntry(
      id: id,
      name: name,
      level: level,
      school: school,
      status: nextStatus ?? status,
      storedStatus: nextStored,
      castingTime: castingTime,
      range: range,
      reactionTrigger: reactionTrigger,
      components: components,
      duration: duration,
      concentration: concentration,
      ritual: ritual,
      spellDuration: spellDuration,
      description: description,
      grantSource: grantSource,
      isPersisted: nextPersisted,
      requiresPreparation: requiresPreparation,
      sourceClassIds: sourceClassIds,
      innateUsesSpent: innateUsesSpent,
      hasInnateRoute: hasInnateRoute,
      racialInnate: racialInnate,
    );
  }

  /// Copie avec un autre compteur d'usages innés dépensés — surcouche
  /// optimiste de `character_detail_screen.dart::_effectiveDetail`.
  CharacterSpellEntry copyWithInnateUsesSpent(int innateUsesSpent) =>
      CharacterSpellEntry(
        id: id,
        name: name,
        level: level,
        school: school,
        status: status,
        castingTime: castingTime,
        range: range,
        reactionTrigger: reactionTrigger,
        components: components,
        duration: duration,
        concentration: concentration,
        ritual: ritual,
        spellDuration: spellDuration,
        description: description,
        grantSource: grantSource,
        isPersisted: isPersisted,
        storedStatus: storedStatus,
        requiresPreparation: requiresPreparation,
        sourceClassIds: sourceClassIds,
        innateUsesSpent: innateUsesSpent,
        // Toujours transmis explicitement (jamais ré-déduit de [status]) :
        // pour un sort à double route (D43), [status] vaut la ligne
        // ordinaire, le repli par défaut du constructeur serait donc
        // toujours `false` et effacerait silencieusement la route innée de
        // cette copie.
        hasInnateRoute: hasInnateRoute,
        racialInnate: racialInnate,
      );

  /// `true` si le sort est accordé par une sous-classe ([grantSource] non
  /// nul) : toujours préparé, exclu du décompte des sorts préparés, non
  /// retirable.
  bool get isAlwaysPrepared => grantSource != null;
}
