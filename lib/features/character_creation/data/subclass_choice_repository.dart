import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/cache/reference_data_cache.dart';
import '../../../core/utils/french_text_normalizer.dart';
import '../domain/character_creation_failure.dart';
import '../domain/subclass_choice_catalog.dart';
import 'character_creation_error_mapper.dart';
import 'class_row_mapper.dart';
import 'subclass_choice_row_mapper.dart';

/// Langue d'affichage, en dur pour l'instant (même rationale que
/// `_locale` de `character_creation_repository.dart`).
const String _locale = 'fr';

const String _subclassChoiceErrorMessage =
    'Impossible de charger les sous-classes disponibles. Réessayez.';

/// Clé de cache et TTL alignés sur les autres catalogues de
/// `character_creation_repository.dart`.
const String _cacheKey = 'subclass_choice_catalog';
const String _anyLevelCacheKey = 'subclass_choice_catalog_any_level';
const Duration _cacheTtl = Duration(hours: 48);

/// Lecture des sous-classes à choisir au niveau 1 (étape 2/9 « Classe »).
///
/// Abstraction dédiée (plutôt qu'une méthode ajoutée à
/// `CharacterCreationRepository`, implémenté par une douzaine de doubles de
/// test) — même choix que `WarlockPactSpellRepository`. Lecture seule sur des
/// tables de référence ; l'écriture de `character_classes.subclass_id` reste
/// dans `CharacterCreationRepository.createCharacter`.
abstract class SubclassChoiceRepository {
  /// Classes qui choisissent leur sous-classe au niveau 1 (déterminées par
  /// les données) avec leurs sous-classes disponibles.
  Future<SubclassChoiceCatalog> fetchLevelOneSubclassChoices();

  /// Variante "any level" de [fetchLevelOneSubclassChoices] — ticket
  /// Project #7 PR 2/6 (boucle "Sous-classe" généralisée au multiclassage et
  /// aux seuils 2/3) : classes qui choisissent leur sous-classe à N'IMPORTE
  /// QUEL niveau (1, 2 ou 3, voir RAW doc section 3), avec leur seuil
  /// (`SubclassChoiceCatalog.availableFromLevelByClassId`) et leurs
  /// sous-classes disponibles.
  ///
  /// Provider et cache DISTINCTS de [fetchLevelOneSubclassChoices] (voir
  /// `presentation/providers/subclass_choice_providers.dart`) : les deux
  /// catalogues ne se substituent jamais l'un à l'autre, pour ne jamais
  /// changer le comportement de `ClassStepScreen`/`SubclassStepScreen`
  /// (qui restent sur le catalogue "niveau 1 uniquement", inchangé).
  Future<SubclassChoiceCatalog> fetchSubclassChoices();
}

/// Même stratégie que les catalogues de `SupabaseCharacterCreationRepository` :
/// cache frais (< 48 h) d'abord, sinon réseau (résultat écrit au cache), et
/// en cas d'échec réseau le cache même périmé ; erreur seulement si aucun
/// cache n'existe non plus.
class SupabaseSubclassChoiceRepository implements SubclassChoiceRepository {
  const SupabaseSubclassChoiceRepository(this._client, this._cache);

  final SupabaseClient _client;
  final ReferenceDataCache _cache;

  @override
  Future<SubclassChoiceCatalog> fetchLevelOneSubclassChoices() async {
    final fresh = await _fromCache(fresh: true);
    if (fresh != null) return fresh;
    try {
      final featureRows = await _client
          .from('class_features')
          .select('class_id, level, choice_type, subclass_id')
          .eq('level', 1)
          .eq('choice_type', 'sous_classe')
          .isFilter('subclass_id', null);
      final classIds = SubclassChoiceRowMapper.collectConcernedClassIds(
        featureRows,
      );
      var subclassRows = const <Map<String, dynamic>>[];
      var nameRows = const <Map<String, dynamic>>[];
      var descriptionRows = const <Map<String, dynamic>>[];
      if (classIds.isNotEmpty) {
        subclassRows = await _client
            .from('subclasses')
            .select('id, class_id, available_from_level')
            .inFilter('class_id', classIds.toList())
            .eq('available_from_level', 1)
            .order('id', ascending: true);
        final ids = SubclassChoiceRowMapper.collectSubclassIds(subclassRows);
        if (ids.isNotEmpty) {
          nameRows = await _fetchTranslated(ids, 'name');
          descriptionRows = await _fetchTranslated(ids, 'description');
        }
      }
      final payload = <String, dynamic>{
        'features': featureRows,
        'subclasses': subclassRows,
        'names': nameRows,
        'descriptions': descriptionRows,
      };
      try {
        await _cache.put(_cacheKey, payload);
      } catch (_) {
        // Best-effort : une écriture de cache ratée ne fait pas échouer la
        // lecture.
      }
      return _map(payload);
    } catch (error) {
      final cached = await _fromCache(fresh: false);
      if (cached != null) return cached;
      if (error is PostgrestException) {
        throw mapCharacterCreationError(
          error,
          fallbackMessage: _subclassChoiceErrorMessage,
        );
      }
      if (error is CharacterCreationFailure) rethrow;
      throw mapUnknownCharacterCreationError();
    }
  }

  Future<SubclassChoiceCatalog?> _fromCache({required bool fresh}) async {
    try {
      final cached = fresh
          ? await _cache.getFresh(_cacheKey, maxAge: _cacheTtl)
          : await _cache.get(_cacheKey);
      if (cached is Map<String, dynamic>) return _map(cached);
    } catch (_) {
      // Cache absent ou corrompu : traité comme « pas de cache ».
    }
    return null;
  }

