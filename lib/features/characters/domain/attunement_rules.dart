import '../../../core/rules/character_class.dart';
import '../../../core/rules/class_spellcasting_rule.dart';
import '../../../core/utils/french_text_normalizer.dart';
import 'attunement_prerequisites.dart';
import 'character_class_feature.dart';
import 'character_detail.dart';
import 'character_detail_class_row.dart';
import 'character_inventory_item.dart';
import 'known_infusion.dart';
import 'unsupported_caster_subclasses.dart';

/// Résultat de l'évaluation d'un prérequis d'harmonisation (ticket Nexus
/// #379, décision 4) : à 3 états, jamais un booléen.
enum AttunementPrerequisiteStatus {
  /// Rempli (ou aucun prérequis).
  met,

  /// Non rempli : l'harmonisation est bloquée (ou devient invalide).
  notMet,

  /// Non vérifiable par l'app (race personnalisée, alignement absent, objet
  /// personnalisé, terme inconnu) : avertissement déclaratif, jamais bloquant.
  unverifiable,
}

/// Pourquoi un objet harmonisable ne peut pas être harmonisé maintenant.
enum AttunementBlockReason {
  /// Plafond d'objets harmonisés atteint ([AttunementRules.capFor]).
  cap,

  /// Déjà harmonisé à un autre exemplaire du même objet du catalogue
  /// (même `item_id`, décision 7).
  duplicate,

  /// Prérequis non rempli (décision 4).
  prerequisite,
}

/// Ce que l'app sait du personnage pour évaluer un prérequis.
class AttunementCharacterContext {
  const AttunementCharacterContext({
    this.classIds = const <int>{},
    this.artificerLevel = 0,
    this.raceId,
    this.isSpellcaster = false,
    this.maySpellcast = false,
    this.alignmentId,
    this.attunedCatalogItemIds = const <int>{},
  });

  /// Pas [isSpellcaster] d'après les données, mais un don ou une sous-classe
  /// susceptible d'accorder un sort (voir
  /// [AttunementRules.maySpellcastFromFeatOrSubclass]) : le terme « lanceur
  /// de sorts » devient non vérifiable plutôt que non rempli (décision de
  /// Matthias du 24/12/2026, R1 : ne jamais bloquer à tort).
  final bool maySpellcast;

  /// `classes.id` des classes où le personnage a au moins un niveau.
  final Set<int> classIds;

  /// Niveaux d'Artificier (exemption du niveau 14, plafond).
  final int artificerLevel;

  /// `characters.race_id` ; `null` (race personnalisée ou absente) rend tout
  /// prérequis d'espèce non vérifiable.
  final int? raceId;

  /// Voir [AttunementRules.isSpellcaster].
  final bool isSpellcaster;

  /// `characters.alignment_id` ; `null` rend un prérequis d'alignement non
  /// vérifiable.
  final int? alignmentId;

  /// `items.id` des objets du catalogue auxquels le personnage est
  /// harmonisé **valablement** (prérequis « harmonisé à l'objet X »).
  final Set<int> attunedCatalogItemIds;

  /// Aptitude « Savant des objets magiques » (Artificier niveau 14) : les
  /// prérequis de classe, d'espèce et de sort (lanceur de sorts) sont
  /// réputés remplis — l'alignement et « harmonisé à l'objet X » restent
  /// vérifiés (décision 6 du ticket #379).
  bool get ignoresClassSpeciesSpellRequirements => artificerLevel >= 14;
}

/// État d'harmonisation d'UN objet pour l'affichage (feuille d'action,
/// panneau « Infos », feuille de repos) — calculé par
/// [AttunementRules.statusOf], jamais stocké.
class AttunementItemStatus {
  const AttunementItemStatus({
    required this.attunable,
    required this.attuned,
    required this.invalid,
    required this.prerequisites,
    required this.prerequisiteStatus,
    required this.count,
    required this.cap,
    this.blockReason,
    this.sameNameAttunedItemName,
  });

