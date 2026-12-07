// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'character_creation_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(characterCreationRepository)
final characterCreationRepositoryProvider =
    CharacterCreationRepositoryProvider._();

final class CharacterCreationRepositoryProvider
    extends
        $FunctionalProvider<
          CharacterCreationRepository,
          CharacterCreationRepository,
          CharacterCreationRepository
        >
    with $Provider<CharacterCreationRepository> {
  CharacterCreationRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'characterCreationRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$characterCreationRepositoryHash();

  @$internal
  @override
  $ProviderElement<CharacterCreationRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CharacterCreationRepository create(Ref ref) {
    return characterCreationRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CharacterCreationRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CharacterCreationRepository>(value),
    );
  }
}

String _$characterCreationRepositoryHash() =>
    r'bc903e491c3a717c037ce8074bf63d863e77be8b';

/// Catalogue races/sous-races de l'étape 1/9, exposé à `RaceStepScreen`.
///
/// `autoDispose` (comportement par défaut du générateur) : pas besoin de
/// survivre à la fermeture de l'écran, contrairement au brouillon de
/// création (`character_creation_draft_provider.dart`) qui doit persister
/// pendant toute la session de création. `retry: null` pour la même raison
/// que `charactersProvider` (`features/characters/presentation/providers/character_providers.dart`) :
/// l'écran expose son propre bouton "Réessayer" plutôt que de masquer une
/// erreur persistante derrière des tentatives automatiques silencieuses.

@ProviderFor(raceCatalog)
final raceCatalogProvider = RaceCatalogProvider._();

/// Catalogue races/sous-races de l'étape 1/9, exposé à `RaceStepScreen`.
///
/// `autoDispose` (comportement par défaut du générateur) : pas besoin de
/// survivre à la fermeture de l'écran, contrairement au brouillon de
/// création (`character_creation_draft_provider.dart`) qui doit persister
/// pendant toute la session de création. `retry: null` pour la même raison
/// que `charactersProvider` (`features/characters/presentation/providers/character_providers.dart`) :
/// l'écran expose son propre bouton "Réessayer" plutôt que de masquer une
/// erreur persistante derrière des tentatives automatiques silencieuses.

final class RaceCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<RaceCatalog>,
          RaceCatalog,
          FutureOr<RaceCatalog>
        >
    with $FutureModifier<RaceCatalog>, $FutureProvider<RaceCatalog> {
  /// Catalogue races/sous-races de l'étape 1/9, exposé à `RaceStepScreen`.
  ///
  /// `autoDispose` (comportement par défaut du générateur) : pas besoin de
  /// survivre à la fermeture de l'écran, contrairement au brouillon de
  /// création (`character_creation_draft_provider.dart`) qui doit persister
  /// pendant toute la session de création. `retry: null` pour la même raison
  /// que `charactersProvider` (`features/characters/presentation/providers/character_providers.dart`) :
  /// l'écran expose son propre bouton "Réessayer" plutôt que de masquer une
  /// erreur persistante derrière des tentatives automatiques silencieuses.
  RaceCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'raceCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$raceCatalogHash();

  @$internal
  @override
  $FutureProviderElement<RaceCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<RaceCatalog> create(Ref ref) {
    return raceCatalog(ref);
  }
}

String _$raceCatalogHash() => r'8c79727f6540a4acf682a33db08f636ed983c91e';

/// Catalogue des classes de l'étape 2/9, exposé à `ClassStepScreen` — même
/// rationale que [raceCatalog] (`autoDispose`, pas de retry automatique).

@ProviderFor(classCatalog)
final classCatalogProvider = ClassCatalogProvider._();

/// Catalogue des classes de l'étape 2/9, exposé à `ClassStepScreen` — même
/// rationale que [raceCatalog] (`autoDispose`, pas de retry automatique).

final class ClassCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<ClassCatalog>,
          ClassCatalog,
          FutureOr<ClassCatalog>
        >
    with $FutureModifier<ClassCatalog>, $FutureProvider<ClassCatalog> {
  /// Catalogue des classes de l'étape 2/9, exposé à `ClassStepScreen` — même
  /// rationale que [raceCatalog] (`autoDispose`, pas de retry automatique).
  ClassCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'classCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$classCatalogHash();

  @$internal
  @override
  $FutureProviderElement<ClassCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ClassCatalog> create(Ref ref) {
    return classCatalog(ref);
  }
}

String _$classCatalogHash() => r'009b8c24097214888340d26f51ffe44117da5b3f';

/// Catalogue des historiques de l'étape 3/9, exposé à `BackgroundStepScreen`
/// — même rationale que [raceCatalog]/[classCatalog] (`autoDispose`, pas de
/// retry automatique).

@ProviderFor(backgroundCatalog)
final backgroundCatalogProvider = BackgroundCatalogProvider._();

/// Catalogue des historiques de l'étape 3/9, exposé à `BackgroundStepScreen`
/// — même rationale que [raceCatalog]/[classCatalog] (`autoDispose`, pas de
/// retry automatique).

final class BackgroundCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<BackgroundCatalog>,
          BackgroundCatalog,
          FutureOr<BackgroundCatalog>
        >
    with
        $FutureModifier<BackgroundCatalog>,
        $FutureProvider<BackgroundCatalog> {
  /// Catalogue des historiques de l'étape 3/9, exposé à `BackgroundStepScreen`
  /// — même rationale que [raceCatalog]/[classCatalog] (`autoDispose`, pas de
  /// retry automatique).
  BackgroundCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'backgroundCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$backgroundCatalogHash();

  @$internal
  @override
  $FutureProviderElement<BackgroundCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<BackgroundCatalog> create(Ref ref) {
    return backgroundCatalog(ref);
  }
}

