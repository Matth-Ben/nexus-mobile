import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/character_failure.dart';

const String _networkErrorMessage =
    'Impossible de contacter le serveur. Vérifiez votre connexion internet '
    'et réessayez.';

const String _genericErrorMessage =
    'Impossible de charger vos personnages. Réessayez.';

/// Traduit une [PostgrestException] Supabase en [CharacterFailure] avec un
/// message utilisateur en français — même principe que `mapAuthException`
/// (`features/auth/data/auth_error_mapper.dart`).
CharacterFailure mapCharacterError(PostgrestException error) {
  // Code Postgres générique de refus RLS. Ne devrait normalement jamais se
  // produire ici puisque la requête filtre déjà explicitement sur
  // `owner_id` (voir `character_repository.dart`), mais un message dédié
  // reste plus clair qu'un message Postgrest brut si la policy RLS venait à
  // changer côté serveur.
  if (error.code == '42501') {
    return const CharacterFailure(
      "Vous n'avez pas accès à ces personnages.",
      code: CharacterErrorCode.accessDenied,
    );
  }

  // Codes stables renvoyés par la RPC `set_character_infused_item` (ticket
  // Project #7 #375, lève D93, voir la migration DeepCore
  // `20261222220000_character_infused_items.sql`) — même principe que
  // `group_character_reassignment_error_mapper.dart` (switch sur
  // `error.message`, un code Postgrest par cas métier plutôt qu'un SQLSTATE
  // générique).
  switch (error.message) {
    case 'inventory_item_already_infused':
      return const CharacterFailure(
        'Cet objet porte déjà une autre infusion.',
        code: CharacterErrorCode.itemAlreadyInfused,
      );
    case 'infusion_attunement_not_configurable':
      return const CharacterFailure(
        "Seule une réplique d'objet magique peut requérir l'harmonisation.",
        code: CharacterErrorCode.infusionAttunementNotConfigurable,
      );
    case 'infused_items_limit_reached':
      return const CharacterFailure(
        "Plafond d'objets infusés atteint : retirez une infusion avant d'en "
        'poser une nouvelle.',
        code: CharacterErrorCode.infusedItemsLimitReached,
      );
  }

  if (error.message.isEmpty) {
    return const CharacterFailure(
      _genericErrorMessage,
      code: CharacterErrorCode.loadFailed,
    );
  }
  return CharacterFailure(error.message);
}

/// Message générique pour toute erreur qui n'est pas une [PostgrestException]
/// (ex. absence de réseau).
CharacterFailure mapUnknownCharacterError() => const CharacterFailure(
  _networkErrorMessage,
  code: CharacterErrorCode.network,
);
