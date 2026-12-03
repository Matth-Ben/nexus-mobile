// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'proficiency_catalog_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Catalogue de référence armes/armures/boucliers — voir
/// [ProficiencyCatalogRepository].

@ProviderFor(proficiencyCatalogRepository)
final proficiencyCatalogRepositoryProvider =
    ProficiencyCatalogRepositoryProvider._();

/// Catalogue de référence armes/armures/boucliers — voir
/// [ProficiencyCatalogRepository].

final class ProficiencyCatalogRepositoryProvider
    extends
        $FunctionalProvider<
          ProficiencyCatalogRepository,
          ProficiencyCatalogRepository,
          ProficiencyCatalogRepository
        >
    with $Provider<ProficiencyCatalogRepository> {
  /// Catalogue de référence armes/armures/boucliers — voir
  /// [ProficiencyCatalogRepository].
  ProficiencyCatalogRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'proficiencyCatalogRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$proficiencyCatalogRepositoryHash();

  @$internal
  @override
  $ProviderElement<ProficiencyCatalogRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  ProficiencyCatalogRepository create(Ref ref) {
    return proficiencyCatalogRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProficiencyCatalogRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProficiencyCatalogRepository>(value),
    );
  }
}

String _$proficiencyCatalogRepositoryHash() =>
    r'6e31c023089f93f3296e33cb8a7178ece5d8d524';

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

@ProviderFor(proficiencyCatalog)
final proficiencyCatalogProvider = ProficiencyCatalogFamily._();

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

final class ProficiencyCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<ProficiencyCatalog>,
          ProficiencyCatalog,
          FutureOr<ProficiencyCatalog>
        >
    with
        $FutureModifier<ProficiencyCatalog>,
        $FutureProvider<ProficiencyCatalog> {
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
  ProficiencyCatalogProvider._({
    required ProficiencyCatalogFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'proficiencyCatalogProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$proficiencyCatalogHash();

  @override
  String toString() {
    return r'proficiencyCatalogProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ProficiencyCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ProficiencyCatalog> create(Ref ref) {
    final argument = this.argument as String;
    return proficiencyCatalog(ref, edition: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProficiencyCatalogProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$proficiencyCatalogHash() =>
    r'8861267934545021bfa9e39417af0fec0ddb9484';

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

final class ProficiencyCatalogFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ProficiencyCatalog>, String> {
  ProficiencyCatalogFamily._()
    : super(
        retry: _noRetry,
        name: r'proficiencyCatalogProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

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

  ProficiencyCatalogProvider call({required String edition}) =>
      ProficiencyCatalogProvider._(argument: edition, from: this);

  @override
  String toString() => r'proficiencyCatalogProvider';
}