String _$backgroundCatalogHash() => r'f03bb8230dc30985f627cac63f3d258a06e61d5d';

/// Catalogue des outils/instruments de l'étape 5/9, exposé à
/// `SkillsAndToolsStepScreen` — même rationale que [raceCatalog]
/// (`autoDispose`, pas de retry automatique).

@ProviderFor(toolCatalog)
final toolCatalogProvider = ToolCatalogProvider._();

/// Catalogue des outils/instruments de l'étape 5/9, exposé à
/// `SkillsAndToolsStepScreen` — même rationale que [raceCatalog]
/// (`autoDispose`, pas de retry automatique).

final class ToolCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<ToolCatalog>,
          ToolCatalog,
          FutureOr<ToolCatalog>
        >
    with $FutureModifier<ToolCatalog>, $FutureProvider<ToolCatalog> {
  /// Catalogue des outils/instruments de l'étape 5/9, exposé à
  /// `SkillsAndToolsStepScreen` — même rationale que [raceCatalog]
  /// (`autoDispose`, pas de retry automatique).
  ToolCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'toolCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$toolCatalogHash();

  @$internal
  @override
  $FutureProviderElement<ToolCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ToolCatalog> create(Ref ref) {
    return toolCatalog(ref);
  }
}

String _$toolCatalogHash() => r'fc8c55981cc99895e180f79d1e3abfc1e514a451';

/// Catalogue des langues de l'étape 5/9, exposé à `SkillsAndToolsStepScreen`
/// — même rationale que [raceCatalog] (`autoDispose`, pas de retry
/// automatique).

@ProviderFor(languageCatalog)
final languageCatalogProvider = LanguageCatalogProvider._();

/// Catalogue des langues de l'étape 5/9, exposé à `SkillsAndToolsStepScreen`
/// — même rationale que [raceCatalog] (`autoDispose`, pas de retry
/// automatique).

final class LanguageCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<LanguageCatalog>,
          LanguageCatalog,
          FutureOr<LanguageCatalog>
        >
    with $FutureModifier<LanguageCatalog>, $FutureProvider<LanguageCatalog> {
  /// Catalogue des langues de l'étape 5/9, exposé à `SkillsAndToolsStepScreen`
  /// — même rationale que [raceCatalog] (`autoDispose`, pas de retry
  /// automatique).
  LanguageCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'languageCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$languageCatalogHash();

  @$internal
  @override
  $FutureProviderElement<LanguageCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LanguageCatalog> create(Ref ref) {
    return languageCatalog(ref);
  }
}

String _$languageCatalogHash() => r'8a9e87cda7d631331b87853fe52dd2777b67525c';

@ProviderFor(skillsAndToolsStepData)
final skillsAndToolsStepDataProvider = SkillsAndToolsStepDataProvider._();

final class SkillsAndToolsStepDataProvider
    extends
        $FunctionalProvider<
          AsyncValue<SkillsAndToolsStepData>,
          SkillsAndToolsStepData,
          FutureOr<SkillsAndToolsStepData>
        >
    with
        $FutureModifier<SkillsAndToolsStepData>,
        $FutureProvider<SkillsAndToolsStepData> {
  SkillsAndToolsStepDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'skillsAndToolsStepDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$skillsAndToolsStepDataHash();

  @$internal
  @override
  $FutureProviderElement<SkillsAndToolsStepData> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SkillsAndToolsStepData> create(Ref ref) {
    return skillsAndToolsStepData(ref);
  }
}

String _$skillsAndToolsStepDataHash() =>
    r'09aaf72abd58a73d419b5b61e6fdc29e3d0b0e0a';

/// Sorts (mineurs et niveau 1 mélangés) accessibles à la classe [classId],
/// exposé à `SpellsStepScreen` — étape 6/9 "Sorts". `family` (paramétré par
/// `classId`) plutôt qu'un provider simple : contrairement à
/// [toolCatalogProvider]/[languageCatalogProvider] (petites tables complètes,
/// indépendantes de tout choix précédent), les sorts sont filtrés côté
/// requête par la classe déjà choisie à l'étape 2/9 (voir
/// `SupabaseCharacterCreationRepository.fetchSpellCatalog`) — même rationale
/// que [raceCatalog]/[classCatalog] pour le reste (`autoDispose`, pas de
/// retry automatique).

@ProviderFor(spellCatalog)
final spellCatalogProvider = SpellCatalogFamily._();

/// Sorts (mineurs et niveau 1 mélangés) accessibles à la classe [classId],
/// exposé à `SpellsStepScreen` — étape 6/9 "Sorts". `family` (paramétré par
/// `classId`) plutôt qu'un provider simple : contrairement à
/// [toolCatalogProvider]/[languageCatalogProvider] (petites tables complètes,
/// indépendantes de tout choix précédent), les sorts sont filtrés côté
/// requête par la classe déjà choisie à l'étape 2/9 (voir
/// `SupabaseCharacterCreationRepository.fetchSpellCatalog`) — même rationale
/// que [raceCatalog]/[classCatalog] pour le reste (`autoDispose`, pas de
/// retry automatique).

