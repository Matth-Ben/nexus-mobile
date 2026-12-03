import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/cache/cache_providers.dart';
import '../../../../core/network/supabase_client_provider.dart';
import '../../data/proficiency_catalog_repository.dart';
import '../../domain/item_edition_filter.dart';
import '../../domain/proficiency_catalog.dart';

part 'proficiency_catalog_providers.g.dart';

/// Catalogue de référence armes/armures/boucliers — voir
/// [ProficiencyCatalogRepository].
@Riverpod(keepAlive: true)
ProficiencyCatalogRepository proficiencyCatalogRepository(Ref ref) {
  return SupabaseProficiencyCatalogRepository(
    ref.watch(supabaseClientProvider),
    ref.watch(referenceDataCacheProvider),
  );
}

/// Catalogue chargé à l'ouverture du panneau "Infos" d'un token de maîtrise
/// (`proficiency_detail_panel.dart`), libéré à sa fermeture.
///
/// `retry: null` : le panneau expose un bouton « Réessayer » explicite, même
/// rationale que `pactWeaponOptionsProvider`.
///
/// [edition] : édition de règles du personnage dont la fiche a ouvert le
/// panneau — filtre les armes/armures/boucliers du catalogue par
/// [ItemEditionFilter] (voir `inventoryCatalogProvider` pour le rationale de
/// ce filtre appliqué ici plutôt que dans `ProficiencyCatalogRepository`).
@Riverpod(retry: _noRetry)
Future<ProficiencyCatalog> proficiencyCatalog(
  Ref ref, {
  required String edition,
}) async {
  final catalog = await ref
      .watch(proficiencyCatalogRepositoryProvider)
      .fetchCatalog();
  return ProficiencyCatalog(
    weapons: ItemEditionFilter.filterByEdition(
      catalog.weapons,
      categoryOf: (_) => 'arme',
      editionOf: (weapon) => weapon.edition,
      characterEdition: edition,
    ),
    armors: ItemEditionFilter.filterByEdition(
      catalog.armors,
      categoryOf: (_) => 'armure',
      editionOf: (armor) => armor.edition,
      characterEdition: edition,
    ),
    shields: ItemEditionFilter.filterByEdition(
      catalog.shields,
      categoryOf: (_) => 'bouclier',
      editionOf: (shield) => shield.edition,
      characterEdition: edition,
    ),
  );
}

Duration? _noRetry(int retryCount, Object error) => null;
