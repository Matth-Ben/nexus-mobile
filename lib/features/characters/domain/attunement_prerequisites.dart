import '../../../core/rules/character_class.dart';

/// Type d'un terme de prérequis d'harmonisation (`items.attunement_prerequisites`,
/// migration DeepCore `20261223100000`, ticket Nexus #379).
enum AttunementTermType {
  /// `{"type":"class","class_id":N}` : au moins un niveau dans la classe N.
  characterClass,

  /// `{"type":"species","race_id":N}` : espèce N (sous-races comprises).
  species,

  /// `{"type":"spellcaster"}` : lanceur de sorts.
  spellcaster,

  /// `{"type":"alignment","alignment_ids":[...]}` : un des alignements.
  alignment,

  /// `{"type":"attuned_to_item","item_id":N}` : déjà harmonisé à l'objet N.
  attunedToItem,

  /// Type inconnu de cette version (ajouté par une version plus récente de
  /// DeepCore) : jamais deviné, évalué « non vérifiable ».
  unknown,
}

/// Un terme de la disjonction `any_of`. [referenceName] : nom traduit de la
/// référence (classe, espèce ou objet), résolu par la couche données ; `null`
/// si inconnu (l'affichage retombe alors sur un libellé générique).
class AttunementPrerequisiteTerm {
  const AttunementPrerequisiteTerm({
    required this.type,
    this.referenceId,
    this.alignmentIds = const <int>{},
    this.referenceName,
  });

  final AttunementTermType type;

  /// `class_id`, `race_id` ou `item_id` selon [type] ; `null` sinon.
  final int? referenceId;

  /// `alignment_ids` pour [AttunementTermType.alignment].
  final Set<int> alignmentIds;

  final String? referenceName;
}

/// Prérequis d'harmonisation d'un objet du catalogue : disjonction de termes
/// (il suffit qu'UN terme soit rempli). `null` côté [CharacterInventoryItem]
/// = aucun prérequis (colonne nulle, objet personnalisé, ou colonne absente
/// d'une base DeepCore antérieure à la migration).
class AttunementPrerequisites {
  const AttunementPrerequisites(this.anyOf);

  final List<AttunementPrerequisiteTerm> anyOf;

  /// Lecture tolérante du jsonb : forme inattendue -> `null` (aucun
  /// prérequis) plutôt qu'une exception ; terme inconnu conservé en
  /// [AttunementTermType.unknown] (non vérifiable, jamais bloquant).
  ///
  /// [raceNames]/[itemNames] : noms traduits, clés = identifiant en chaîne
  /// (même convention que le reste des mappers). Le nom d'une classe vient de
  /// [CharacterClass] (13 classes du socle, toutes connues de l'app).
  static AttunementPrerequisites? parse(
    Object? raw, {
    Map<String, String> raceNames = const {},
    Map<String, String> itemNames = const {},
  }) {
    if (raw is! Map) return null;
    final anyOf = raw['any_of'];
    if (anyOf is! List || anyOf.isEmpty) return null;
    final terms = <AttunementPrerequisiteTerm>[];
    for (final entry in anyOf) {
      if (entry is! Map) {
        terms.add(
          const AttunementPrerequisiteTerm(type: AttunementTermType.unknown),
        );
        continue;
      }
      terms.add(_parseTerm(entry, raceNames: raceNames, itemNames: itemNames));
    }
    return AttunementPrerequisites(terms);
  }

  static AttunementPrerequisiteTerm _parseTerm(
    Map<dynamic, dynamic> entry, {
    required Map<String, String> raceNames,
    required Map<String, String> itemNames,
  }) {
    int? idOf(String key) {
      final value = entry[key];
      return value is num ? value.toInt() : null;
    }

    switch (entry['type']) {
      case 'class':
        final id = idOf('class_id');
        if (id == null) break;
        return AttunementPrerequisiteTerm(
          type: AttunementTermType.characterClass,
          referenceId: id,
          referenceName: CharacterClass.fromId(id)?.frenchName,
        );
      case 'species':
        final id = idOf('race_id');
        if (id == null) break;
        return AttunementPrerequisiteTerm(
          type: AttunementTermType.species,
          referenceId: id,
          referenceName: raceNames['$id'],
        );
      case 'spellcaster':
        return const AttunementPrerequisiteTerm(
          type: AttunementTermType.spellcaster,
        );
      case 'alignment':
        final ids = entry['alignment_ids'];
        if (ids is! List) break;
        return AttunementPrerequisiteTerm(
          type: AttunementTermType.alignment,
          alignmentIds: {
            for (final id in ids)
              if (id is num) id.toInt(),
          },
        );
      case 'attuned_to_item':
        final id = idOf('item_id');
        if (id == null) break;
        return AttunementPrerequisiteTerm(
          type: AttunementTermType.attunedToItem,
          referenceId: id,
          referenceName: itemNames['$id'],
        );
    }
    return const AttunementPrerequisiteTerm(type: AttunementTermType.unknown);
  }

  /// Identifiants d'espèces référencés par [raw] (pour résoudre leurs noms).
  static Set<int> referencedRaceIds(Object? raw) =>
      _referencedIds(raw, type: 'species', key: 'race_id');

  /// Identifiants d'objets référencés par [raw] (pour résoudre leurs noms).
  static Set<int> referencedItemIds(Object? raw) =>
      _referencedIds(raw, type: 'attuned_to_item', key: 'item_id');

  static Set<int> _referencedIds(
    Object? raw, {
    required String type,
    required String key,
  }) {
    if (raw is! Map) return const {};
    final anyOf = raw['any_of'];
    if (anyOf is! List) return const {};
    return {
      for (final entry in anyOf)
        if (entry is Map && entry['type'] == type && entry[key] is num)
          (entry[key] as num).toInt(),
    };
  }
}