final class SpellCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<SpellCatalog>,
          SpellCatalog,
          FutureOr<SpellCatalog>
        >
    with $FutureModifier<SpellCatalog>, $FutureProvider<SpellCatalog> {
  /// Sorts (mineurs et niveau 1 mélangés) accessibles à la classe [classId],
  /// exposé à `SpellsStepScreen` — étape 6/9 "Sorts". `family` (paramétré par
  /// `classId`) plutôt qu'un provider simple : contrairement à
  /// [toolCatalogProvider]/[languageCatalogProvider] (petites tables complètes,
  /// indépendantes de tout choix précédent), les sorts sont filtrés côté
  /// requête par la classe déjà choisie à l'étape 2/9 (voir
  /// `SupabaseCharacterCreationRepository.fetchSpellCatalog`) — même rationale
  /// que [raceCatalog]/[classCatalog] pour le reste (`autoDispose`, pas de
  /// retry automatique).
  SpellCatalogProvider._({
    required SpellCatalogFamily super.from,
    required int super.argument,
  }) : super(
         retry: _noRetry,
         name: r'spellCatalogProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$spellCatalogHash();

  @override
  String toString() {
    return r'spellCatalogProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<SpellCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SpellCatalog> create(Ref ref) {
    final argument = this.argument as int;
    return spellCatalog(ref, classId: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SpellCatalogProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$spellCatalogHash() => r'508427cca86b7c320027a1eb408fb2f3ebb78343';

/// Sorts (mineurs et niveau 1 mélangés) accessibles à la classe [classId],
/// exposé à `SpellsStepScreen` — étape 6/9 "Sorts". `family` (paramétré par
/// `classId`) plutôt qu'un provider simple : contrairement à
/// [toolCatalogProvider]/[languageCatalogProvider] (petites tables complètes,
/// indépendantes de tout choix précédent), les sorts sont filtrés côté
/// requête par la classe déjà choisie à l'étape 2/9 (voir
/// `SupabaseCharacterCreationRepository.fetchSpellCatalog`) — même rationale
/// que [raceCatalog]/[classCatalog] pour le reste (`autoDispose`, pas de
/// retry automatique).

final class SpellCatalogFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SpellCatalog>, int> {
  SpellCatalogFamily._()
    : super(
        retry: _noRetry,
        name: r'spellCatalogProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Sorts (mineurs et niveau 1 mélangés) accessibles à la classe [classId],
  /// exposé à `SpellsStepScreen` — étape 6/9 "Sorts". `family` (paramétré par
  /// `classId`) plutôt qu'un provider simple : contrairement à
  /// [toolCatalogProvider]/[languageCatalogProvider] (petites tables complètes,
  /// indépendantes de tout choix précédent), les sorts sont filtrés côté
  /// requête par la classe déjà choisie à l'étape 2/9 (voir
  /// `SupabaseCharacterCreationRepository.fetchSpellCatalog`) — même rationale
  /// que [raceCatalog]/[classCatalog] pour le reste (`autoDispose`, pas de
  /// retry automatique).

  SpellCatalogProvider call({required int classId}) =>
      SpellCatalogProvider._(argument: classId, from: this);

  @override
  String toString() => r'spellCatalogProvider';
}

/// Sorts candidats de la classe [classId] pour la création : la liste de
/// classe, à laquelle s'ajoutent, pour tout [subclassId] non nul, les sorts de
/// niveau 1 de la liste ÉTENDUE de cette sous-classe
/// (`subclass_spells.grant_kind = 'extends_list'`, `class_level <= 1`) — c'est
/// la base qui décide quelles sous-classes en ont (patrons d'Occultiste), pas
/// le nom de la classe. Même logique que la montée de niveau
/// (`PatronExtendedSpells.merge`), plafond de niveau de sort 1. Utilisé par
/// l'étape Sorts ET par le récapitulatif : `createCharacter` résout les noms
/// choisis contre ce catalogue.
///
/// Un échec de lecture des sorts de patron (ni réseau ni cache) n'échoue pas
/// l'écran : on continue avec le catalogue de classe seul, comme la montée de
/// niveau. [subclassId] est un paramètre de la `family` (celui du brouillon)
/// pour ne pas recharger à chaque modification d'un autre champ.

@ProviderFor(creationSpellCatalog)
final creationSpellCatalogProvider = CreationSpellCatalogFamily._();

/// Sorts candidats de la classe [classId] pour la création : la liste de
/// classe, à laquelle s'ajoutent, pour tout [subclassId] non nul, les sorts de
/// niveau 1 de la liste ÉTENDUE de cette sous-classe
/// (`subclass_spells.grant_kind = 'extends_list'`, `class_level <= 1`) — c'est
/// la base qui décide quelles sous-classes en ont (patrons d'Occultiste), pas
/// le nom de la classe. Même logique que la montée de niveau
/// (`PatronExtendedSpells.merge`), plafond de niveau de sort 1. Utilisé par
/// l'étape Sorts ET par le récapitulatif : `createCharacter` résout les noms
/// choisis contre ce catalogue.
///
/// Un échec de lecture des sorts de patron (ni réseau ni cache) n'échoue pas
/// l'écran : on continue avec le catalogue de classe seul, comme la montée de
/// niveau. [subclassId] est un paramètre de la `family` (celui du brouillon)
/// pour ne pas recharger à chaque modification d'un autre champ.

final class CreationSpellCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<SpellCatalog>,
          SpellCatalog,
          FutureOr<SpellCatalog>
        >
    with $FutureModifier<SpellCatalog>, $FutureProvider<SpellCatalog> {
  /// Sorts candidats de la classe [classId] pour la création : la liste de
  /// classe, à laquelle s'ajoutent, pour tout [subclassId] non nul, les sorts de
  /// niveau 1 de la liste ÉTENDUE de cette sous-classe
  /// (`subclass_spells.grant_kind = 'extends_list'`, `class_level <= 1`) — c'est
  /// la base qui décide quelles sous-classes en ont (patrons d'Occultiste), pas
  /// le nom de la classe. Même logique que la montée de niveau
  /// (`PatronExtendedSpells.merge`), plafond de niveau de sort 1. Utilisé par
  /// l'étape Sorts ET par le récapitulatif : `createCharacter` résout les noms
  /// choisis contre ce catalogue.
  ///
  /// Un échec de lecture des sorts de patron (ni réseau ni cache) n'échoue pas
  /// l'écran : on continue avec le catalogue de classe seul, comme la montée de
  /// niveau. [subclassId] est un paramètre de la `family` (celui du brouillon)
  /// pour ne pas recharger à chaque modification d'un autre champ.
  CreationSpellCatalogProvider._({
    required CreationSpellCatalogFamily super.from,
    required ({int classId, int? subclassId}) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'creationSpellCatalogProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$creationSpellCatalogHash();

  @override
  String toString() {
    return r'creationSpellCatalogProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<SpellCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SpellCatalog> create(Ref ref) {
    final argument = this.argument as ({int classId, int? subclassId});
    return creationSpellCatalog(
      ref,
      classId: argument.classId,
      subclassId: argument.subclassId,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is CreationSpellCatalogProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$creationSpellCatalogHash() =>
    r'b44343ef4af5b97deb3304eff3363306ecb55194';

/// Sorts candidats de la classe [classId] pour la création : la liste de
/// classe, à laquelle s'ajoutent, pour tout [subclassId] non nul, les sorts de
/// niveau 1 de la liste ÉTENDUE de cette sous-classe
/// (`subclass_spells.grant_kind = 'extends_list'`, `class_level <= 1`) — c'est
/// la base qui décide quelles sous-classes en ont (patrons d'Occultiste), pas
/// le nom de la classe. Même logique que la montée de niveau
/// (`PatronExtendedSpells.merge`), plafond de niveau de sort 1. Utilisé par
/// l'étape Sorts ET par le récapitulatif : `createCharacter` résout les noms
/// choisis contre ce catalogue.
///
/// Un échec de lecture des sorts de patron (ni réseau ni cache) n'échoue pas
/// l'écran : on continue avec le catalogue de classe seul, comme la montée de
/// niveau. [subclassId] est un paramètre de la `family` (celui du brouillon)
/// pour ne pas recharger à chaque modification d'un autre champ.

final class CreationSpellCatalogFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<SpellCatalog>,
          ({int classId, int? subclassId})
        > {
  CreationSpellCatalogFamily._()
    : super(
        retry: _noRetry,
        name: r'creationSpellCatalogProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Sorts candidats de la classe [classId] pour la création : la liste de
  /// classe, à laquelle s'ajoutent, pour tout [subclassId] non nul, les sorts de
  /// niveau 1 de la liste ÉTENDUE de cette sous-classe
  /// (`subclass_spells.grant_kind = 'extends_list'`, `class_level <= 1`) — c'est
  /// la base qui décide quelles sous-classes en ont (patrons d'Occultiste), pas
  /// le nom de la classe. Même logique que la montée de niveau
  /// (`PatronExtendedSpells.merge`), plafond de niveau de sort 1. Utilisé par
  /// l'étape Sorts ET par le récapitulatif : `createCharacter` résout les noms
  /// choisis contre ce catalogue.
  ///
  /// Un échec de lecture des sorts de patron (ni réseau ni cache) n'échoue pas
  /// l'écran : on continue avec le catalogue de classe seul, comme la montée de
  /// niveau. [subclassId] est un paramètre de la `family` (celui du brouillon)
  /// pour ne pas recharger à chaque modification d'un autre champ.

  CreationSpellCatalogProvider call({required int classId, int? subclassId}) =>
      CreationSpellCatalogProvider._(
        argument: (classId: classId, subclassId: subclassId),
        from: this,
      );

  @override
  String toString() => r'creationSpellCatalogProvider';
}

@ProviderFor(spellsStepData)
final spellsStepDataProvider = SpellsStepDataProvider._();

final class SpellsStepDataProvider
    extends
        $FunctionalProvider<
          AsyncValue<SpellsStepData>,
          SpellsStepData,
          FutureOr<SpellsStepData>
        >
    with $FutureModifier<SpellsStepData>, $FutureProvider<SpellsStepData> {
  SpellsStepDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'spellsStepDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$spellsStepDataHash();

  @$internal
  @override
  $FutureProviderElement<SpellsStepData> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SpellsStepData> create(Ref ref) {
    return spellsStepData(ref);
  }
}

String _$spellsStepDataHash() => r'f6cb5fc2b0332b027d9fe98a154b6ce27cb1e312';

/// Catalogue complet des objets de l'étape 7/9 "Équipement de départ",
/// exposé à `EquipmentStepScreen` — même rationale que [toolCatalog]
/// (`autoDispose`, pas de retry automatique).
///
/// [edition] : édition de règles choisie à l'étape "Édition" du brouillon
/// (`CharacterCreationDraft.edition`) — filtre les armes/armures/boucliers
/// du catalogue par [ItemEditionFilter] (voir
/// `characters/presentation/providers/character_providers.dart
/// ::inventoryCatalog` pour le rationale de ce filtre appliqué ici plutôt
/// que dans `CharacterCreationRepository`).

@ProviderFor(itemCatalog)
final itemCatalogProvider = ItemCatalogFamily._();

/// Catalogue complet des objets de l'étape 7/9 "Équipement de départ",
/// exposé à `EquipmentStepScreen` — même rationale que [toolCatalog]
/// (`autoDispose`, pas de retry automatique).
///
/// [edition] : édition de règles choisie à l'étape "Édition" du brouillon
/// (`CharacterCreationDraft.edition`) — filtre les armes/armures/boucliers
/// du catalogue par [ItemEditionFilter] (voir
/// `characters/presentation/providers/character_providers.dart
/// ::inventoryCatalog` pour le rationale de ce filtre appliqué ici plutôt
/// que dans `CharacterCreationRepository`).

final class ItemCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<ItemCatalog>,
          ItemCatalog,
          FutureOr<ItemCatalog>
        >
    with $FutureModifier<ItemCatalog>, $FutureProvider<ItemCatalog> {
  /// Catalogue complet des objets de l'étape 7/9 "Équipement de départ",
  /// exposé à `EquipmentStepScreen` — même rationale que [toolCatalog]
  /// (`autoDispose`, pas de retry automatique).
  ///
  /// [edition] : édition de règles choisie à l'étape "Édition" du brouillon
  /// (`CharacterCreationDraft.edition`) — filtre les armes/armures/boucliers
  /// du catalogue par [ItemEditionFilter] (voir
  /// `characters/presentation/providers/character_providers.dart
  /// ::inventoryCatalog` pour le rationale de ce filtre appliqué ici plutôt
  /// que dans `CharacterCreationRepository`).
  ItemCatalogProvider._({
    required ItemCatalogFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'itemCatalogProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$itemCatalogHash();

  @override
  String toString() {
    return r'itemCatalogProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ItemCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ItemCatalog> create(Ref ref) {
    final argument = this.argument as String;
    return itemCatalog(ref, edition: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ItemCatalogProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$itemCatalogHash() => r'9306b5ef7654de92144ede24256759f766ba6eb5';

/// Catalogue complet des objets de l'étape 7/9 "Équipement de départ",
/// exposé à `EquipmentStepScreen` — même rationale que [toolCatalog]
/// (`autoDispose`, pas de retry automatique).
///
/// [edition] : édition de règles choisie à l'étape "Édition" du brouillon
/// (`CharacterCreationDraft.edition`) — filtre les armes/armures/boucliers
/// du catalogue par [ItemEditionFilter] (voir
/// `characters/presentation/providers/character_providers.dart
/// ::inventoryCatalog` pour le rationale de ce filtre appliqué ici plutôt
/// que dans `CharacterCreationRepository`).

final class ItemCatalogFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ItemCatalog>, String> {
  ItemCatalogFamily._()
    : super(
        retry: _noRetry,
        name: r'itemCatalogProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Catalogue complet des objets de l'étape 7/9 "Équipement de départ",
  /// exposé à `EquipmentStepScreen` — même rationale que [toolCatalog]
  /// (`autoDispose`, pas de retry automatique).
  ///
  /// [edition] : édition de règles choisie à l'étape "Édition" du brouillon
  /// (`CharacterCreationDraft.edition`) — filtre les armes/armures/boucliers
  /// du catalogue par [ItemEditionFilter] (voir
  /// `characters/presentation/providers/character_providers.dart
  /// ::inventoryCatalog` pour le rationale de ce filtre appliqué ici plutôt
  /// que dans `CharacterCreationRepository`).

  ItemCatalogProvider call({required String edition}) =>
      ItemCatalogProvider._(argument: edition, from: this);

  @override
  String toString() => r'itemCatalogProvider';
}

@ProviderFor(equipmentStepData)
final equipmentStepDataProvider = EquipmentStepDataProvider._();

final class EquipmentStepDataProvider
    extends
        $FunctionalProvider<
          AsyncValue<EquipmentStepData>,
          EquipmentStepData,
          FutureOr<EquipmentStepData>
        >
    with
        $FutureModifier<EquipmentStepData>,
        $FutureProvider<EquipmentStepData> {
  EquipmentStepDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'equipmentStepDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$equipmentStepDataHash();

  @$internal
  @override
  $FutureProviderElement<EquipmentStepData> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<EquipmentStepData> create(Ref ref) {
    return equipmentStepData(ref);
  }
}

String _$equipmentStepDataHash() => r'5ddafbc13327741c2569583e43dd058a81ea2a61';

@ProviderFor(multiclassChoiceLoopData)
final multiclassChoiceLoopDataProvider = MulticlassChoiceLoopDataProvider._();

final class MulticlassChoiceLoopDataProvider
    extends
        $FunctionalProvider<
          AsyncValue<MulticlassChoiceLoopData>,
          MulticlassChoiceLoopData,
          FutureOr<MulticlassChoiceLoopData>
        >
    with
        $FutureModifier<MulticlassChoiceLoopData>,
        $FutureProvider<MulticlassChoiceLoopData> {
  MulticlassChoiceLoopDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'multiclassChoiceLoopDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$multiclassChoiceLoopDataHash();

  @$internal
  @override
  $FutureProviderElement<MulticlassChoiceLoopData> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MulticlassChoiceLoopData> create(Ref ref) {
    return multiclassChoiceLoopData(ref);
  }
}

String _$multiclassChoiceLoopDataHash() =>
    r'fa6678f3dba5b1524ce29e0aeba435e0f92cd076';

@ProviderFor(multiclassSpellsStepData)
final multiclassSpellsStepDataProvider = MulticlassSpellsStepDataProvider._();

final class MulticlassSpellsStepDataProvider
    extends
        $FunctionalProvider<
          AsyncValue<MulticlassSpellsStepData>,
          MulticlassSpellsStepData,
          FutureOr<MulticlassSpellsStepData>
        >
    with
        $FutureModifier<MulticlassSpellsStepData>,
        $FutureProvider<MulticlassSpellsStepData> {
  MulticlassSpellsStepDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'multiclassSpellsStepDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$multiclassSpellsStepDataHash();

  @$internal
  @override
  $FutureProviderElement<MulticlassSpellsStepData> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<MulticlassSpellsStepData> create(Ref ref) {
    return multiclassSpellsStepData(ref);
  }
}

String _$multiclassSpellsStepDataHash() =>
    r'6cd89f84f264d3d5e3a5d118cd93aca19be17890';

/// Options d'une mécanique du Groupe A (Manœuvres/Tirs arcaniques/Runes/
/// Disciplines élémentaires/Métamagie/Infusions, ticket Project #7 PR 5/6),
/// exposées à `ClassFeatureChoiceLoopScreen` — même rationale que
/// [spellCatalog] (`family`, `autoDispose`, pas de retry automatique).

@ProviderFor(classFeatureOptionCatalog)
final classFeatureOptionCatalogProvider = ClassFeatureOptionCatalogFamily._();

/// Options d'une mécanique du Groupe A (Manœuvres/Tirs arcaniques/Runes/
/// Disciplines élémentaires/Métamagie/Infusions, ticket Project #7 PR 5/6),
/// exposées à `ClassFeatureChoiceLoopScreen` — même rationale que
/// [spellCatalog] (`family`, `autoDispose`, pas de retry automatique).

final class ClassFeatureOptionCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<ClassFeatureOption>>,
          List<ClassFeatureOption>,
          FutureOr<List<ClassFeatureOption>>
        >
    with
        $FutureModifier<List<ClassFeatureOption>>,
        $FutureProvider<List<ClassFeatureOption>> {
  /// Options d'une mécanique du Groupe A (Manœuvres/Tirs arcaniques/Runes/
  /// Disciplines élémentaires/Métamagie/Infusions, ticket Project #7 PR 5/6),
  /// exposées à `ClassFeatureChoiceLoopScreen` — même rationale que
  /// [spellCatalog] (`family`, `autoDispose`, pas de retry automatique).
  ClassFeatureOptionCatalogProvider._({
    required ClassFeatureOptionCatalogFamily super.from,
    required ({
      String optionType,
      int? classId,
      int? subclassId,
      int targetLevel,
    })
    super.argument,
  }) : super(
         retry: _noRetry,
         name: r'classFeatureOptionCatalogProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$classFeatureOptionCatalogHash();

  @override
  String toString() {
    return r'classFeatureOptionCatalogProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<ClassFeatureOption>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<ClassFeatureOption>> create(Ref ref) {
    final argument =
        this.argument
            as ({
              String optionType,
              int? classId,
              int? subclassId,
              int targetLevel,
            });
    return classFeatureOptionCatalog(
      ref,
      optionType: argument.optionType,
      classId: argument.classId,
      subclassId: argument.subclassId,
      targetLevel: argument.targetLevel,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ClassFeatureOptionCatalogProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$classFeatureOptionCatalogHash() =>
    r'1a27e4cd2dad48fdabc8e97368dd14013269d1f5';

/// Options d'une mécanique du Groupe A (Manœuvres/Tirs arcaniques/Runes/
/// Disciplines élémentaires/Métamagie/Infusions, ticket Project #7 PR 5/6),
/// exposées à `ClassFeatureChoiceLoopScreen` — même rationale que
/// [spellCatalog] (`family`, `autoDispose`, pas de retry automatique).

final class ClassFeatureOptionCatalogFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<ClassFeatureOption>>,
          ({String optionType, int? classId, int? subclassId, int targetLevel})
        > {
  ClassFeatureOptionCatalogFamily._()
    : super(
        retry: _noRetry,
        name: r'classFeatureOptionCatalogProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Options d'une mécanique du Groupe A (Manœuvres/Tirs arcaniques/Runes/
  /// Disciplines élémentaires/Métamagie/Infusions, ticket Project #7 PR 5/6),
  /// exposées à `ClassFeatureChoiceLoopScreen` — même rationale que
  /// [spellCatalog] (`family`, `autoDispose`, pas de retry automatique).

  ClassFeatureOptionCatalogProvider call({
    required String optionType,
    int? classId,
    int? subclassId,
    required int targetLevel,
  }) => ClassFeatureOptionCatalogProvider._(
    argument: (
      optionType: optionType,
      classId: classId,
      subclassId: subclassId,
      targetLevel: targetLevel,
    ),
    from: this,
  );

  @override
  String toString() => r'classFeatureOptionCatalogProvider';
}

/// Catalogue complet des invocations occultistes (ticket Project #7 PR
/// 5/6), exposé à `InvocationsStepScreen` — même rationale que [skillCatalog]
/// (`autoDispose`, pas de retry automatique).

@ProviderFor(invocationCatalog)
final invocationCatalogProvider = InvocationCatalogProvider._();

/// Catalogue complet des invocations occultistes (ticket Project #7 PR
/// 5/6), exposé à `InvocationsStepScreen` — même rationale que [skillCatalog]
/// (`autoDispose`, pas de retry automatique).

final class InvocationCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LevelUpInvocationOption>>,
          List<LevelUpInvocationOption>,
          FutureOr<List<LevelUpInvocationOption>>
        >
    with
        $FutureModifier<List<LevelUpInvocationOption>>,
        $FutureProvider<List<LevelUpInvocationOption>> {
  /// Catalogue complet des invocations occultistes (ticket Project #7 PR
  /// 5/6), exposé à `InvocationsStepScreen` — même rationale que [skillCatalog]
  /// (`autoDispose`, pas de retry automatique).
  InvocationCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'invocationCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$invocationCatalogHash();

  @$internal
  @override
  $FutureProviderElement<List<LevelUpInvocationOption>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LevelUpInvocationOption>> create(Ref ref) {
    return invocationCatalog(ref);
  }
}

String _$invocationCatalogHash() => r'cacad9e2d09b0c4fc7d88a82f10247545c4c685c';

@ProviderFor(invocationsStepData)
final invocationsStepDataProvider = InvocationsStepDataProvider._();

final class InvocationsStepDataProvider
    extends
        $FunctionalProvider<
          AsyncValue<InvocationsStepData>,
          InvocationsStepData,
          FutureOr<InvocationsStepData>
        >
    with
        $FutureModifier<InvocationsStepData>,
        $FutureProvider<InvocationsStepData> {
  InvocationsStepDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'invocationsStepDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$invocationsStepDataHash();

  @$internal
  @override
  $FutureProviderElement<InvocationsStepData> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<InvocationsStepData> create(Ref ref) {
    return invocationsStepData(ref);
  }
}

String _$invocationsStepDataHash() =>
    r'd8415b7983b544082a70c4677ae18e7dab048a32';

/// Données déjà résolues nécessaires à `ExpertiseStepScreen` (Groupe C,
/// ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 3) :
/// le [ExpertiseCreationPlan] (quota combiné/pool de candidats, `quota == 0`
/// si aucun déclenchement concerné — l'écran n'est alors jamais poussé, voir
/// `presentation/skills_and_tools_step_screen.dart`/`class_choice_step_screen.dart`
/// ::`_submit`).

@ProviderFor(expertiseLevelNStepData)
final expertiseLevelNStepDataProvider = ExpertiseLevelNStepDataProvider._();

/// Données déjà résolues nécessaires à `ExpertiseStepScreen` (Groupe C,
/// ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 3) :
/// le [ExpertiseCreationPlan] (quota combiné/pool de candidats, `quota == 0`
/// si aucun déclenchement concerné — l'écran n'est alors jamais poussé, voir
/// `presentation/skills_and_tools_step_screen.dart`/`class_choice_step_screen.dart`
/// ::`_submit`).

final class ExpertiseLevelNStepDataProvider
    extends
        $FunctionalProvider<
          AsyncValue<ExpertiseCreationPlan>,
          ExpertiseCreationPlan,
          FutureOr<ExpertiseCreationPlan>
        >
    with
        $FutureModifier<ExpertiseCreationPlan>,
        $FutureProvider<ExpertiseCreationPlan> {
  /// Données déjà résolues nécessaires à `ExpertiseStepScreen` (Groupe C,
  /// ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 3) :
  /// le [ExpertiseCreationPlan] (quota combiné/pool de candidats, `quota == 0`
  /// si aucun déclenchement concerné — l'écran n'est alors jamais poussé, voir
  /// `presentation/skills_and_tools_step_screen.dart`/`class_choice_step_screen.dart`
  /// ::`_submit`).
  ExpertiseLevelNStepDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'expertiseLevelNStepDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expertiseLevelNStepDataHash();

  @$internal
  @override
  $FutureProviderElement<ExpertiseCreationPlan> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ExpertiseCreationPlan> create(Ref ref) {
    return expertiseLevelNStepData(ref);
  }
}

String _$expertiseLevelNStepDataHash() =>
    r'8cafec745a3de8fcdecf5b4570f3cd04e21d607c';

/// Catalogue des dons de l'écran "Dons & augmentations" (ticket Project #7
/// PR 3/6), exposé à `AsiStepScreen` — même rationale que [skillCatalog]
/// (`autoDispose`, pas de retry automatique).

@ProviderFor(featCatalog)
final featCatalogProvider = FeatCatalogProvider._();

/// Catalogue des dons de l'écran "Dons & augmentations" (ticket Project #7
/// PR 3/6), exposé à `AsiStepScreen` — même rationale que [skillCatalog]
/// (`autoDispose`, pas de retry automatique).

final class FeatCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<LevelUpFeatOption>>,
          List<LevelUpFeatOption>,
          FutureOr<List<LevelUpFeatOption>>
        >
    with
        $FutureModifier<List<LevelUpFeatOption>>,
        $FutureProvider<List<LevelUpFeatOption>> {
  /// Catalogue des dons de l'écran "Dons & augmentations" (ticket Project #7
  /// PR 3/6), exposé à `AsiStepScreen` — même rationale que [skillCatalog]
  /// (`autoDispose`, pas de retry automatique).
  FeatCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'featCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$featCatalogHash();

  @$internal
  @override
  $FutureProviderElement<List<LevelUpFeatOption>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<LevelUpFeatOption>> create(Ref ref) {
    return featCatalog(ref);
  }
}

String _$featCatalogHash() => r'2ee8043ae689039b928ff5205956da65660a473e';

@ProviderFor(asiStepData)
final asiStepDataProvider = AsiStepDataProvider._();

final class AsiStepDataProvider
    extends
        $FunctionalProvider<
          AsyncValue<AsiStepData>,
          AsiStepData,
          FutureOr<AsiStepData>
        >
    with $FutureModifier<AsiStepData>, $FutureProvider<AsiStepData> {
  AsiStepDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'asiStepDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$asiStepDataHash();

  @$internal
  @override
  $FutureProviderElement<AsiStepData> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AsiStepData> create(Ref ref) {
    return asiStepData(ref);
  }
}

String _$asiStepDataHash() => r'ef3f2a3705f02147ab2d7cbfb2dd17201e6891e9';

/// Sorts mineurs candidats au Livre des ombres (pacte du grimoire,
/// Occultiste) — boucle généralisée "Sorts" (ticket Project #7 PR 2/6).
/// Réutilise `WarlockPactSpellRepository.fetchAllCantrips` tel quel, même
/// source que la montée de niveau (`presentation/providers
/// /level_up_provider.dart`). Simplification assumée par rapport à la
/// montée de niveau : aucune exclusion des cantrips déjà choisis par
/// ailleurs dans CETTE création (`knownSpellIds` toujours vide) — à la
/// création, rien n'est encore "déjà appris" avant cet écran, contrairement
/// à la montée de niveau d'un personnage existant.

@ProviderFor(pactCantripCandidates)
final pactCantripCandidatesProvider = PactCantripCandidatesProvider._();

/// Sorts mineurs candidats au Livre des ombres (pacte du grimoire,
/// Occultiste) — boucle généralisée "Sorts" (ticket Project #7 PR 2/6).
/// Réutilise `WarlockPactSpellRepository.fetchAllCantrips` tel quel, même
/// source que la montée de niveau (`presentation/providers
/// /level_up_provider.dart`). Simplification assumée par rapport à la
/// montée de niveau : aucune exclusion des cantrips déjà choisis par
/// ailleurs dans CETTE création (`knownSpellIds` toujours vide) — à la
/// création, rien n'est encore "déjà appris" avant cet écran, contrairement
/// à la montée de niveau d'un personnage existant.

final class PactCantripCandidatesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<SpellOption>>,
          List<SpellOption>,
          FutureOr<List<SpellOption>>
        >
    with
        $FutureModifier<List<SpellOption>>,
        $FutureProvider<List<SpellOption>> {
  /// Sorts mineurs candidats au Livre des ombres (pacte du grimoire,
  /// Occultiste) — boucle généralisée "Sorts" (ticket Project #7 PR 2/6).
  /// Réutilise `WarlockPactSpellRepository.fetchAllCantrips` tel quel, même
  /// source que la montée de niveau (`presentation/providers
  /// /level_up_provider.dart`). Simplification assumée par rapport à la
  /// montée de niveau : aucune exclusion des cantrips déjà choisis par
  /// ailleurs dans CETTE création (`knownSpellIds` toujours vide) — à la
  /// création, rien n'est encore "déjà appris" avant cet écran, contrairement
  /// à la montée de niveau d'un personnage existant.
  PactCantripCandidatesProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'pactCantripCandidatesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pactCantripCandidatesHash();

  @$internal
  @override
  $FutureProviderElement<List<SpellOption>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<SpellOption>> create(Ref ref) {
    return pactCantripCandidates(ref);
  }
}

String _$pactCantripCandidatesHash() =>
    r'c1f1b49accd104710335593195297fe699f6712f';

/// Catalogue des 18 compétences de l'étape 9/9 "Récapitulatif", exposé à
/// `SummaryStepScreen` — même rationale que [toolCatalog] (`autoDispose`,
/// pas de retry automatique).

@ProviderFor(skillCatalog)
final skillCatalogProvider = SkillCatalogProvider._();

/// Catalogue des 18 compétences de l'étape 9/9 "Récapitulatif", exposé à
/// `SummaryStepScreen` — même rationale que [toolCatalog] (`autoDispose`,
/// pas de retry automatique).

final class SkillCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<SkillCatalog>,
          SkillCatalog,
          FutureOr<SkillCatalog>
        >
    with $FutureModifier<SkillCatalog>, $FutureProvider<SkillCatalog> {
  /// Catalogue des 18 compétences de l'étape 9/9 "Récapitulatif", exposé à
  /// `SummaryStepScreen` — même rationale que [toolCatalog] (`autoDispose`,
  /// pas de retry automatique).
  SkillCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'skillCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$skillCatalogHash();

  @$internal
  @override
  $FutureProviderElement<SkillCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SkillCatalog> create(Ref ref) {
    return skillCatalog(ref);
  }
}

String _$skillCatalogHash() => r'a714ff5e0126d605d6ff0084293eab63cfe29f87';

/// Catalogue des alignements, exposé au choix d'alignement de l'étape 8/9
/// — même rationale que [skillCatalog].

@ProviderFor(alignmentCatalog)
final alignmentCatalogProvider = AlignmentCatalogProvider._();

/// Catalogue des alignements, exposé au choix d'alignement de l'étape 8/9
/// — même rationale que [skillCatalog].

final class AlignmentCatalogProvider
    extends
        $FunctionalProvider<
          AsyncValue<AlignmentCatalog>,
          AlignmentCatalog,
          FutureOr<AlignmentCatalog>
        >
    with $FutureModifier<AlignmentCatalog>, $FutureProvider<AlignmentCatalog> {
  /// Catalogue des alignements, exposé au choix d'alignement de l'étape 8/9
  /// — même rationale que [skillCatalog].
  AlignmentCatalogProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'alignmentCatalogProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$alignmentCatalogHash();

  @$internal
  @override
  $FutureProviderElement<AlignmentCatalog> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<AlignmentCatalog> create(Ref ref) {
    return alignmentCatalog(ref);
  }
}

String _$alignmentCatalogHash() => r'152a617f83c5efbf86d5b7ce623445026697ef2a';

@ProviderFor(summaryStepData)
final summaryStepDataProvider = SummaryStepDataProvider._();

final class SummaryStepDataProvider
    extends
        $FunctionalProvider<
          AsyncValue<SummaryStepData>,
          SummaryStepData,
          FutureOr<SummaryStepData>
        >
    with $FutureModifier<SummaryStepData>, $FutureProvider<SummaryStepData> {
  SummaryStepDataProvider._()
    : super(
        from: null,
        argument: null,
        retry: _noRetry,
        name: r'summaryStepDataProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$summaryStepDataHash();

  @$internal
  @override
  $FutureProviderElement<SummaryStepData> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SummaryStepData> create(Ref ref) {
    return summaryStepData(ref);
  }
}

String _$summaryStepDataHash() => r'3390eb76f835a381b6c617fabf1a3a6684142d94';
