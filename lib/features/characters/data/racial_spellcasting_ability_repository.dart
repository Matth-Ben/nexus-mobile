import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/network/connectivity_checker.dart';
import '../domain/character_failure.dart';
import '../domain/racial_spellcasting_ability.dart';
import 'character_error_mapper.dart';
import 'inventory_catalog_cache.dart';

/// Résultat de [RacialSpellcastingAbilityRepository.setAbility].
enum RacialSpellcastingAbilityWriteResult {
  /// Écrit côté serveur.
  saved,

  /// Hors ligne : rien n'est écrit ni mis en file (choix ponctuel, même
  /// catégorie que `CharacterRepository.setDead`).
  offline,

  /// Colonne `characters.racial_spellcasting_ability` absente (DeepCore
  /// antérieur à `20261225090000`, 42703/PGRST204) : rien n'est écrit.
  unavailable,
}

/// Écriture de `characters.racial_spellcasting_ability` (ticket Nexus #384)
/// depuis la fiche d'un personnage existant qui ne l'a pas encore choisie
/// (Tieffelin 2024 créé avant ce ticket, Gnome 2024…). L'écriture de la
/// création passe par `CharacterCreationRepository.createCharacter`.
///
/// Abstraction dédiée plutôt qu'une méthode de `CharacterRepository` : même
/// rationale que [RacialInnateSpellRepository] (n'impose pas cette méthode
/// aux nombreux doubles de test de `CharacterRepository`).
abstract class RacialSpellcastingAbilityRepository {
  /// Écrit [abilityKey] (une des [RacialSpellcastingAbility.choosableKeys])
  /// sur [characterId], filtré par `owner_id` (RLS `auth.uid() = owner_id`).
  /// Zéro ligne affectée ou refus Postgrest : [CharacterFailure].
  Future<RacialSpellcastingAbilityWriteResult> setAbility({
    required String characterId,
    required String abilityKey,
  });
}

class SupabaseRacialSpellcastingAbilityRepository
    implements RacialSpellcastingAbilityRepository {
  const SupabaseRacialSpellcastingAbilityRepository(
    this._client,
    this._connectivityChecker,
  );

  final SupabaseClient _client;
  final ConnectivityChecker _connectivityChecker;

  @override
  Future<RacialSpellcastingAbilityWriteResult> setAbility({
    required String characterId,
    required String abilityKey,
  }) async {
    if (!RacialSpellcastingAbility.choosableKeys.contains(abilityKey)) {
      throw ArgumentError.value(abilityKey, 'abilityKey');
    }
    final ownerId = _client.auth.currentUser?.id;
    if (ownerId == null) {
      throw const CharacterFailure(
        'Session expirée. Reconnectez-vous pour continuer.',
      );
    }
    if (!await _connectivityChecker.hasConnection()) {
      return RacialSpellcastingAbilityWriteResult.offline;
    }
    try {
      final updated = await _client
          .from('characters')
          .update({'racial_spellcasting_ability': abilityKey})
          .eq('id', characterId)
          .eq('owner_id', ownerId)
          .select('id');
      if (updated.isEmpty) {
        throw mapCharacterError(
          const PostgrestException(
            message: 'Aucune ligne affectée (characters).',
            code: '42501',
          ),
        );
      }
      return RacialSpellcastingAbilityWriteResult.saved;
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      if (isMissingColumnErrorCode(error.code)) {
        return RacialSpellcastingAbilityWriteResult.unavailable;
      }
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }
}
