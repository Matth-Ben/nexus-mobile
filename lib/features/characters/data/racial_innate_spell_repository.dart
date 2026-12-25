import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/cache/reference_data_cache.dart';
import '../domain/racial_innate_spell_grant.dart';
import 'character_error_mapper.dart';
import 'inventory_catalog_cache.dart';
import 'racial_innate_spell_row_mapper.dart';

/// Langue d'affichage des noms de sorts, en dur pour l'instant — même
/// rationale que `_locale` de `character_repository.dart`.
const String _locale = 'fr';

/// Colonnes lues dans `racial_innate_spells` — `cast_at_spell_level` et
/// `castable_with_slot` viennent de la migration DeepCore `20261225090000`
/// (ticket Nexus #384), d'où le repli [racialInnateSpellLegacyColumns].
const String racialInnateSpellColumns =
    'spell_id, subrace_id, lineage_id, character_level, ability_used_for_dc, '
    'cast_at_spell_level, castable_with_slot';

/// [racialInnateSpellColumns] sans les colonnes de `20261225090000` : repli
/// pour une base DeepCore où cette migration n'est pas encore appliquée.
const String racialInnateSpellLegacyColumns =
    'spell_id, subrace_id, lineage_id, character_level, ability_used_for_dc';

/// Lignes `racial_innate_spells` de la race [raceId] : celles sans choix de
/// lignée (`lineage_id IS NULL`, toujours incluses) PLUS celles de la lignée
/// [lineageId] quand elle est non nulle, `spell_id` non nul, et
/// `character_level <=` [maxCharacterLevel] s'il est fourni. Le filtre de
/// sous-race reste côté client (`RacialInnateSpellRowMapper`).
///
/// Tolérante (même patron que `isMissingColumnErrorCode` de
/// `inventory_catalog_cache.dart`) : une colonne absente (42703/PGRST204)
/// relance la requête avec [racialInnateSpellLegacyColumns] — les lignes
/// reviennent alors sans `cast_at_spell_level`/`castable_with_slot`, lus
/// comme leurs valeurs par défaut. Toute autre erreur remonte.
Future<List<Map<String, dynamic>>> selectRacialInnateSpellRows(
  SupabaseClient client, {
  required int raceId,
  int? lineageId,
  int? maxCharacterLevel,
}) async {
  Future<List<Map<String, dynamic>>> run(String columns) {
    final baseQuery = client
        .from('racial_innate_spells')
        .select(columns)
        .eq('race_id', raceId);
    // `.isFilter` seul (comportement historique, inchangé pour un personnage
    // sans lignée) quand [lineageId] est `null`.
    final filteredQuery = lineageId == null
        ? baseQuery.isFilter('lineage_id', null)
        : baseQuery.or('lineage_id.is.null,lineage_id.eq.$lineageId');
    final withSpell = filteredQuery.not('spell_id', 'is', null);
    return maxCharacterLevel == null
        ? withSpell
        : withSpell.lte('character_level', maxCharacterLevel);
  }

  try {
    return await run(racialInnateSpellColumns);
  } on PostgrestException catch (error) {
    if (!isMissingColumnErrorCode(error.code)) rethrow;
    return run(racialInnateSpellLegacyColumns);
  }
}