  /// [CharacterInventoryItem.effectiveRequiresAttunement].
  final bool attunable;

  /// [CharacterInventoryItem.isAttuned].
  final bool attuned;

  /// Harmonisé mais prérequis plus rempli (bonus suspendus).
  final bool invalid;

  final AttunementPrerequisites? prerequisites;

  /// Évaluation du prérequis pour CE personnage, maintenant.
  final AttunementPrerequisiteStatus prerequisiteStatus;

  /// Objets harmonisés (invalides compris) et plafond réel.
  final int count;
  final int cap;

  /// `null` : harmonisable maintenant (ou déjà harmonisé).
  final AttunementBlockReason? blockReason;

  /// Nom d'un objet déjà harmonisé portant le même nom (normalisé) qu'un
  /// objet personnalisé : avertissement non bloquant (décision 7).
  final String? sameNameAttunedItemName;

  /// Harmonisable à un prochain repos.
  bool get eligible => attunable && !attuned && blockReason == null;

  /// Prérequis à vérifier avec le MJ (non vérifiable par l'app).
  bool get needsGmCheck =>
      prerequisiteStatus == AttunementPrerequisiteStatus.unverifiable;
}

/// Un objet harmonisable non harmonisé proposé par la feuille de repos.
class RestAttunementEntry {
  const RestAttunementEntry({required this.item, required this.status});

  final CharacterInventoryItem item;
  final AttunementItemStatus status;
}

/// Contenu de la section « HARMONISATION » de la feuille de repos (ticket
/// Nexus #379, spec A) — [AttunementRules.restOptionsOf].
class RestAttunementOptions {
  const RestAttunementOptions({
    required this.count,
    required this.cap,
    required this.entries,
  });

  /// Objets harmonisés (invalides compris) et plafond réel.
  final int count;
  final int cap;

  /// Objets harmonisables non harmonisés, dans l'ordre de l'inventaire.
  final List<RestAttunementEntry> entries;

  /// Section masquée : aucun objet harmonisable non harmonisé.
  bool get isEmpty => entries.isEmpty;

  /// Plafond atteint : ni choix ni liste, une phrase seulement (A6).
  bool get atCap => count >= cap;

  List<RestAttunementEntry> get eligible => [
    for (final entry in entries)
      if (entry.status.eligible) entry,
  ];

  List<RestAttunementEntry> get blocked => [
    for (final entry in entries)
      if (!entry.status.eligible) entry,
  ];
}

/// Règles d'harmonisation D&D 5e (ticket Nexus #379, décisions de Matthias du
/// 23/12/2026, règle validée par `regles-dnd`) — pures, sans accès réseau.
abstract final class AttunementRules {
  /// Plafond RAW de base (Manuel des Joueurs).
  static const int baseCap = 3;

  /// Plafond d'objets harmonisés simultanément : 3, puis Artificier 4 au
  /// niveau 10 (Adepte des objets magiques), 5 au 14 (Savant), 6 au 18
  /// (Maître).
  static int capFor(int artificerLevel) {
    if (artificerLevel >= 18) return 6;
    if (artificerLevel >= 14) return 5;
    if (artificerLevel >= 10) return 4;
    return baseCap;
  }

  /// Somme des niveaux d'Artificier.
  static int artificerLevelOf(List<CharacterDetailClassRow> classes) => classes
      .where((row) => row.className == CharacterClass.artificer.frenchName)
      .fold(0, (sum, row) => sum + row.level);

