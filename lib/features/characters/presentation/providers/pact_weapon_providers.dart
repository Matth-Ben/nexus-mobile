import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/cache/cache_providers.dart';
import '../../../../core/network/connectivity_providers.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../data/pact_weapon_repository.dart';
import '../../domain/item_edition_filter.dart';
import '../../domain/pact_weapon_option.dart';

part 'pact_weapon_providers.g.dart';

/// Arme de pacte de l'Occultiste (Pacte de la lame) — voir
/// [PactWeaponRepository].
@Riverpod(keepAlive: true)
PactWeaponRepository pactWeaponRepository(Ref ref) {
  return SupabasePactWeaponRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(connectivityCheckerProvider),
    ref.watch(referenceDataCacheProvider),
  );
}

/// Armes éligibles de la feuille « FORME DE L'ARME » (chargées à
/// l'ouverture de la feuille, libérées à sa fermeture).
///
/// `retry: null` : la feuille expose un bouton « Réessayer » explicite, même
/// rationale que `inventoryCatalogProvider`.
///
/// [edition] : édition de règles du personnage — filtre les armes par
/// [ItemEditionFilter] (voir `inventoryCatalogProvider` pour le rationale de
/// ce filtre appliqué ici plutôt que dans `PactWeaponRepository`).
@Riverpod(retry: _noRetry)
Future<List<PactWeaponOption>> pactWeaponOptions(
  Ref ref, {
  required String edition,
}) async {
  final options = await ref
      .watch(pactWeaponRepositoryProvider)
      .fetchEligibleWeapons();
  return [
    for (final option in options)
      if (ItemEditionFilter.keep(
        category: 'arme',
        itemEdition: option.edition,
        characterEdition: edition,
      ))
        option,
  ];
}

Duration? _noRetry(int retryCount, Object error) => null;