/// Lecture de référence de `racial_innate_spells` : sorts innés accordés
/// automatiquement par la race/sous-race d'un personnage à certains niveaux
/// TOTAUX (ex. Tieffelin : Thaumaturgie niveau 1, Représailles infernales
/// niveau 3, Ténèbres niveau 5).
///
/// Périmètre : les lignes **sans choix de lignée** (`lineage_id IS NULL`,
/// toujours incluses), PLUS, quand [fetchApplicableGrants] reçoit un
/// [RacialInnateSpellRepository.fetchApplicableGrants.lineageId] non nul,
/// les lignes de CETTE lignée précisément (ex. Tieffelin : Thaumaturgie
/// niveau 1, Représailles infernales niveau 3, Ténèbres niveau 5, selon la
/// lignée fiélonne choisie à `LineageStepScreen` — voir
/// `domain/lineage_choice_catalog.dart`). Les lignées d'une race que le
/// joueur ne choisit pas encore explicitement à la création (Elfe 2024,
/// Gnome quand sa sous-race n'a pas de lignée correspondante) restent hors
/// périmètre : leurs lignes `lineage_id` ne sont jamais incluses tant
/// qu'aucun `lineageId` correspondant n'est passé. Une ligne dont `spell_id`
/// est nul (pas de sort à ce palier pour cette race/sous-race, ex. la
/// plupart des sous-races d'Elfe) n'est jamais résolue en
/// [RacialInnateSpellGrant].
///
/// Lecture seule sur des tables de référence (`racial_innate_spells`,
/// `translations`), jamais d'écriture : les sorts accordés sont écrits par
/// `CharacterCreationRepository.createCharacter` (à la création) et
/// `CharacterRepository.applyLevelUp` (à la montée de niveau).
///
/// Abstraction dédiée (plutôt que méthodes ajoutées à `CharacterRepository`/
/// `CharacterCreationRepository`) : même rationale que
/// `WarlockPactSpellRepository`, cela évite d'imposer cette méthode aux
/// doubles de test de tous les autres écrans.
abstract class RacialInnateSpellRepository {
  /// Sorts innés accordés par la race [raceId] (et sa sous-race [subraceId],
  /// `null` si le personnage n'en a pas, et sa lignée [lineageId], `null` si
  /// le personnage n'en a pas choisi — voir `characters.lineage_id`) à un
  /// niveau TOTAL de personnage au plus [maxCharacterLevel] — triés par
  /// [RacialInnateSpellGrant.characterLevel] croissant. Réseau d'abord,
  /// dernière lecture réussie en secours.
  Future<List<RacialInnateSpellGrant>> fetchApplicableGrants({
    required int raceId,
    int? subraceId,
    int? lineageId,
    required int maxCharacterLevel,
  });
}

class SupabaseRacialInnateSpellRepository
    implements RacialInnateSpellRepository {
  const SupabaseRacialInnateSpellRepository(this._client, [this._cache]);

  final SupabaseClient _client;
  final ReferenceDataCache? _cache;

  @override
  Future<List<RacialInnateSpellGrant>> fetchApplicableGrants({
    required int raceId,
    int? subraceId,
    int? lineageId,
    required int maxCharacterLevel,
  }) async {
    final cacheKey =
        'racial_innate_spells:$raceId:${subraceId ?? '-'}:'
        '${lineageId ?? '-'}:$maxCharacterLevel';
    try {
      final rows = await selectRacialInnateSpellRows(
        _client,
        raceId: raceId,
        lineageId: lineageId,
        maxCharacterLevel: maxCharacterLevel,
      );
      final nameRows = await _fetchNameRows(
        RacialInnateSpellRowMapper.collectSpellIds(rows),
      );
      final payload = <String, dynamic>{'rows': rows, 'names': nameRows};
      try {
        await _cache?.put(cacheKey, payload);
      } catch (_) {
        // Best-effort.
      }
      return _parse(payload, subraceId: subraceId);
    } catch (error) {
      try {
        final cached = await _cache?.get(cacheKey);
        if (cached is Map<String, dynamic>) {
          return _parse(cached, subraceId: subraceId);
        }
      } catch (_) {
        // Cache illisible : on relance l'erreur d'origine.
      }
      if (error is PostgrestException) throw mapCharacterError(error);
      throw mapUnknownCharacterError();
    }
  }

  Future<List<Map<String, dynamic>>> _fetchNameRows(Set<String> ids) async {
    if (ids.isEmpty) return const [];
    return _client
        .from('translations')
        .select('entity_id, value')
        .eq('entity_type', 'spell')
        .eq('field_name', 'name')
        .eq('locale', _locale)
        .inFilter('entity_id', ids.toList());
  }

  static List<Map<String, dynamic>> _rows(Object? value) => value is List
      ? [for (final row in value) Map<String, dynamic>.from(row as Map)]
      : const [];

  List<RacialInnateSpellGrant> _parse(
    Map<String, dynamic> payload, {
    required int? subraceId,
  }) {
    final names = <String, String>{
      for (final row in _rows(payload['names']))
        if (row['entity_id'] != null && row['value'] is String)
          row['entity_id'].toString(): row['value'] as String,
    };
    return RacialInnateSpellRowMapper.parse(
      rows: _rows(payload['rows']),
      subraceId: subraceId,
      names: names,
    );
  }
}