  /// « Lanceur de sorts » au sens des prérequis d'objet : au moins une classe
  /// qui donne l'aptitude Incantation/Magie de pacte à son niveau actuel
  /// (Paladin et Rôdeur 2014 : à partir du niveau 2 ; Chevalier occulte et
  /// Escroc arcanique : niveau 3 de leur classe), OU un sort inné (trait
  /// racial, don). Jamais un sort d'objet (l'app n'en modélise aucun).
  ///
  /// Compte aussi toute aptitude de classe atteinte qui accorde un sort
  /// ([CharacterClassFeature.innateSpellName], R1 du 24/12/2026).
  static bool isSpellcaster(CharacterDetail detail) {
    if (detail.classFeatures.any(
      (feature) => feature.innateSpellName != null,
    )) {
      return true;
    }
    for (final row in detail.classes) {
      final characterClass = CharacterClass.fromFrenchName(row.className);
      if (characterClass != null &&
          ClassSpellcastingRegistry.ruleFor(characterClass).isCaster) {
        final halfCaster2014 =
            detail.edition != '2024' &&
            (characterClass == CharacterClass.paladin ||
                characterClass == CharacterClass.ranger);
        if (row.level >= (halfCaster2014 ? 2 : 1)) return true;
      }
      if (UnsupportedCasterSubclasses.matches(row) && row.level >= 3) {
        return true;
      }
    }
    return detail.spells.any((spell) => spell.hasInnateRoute);
  }

  /// Dons du catalogue (noms FR) susceptibles d'accorder un sort — aucune
  /// donnée de `feats` ne le dit (le choix de sort vit dans la description),
  /// d'où cette liste explicite (relevé du catalogue DeepCore le 24/12/2026).
  /// Un don listé à tort ne fait qu'afficher un avertissement (non
  /// vérifiable), jamais un blocage.
  static const Set<String> spellGrantingFeatNames = {
    'Initié à la magie',
    'Rituels magiques',
    'Touché par les fées',
    "Touché par l'ombre",
    'Télékinésiste',
    'Télépathe',
    "Tireur d'élite occulte",
    'Adepte occulte',
    'Initié artificier',
    'Initié de la Haute Sorcellerie',
    'Adepte des Robes noires',
    'Adepte des Robes rouges',
    'Adepte des Robes blanches',
    'Haute magie drow',
    'Magie des elfes sylvains',
    'Téléportation féerique',
    'Don du dragon métallique',
    'Rejeton des plans extérieurs',
  };

  /// Sous-classes (nom FR -> niveau de classe minimal) susceptibles
  /// d'accorder un sort (R1 du 24/12/2026) : Archer arcanique, Barbare Voie
  /// du géant et Guerrier totem, Moine Voie de l'ombre et Voie des quatre
  /// éléments, toutes au niveau 3.
  static const Map<String, int> spellGrantingSubclasses = {
    'Archer arcanique': 3,
    'Géant': 3,
    'Voie du géant': 3,
    'Guerrier totem': 3,
    'Voie du guerrier totem': 3,
    "Voie de l'ombre": 3,
    'Voie des quatre éléments': 3,
  };

  /// `true` si un don ou une sous-classe de [detail] peut accorder un sort
  /// (voir [spellGrantingFeatNames]/[spellGrantingSubclasses]).
  static bool maySpellcastFromFeatOrSubclass(CharacterDetail detail) {
    final feats = {
      for (final name in spellGrantingFeatNames)
        FrenchTextNormalizer.normalize(name),
    };
    if (detail.featNames.any(
      (name) => feats.contains(FrenchTextNormalizer.normalize(name)),
    )) {
      return true;
    }
    final subclasses = {
      for (final entry in spellGrantingSubclasses.entries)
        FrenchTextNormalizer.normalize(entry.key): entry.value,
    };
    return detail.classes.any((row) {
      final subclass = row.subclassName;
      if (subclass == null) return false;
      final minLevel = subclasses[FrenchTextNormalizer.normalize(subclass)];
      return minLevel != null && row.level >= minLevel;
    });
  }