  @override
  Future<SubclassChoiceCatalog> fetchSubclassChoices() async {
    final fresh = await _fromAnyLevelCache(fresh: true);
    if (fresh != null) return fresh;
    try {
      // Même requête que [fetchLevelOneSubclassChoices], SANS les deux
      // filtres `level`/`available_from_level == 1` — voir
      // `SubclassChoiceRowMapper.collectThresholdsByClassId`/
      // `.toCatalogAnyLevel`.
      final featureRows = await _client
          .from('class_features')
          .select('class_id, level, choice_type, subclass_id')
          .eq('choice_type', 'sous_classe')
          .isFilter('subclass_id', null);
      final thresholds = SubclassChoiceRowMapper.collectThresholdsByClassId(
        featureRows,
      );
      var subclassRows = const <Map<String, dynamic>>[];
      var nameRows = const <Map<String, dynamic>>[];
      var descriptionRows = const <Map<String, dynamic>>[];
      if (thresholds.isNotEmpty) {
        subclassRows = await _client
            .from('subclasses')
            .select('id, class_id, available_from_level')
            .inFilter('class_id', thresholds.keys.toList())
            .order('id', ascending: true);
        final ids = SubclassChoiceRowMapper.collectSubclassIds(subclassRows);
        if (ids.isNotEmpty) {
          nameRows = await _fetchTranslated(ids, 'name');
          descriptionRows = await _fetchTranslated(ids, 'description');
        }
      }
      final payload = <String, dynamic>{
        'thresholds': thresholds.map((k, v) => MapEntry(k.toString(), v)),
        'subclasses': subclassRows,
        'names': nameRows,
        'descriptions': descriptionRows,
      };
      try {
        await _cache.put(_anyLevelCacheKey, payload);
      } catch (_) {
        // Best-effort, même rationale que [fetchLevelOneSubclassChoices].
      }
      return _mapAnyLevel(payload);
    } catch (error) {
      final cached = await _fromAnyLevelCache(fresh: false);
      if (cached != null) return cached;
      if (error is PostgrestException) {
        throw mapCharacterCreationError(
          error,
          fallbackMessage: _subclassChoiceErrorMessage,
        );
      }
      if (error is CharacterCreationFailure) rethrow;
      throw mapUnknownCharacterCreationError();
    }
  }

  Future<SubclassChoiceCatalog?> _fromAnyLevelCache({
    required bool fresh,
  }) async {
    try {
      final cached = fresh
          ? await _cache.getFresh(_anyLevelCacheKey, maxAge: _cacheTtl)
          : await _cache.get(_anyLevelCacheKey);
      if (cached is Map<String, dynamic>) return _mapAnyLevel(cached);
    } catch (_) {
      // Cache absent ou corrompu : traité comme « pas de cache ».
    }
    return null;
  }

  SubclassChoiceCatalog _mapAnyLevel(Map<String, dynamic> payload) {
    final rawThresholds = payload['thresholds'];
    final thresholds = <int, int>{
      if (rawThresholds is Map)
        for (final entry in rawThresholds.entries)
          int.parse(entry.key.toString()): (entry.value as num).toInt(),
    };
    final catalog = SubclassChoiceRowMapper.toCatalogAnyLevel(
      thresholdsByClassId: thresholds,
      subclassRows: _rows(payload['subclasses']),
      names: ClassRowMapper.parseTranslatedValues(_rows(payload['names'])),
      descriptions: ClassRowMapper.parseTranslatedValues(
        _rows(payload['descriptions']),
      ),
    );
    return SubclassChoiceCatalog(
      optionsByClassId: {
        for (final entry in catalog.optionsByClassId.entries)
          entry.key: [...entry.value]
            ..sort((a, b) => FrenchTextNormalizer.compare(a.name, b.name)),
      },
      availableFromLevelByClassId: catalog.availableFromLevelByClassId,
    );
  }

  static List<Map<String, dynamic>> _rows(Object? value) => value is List
      ? [for (final row in value) Map<String, dynamic>.from(row as Map)]
      : const [];

  SubclassChoiceCatalog _map(Map<String, dynamic> payload) {
    final catalog = SubclassChoiceRowMapper.toCatalog(
      concernedClassIds: SubclassChoiceRowMapper.collectConcernedClassIds(
        _rows(payload['features']),
      ),
      subclassRows: _rows(payload['subclasses']),
      names: ClassRowMapper.parseTranslatedValues(_rows(payload['names'])),
      descriptions: ClassRowMapper.parseTranslatedValues(
        _rows(payload['descriptions']),
      ),
    );
    // Tri alphabétique (normalisé, insensible aux accents/casse) des
    // sous-classes candidates de chaque classe, plutôt que l'ordre `id` des
    // lignes `subclasses` — même rationale que les catalogues de
    // `character_creation_repository.dart`.
    return SubclassChoiceCatalog(
      optionsByClassId: {
        for (final entry in catalog.optionsByClassId.entries)
          entry.key: [...entry.value]
            ..sort((a, b) => FrenchTextNormalizer.compare(a.name, b.name)),
      },
    );
  }

  Future<List<Map<String, dynamic>>> _fetchTranslated(
    Set<String> ids,
    String fieldName,
  ) async {
    return await _client
        .from('translations')
        .select('entity_id, value')
        .eq('entity_type', 'subclass')
        .eq('field_name', fieldName)
        .eq('locale', _locale)
        .inFilter('entity_id', ids.toList());
  }
}
