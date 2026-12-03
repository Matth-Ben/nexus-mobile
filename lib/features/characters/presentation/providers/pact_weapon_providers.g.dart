// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pact_weapon_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Arme de pacte de l'Occultiste (Pacte de la lame) — voir
/// [PactWeaponRepository].

@ProviderFor(pactWeaponRepository)
final pactWeaponRepositoryProvider = PactWeaponRepositoryProvider._();

/// Arme de pacte de l'Occultiste (Pacte de la lame) — voir
/// [PactWeaponRepository].

final class PactWeaponRepositoryProvider
    extends
        $FunctionalProvider<
          PactWeaponRepository,
          PactWeaponRepository,
          PactWeaponRepository
        >
    with $Provider<PactWeaponRepository> {
  /// Arme de pacte de l'Occultiste (Pacte de la lame) — voir
  /// [PactWeaponRepository].
  PactWeaponRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pactWeaponRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pactWeaponRepositoryHash();

  @$internal
  @override
  $ProviderElement<PactWeaponRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PactWeaponRepository create(Ref ref) {
    return pactWeaponRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PactWeaponRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PactWeaponRepository>(value),
    );
  }
}

String _$pactWeaponRepositoryHash() =>
    r'd2d4d2c01a3fe480c4de32b620b0e8fc54137029';

/// Armes éligibles de la feuille « FORME DE L'ARME » (chargées à
/// l'ouverture de la feuille, libérées à sa fermeture).
///
/// `retry: null` : la feuille expose un bouton « Réessayer » explicite, même
/// rationale que `inventoryCatalogProvider`.
///
/// [edition] : édition de règles du personnage — filtre les armes par
/// [ItemEditionFilter] (voir `inventoryCatalogProvider` pour le rationale de
/// ce filtre appliqué ici plutôt que dans `PactWeaponRepository`).

@ProviderFor(pactWeaponOptions)
final pactWeaponOptionsProvider = PactWeaponOptionsFamily._();

/// Armes éligibles de la feuille « FORME DE L'ARME » (chargées à
/// l'ouverture de la feuille, libérées à sa fermeture).
///
/// `retry: null` : la feuille expose un bouton « Réessayer » explicite, même
/// rationale que `inventoryCatalogProvider`.
///
/// [edition] : édition de règles du personnage — filtre les armes par
/// [ItemEditionFilter] (voir `inventoryCatalogProvider` pour le rationale de
/// ce filtre appliqué ici plutôt que dans `PactWeaponRepository`).

final class PactWeaponOptionsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<PactWeaponOption>>,
          List<PactWeaponOption>,
          FutureOr<List<PactWeaponOption>>
        >
    with
        $FutureModifier<List<PactWeaponOption>>,
        $FutureProvider<List<PactWeaponOption>> {
  /// Armes éligibles de la feuille « FORME DE L'ARME » (chargées à
  /// l'ouverture de la feuille, libérées à sa fermeture).
  ///
  /// `retry: null` : la feuille expose un bouton « Réessayer » explicite, même
  /// rationale que `inventoryCatalogProvider`.
  ///
  /// [edition] : édition de règles du personnage — filtre les armes par
  /// [ItemEditionFilter] (voir `inventoryCatalogProvider` pour le rationale de
  /// ce filtre appliqué ici plutôt que dans `PactWeaponRepository`).
  PactWeaponOptionsProvider._({
    required PactWeaponOptionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'pactWeaponOptionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pactWeaponOptionsHash();

  @override
  String toString() {
    return r'pactWeaponOptionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<PactWeaponOption>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<PactWeaponOption>> create(Ref ref) {
    final argument = this.argument as String;
    return pactWeaponOptions(ref, edition: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is PactWeaponOptionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pactWeaponOptionsHash() => r'17d169f865f548221070d404b105e56bd8c8a88c';

/// Armes éligibles de la feuille « FORME DE L'ARME » (chargées à
/// l'ouverture de la feuille, libérées à sa fermeture).
///
/// `retry: null` : la feuille expose un bouton « Réessayer » explicite, même
/// rationale que `inventoryCatalogProvider`.
///
/// [edition] : édition de règles du personnage — filtre les armes par
/// [ItemEditionFilter] (voir `inventoryCatalogProvider` pour le rationale de
/// ce filtre appliqué ici plutôt que dans `PactWeaponRepository`).

final class PactWeaponOptionsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<PactWeaponOption>>, String> {
  PactWeaponOptionsFamily._()
    : super(
        retry: _noRetry,
        name: r'pactWeaponOptionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Armes éligibles de la feuille « FORME DE L'ARME » (chargées à
  /// l'ouverture de la feuille, libérées à sa fermeture).
  ///
  /// `retry: null` : la feuille expose un bouton « Réessayer » explicite, même
  /// rationale que `inventoryCatalogProvider`.
  ///
  /// [edition] : édition de règles du personnage — filtre les armes par
  /// [ItemEditionFilter] (voir `inventoryCatalogProvider` pour le rationale de
  /// ce filtre appliqué ici plutôt que dans `PactWeaponRepository`).

  PactWeaponOptionsProvider call({required String edition}) =>
      PactWeaponOptionsProvider._(argument: edition, from: this);

  @override
  String toString() => r'pactWeaponOptionsProvider';
}