  /// Contexte d'évaluation de [detail]. [attunedCatalogItemIds] : objets
  /// harmonisés valablement ; par défaut, ceux dont l'harmonisation est en
  /// vigueur ([CharacterInventoryItem.hasActiveAttunement]).
  static AttunementCharacterContext contextOf(
    CharacterDetail detail, {
    Set<int>? attunedCatalogItemIds,
  }) => AttunementCharacterContext(
    classIds: {for (final row in detail.classes) ?_asInt(row.classId)},
    artificerLevel: artificerLevelOf(detail.classes),
    raceId: detail.raceId,
    isSpellcaster: isSpellcaster(detail),
    maySpellcast: maySpellcastFromFeatOrSubclass(detail),
    alignmentId: detail.alignmentId,
    attunedCatalogItemIds:
        attunedCatalogItemIds ??
        {
          for (final item in detail.inventory)
            if (item.hasActiveAttunement && item.itemId != null) item.itemId!,
        },
  );

  /// Évalue un terme seul.
  static AttunementPrerequisiteStatus evaluateTerm(
    AttunementPrerequisiteTerm term,
    AttunementCharacterContext context,
  ) {
    const met = AttunementPrerequisiteStatus.met;
    const notMet = AttunementPrerequisiteStatus.notMet;
    const unverifiable = AttunementPrerequisiteStatus.unverifiable;
    switch (term.type) {
      case AttunementTermType.characterClass:
        if (context.ignoresClassSpeciesSpellRequirements) return met;
        return context.classIds.contains(term.referenceId) ? met : notMet;
      case AttunementTermType.species:
        if (context.ignoresClassSpeciesSpellRequirements) return met;
        final raceId = context.raceId;
        if (raceId == null) return unverifiable;
        return raceId == term.referenceId ? met : notMet;
      case AttunementTermType.spellcaster:
        if (context.ignoresClassSpeciesSpellRequirements) return met;
        if (context.isSpellcaster) return met;
        return context.maySpellcast ? unverifiable : notMet;
      case AttunementTermType.alignment:
        final alignmentId = context.alignmentId;
        if (alignmentId == null) return unverifiable;
        return term.alignmentIds.contains(alignmentId) ? met : notMet;
      case AttunementTermType.attunedToItem:
        return context.attunedCatalogItemIds.contains(term.referenceId)
            ? met
            : notMet;
      case AttunementTermType.unknown:
        return unverifiable;
    }
  }

  /// Disjonction : rempli si un terme l'est ; sinon non vérifiable si un
  /// terme l'est ; sinon non rempli. [prerequisites] `null` (ou vide) :
  /// rempli. [isCustom] : objet personnalisé, prérequis inconnu de l'app ->
  /// toujours non vérifiable (décision 4).
  static AttunementPrerequisiteStatus evaluate(
    AttunementPrerequisites? prerequisites,
    AttunementCharacterContext context, {
    bool isCustom = false,
  }) {
    if (isCustom) return AttunementPrerequisiteStatus.unverifiable;
    if (prerequisites == null || prerequisites.anyOf.isEmpty) {
      return AttunementPrerequisiteStatus.met;
    }
    var sawUnverifiable = false;
    for (final term in prerequisites.anyOf) {
      switch (evaluateTerm(term, context)) {
        case AttunementPrerequisiteStatus.met:
          return AttunementPrerequisiteStatus.met;
        case AttunementPrerequisiteStatus.unverifiable:
          sawUnverifiable = true;
        case AttunementPrerequisiteStatus.notMet:
          break;
      }
    }
    return sawUnverifiable
        ? AttunementPrerequisiteStatus.unverifiable
        : AttunementPrerequisiteStatus.notMet;
  }

  /// Résout, à la lecture, l'état d'harmonisation de chaque objet de
  /// [detail] (idempotent) :
  /// - [CharacterInventoryItem.infusionRequiresAttunement] depuis les
  ///   infusions posées ([KnownInfusion.requiresAttunement], D349) ;
  /// - [CharacterInventoryItem.attunementInvalid] : harmonisé mais prérequis
  ///   « non rempli » (un prérequis non vérifiable ne rend jamais invalide).
  ///   Calcul par point fixe, un prérequis « harmonisé à l'objet X » ne
  ///   comptant que si l'harmonisation à X est elle-même valide.
  ///
  /// Aucune écriture : l'invalidité suspend les bonus et invite à rompre
  /// (décision 3).
  static CharacterDetail resolve(CharacterDetail detail) {
    final infusionAttunement = <String>{
      for (final infusion in detail.knownInfusions)
        if (infusion.effectiveRequiresAttunement)
          ?infusion.assignedInventoryItemId,
    };
    final base = [
      for (final item in detail.inventory)
        item.copyWithAttunementResolution(
          infusionRequiresAttunement: infusionAttunement.contains(item.id),
          attunementInvalid: false,
        ),
    ];
    var valid = {
      for (final item in base)
        if (item.isAttuned) item.id,
    };
    final probe = detail.copyWith(inventory: base);
    for (var round = 0; round <= base.length; round++) {
      final context = contextOf(
        probe,
        attunedCatalogItemIds: {
          for (final item in base)
            if (valid.contains(item.id) && item.itemId != null) item.itemId!,
        },
      );
      final next = {
        for (final item in base)
          if (item.isAttuned &&
              evaluate(
                    item.attunementPrerequisites,
                    context,
                    isCustom: item.isCustom,
                  ) !=
                  AttunementPrerequisiteStatus.notMet)
            item.id,
      };
      if (next.length == valid.length && next.containsAll(valid)) break;
      valid = next;
    }
    return detail.copyWith(
      inventory: [
        for (final item in base)
          item.isAttuned && !valid.contains(item.id)
              ? item.copyWithAttunementResolution(
                  infusionRequiresAttunement: item.infusionRequiresAttunement,
                  attunementInvalid: true,
                )
              : item,
      ],
    );
  }

  /// État d'harmonisation de [item] pour [detail] (déjà résolu par
  /// [resolve]). [releasedInventoryIds] : objets dont l'harmonisation va
  /// être rompue par la même action (déplacement d'une infusion), exclus du
  /// décompte pour le plafond.
  static AttunementItemStatus statusOf(
    CharacterDetail detail,
    CharacterInventoryItem item, {
    Set<String> releasedInventoryIds = const {},
  }) {
    final cap = detail.attunementCap;
    final count = detail.inventory
        .where(
          (other) =>
              other.isAttuned && !releasedInventoryIds.contains(other.id),
        )
        .length;
    final prerequisiteStatus = evaluate(
      item.attunementPrerequisites,
      contextOf(detail),
      isCustom: item.isCustom,
    );
    final attunable = item.effectiveRequiresAttunement;
    AttunementBlockReason? blockReason;
    String? sameName;
    if (attunable && !item.isAttuned) {
      if (count >= cap) {
        blockReason = AttunementBlockReason.cap;
      } else if (_hasAttunedDuplicate(detail, item)) {
        blockReason = AttunementBlockReason.duplicate;
      } else if (prerequisiteStatus == AttunementPrerequisiteStatus.notMet) {
        blockReason = AttunementBlockReason.prerequisite;
      } else {
        sameName = sameNameAttunedItem(detail.inventory, item)?.name;
      }
    }
    return AttunementItemStatus(
      attunable: attunable,
      attuned: item.isAttuned,
      invalid: item.isAttuned && item.attunementInvalid,
      prerequisites: item.attunementPrerequisites,
      prerequisiteStatus: prerequisiteStatus,
      count: count,
      cap: cap,
      blockReason: blockReason,
      sameNameAttunedItemName: sameName,
    );
  }

  /// Décision 7 : même `item_id` du catalogue déjà harmonisé sur une autre
  /// ligne. Seulement pour un objet qui requiert l'harmonisation par
  /// lui-même : deux armes ordinaires identiques portant deux infusions
  /// différentes sont deux objets magiques différents.
  static bool _hasAttunedDuplicate(
    CharacterDetail detail,
    CharacterInventoryItem item,
  ) {
    final itemId = item.itemId;
    if (itemId == null || !item.requiresAttunement) return false;
    return detail.inventory.any(
      (other) =>
          other.id != item.id && other.isAttuned && other.itemId == itemId,
    );
  }

  /// Décision 7 : objet déjà harmonisé portant le même nom normalisé que
  /// [candidate], quand l'un des deux est un objet personnalisé (l'app ne
  /// peut pas savoir s'il s'agit du même objet) — `null` sinon.
  static CharacterInventoryItem? sameNameAttunedItem(
    List<CharacterInventoryItem> inventory,
    CharacterInventoryItem candidate,
  ) => sameNameAttunedItemFor(
    inventory,
    name: candidate.name,
    excludeInventoryId: candidate.id,
    candidateIsCustom: candidate.isCustom,
  );

  /// Variante par nom, pour un objet pas encore créé (formulaire d'objet
  /// personnalisé, « Harmoniser maintenant »).
  static CharacterInventoryItem? sameNameAttunedItemFor(
    List<CharacterInventoryItem> inventory, {
    required String name,
    String? excludeInventoryId,
    bool candidateIsCustom = true,
  }) {
    final key = FrenchTextNormalizer.normalize(name);
    if (key.isEmpty) return null;
    for (final other in inventory) {
      if (other.id == excludeInventoryId || !other.isAttuned) continue;
      if (!candidateIsCustom && !other.isCustom) continue;
      if (FrenchTextNormalizer.normalize(other.name) == key) return other;
    }
    return null;
  }

  /// Objets harmonisables non harmonisés (section « HARMONISATION » de la
  /// feuille de repos, masquée si vide).
  static List<CharacterInventoryItem> restCandidates(CharacterDetail detail) =>
      [
        for (final item in detail.inventory)
          if (item.effectiveRequiresAttunement && !item.isAttuned) item,
      ];

  /// Section « HARMONISATION » de la feuille de repos pour [detail].
  static RestAttunementOptions restOptionsOf(CharacterDetail detail) =>
      RestAttunementOptions(
        count: detail.attunedItemCount,
        cap: detail.attunementCap,
        entries: [
          for (final item in restCandidates(detail))
            RestAttunementEntry(item: item, status: statusOf(detail, item)),
        ],
      );

  /// Harmonisations à rompre quand [infusion] passe sur [newInventoryId]
  /// (décision 5 : fin, retrait ou remplacement d'une infusion à
  /// harmonisation -> `is_attuned = false` sur l'objet qui la portait), sauf
  /// si cet objet requiert l'harmonisation par lui-même.
  ///
  /// Réplique d'objet magique réaffectée au MÊME objet avec
  /// [newReplicaRequiresAttunement] faux alors qu'elle requérait
  /// l'harmonisation : rupture aussi (même règle que le déclencheur DeepCore
  /// `character_infused_items_end_attunement`, 20261224090000).
  static Set<String> inventoryIdsToUnattuneOnInfusionMove({
    required List<CharacterInventoryItem> inventory,
    required KnownInfusion infusion,
    required String? newInventoryId,
    bool? newReplicaRequiresAttunement,
  }) {
    if (!infusion.effectiveRequiresAttunement) return const {};
    final previous = infusion.assignedInventoryItemId;
    if (previous == null) return const {};
    if (previous == newInventoryId) {
      final replicaStops =
          infusion.isReplica &&
          !infusion.requiresAttunement &&
          newReplicaRequiresAttunement == false;
      if (!replicaStops) return const {};
    }
    for (final item in inventory) {
      if (item.id == previous) {
        return item.isAttuned && !item.requiresAttunement
            ? {previous}
            : const {};
      }
    }
    return const {};
  }

  static int? _asInt(Object? value) => switch (value) {
    final num number => number.toInt(),
    final String text => int.tryParse(text),
    _ => null,
  };
}
