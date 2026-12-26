import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/cache/reference_data_cache.dart';
import '../../../core/crash_reporting/crash_reporter.dart';
import '../../../core/rules/spell_status.dart';
import '../../../core/utils/french_text_normalizer.dart';
import '../../characters/data/level_up_feat_row_mapper.dart';
import '../../characters/data/inventory_catalog_cache.dart';
import '../../characters/data/level_up_invocation_row_mapper.dart';
import '../../characters/data/racial_innate_spell_repository.dart';
import '../../characters/data/warlock_pact_spell_repository.dart';
import '../../characters/domain/level_up_feat_option.dart';
import '../../characters/domain/level_up_invocation_option.dart';
import '../../characters/domain/racial_spellcasting_ability.dart';
import '../../characters/domain/spell_slot_progression.dart';
import '../../characters/domain/warlock_pact.dart';
import '../domain/ability_score_rules.dart';
import '../domain/alignment_catalog.dart';
import '../domain/alignment_option.dart';
import '../domain/asi_card_selection.dart';
import '../domain/background_catalog.dart';
import '../domain/background_option.dart';
import '../domain/character_creation_draft.dart';
import '../domain/character_creation_equipment_resolver.dart';
import '../domain/character_creation_failure.dart';
import '../domain/class_catalog.dart';
import '../domain/class_choice_rules.dart';
import '../domain/class_feature_mechanic.dart';
import '../domain/class_feature_option.dart';
import '../domain/class_option.dart';
import '../domain/direct_creation_ability_score_planner.dart';
import '../domain/direct_creation_asi_step_planner.dart';
import '../domain/direct_creation_class_build.dart';
import '../domain/direct_creation_hit_points_calculator.dart';
import '../domain/direct_creation_level_hp_planner.dart';
import '../domain/direct_creation_multiclass_validator.dart';
import '../domain/equipment_choice_tab.dart';
import '../domain/expertise_step_selection.dart';
import '../domain/final_ability_scores_resolver.dart';
import '../../characters/domain/hit_point_bonus_rules.dart';
import '../domain/class_starting_equipment.dart';
import '../domain/item_catalog.dart';
import '../domain/language_catalog.dart';
import '../domain/language_selection_resolver.dart';
import '../domain/race_catalog.dart';
import '../domain/race_option.dart';
import '../domain/skill_catalog.dart';
import '../domain/skill_proficiency_resolver.dart';
import '../domain/spell_catalog.dart';
import '../domain/spell_selection_resolver.dart';
import '../domain/subclass_catalog.dart';
import '../domain/tool_catalog.dart';
import '../domain/tool_proficiency_resolver.dart';
import 'background_row_mapper.dart';
import 'character_creation_error_mapper.dart';
import 'class_row_mapper.dart';
import 'feat_catalog_row_mapper.dart';
import 'item_row_mapper.dart';
import 'language_row_mapper.dart';
import 'race_row_mapper.dart';
import 'skill_row_mapper.dart';
import 'spell_row_mapper.dart';
import 'subclass_row_mapper.dart';
import 'tool_row_mapper.dart';

/// Langue d'affichage des noms de race/sous-race/classe, en dur pour
/// l'instant — même rationale que `_locale` de
/// `features/characters/data/character_repository.dart`.
const String _locale = 'fr';

const String _raceCatalogErrorMessage =
    'Impossible de charger les races disponibles. Réessayez.';

const String _classCatalogErrorMessage =
    'Impossible de charger les classes disponibles. Réessayez.';

const String _backgroundCatalogErrorMessage =
    'Impossible de charger les historiques disponibles. Réessayez.';

const String _toolCatalogErrorMessage =
    'Impossible de charger les outils disponibles. Réessayez.';

const String _languageCatalogErrorMessage =
    'Impossible de charger les langues disponibles. Réessayez.';

const String _spellCatalogErrorMessage =
    'Impossible de charger les sorts disponibles. Réessayez.';

const String _itemCatalogErrorMessage =
    'Impossible de charger le catalogue d\'équipement. Réessayez.';

const String _skillCatalogErrorMessage =
    'Impossible de charger les compétences disponibles. Réessayez.';

const String _alignmentCatalogErrorMessage =
    'Impossible de charger les alignements disponibles. Réessayez.';

const String _subclassCatalogErrorMessage =
    'Impossible de charger les sous-classes disponibles. Réessayez.';

const String _featCatalogErrorMessage =
    'Impossible de charger les dons disponibles. Réessayez.';

const String _createCharacterErrorMessage =
    'Impossible de créer le personnage. Réessayez.';

/// Clés de cache (`ReferenceDataCache`) des 8 catalogues non paramétrés —
/// `fetchSpellCatalog` construit la sienne dynamiquement (`'spell_catalog_v2:$classId'`,
/// voir sa documentation), les 8 autres sont globales (une seule entrée pour
/// tous les utilisateurs/personnages, ce sont des données de référence).
const String _raceCatalogCacheKey = 'race_catalog';
const String _classCatalogCacheKey = 'class_catalog';
const String _backgroundCatalogCacheKey = 'background_catalog';
const String _toolCatalogCacheKey = 'tool_catalog';
const String _languageCatalogCacheKey = 'language_catalog';
const String _itemCatalogCacheKey = 'item_catalog';
const String _skillCatalogCacheKey = 'skill_catalog';
const String _alignmentCatalogCacheKey = 'alignment_catalog';
const String _subclassCatalogCacheKey = 'subclass_catalog';
const String _featCatalogCacheKey = 'feat_catalog';

/// Passerelle vers les données de l'assistant de création de personnage.
///
/// Lecture seule pour toutes les méthodes `fetchXxxCatalog` : le brouillon de
/// création (choix de race/sous-race, puis des étapes suivantes) est tenu
/// entièrement côté client, en mémoire, par
/// `presentation/providers/character_creation_draft_provider.dart` — aucune
/// ligne `characters` n'est créée ni mise à jour en base avant l'étape 9
/// "Récapitulatif". Ce choix fait suite à un problème identifié en revue sur
/// la première architecture (une ligne `characters` incomplète, sans nom,
/// était créée dès l'étape 1, visible comme personnage fantôme dans
/// `CharacterListScreen`) : voir le rapport de la tâche qui a supprimé
/// l'ancienne méthode `saveRaceStep` pour le détail.
///
/// [createCharacter] est la seule exception : l'étape 9 "Récapitulatif" est
/// la seule étape de tout l'assistant qui écrit réellement en base, une fois
/// pour toutes les tables enfants — voir sa documentation pour le détail de
/// la séquence d'écriture et du compromis assumé en cas d'échec partiel.
///
/// Abstraction (plutôt qu'une classe concrète directement injectée) pour
/// permettre aux tests de fournir un double sans jamais toucher à
/// `Supabase.instance.client` — même principe que `CharacterRepository`.
abstract class CharacterCreationRepository {
  /// Récupère l'intégralité des races et sous-races disponibles, avec leurs
  /// noms déjà résolus (`translations`, locale FR).
  Future<RaceCatalog> fetchRaceCatalog();

  /// Récupère l'intégralité des classes disponibles, avec leur nom et leur
  /// description déjà résolus (`translations`, locale FR) — étape 2/9 de
  /// l'assistant.
  Future<ClassCatalog> fetchClassCatalog();

  /// Récupère l'intégralité des historiques disponibles, avec leur nom et
  /// leur aptitude (nom + description) déjà résolus (`translations`, locale
  /// FR) — étape 3/9 de l'assistant.
  Future<BackgroundCatalog> fetchBackgroundCatalog();

  /// Récupère l'intégralité des outils/instruments disponibles, avec leur
  /// nom déjà résolu (`translations`, locale FR) — étape 5/9 de l'assistant
  /// ("Compétences et outils"), utilisé pour proposer les candidats d'un
  /// choix interactif d'outils de classe (`ClassOption.toolChoice`).
  Future<ToolCatalog> fetchToolCatalog();

  /// Récupère l'intégralité des langues disponibles, avec leur nom déjà
  /// résolu (`translations`, locale FR) — étape 5/9 de l'assistant
  /// ("Compétences et outils"), utilisé pour proposer les candidats du choix
  /// de langues d'historique (`BackgroundOption.languageChoiceCount`).
  Future<LanguageCatalog> fetchLanguageCatalog();

  /// Récupère les sorts (mineurs ET niveau 1 mélangés, voir
  /// `domain/spell_catalog.dart`) accessibles à la classe [classId]
  /// (`spell_classes`), avec leur nom déjà résolu (`translations`, locale
  /// FR) — étape 6/9 de l'assistant ("Sorts"). Retourne un catalogue vide
  /// sans requête sur `spells`/`translations` si la classe n'a aucune ligne
  /// `spell_classes` (classe non lanceuse — ne devrait normalement jamais
  /// être appelé pour une telle classe, voir
  /// `SpellcastingRules.isSpellcastingClass`, mais reste sûr si c'est le cas
  /// malgré tout).
  Future<SpellCatalog> fetchSpellCatalog({required int classId});

  /// Récupère l'intégralité des objets disponibles, avec leur nom déjà
  /// résolu (`translations`, locale FR) — étape 7/9 de l'assistant
  /// ("Équipement de départ"), utilisé à la fois pour résoudre les chaînes
  /// de `backgrounds.equipment` (onglet "Historique",
  /// `domain/background_equipment_resolver.dart`) et pour peupler le
  /// catalogue d'achat libre (onglet "Acheter").
  Future<ItemCatalog> fetchItemCatalog();

  /// Récupère l'intégralité des 18 compétences disponibles, avec leur nom
  /// déjà résolu (`translations`, locale FR) — étape 9/9 de l'assistant
  /// ("Récapitulatif"), utilisé pour résoudre `CharacterCreationDraft
  /// .classSkillChoices`/`BackgroundOption.skillProficiencies` (des noms)
  /// vers de vrais `skill_id` avant écriture dans
  /// `character_skill_proficiencies` (voir [createCharacter]).
  Future<SkillCatalog> fetchSkillCatalog();

  /// Récupère l'intégralité des 9 alignements disponibles (`alignments`,
  /// colonne `name` directe, pas de résolution `translations` — voir la
  /// documentation de classe d'[AlignmentOption]) — utilisé par l'écran de
  /// vérification de l'import XML aidedd.org (`features/xml_import/`),
  /// jamais par l'assistant de création lui-même (`characters.alignment_id`
  /// y reste toujours `null`, voir [createCharacter]).
  Future<AlignmentCatalog> fetchAlignmentCatalog();

  /// Récupère l'intégralité des sous-classes disponibles (`subclasses`),
  /// toutes classes et tous niveaux d'obtention confondus, avec leur nom
  /// déjà résolu (`translations`, locale FR) — voir la documentation de
  /// classe de [SubclassCatalog]/[SubclassOption] pour le rationale complet.
  /// Utilisé par l'écran de vérification de l'import XML aidedd.org
  /// (`features/xml_import/`) pour résoudre `classPath`, jamais par
  /// l'assistant de création manuel lui-même (qui choisit sa propre
  /// sous-classe de niveau 1 via `SubclassChoiceRepository`, un catalogue
  /// distinct et volontairement filtré) — même rationale que
  /// [fetchAlignmentCatalog].
  Future<SubclassCatalog> fetchSubclassCatalog();

  /// Récupère l'intégralité des dons disponibles (`feats`), avec leur nom et
  /// leur description déjà résolus (`translations`, locale FR) — écran
  /// "Dons & augmentations" (ticket Project #7 PR 3/6,
  /// `docs/spec-creation-niveau-n.md` section 4), mode don. Réutilise le
  /// type [LevelUpFeatOption] et le mapper
  /// `characters/data/level_up_feat_row_mapper.dart::LevelUpFeatRowMapper`
  /// de la montée de niveau existante (même structure `feats`/
  /// `translations`) — AUCUNE exclusion "déjà possédé" ici (contrairement à
  /// `CharacterRepository.fetchAvailableFeats`, qui exclut
  /// `character_feats` d'un personnage déjà créé) : à la création, aucun
  /// personnage n'existe encore, donc aucun don ne peut déjà être "possédé".
  ///
  /// **Même dette que la montée de niveau, pas à corriger ici (D280,
  /// `docs/dette-technique.md`)** : AUCUN filtre d'édition n'est appliqué,
  /// y compris sur `feats.category = 'epic_boon'` — comportement
  /// volontairement identique à `fetchAvailableFeats` pour ne pas introduire
  /// une divergence entre les deux écrans qui proposent des dons.
  Future<List<LevelUpFeatOption>> fetchFeatCatalog();

  /// Récupère les options d'une des 6 mécaniques du Groupe A (Manœuvres/
  /// Tirs arcaniques/Runes/Disciplines élémentaires/Métamagie/Infusions,
  /// ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section
  /// 1), toutes celles dont `min_level <= targetLevel` (jamais de delta de
  /// montée de niveau, voir `domain/class_feature_mechanic.dart`) — AUCUNE
  /// exclusion "déjà connu" (aucun personnage en base encore, même
  /// rationale que [fetchFeatCatalog]).
  ///
  /// Exactement un de [classId]/[subclassId] doit être non `null` (aptitude
  /// de CLASSE pour Métamagie/Infusions, de SOUS-classe pour les 4 autres —
  /// voir `domain/class_feature_mechanic.dart::ClassFeatureMechanicDefinition
  /// .isClassAptitude`), jamais les deux ni aucun des deux.
  Future<List<ClassFeatureOption>> fetchClassFeatureOptionCatalog({
    required String optionType,
    int? classId,
    int? subclassId,
    required int targetLevel,
  });

  /// Récupère l'intégralité des invocations occultistes disponibles
  /// (`invocations`), avec leur nom/description/prérequis déjà résolus
  /// (`translations`, locale FR) — `InvocationsStepScreen` (Groupe B,
  /// ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section
  /// 2). AUCUNE exclusion "déjà connue" (même rationale que
  /// [fetchFeatCatalog]) : contrairement à
  /// `CharacterRepository.fetchAvailableInvocations` (montée de niveau d'un
  /// personnage déjà en base), rien n'est encore "déjà connu" à la
  /// création.
  Future<List<LevelUpInvocationOption>> fetchInvocationCatalog();

  /// Crée le personnage complet à partir du brouillon [draft] et des
  /// catalogues déjà résolus (déjà chargés par l'écran "Récapitulatif" pour
  /// construire son affichage, réutilisés ici plutôt que rechargés) — seul
  /// point d'écriture de tout l'assistant de création (voir la documentation
  /// de classe). Retourne l'identifiant du personnage créé.
  ///
  /// Séquence d'écriture : `characters` d'abord (récupère son `id` généré),
  /// puis toutes les tables enfants dans un ordre libre entre elles
  /// (`character_classes`, `character_level_hp`, `character_ability_scores`,
  /// `character_skill_proficiencies`, `character_tool_proficiencies`,
  /// `character_languages`, `character_spells`, `character_inventory`).
  ///
  /// **Compromis assumé (décision utilisateur) : pas de RPC Postgres
  /// atomique pour cette itération.** Ces inserts sont séquentiels côté
  /// client, pas enveloppés dans une vraie transaction — si l'un des inserts
  /// de table enfant échoue après que `characters` a déjà réussi,
  /// [createCharacter] supprime au mieux ("best effort") la ligne
  /// `characters` fraîchement créée avant de remonter l'erreur (le `on
  /// delete cascade` de toutes les FK enfants nettoie alors le reste), pour
  /// éviter de laisser un personnage fantôme partiellement créé visible dans
  /// `CharacterListScreen`. Si cette suppression de nettoyage échoue elle
  /// aussi (ex. perte réseau juste après l'insert initial), le personnage
  /// fantôme reste visible : cas limite non couvert par cette itération, une
  /// RPC atomique aurait évité ce risque mais a été écartée par décision du
  /// chef de projet pour rester au plus simple à ce stade.
  Future<String> createCharacter({
    required CharacterCreationDraft draft,
    required String characterName,
    required RaceCatalog raceCatalog,
    required ClassOption classOption,
    required BackgroundOption backgroundOption,
    required SkillCatalog skillCatalog,
    required ToolCatalog toolCatalog,
    required LanguageCatalog languageCatalog,
    required SpellCatalog spellCatalog,
    required ItemCatalog itemCatalog,

    /// Catalogue COMPLET des classes (toutes, pas seulement [classOption]) —
    /// ticket Project #7 PR 4/6, nécessaire pour résoudre le nom/dé de vie
    /// des classes ADDITIONNELLES d'un build multiclasse
    /// (`draft.additionalClasses`). Vide par défaut : sans effet pour un
    /// personnage mono-classe (`draft.additionalClasses` est alors
    /// toujours vide, voir `domain/character_creation_draft.dart`), ce
    /// paramètre n'est donc jamais consulté dans ce cas — tous les appels
    /// historiques (tests inclus) restent valides sans le renseigner.
    ClassCatalog classCatalog = const ClassCatalog(classes: []),
  });
}

/// Implémentation réelle, basée sur `Supabase.instance.client`.
///
/// ## Cache hors-ligne des catalogues (`fetchXxxCatalog`)
///
/// Stratégie à deux niveaux (le second ajouté par la tâche de performance
/// perçue qui a introduit [_catalogCacheTtl] ; le premier est la stratégie
/// d'origine, inchangée) :
///
/// 1. **"Cache d'abord si frais"** : si une entrée de cache existe pour la
///    clé de ce catalogue et a moins de [_catalogCacheTtl], elle est
///    retournée directement (voir [_mappedFromFreshCache]) — **aucun appel
///    réseau**. Sûr spécifiquement parce que ces catalogues sont des données
///    de référence D&D en lecture seule, jamais modifiées côté client (voir
///    la doc de classe de [CharacterCreationRepository]) : contrairement à
///    la fiche personnage (`CharacterRepository.fetchCharacterDetail`, qui
///    reste volontairement réseau-d'abord), aucun risque de servir une
///    valeur obsolète qu'un autre utilisateur/appareil aurait modifiée entre
///    temps.
/// 2. **"Réseau d'abord, cache en secours"** (décision chef de projet, voir
///    la tâche qui a introduit [_cache]) : si aucune entrée fraîche
///    n'existe (absente, ou plus vieille que [_catalogCacheTtl]), chaque
///    méthode `fetchXxxCatalog` tente d'abord la requête réseau comme avant ;
///    si elle réussit, les **lignes brutes** (`List<Map<String, dynamic>>`,
///    avant tout mapping) sont aussi écrites dans [_cache] (best-effort, voir
///    [_writeCacheBestEffort], avec un nouveau `cachedAt`), en plus d'être
///    mappées et retournées comme aujourd'hui. Si le réseau échoue
///    (`PostgrestException` ou n'importe quelle autre exception), une entrée
///    de cache existante — même périmée au sens de [_catalogCacheTtl] — est
///    relue et passée par le **même mapper** que le chemin réseau (voir
///    [_mappedFromCache]) — jamais de logique de parsing dupliquée entre les
///    deux chemins. Si aucune entrée de cache n'existe non plus, l'erreur
///    d'origine est relancée (comportement inchangé par rapport à avant
///    l'introduction du cache).
///
/// Pas de vérification de version au-delà de ce TTL : un upsert à chaque
/// succès réseau suffit à garder le cache raisonnablement à jour (volume de
/// données de référence trop faible pour justifier davantage — voir la
/// consigne de la tâche). Aucune file de synchro d'écritures ici : ces 9
/// catalogues sont en lecture seule côté client (voir la doc de classe de
/// [CharacterCreationRepository]).
class SupabaseCharacterCreationRepository
    implements CharacterCreationRepository {
  /// [racialInnateSpellRepository] optionnel (`null` par défaut) : construit
  /// sa propre lecture par défaut depuis [_client]/[_cache] plutôt que
  /// d'exiger explicitement cette dépendance comme le reste de ce dépôt —
  /// seule exception assumée, pour ne pas forcer une mise à jour mécanique
  /// des ~25 doubles de test qui instancient déjà cette classe pour un tout
  /// autre usage (catalogues de référence), aucun d'entre eux n'exerçant
  /// [createCharacter] (seul site qui lit cette dépendance).
  SupabaseCharacterCreationRepository(
    this._client,
    this._cache, [
    RacialInnateSpellRepository? racialInnateSpellRepository,
    WarlockPactSpellRepository? warlockPactSpellRepository,
  ]) : _racialInnateSpellRepository =
           racialInnateSpellRepository ??
           SupabaseRacialInnateSpellRepository(_client, _cache),
       _warlockPactSpellRepository =
           warlockPactSpellRepository ??
           SupabaseWarlockPactSpellRepository(_client, _cache);

  final SupabaseClient _client;
  final ReferenceDataCache _cache;

  /// Lecture des sorts innés raciaux accordés à la création — voir
  /// `RacialInnateSpellRepository` et la documentation de [createCharacter].
  final RacialInnateSpellRepository _racialInnateSpellRepository;

  /// Lecture des sorts du Livre des ombres/Appel de familier accordés par la
  /// faveur de pacte de l'Occultiste (ticket Project #7 PR 4/6,
  /// `draft.warlockPactKey`/`warlockPactCantrips`) — même paramètre optionnel
  /// que [_racialInnateSpellRepository], même rationale (ne pas forcer une
  /// mise à jour mécanique des doubles de test existants).
  final WarlockPactSpellRepository _warlockPactSpellRepository;

  /// Durée de fraîcheur d'une entrée de cache de catalogue avant de retenter
  /// le réseau en priorité (voir la doc de classe, point 1) — 48h, valeur
  /// demandée par la tâche de performance perçue qui a introduit ce TTL :
  /// ces données de référence D&D changent rarement, un cache d'un jour ou
  /// deux reste largement acceptable pour l'assistant de création.
  static const Duration _catalogCacheTtl = Duration(hours: 48);

  @override
  Future<RaceCatalog> fetchRaceCatalog() async {
    final freshCached = await _mappedFromFreshCache(
      _raceCatalogCacheKey,
      _mapRaceCatalogPayload,
    );
    if (freshCached != null) return freshCached;
    try {
      final raceRows = await _client
          .from('races')
          .select(
            'id, ability_bonuses, traits, traits_2024, is_incomplete, '
            'source, skill_choice, tool_choice, skill_proficiencies, '
            'natural_weapon_item_id',
          )
          .order('id', ascending: true);
      final subraceRows = await _client
          .from('subraces')
          .select('id, race_id, ability_bonuses, traits, traits_2024')
          .order('id', ascending: true);
      final raceNameRows = await _fetchTranslationRows(
        entityType: 'race',
        entityIds: RaceRowMapper.collectIds(raceRows),
      );
      final subraceNameRows = await _fetchTranslationRows(
        entityType: 'subrace',
        entityIds: RaceRowMapper.collectIds(subraceRows),
      );
      // Catalogue d'outils complet, nécessaire pour développer la forme
      // `categories`/le choix libre de `races.tool_choice` (voir
      // `RaceRowMapper.parseToolChoice`) en liste plate de noms — mêmes
      // colonnes que `fetchToolCatalog`, requêtées à nouveau ici (plutôt que
      // via un appel à cette méthode) pour que le payload de CE cache
      // (`race_catalog`) reste autonome : `_mapRaceCatalogPayload` doit
      // rester synchrone (signature imposée par [_mappedFromCache]/
      // [_mappedFromFreshCache]), donc ne peut pas déclencher lui-même une
      // requête réseau/un second accès cache.
      final toolRows = await _client
          .from('tools')
          .select('id, category')
          .order('id', ascending: true);
      final toolNameRows = await _fetchTranslationRows(
        entityType: 'tool',
        entityIds: ToolRowMapper.collectIds(toolRows),
      );

      final payload = <String, dynamic>{
        'races': raceRows,
        'subraces': subraceRows,
        'raceNames': raceNameRows,
        'subraceNames': subraceNameRows,
        'tools': toolRows,
        'toolNames': toolNameRows,
      };
      await _writeCacheBestEffort(_raceCatalogCacheKey, payload);
      return _mapRaceCatalogPayload(payload);
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(
        _raceCatalogCacheKey,
        _mapRaceCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _raceCatalogErrorMessage,
      );
    } catch (_) {
      final cached = await _mappedFromCache(
        _raceCatalogCacheKey,
        _mapRaceCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapUnknownCharacterCreationError();
    }
  }

  RaceCatalog _mapRaceCatalogPayload(Map<String, dynamic> payload) {
    final raceNames = RaceRowMapper.parseTranslatedNames(
      _rowsOf(payload['raceNames']),
    );
    final subraceNames = RaceRowMapper.parseTranslatedNames(
      _rowsOf(payload['subraceNames']),
    );
    // Réutilise le mapper de `fetchToolCatalog` tel quel (même paire de clés
    // 'tools'/'toolNames') plutôt que de dupliquer sa logique de résolution
    // des noms — voir `RaceRowMapper.parseToolChoice`, qui a besoin de ce
    // catalogue complet pour développer `races.tool_choice` par catégorie/
    // choix libre. Un ancien cache écrit avant l'introduction de ces clés
    // retombe sur un `ToolCatalog` vide (`_rowsOf(null) == []`), voir la doc
    // de [RaceRowMapper.toRaceOption] pour le gap assumé dans ce cas.
    final toolCatalogForRaces = _mapToolCatalogPayload({
      'tools': payload['tools'],
      'toolNames': payload['toolNames'],
    });
    return RaceCatalog(
      // Une race `is_incomplete: true` (contenu de référence encore en cours
      // de peuplement — pas de traits/bonus/sous-race saisis, voir la doc de
      // classe de `RaceOption.isIncomplete`) n'est jamais proposée à la
      // création de personnage, filtrée ici plutôt que dans `RaceRowMapper`
      // (qui doit continuer à exposer le flag tel quel, ex. pour un futur
      // écran d'administration) — même rationale que le filtrage de
      // `items.rarity` ailleurs dans ce dépôt. Pas de filtre équivalent sur
      // `subraces` : pas de colonne `is_incomplete` sur cette table.
      //
      // Tri à deux niveaux : races de base (Manuel des Joueurs) avant les
      // races d'extension (`RaceOption.isCoreSource`), puis alphabétique
      // (normalisé, insensible aux accents/casse, voir
      // `FrenchTextNormalizer`) au sein de chaque groupe — demandé par le
      // chef de projet (retour utilisateur du 03/10/2026) pour l'étape 1/9 ;
      // remplace l'ancien tri purement alphabétique (la maquette d'origine
      // ne distinguait pas encore les deux groupes). `race_step_screen.dart`
      // s'appuie sur cet ordre déjà groupé pour construire ses deux sections
      // sans retrier lui-même.
      races:
          _rowsOf(payload['races'])
              .map(
                (row) => RaceRowMapper.toRaceOption(
                  row,
                  names: raceNames,
                  toolCatalog: toolCatalogForRaces,
                ),
              )
              .where((race) => !race.isIncomplete)
              .toList()
            ..sort((a, b) {
              final byGroup = (a.isCoreSource ? 0 : 1).compareTo(
                b.isCoreSource ? 0 : 1,
              );
              return byGroup != 0
                  ? byGroup
                  : FrenchTextNormalizer.compare(a.name, b.name);
            }),
      // Triées par race (`raceId`) puis par nom au sein d'une même race :
      // `RaceCatalog.subracesOf` filtre cette liste par race, le tri entre
      // races elles-mêmes n'a donc aucun effet visible, seul compte le tri
      // par nom au sein de chaque groupe.
      subraces:
          _rowsOf(payload['subraces'])
              .map(
                (row) =>
                    RaceRowMapper.toSubraceOption(row, names: subraceNames),
              )
              .toList()
            ..sort((a, b) {
              final byRace = a.raceId.compareTo(b.raceId);
              return byRace != 0
                  ? byRace
                  : FrenchTextNormalizer.compare(a.name, b.name);
            }),
    );
  }

  @override
  Future<ClassCatalog> fetchClassCatalog() async {
    final freshCached = await _mappedFromFreshCache(
      _classCatalogCacheKey,
      _mapClassCatalogPayload,
    );
    if (freshCached != null) return freshCached;
    try {
      final classRows = await _client
          .from('classes')
          .select(
            'id, hit_die, skill_choices, tool_proficiencies, starting_equipment',
          )
          .order('id', ascending: true);

      final classIds = ClassRowMapper.collectIds(classRows);
      final nameRows = await _fetchTranslationRows(
        entityType: 'class',
        entityIds: classIds,
      );
      final descriptionRows = await _fetchTranslationRows(
        entityType: 'class',
        entityIds: classIds,
        fieldName: 'description',
      );

      final payload = <String, dynamic>{
        'classes': classRows,
        'classNames': nameRows,
        'classDescriptions': descriptionRows,
      };
      await _writeCacheBestEffort(_classCatalogCacheKey, payload);
      return _mapClassCatalogPayload(payload);
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(
        _classCatalogCacheKey,
        _mapClassCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _classCatalogErrorMessage,
      );
    } catch (_) {
      final cached = await _mappedFromCache(
        _classCatalogCacheKey,
        _mapClassCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapUnknownCharacterCreationError();
    }
  }

  ClassCatalog _mapClassCatalogPayload(Map<String, dynamic> payload) {
    final names = ClassRowMapper.parseTranslatedValues(
      _rowsOf(payload['classNames']),
    );
    final descriptions = ClassRowMapper.parseTranslatedValues(
      _rowsOf(payload['classDescriptions']),
    );
    return ClassCatalog(
      // Tri alphabétique, même rationale que `_mapRaceCatalogPayload`.
      classes:
          _rowsOf(payload['classes'])
              .map(
                (row) => ClassRowMapper.toClassOption(
                  row,
                  names: names,
                  descriptions: descriptions,
                ),
              )
              .toList()
            ..sort((a, b) => FrenchTextNormalizer.compare(a.name, b.name)),
    );
  }

  @override
  Future<BackgroundCatalog> fetchBackgroundCatalog() async {
    final freshCached = await _mappedFromFreshCache(
      _backgroundCatalogCacheKey,
      _mapBackgroundCatalogPayload,
    );
    if (freshCached != null) return freshCached;
    try {
      final backgroundRows = await _client
          .from('backgrounds')
          .select(
            'id, skill_proficiencies, tool_or_language_choices, equipment, '
            'is_incomplete',
          )
          .order('id', ascending: true);

      final backgroundIds = BackgroundRowMapper.collectIds(backgroundRows);
      final nameRows = await _fetchTranslationRows(
        entityType: 'background',
        entityIds: backgroundIds,
      );
      final featureNameRows = await _fetchTranslationRows(
        entityType: 'background',
        entityIds: backgroundIds,
        fieldName: 'feature_name',
      );
      final featureDescriptionRows = await _fetchTranslationRows(
        entityType: 'background',
        entityIds: backgroundIds,
        fieldName: 'feature_description',
      );

      final payload = <String, dynamic>{
        'backgrounds': backgroundRows,
        'backgroundNames': nameRows,
        'featureNames': featureNameRows,
        'featureDescriptions': featureDescriptionRows,
      };
      await _writeCacheBestEffort(_backgroundCatalogCacheKey, payload);
      return _mapBackgroundCatalogPayload(payload);
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(
        _backgroundCatalogCacheKey,
        _mapBackgroundCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _backgroundCatalogErrorMessage,
      );
    } catch (_) {
      final cached = await _mappedFromCache(
        _backgroundCatalogCacheKey,
        _mapBackgroundCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapUnknownCharacterCreationError();
    }
  }

  BackgroundCatalog _mapBackgroundCatalogPayload(Map<String, dynamic> payload) {
    final names = BackgroundRowMapper.parseTranslatedValues(
      _rowsOf(payload['backgroundNames']),
    );
    final featureNames = BackgroundRowMapper.parseTranslatedValues(
      _rowsOf(payload['featureNames']),
    );
    final featureDescriptions = BackgroundRowMapper.parseTranslatedValues(
      _rowsOf(payload['featureDescriptions']),
    );
    return BackgroundCatalog(
      // Même filtre que `_mapRaceCatalogPayload` : un historique
      // `is_incomplete: true` (contenu de référence encore en cours de
      // peuplement) n'est jamais proposé à la création de personnage. Même
      // tri alphabétique que les autres catalogues de cette classe.
      backgrounds:
          _rowsOf(payload['backgrounds'])
              .map(
                (row) => BackgroundRowMapper.toBackgroundOption(
                  row,
                  names: names,
                  featureNames: featureNames,
                  featureDescriptions: featureDescriptions,
                ),
              )
              .where((background) => !background.isIncomplete)
              .toList()
            ..sort((a, b) => FrenchTextNormalizer.compare(a.name, b.name)),
    );
  }

  @override
  Future<ToolCatalog> fetchToolCatalog() async {
    final freshCached = await _mappedFromFreshCache(
      _toolCatalogCacheKey,
      _mapToolCatalogPayload,
    );
    if (freshCached != null) return freshCached;
    try {
      final toolRows = await _client
          .from('tools')
          .select('id, category')
          .order('id', ascending: true);

      final nameRows = await _fetchTranslationRows(
        entityType: 'tool',
        entityIds: ToolRowMapper.collectIds(toolRows),
      );

      final payload = <String, dynamic>{
        'tools': toolRows,
        'toolNames': nameRows,
      };
      await _writeCacheBestEffort(_toolCatalogCacheKey, payload);
      return _mapToolCatalogPayload(payload);
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(
        _toolCatalogCacheKey,
        _mapToolCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _toolCatalogErrorMessage,
      );
    } catch (_) {
      final cached = await _mappedFromCache(
        _toolCatalogCacheKey,
        _mapToolCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapUnknownCharacterCreationError();
    }
  }

  ToolCatalog _mapToolCatalogPayload(Map<String, dynamic> payload) {
    final names = ToolRowMapper.parseTranslatedValues(
      _rowsOf(payload['toolNames']),
    );
    return ToolCatalog(
      // Tri alphabétique, même rationale que `_mapRaceCatalogPayload`.
      tools:
          _rowsOf(payload['tools'])
              .map((row) => ToolRowMapper.toToolOption(row, names: names))
              .toList()
            ..sort((a, b) => FrenchTextNormalizer.compare(a.name, b.name)),
    );
  }

  @override
  Future<LanguageCatalog> fetchLanguageCatalog() async {
    final freshCached = await _mappedFromFreshCache(
      _languageCatalogCacheKey,
      _mapLanguageCatalogPayload,
    );
    if (freshCached != null) return freshCached;
    try {
      final languageRows = await _client
          .from('languages')
          .select('id, type')
          .order('id', ascending: true);

      final nameRows = await _fetchTranslationRows(
        entityType: 'language',
        entityIds: LanguageRowMapper.collectIds(languageRows),
      );

      final payload = <String, dynamic>{
        'languages': languageRows,
        'languageNames': nameRows,
      };
      await _writeCacheBestEffort(_languageCatalogCacheKey, payload);
      return _mapLanguageCatalogPayload(payload);
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(
        _languageCatalogCacheKey,
        _mapLanguageCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _languageCatalogErrorMessage,
      );
    } catch (_) {
      final cached = await _mappedFromCache(
        _languageCatalogCacheKey,
        _mapLanguageCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapUnknownCharacterCreationError();
    }
  }

  LanguageCatalog _mapLanguageCatalogPayload(Map<String, dynamic> payload) {
    final names = LanguageRowMapper.parseTranslatedValues(
      _rowsOf(payload['languageNames']),
    );
    return LanguageCatalog(
      // Tri alphabétique, même rationale que `_mapRaceCatalogPayload`.
      languages:
          _rowsOf(payload['languages'])
              .map(
                (row) => LanguageRowMapper.toLanguageOption(row, names: names),
              )
              .toList()
            ..sort((a, b) => FrenchTextNormalizer.compare(a.name, b.name)),
    );
  }

  @override
  Future<SpellCatalog> fetchSpellCatalog({required int classId}) async {
    // Paramétrée par classId (contrairement aux 7 autres catalogues,
    // globaux) : une entrée de cache distincte par classe, voir la doc de
    // classe de `SupabaseCharacterCreationRepository`.
    // Suffixe `v2` : les entrées en cache avant l'ajout des détails
    // (portée, description...) n'en portent pas — les ignorer plutôt que
    // d'afficher des panneaux d'information vides.
    final cacheKey = 'spell_catalog_v2:$classId';
    final freshCached = await _mappedFromFreshCache(
      cacheKey,
      _mapSpellCatalogPayload,
    );
    if (freshCached != null) return freshCached;
    try {
      final spellClassRows = await _client
          .from('spell_classes')
          .select('spell_id')
          .eq('class_id', classId);

      final spellIds = SpellRowMapper.collectSpellIds(spellClassRows);

      var spellRows = const <Map<String, dynamic>>[];
      var spellNameRows = const <Map<String, dynamic>>[];
      var spellDescriptionRows = const <Map<String, dynamic>>[];
      if (spellIds.isNotEmpty) {
        spellRows = await _client
            .from('spells')
            .select(
              'id, level, school, casting_time, range, reaction_trigger, '
              'components, duration, concentration, is_incomplete',
            )
            .inFilter('id', spellIds.toList())
            .order('id', ascending: true);
        final ids = SpellRowMapper.collectIds(spellRows);
        spellNameRows = await _fetchTranslationRows(
          entityType: 'spell',
          entityIds: ids,
        );
        spellDescriptionRows = await _fetchTranslationRows(
          entityType: 'spell',
          entityIds: ids,
          fieldName: 'description',
        );
      }

      final payload = <String, dynamic>{
        'spells': spellRows,
        'spellNames': spellNameRows,
        'spellDescriptions': spellDescriptionRows,
      };
      await _writeCacheBestEffort(cacheKey, payload);
      return _mapSpellCatalogPayload(payload);
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(cacheKey, _mapSpellCatalogPayload);
      if (cached != null) return cached;
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _spellCatalogErrorMessage,
      );
    } catch (_) {
      final cached = await _mappedFromCache(cacheKey, _mapSpellCatalogPayload);
      if (cached != null) return cached;
      throw mapUnknownCharacterCreationError();
    }
  }

  SpellCatalog _mapSpellCatalogPayload(Map<String, dynamic> payload) {
    final names = SpellRowMapper.parseTranslatedValues(
      _rowsOf(payload['spellNames']),
    );
    final descriptions = SpellRowMapper.parseTranslatedValues(
      _rowsOf(payload['spellDescriptions']),
    );
    // Même filtre que `_mapRaceCatalogPayload`/`_mapBackgroundCatalogPayload` :
    // un sort `is_incomplete: true` (contenu de référence encore en cours de
    // peuplement) n'est jamais proposé à la création de personnage —
    // appliqué avant le tri alphabétique ci-dessous.
    final spells =
        _rowsOf(payload['spells'])
            .map(
              (row) => SpellRowMapper.toSpellOption(
                row,
                names: names,
                descriptions: descriptions,
              ),
            )
            .where((spell) => !spell.isIncomplete)
            .toList()
          ..sort((a, b) => FrenchTextNormalizer.compare(a.name, b.name));
    return SpellCatalog(spells: spells);
  }

  @override
  Future<ItemCatalog> fetchItemCatalog() async {
    final freshCached = await _mappedFromFreshCache(
      _itemCatalogCacheKey,
      _mapItemCatalogPayload,
    );
    if (freshCached != null) return freshCached;
    try {
      final itemRows = await _client
          .from('items')
          .select(
            'id, category, cost, edition, '
            'weapon_properties(properties)',
          )
          .order('id', ascending: true);

      final nameRows = await _fetchTranslationRows(
        entityType: 'item',
        entityIds: ItemRowMapper.collectIds(itemRows),
      );

      final payload = <String, dynamic>{
        'items': itemRows,
        'itemNames': nameRows,
      };
      await _writeCacheBestEffort(_itemCatalogCacheKey, payload);
      return _mapItemCatalogPayload(payload);
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(
        _itemCatalogCacheKey,
        _mapItemCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _itemCatalogErrorMessage,
      );
    } catch (_) {
      final cached = await _mappedFromCache(
        _itemCatalogCacheKey,
        _mapItemCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapUnknownCharacterCreationError();
    }
  }

  ItemCatalog _mapItemCatalogPayload(Map<String, dynamic> payload) {
    final names = ItemRowMapper.parseTranslatedValues(
      _rowsOf(payload['itemNames']),
    );
    return ItemCatalog(
      // Une arme naturelle (`weapon_properties.properties` contient
      // « naturelle », voir `ItemRowMapper.isNaturalWeapon`) n'est jamais
      // proposée dans ce catalogue : elle n'est ajoutée à l'inventaire
      // qu'automatiquement, à la création, pour la race qui la possède
      // (voir [createCharacter]) — jamais choisissable manuellement par un
      // joueur d'une autre race, ni à l'étape 7/9 ni dans le catalogue
      // d'ajout d'objet post-création (voir `features/characters/data
      // /character_repository.dart::fetchInventoryCatalog`, filtré de la
      // même façon).
      items: _rowsOf(payload['items'])
          .where((row) => !ItemRowMapper.isNaturalWeapon(row))
          .map((row) => ItemRowMapper.toItemOption(row, names: names))
          .toList(),
    );
  }

  @override
  Future<SkillCatalog> fetchSkillCatalog() async {
    final freshCached = await _mappedFromFreshCache(
      _skillCatalogCacheKey,
      _mapSkillCatalogPayload,
    );
    if (freshCached != null) return freshCached;
    try {
      final skillRows = await _client
          .from('skills')
          .select('id, ability_id')
          .order('id', ascending: true);

      final nameRows = await _fetchTranslationRows(
        entityType: 'skill',
        entityIds: SkillRowMapper.collectIds(skillRows),
      );

      final payload = <String, dynamic>{
        'skills': skillRows,
        'skillNames': nameRows,
      };
      await _writeCacheBestEffort(_skillCatalogCacheKey, payload);
      return _mapSkillCatalogPayload(payload);
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(
        _skillCatalogCacheKey,
        _mapSkillCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _skillCatalogErrorMessage,
      );
    } catch (_) {
      final cached = await _mappedFromCache(
        _skillCatalogCacheKey,
        _mapSkillCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapUnknownCharacterCreationError();
    }
  }

  SkillCatalog _mapSkillCatalogPayload(Map<String, dynamic> payload) {
    final names = SkillRowMapper.parseTranslatedValues(
      _rowsOf(payload['skillNames']),
    );
    return SkillCatalog(
      skills: _rowsOf(payload['skills'])
          .map((row) => SkillRowMapper.toSkillOption(row, names: names))
          .toList(),
    );
  }

  @override
  Future<AlignmentCatalog> fetchAlignmentCatalog() async {
    final freshCached = await _mappedFromFreshCache(
      _alignmentCatalogCacheKey,
      _mapAlignmentCatalogPayload,
    );
    if (freshCached != null) return freshCached;
    try {
      // Pas de colonne `name` directe sur `alignments` (vérifié contre le
      // schéma réel — la doc `02-modele-donnees.md` la documente à tort
      // comme une exception : une régression avait supposé le contraire,
      // faisant échouer l'import XML avec 42703 `column alignments.name
      // does not exist`). Résolue via `translations`, même pattern que
      // `skills`/`races`/`classes`/`backgrounds` ci-dessus.
      final alignmentRows = await _client
          .from('alignments')
          .select('id')
          .order('id', ascending: true);
      final alignmentIds = <String>{
        for (final row in alignmentRows)
          if (row['id'] != null) row['id'].toString(),
      };
      final alignmentNameRows = await _fetchTranslationRows(
        entityType: 'alignment',
        entityIds: alignmentIds,
      );

      final payload = <String, dynamic>{
        'alignments': alignmentRows,
        'alignmentNames': alignmentNameRows,
      };
      await _writeCacheBestEffort(_alignmentCatalogCacheKey, payload);
      return _mapAlignmentCatalogPayload(payload);
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(
        _alignmentCatalogCacheKey,
        _mapAlignmentCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _alignmentCatalogErrorMessage,
      );
    } catch (_) {
      final cached = await _mappedFromCache(
        _alignmentCatalogCacheKey,
        _mapAlignmentCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapUnknownCharacterCreationError();
    }
  }

  AlignmentCatalog _mapAlignmentCatalogPayload(Map<String, dynamic> payload) {
    final names = <String, String>{
      for (final row in _rowsOf(payload['alignmentNames']))
        if (row['entity_id'] is String && row['value'] is String)
          row['entity_id'] as String: row['value'] as String,
    };
    return AlignmentCatalog(
      alignments: _rowsOf(payload['alignments']).map((row) {
        final id = (row['id'] as num).toInt();
        return AlignmentOption(id: id, name: names[id.toString()] ?? '');
      }).toList(),
    );
  }

  @override
  Future<SubclassCatalog> fetchSubclassCatalog() async {
    final freshCached = await _mappedFromFreshCache(
      _subclassCatalogCacheKey,
      _mapSubclassCatalogPayload,
    );
    if (freshCached != null) return freshCached;
    try {
      final subclassRows = await _client
          .from('subclasses')
          .select('id, class_id')
          .order('id', ascending: true);

      final nameRows = await _fetchTranslationRows(
        entityType: 'subclass',
        entityIds: SubclassRowMapper.collectIds(subclassRows),
      );

      final payload = <String, dynamic>{
        'subclasses': subclassRows,
        'subclassNames': nameRows,
      };
      await _writeCacheBestEffort(_subclassCatalogCacheKey, payload);
      return _mapSubclassCatalogPayload(payload);
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(
        _subclassCatalogCacheKey,
        _mapSubclassCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _subclassCatalogErrorMessage,
      );
    } catch (_) {
      final cached = await _mappedFromCache(
        _subclassCatalogCacheKey,
        _mapSubclassCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapUnknownCharacterCreationError();
    }
  }

  SubclassCatalog _mapSubclassCatalogPayload(Map<String, dynamic> payload) {
    final names = SubclassRowMapper.parseTranslatedNames(
      _rowsOf(payload['subclassNames']),
    );
    return SubclassCatalog(
      subclasses: _rowsOf(payload['subclasses'])
          .map((row) => SubclassRowMapper.toSubclassOption(row, names: names))
          .toList(),
    );
  }

  @override
  Future<List<LevelUpFeatOption>> fetchFeatCatalog() async {
    final freshCached = await _mappedFromFreshCache(
      _featCatalogCacheKey,
      _mapFeatCatalogPayload,
    );
    if (freshCached != null) return freshCached;
    try {
      final featRows = await _selectFeatRows();
      final featIds = LevelUpFeatRowMapper.collectFeatIds(featRows);
      final nameRows = await _fetchTranslationRows(
        entityType: 'feat',
        entityIds: featIds,
      );
      final descriptionRows = await _fetchTranslationRows(
        entityType: 'feat',
        entityIds: featIds,
        fieldName: 'description',
      );

      final payload = <String, dynamic>{
        'feats': featRows,
        'featNames': nameRows,
        'featDescriptions': descriptionRows,
      };
      await _writeCacheBestEffort(_featCatalogCacheKey, payload);
      return _mapFeatCatalogPayload(payload);
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(
        _featCatalogCacheKey,
        _mapFeatCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _featCatalogErrorMessage,
      );
    } catch (_) {
      final cached = await _mappedFromCache(
        _featCatalogCacheKey,
        _mapFeatCatalogPayload,
      );
      if (cached != null) return cached;
      throw mapUnknownCharacterCreationError();
    }
  }

  List<LevelUpFeatOption> _mapFeatCatalogPayload(Map<String, dynamic> payload) {
    final names = FeatCatalogRowMapper.parseTranslatedValues(
      _rowsOf(payload['featNames']),
    );
    final descriptions = FeatCatalogRowMapper.parseTranslatedValues(
      _rowsOf(payload['featDescriptions']),
    );
    return LevelUpFeatRowMapper.toFeatOptions(
      _rowsOf(payload['feats']),
      names: names,
      descriptions: descriptions,
    );
  }

  /// Lit `feats` avec les colonnes d'étiquette `category`/`source` (P13),
  /// avec la même tolérance de schéma que
  /// `characters/data/character_repository.dart
  /// ::SupabaseCharacterRepository._selectFeatsWithTags` (dupliquée ici
  /// plutôt qu'appelée, cette méthode étant privée à l'autre repository) :
  /// sur une base antérieure à la migration
  /// `20261112120000_feats_category_source_edition` (colonne inexistante,
  /// SQLSTATE 42703 ou PGRST204), relit sans ces colonnes — aucune pastille
  /// n'est alors affichée. La production possède les colonnes.
  Future<List<Map<String, dynamic>>> _selectFeatRows() async {
    try {
      return await _client
          .from('feats')
          .select('id, prerequisites, ability_increase, category, source');
    } on PostgrestException catch (error) {
      if (error.code != '42703' && error.code != 'PGRST204') rethrow;
      return _client
          .from('feats')
          .select('id, prerequisites, ability_increase');
    }
  }

  @override
  Future<List<ClassFeatureOption>> fetchClassFeatureOptionCatalog({
    required String optionType,
    int? classId,
    int? subclassId,
    required int targetLevel,
  }) async {
    assert(
      (classId == null) != (subclassId == null),
      'fetchClassFeatureOptionCatalog attend exactement un de classId/'
      'subclassId, jamais les deux ni aucun des deux.',
    );
    try {
      final rows = classId != null
          ? await _client
                .from('class_options')
                .select('id, prerequisites')
                .eq('option_type', optionType)
                .eq('class_id', classId)
                .lte('min_level', targetLevel)
          : await _client
                .from('class_options')
                .select('id, prerequisites')
                .eq('option_type', optionType)
                .eq('subclass_id', subclassId!)
                .lte('min_level', targetLevel);

      final ids = <String>{
        for (final row in rows)
          if (row['id'] != null) row['id'].toString(),
      };
      final names = FeatCatalogRowMapper.parseTranslatedValues(
        await _fetchTranslationRows(entityType: 'class_option', entityIds: ids),
      );
      final descriptions = FeatCatalogRowMapper.parseTranslatedValues(
        await _fetchTranslationRows(
          entityType: 'class_option',
          entityIds: ids,
          fieldName: 'description',
        ),
      );

      final options = [
        for (final row in rows)
          if (row['id'] != null)
            ClassFeatureOption(
              id: row['id'] as Object,
              name:
                  names[row['id'].toString()] ??
                  'Option #${row['id']} ($optionType)',
              description: descriptions[row['id'].toString()] ?? '',
              extraText: _classOptionExtraTextFor(row),
            ),
      ]..sort((a, b) => FrenchTextNormalizer.compare(a.name, b.name));
      return options;
    } on PostgrestException catch (error) {
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _classFeatureOptionCatalogErrorMessage,
      );
    } catch (_) {
      throw mapUnknownCharacterCreationError();
    }
  }

  /// `class_options.prerequisites->>'cost'` (Métamagie) ou `->>'text'`
  /// (Infusions), `null` pour les 4 autres mécaniques — voir la doc de
  /// classe de [ClassFeatureOption.extraText].
  static String? _classOptionExtraTextFor(Map<String, dynamic> row) {
    final prerequisites = row['prerequisites'];
    if (prerequisites is Map) {
      final cost = prerequisites['cost'];
      if (cost is String && cost.isNotEmpty) return cost;
      final text = prerequisites['text'];
      if (text is String && text.isNotEmpty) return text;
    }
    return null;
  }

  static const String _classFeatureOptionCatalogErrorMessage =
      'Impossible de charger ces options de classe. Réessayez.';

  @override
  Future<List<LevelUpInvocationOption>> fetchInvocationCatalog() async {
    try {
      final allRows = await _client
          .from('invocations')
          .select('id, prerequisites');

      final ids = LevelUpInvocationRowMapper.collectInvocationIds(allRows);
      final names = FeatCatalogRowMapper.parseTranslatedValues(
        await _fetchTranslationRows(entityType: 'invocation', entityIds: ids),
      );
      final descriptions = FeatCatalogRowMapper.parseTranslatedValues(
        await _fetchTranslationRows(
          entityType: 'invocation',
          entityIds: ids,
          fieldName: 'description',
        ),
      );
      final cantripNames = FeatCatalogRowMapper.parseTranslatedValues(
        await _fetchTranslationRows(
          entityType: 'spell',
          entityIds: LevelUpInvocationRowMapper.collectCantripSpellIds(allRows),
        ),
      );

      return LevelUpInvocationRowMapper.toInvocationOptions(
        allRows,
        names: names,
        descriptions: descriptions,
        cantripNames: cantripNames,
      );
    } on PostgrestException catch (error) {
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _invocationCatalogErrorMessage,
      );
    } catch (_) {
      throw mapUnknownCharacterCreationError();
    }
  }

  static const String _invocationCatalogErrorMessage =
      'Impossible de charger les invocations disponibles. Réessayez.';

  @override
  Future<String> createCharacter({
    required CharacterCreationDraft draft,
    required String characterName,
    required RaceCatalog raceCatalog,
    required ClassOption classOption,
    required BackgroundOption backgroundOption,
    required SkillCatalog skillCatalog,
    required ToolCatalog toolCatalog,
    required LanguageCatalog languageCatalog,
    required SpellCatalog spellCatalog,
    required ItemCatalog itemCatalog,
    ClassCatalog classCatalog = const ClassCatalog(classes: []),
  }) async {
    final ownerId = _client.auth.currentUser?.id;
    if (ownerId == null) {
      throw const CharacterCreationFailure(
        'Session expirée. Reconnectez-vous pour créer un personnage.',
        code: CharacterCreationErrorCode.sessionExpiredCreate,
      );
    }

    final baseAbilityScores = Map<String, int>.from(
      FinalAbilityScoresResolver.resolve(
        baseScores: draft.abilityScores ?? const {},
        raceCatalog: raceCatalog,
        raceId: draft.raceId,
        subraceId: draft.subraceId,
        edition: draft.edition,
        racialBonusChoices: draft.racialBonusChoices,
      ),
    );

    // Ticket Project #7 PR 4/6 : niveau/classe de départ + classes
    // additionnelles -> niveau DANS chaque classe, pour résoudre les cartes
    // "Dons & augmentations" (`DirectCreationAsiStepPlanner`, même ordre que
    // `presentation/asi_step_screen.dart`) et les classes du build
    // (`DirectCreationClassBuild`, plus loin). Vide pour un personnage
    // mono-classe niveau 1 : [asiCardItems] est alors toujours vide
    // (aucun seuil ASI atteint au niveau 1), donc sans effet sur le chemin
    // historique.
    final levelByClassId = <int, int>{
      classOption.id: draft.primaryClassLevel,
      for (final entry in draft.additionalClasses) entry.classId: entry.level,
    };
    final classNameById = <int, String>{
      classOption.id: classOption.name,
      for (final entry in draft.additionalClasses)
        entry.classId: _classNameFromCatalog(classCatalog, entry.classId) ?? '',
    };
    // Ticket Project #7 PR 5/6 : sous-classe choisie par `classes.id`, pour
    // résoudre la mécanique du Groupe A déclenchée par chaque classe du
    // build (voir [_resolveSubclassName]/[ClassFeatureMechanics.matchFor]
    // plus bas). `null` pour une classe sans sous-classe choisie (ou qui
    // n'en a simplement pas, ex. Guerrier niveau < seuil).
    final subclassIdByClassId = <int, int?>{
      classOption.id: draft.subclassId,
      for (final entry in draft.additionalClasses)
        entry.classId: entry.subclassId,
    };
    final asiCardItems = DirectCreationAsiStepPlanner.plan(
      draft: draft,
      classCatalog: classCatalog,
    );
    final orderedAsiSelections = [
      for (final item in asiCardItems)
        draft.asiCardSelections[item.cardKey] ?? const AsiCardSelection(),
    ];
    final chosenFeatIds = <String>{
      for (final selection in orderedAsiSelections)
        if (selection.method == AsiCardMethod.feat && selection.featId != null)
          '${selection.featId}',
    };
    var featNamesById = const <String, String>{};
    if (chosenFeatIds.isNotEmpty) {
      final rows = await _fetchTranslationRows(
        entityType: 'feat',
        entityIds: chosenFeatIds,
      );
      featNamesById = {
        for (final row in rows)
          if (row['entity_id'] is String && row['value'] is String)
            row['entity_id'] as String: row['value'] as String,
      };
    }
    // Applique cumulativement chaque carte ASI/don à [baseAbilityScores] —
    // AVANT le calcul du modificateur de Constitution/des PV ci-dessous : une
    // construction DIRECTE n'a pas de logique rétroactive à part
    // (`docs/regles-creation-niveau-n.md` section 2.2), le score final sert
    // uniformément à tout le calcul. Logique PARTAGÉE avec l'aperçu affiché
    // par `SummaryStepScreen` (voir la doc de classe de
    // [DirectCreationAbilityScorePlanner]), pour ne jamais risquer une
    // divergence entre l'aperçu et le personnage réellement créé.
    final abilityScorePlan = DirectCreationAbilityScorePlanner.apply(
      baseAbilityScores: baseAbilityScores,
      asiCardItems: asiCardItems,
      asiCardSelections: draft.asiCardSelections,
      featNamesById: featNamesById,
    );
    final finalAbilityScores = abilityScorePlan.abilityScores;
    final hasToughFeat = abilityScorePlan.hasToughFeat;

    final constitutionModifier = AbilityScoreRules.abilityModifier(
      finalAbilityScores['con'] ?? 10,
    );
    String? subraceName;
    for (final subrace in raceCatalog.subraces) {
      if (subrace.id == draft.subraceId) subraceName = subrace.name;
    }
    // Race choisie (pour ses choix de compétence(s)/outil(s) de race — carte
    // "CHOIX DE RACE" de la fiche, voir plus bas) : `null` pour une race
    // personnalisée (`draft.raceId` nul) ou si l'id ne résout à aucune race
    // du catalogue (ne devrait pas arriver, [raceCatalog] vient du même
    // écran "Récapitulatif" qui a affiché ce choix) — dans les deux cas,
    // [raceOption] reste `null` et aucune ligne `character_race_choices`
    // n'est écrite plus bas, même traitement défensif que [subraceName].
    RaceOption? raceOption;
    for (final race in raceCatalog.races) {
      if (race.id == draft.raceId) raceOption = race;
    }
    // Sous-classe de niveau 1 (Ensorceleur) : seul son nom compte ici, pour
    // la Résilience draconique — généralisé (ticket Project #7 PR 4/6) à
    // CHAQUE classe du build (classe de départ ET additionnelles), la
    // condition RAW ne portant que sur la classe/sous-classe EN TRAIN de
    // gagner le niveau (`HitPointBonusRules.perLevelBonus`), jamais sur la
    // classe de départ par convention.
    final subclassName = await _resolveSubclassNameIfSorcerer(
      className: classOption.name,
      subclassId: draft.subclassId,
    );

    // `characters.lineage_id` : choix explicite de l'étape "Lignée"
    // (Drakéide/Tieffelin/Goliath, voir `domain/lineage_choice_catalog.dart`
    // et `presentation/lineage_step_screen.dart`) s'il existe ; sinon,
    // dérivation automatique depuis la sous-race choisie pour les races
    // dont la lignée s'en déduit entièrement (Gnome, Génasi — voir
    // `race_lineages.subrace_id`, backfillé côté dépôt web) : une ligne
    // `race_lineages` dont `race_id`/`subrace_id` correspondent exactement
    // donne son `id` comme lignée ; sinon `lineage_id` reste `null` (ex.
    // Gnome des profondeurs, qui n'a pas de ligne lignée). Aucune requête si
    // ni l'un ni l'autre cas ne s'applique (race personnalisée, ou race/
    // sous-race sans lignée du tout). Best-effort : un échec réseau de cette
    // seule dérivation ne doit jamais empêcher la création du personnage,
    // `lineage_id` reste simplement `null` comme s'il n'y avait pas de
    // lignée à déduire.
    //
    // Cette dérivation AUTOMATIQUE (depuis la sous-race) est réservée à
    // l'édition 2024 (chantier "différenciation 2014/2024 pour les races",
    // 24/10/2026) : en 2014, le Gnome/Génasi garde uniquement `subrace_id`,
    // les sorts raciaux innés revenant alors au système `subrace_id` déjà
    // existant (`RacialInnateSpellRepository`) — c'est le comportement
    // d'AVANT l'introduction du système "Lignée", qui représente
    // correctement le 2014 par coïncidence historique (ces lignes
    // existaient déjà). Le choix EXPLICITE (`draft.lineageId`, Drakéide/
    // Tieffelin/Goliath) n'est lui PAS conditionné ici : pour le Tieffelin
    // en 2014, c'est `presentation/race_step_screen.dart` qui écrit
    // directement le legs 2014 « Legs infernal » dans le brouillon (RAW 2014
    // n'a qu'un seul legs, sans choix — ticket Nexus #384), pas cette
    // méthode.
    var lineageId = draft.lineageId;
    if (draft.edition == '2024') {
      final raceIdForLineage = draft.raceId;
      final subraceIdForLineage = draft.subraceId;
      if (lineageId == null &&
          raceIdForLineage != null &&
          subraceIdForLineage != null) {
        try {
          final rows = await _client
              .from('race_lineages')
              .select('id')
              .eq('race_id', raceIdForLineage)
              .eq('subrace_id', subraceIdForLineage)
              .limit(1);
          final derivedId = rows.firstOrNull?['id'];
          if (derivedId is num) lineageId = derivedId.toInt();
        } catch (_) {
          // Best-effort : voir le commentaire ci-dessus.
        }
      }
    }

    // Ticket Project #7 PR 4/6 : classes du build (classe de départ EN
    // PREMIER, puis les classes additionnelles dans l'ordre de
    // `draft.additionalClasses`), pour les calculateurs généralisés
    // `DirectCreationHitPointsCalculator`/`DirectCreationLevelHpPlanner` —
    // identique, résultat par résultat, à l'ancien calcul mono-classe
    // niveau 1 quand `draft.additionalClasses` est vide (voir la doc de
    // classe de [DirectCreationHitPointsCalculator] : `extraLevels == 0`
    // pour la classe de départ dans ce cas, aucun terme supplémentaire).
    final additionalClassBuilds = <DirectCreationClassBuild>[];
    for (final entry in draft.additionalClasses) {
      final additionalSubclassName = await _resolveSubclassNameIfSorcerer(
        className: classNameById[entry.classId] ?? '',
        subclassId: entry.subclassId,
      );
      additionalClassBuilds.add((
        className: classNameById[entry.classId] ?? '',
        hitDie: _classHitDieFromCatalog(classCatalog, entry.classId) ?? 8,
        subclassName: additionalSubclassName,
        level: entry.level,
        isPrimary: false,
      ));
    }
    final classBuilds = <DirectCreationClassBuild>[
      (
        className: classOption.name,
        hitDie: classOption.hitDie,
        subclassName: subclassName,
        level: draft.primaryClassLevel,
        isPrimary: true,
      ),
      ...additionalClassBuilds,
    ];

    // Défense en profondeur (ticket Project #7, correction du garde-fou
    // central levé par la PR 4/6 sans jamais être revérifié ailleurs) : même
    // garde-fou RAW de multiclassage que l'étape Récapitulatif
    // (`presentation/summary_step_screen.dart`, `docs/regles-creation-niveau-n.md`
    // section 8.1), revérifié ici avec les scores FINAUX réellement calculés
    // pour CE personnage ([finalAbilityScores], bonus racial + dons/
    // augmentations inclus) — même discipline que le plafond ASI à 20
    // (`AsiCardSelectionRules.abilityScoreCap`, voir
    // `domain/direct_creation_ability_score_planner.dart`) : un bug/contourne
    // futur côté UI ne doit jamais pouvoir persister un personnage
    // RAW-invalide. AVANT tout appel réseau : un échec ici ne crée donc
    // aucune ligne `characters` à nettoyer.
    final failingMulticlassClasses =
        DirectCreationMulticlassValidator.classesFailingMulticlassPrerequisite(
          classes: classBuilds,
          finalAbilityScores: finalAbilityScores,
        );
    if (failingMulticlassClasses.isNotEmpty) {
      throw CharacterCreationFailure(
        DirectCreationMulticlassValidator.multiclassPrerequisiteFailureMessage(
          failingMulticlassClasses,
        ),
      );
    }

    // Même défense en profondeur que le garde-fou §8.1 ci-dessus, pour les
    // invariants RAW doc §9.1 (somme des niveaux de classe EXACTEMENT égale
    // à `draft.totalLevel`) et §9.5 (aucune classe individuelle hors 1-20) —
    // signalé par `regles-dnd` : garantis aujourd'hui seulement par les
    // clamps de `character_creation_draft_provider.dart`
    // (`setTotalLevel`/`setPrimaryClassLevel`/les méthodes équivalentes des
    // classes additionnelles), jamais revérifiés côté repository. Les deux
    // méthodes de [DirectCreationMulticlassValidator] existaient déjà (RAW
    // doc §9.1/§9.5) mais n'étaient appelées nulle part avant cette
    // correction. AVANT tout appel réseau, même discipline que le garde-fou
    // §8.1 : un échec ici ne crée donc aucune ligne `characters` à nettoyer.
    if (!DirectCreationMulticlassValidator.sumMatchesTotalLevel(
          totalLevel: draft.totalLevel,
          classes: classBuilds,
        ) ||
        !DirectCreationMulticlassValidator.allClassLevelsWithinBounds(
          classBuilds,
        )) {
      throw const CharacterCreationFailure(
        'Répartition de niveaux invalide entre les classes du personnage.',
      );
    }

    final maxHp = DirectCreationHitPointsCalculator.maxHp(
      classes: classBuilds,
      constitutionModifier: constitutionModifier,
      subraceName: subraceName,
      hasToughFeat: hasToughFeat,
    );

    final equipmentResolution = CharacterCreationEquipmentResolver.resolve(
      tab: draft.equipmentChoiceTab ?? EquipmentChoiceTab.background,
      backgroundOption: backgroundOption,
      purchasedEquipment: draft.purchasedEquipment,
      itemCatalog: itemCatalog,
      className: classOption.name,
      classEquipment: ClassEquipmentOption.select(
        classOption.startingEquipment,
        draft.classEquipmentOption,
      ),
      // Arme naturelle de race (Aarakocra/Centaure/Homme-lézard/Minotaure/
      // Tabaxi/Tortue, voir `RaceOption.naturalWeaponItemId`) : `null` pour
      // toute autre race (la grande majorité) — voir la doc de
      // `CharacterCreationEquipmentResolver.resolve`.
      naturalWeaponItemId: raceOption?.naturalWeaponItemId,
    );

    String? characterId;
    try {
      final characterRow = await _client
          .from('characters')
          .insert({
            'owner_id': ownerId,
            'name': characterName,
            // Choisie à l'étape 1 "Édition" (`EditionStepScreen`, TOUTE
            // PREMIÈRE étape de l'assistant), immuable ensuite — voir
            // `domain/character_creation_draft.dart::edition`. Jamais
            // `null` (`@Default('2014')` sur le brouillon, même défaut que
            // la colonne DB).
            'edition': draft.edition,
            'race_id': draft.raceId,
            'subrace_id': draft.subraceId,
            'lineage_id': lineageId,
            'race_custom_text': draft.raceCustomText,
            'background_id': draft.backgroundId,
            'alignment_id': draft.alignmentId,
            'xp': 0,
            'max_hp': maxHp,
            'current_hp': maxHp,
            'temporary_hp': 0,
            'sexe': draft.sexe,
            'age': draft.age,
            'height': draft.height,
            'weight': draft.weight,
            'eyes': draft.eyes,
            'skin': draft.skin,
            'hair': draft.hair,
            'portrait_url': null,
            // `characters.*_text` sont `not null default ''` en base (vérifié
            // par le test d'intégration `createCharacter` : un premier essai
            // avec `draft.appearanceText` tel quel, potentiellement `null`,
            // a échoué avec "null value in column appearance_text violates
            // not-null constraint" — la doc locale `02-modele-donnees.md` ne
            // le précisait pas explicitement, contrairement à d'autres
            // colonnes marquées "nullable"). Coalescé vers `''` comme
            // `characters.name`, plutôt que de changer le brouillon lui-même
            // (qui garde `null` = "jamais renseigné" tant que l'étape 8 n'a
            // pas été validée, une distinction utile jusqu'à ce point).
            'appearance_text': draft.appearanceText ?? '',
            'traits_text': draft.traitsText ?? '',
            'ideals_text': draft.idealsText ?? '',
            'bonds_text': draft.bondsText ?? '',
            'flaws_text': draft.flawsText ?? '',
            'backstory_text': draft.backstoryText ?? '',
            'allies_text': draft.alliesText ?? '',
            'features_text': draft.featuresText ?? '',
            'treasure_text': draft.treasureText ?? '',
            'currency_gp': equipmentResolution.currencyGp,
            'currency_pp': 0,
            'currency_ep': 0,
            'currency_sp': 0,
            'currency_cp': 0,
          })
          .select('id')
          .single();
      characterId = characterRow['id'] as String;

      // Ticket Project #7 PR 4/6 : une ligne `character_classes` PAR classe
      // du build, pas seulement la classe de départ — [classBuilds] calculé
      // plus haut, `allClassLevelPairs` dérivé juste en dessous pour les
      // calculs d'emplacements de sorts. Les maîtrises d'armure/armes
      // réduites de multiclassage (RAW doc section 9.4,
      // `domain/multiclass_proficiencies.dart`) n'ont besoin d'AUCUNE
      // écriture supplémentaire ici : elles sont déjà dérivées en LECTURE à
      // partir de `is_primary` (`characters/data/character_detail_row_mapper
      // .dart::mergeArmorProficiencyNames`/`mergeWeaponProficiencyNames`),
      // exactement comme pour le multiclassage via la montée de niveau
      // existante.
      await _client.from('character_classes').insert([
        {
          'character_id': characterId,
          'class_id': classOption.id,
          // Sous-classe choisie à l'étape 2/9 pour les classes qui la
          // choisissent au niveau 1 (Clerc, Occultiste, Ensorceleur) ; `null`
          // sinon. Même colonne que celle écrite par `applyLevelUp`.
          'subclass_id': draft.subclassId,
          'level': draft.primaryClassLevel,
          'is_primary': true,
        },
        for (final entry in draft.additionalClasses)
          {
            'character_id': characterId,
            'class_id': entry.classId,
            'subclass_id': entry.subclassId,
            'level': entry.level,
            'is_primary': false,
          },
      ]);

      // `character_spell_slots`/`character_pact_slots` (dettes D14/D71,
      // `docs/dette-technique.md`) : au niveau DU BUILD COMPLET (ticket
      // Project #7 PR 4/6, pas seulement le niveau 1 de la classe de départ)
      // — [SpellSlotProgression.nonZeroSlotTotals]/[initialPactSlotFor]
      // gèrent déjà nativement le calcul combiné multiclasse (section 5.1 de
      // la RAW doc), identique au calcul mono-classe niveau 1 quand
      // `draft.additionalClasses` est vide. Un simple `insert` (jamais un
      // `upsert`) suffit toujours : `characterId` vient d'être créé, aucune
      // ligne préexistante à préserver.
      final allClassLevelPairs = [
        for (final build in classBuilds)
          (className: build.className, level: build.level),
      ];
      final initialSpellSlots = SpellSlotProgression.nonZeroSlotTotals(
        allClassLevelPairs,
      );
      if (initialSpellSlots.isNotEmpty) {
        await _client.from('character_spell_slots').insert([
          for (final slot in initialSpellSlots)
            {
              'character_id': characterId,
              'slot_level': slot.slotLevel,
              'slots_total': slot.total,
              'slots_used': 0,
            },
        ]);
      }

      final initialPactSlot = SpellSlotProgression.initialPactSlotFor(
        allClassLevelPairs,
      );
      if (initialPactSlot != null) {
        await _client.from('character_pact_slots').insert({
          'character_id': characterId,
          'slot_level': initialPactSlot.slotLevel,
          'slots_total': initialPactSlot.total,
          'slots_used': 0,
        });
      }

      // `character_level_hp` : historique PUR (jamais relu pour un calcul,
      // voir `domain/direct_creation_level_hp_planner.dart`), une ligne PAR
      // NIVEAU du personnage (1 à N) — ticket Project #7 PR 4/6, généralise
      // l'ancienne unique ligne "niveau 1" à un build multiclasse complet.
      // 'moyenne' pour toutes les lignes (jamais 'lance') : même rationale
      // que l'ancienne ligne niveau 1 unique (calcul RAW déterministe, pas
      // un lancer de dé, pour une construction DIRECTE).
      await _client.from('character_level_hp').insert([
        for (final row in DirectCreationLevelHpPlanner.rows(classBuilds))
          {
            'character_id': characterId,
            'level': row.level,
            'hp_rolled': row.hpRolled,
            'method': 'moyenne',
          },
      ]);

      if (finalAbilityScores.isNotEmpty) {
        await _client.from('character_ability_scores').insert([
          for (final entry in finalAbilityScores.entries)
            {
              'character_id': characterId,
              'ability_id': entry.key,
              'score': entry.value,
            },
        ]);
      }

      // Compétences/outils de race (choix interactif `draft.raceSkillChoices`/
      // `draft.raceToolChoices`, étape 5/9, + octroi automatique
      // `raceOption.skillProficiencies`, Satyre uniquement) : les noms bruts
      // voyagent directement dans les résolveurs ci-dessous (dédoublonnage
      // par `skill_id`/`tool_id` avec les compétences/outils de classe/
      // historique déjà géré par ces résolveurs) — [raceSkillNames] est
      // recalculée séparément juste après pour résoudre les `skill_id`
      // PRÉCISÉMENT dus à la race, nécessaires pour `character_race_choices`
      // (voir plus bas), que `SkillProficiencyResolver.resolve` ne peut pas
      // distinguer une fois les trois sources fusionnées/dédupliquées.
      final raceSkillNames = <String>[
        ...draft.raceSkillChoices,
        ...(raceOption?.skillProficiencies ?? const <String>[]),
      ];
      // Calculé ici (plutôt que plus bas, voir l'ancien emplacement de
      // `skillIdByName` juste avant `character_race_choices`) pour pouvoir
      // déjà résoudre les `skill_id` de l'Expertise du Roublard
      // ([expertiseSkillIds] ci-dessous) avant l'insertion de
      // `character_skill_proficiencies` — correctif D99
      // (`docs/dette-technique.md`).
      final skillIdByName = {
        for (final skill in skillCatalog.skills) skill.name: skill.id,
      };
      final rawSkillRows = SkillProficiencyResolver.resolve(
        classSkillNames: draft.classSkillChoices,
        backgroundSkillNames: backgroundOption.skillProficiencies,
        raceSkillNames: raceSkillNames,
        catalog: skillCatalog,
      );
      // Rehausse la maîtrise des compétences choisies pour l'Expertise du
      // Roublard au niveau 1 ('competente' -> 'expertise', voir
      // `domain/expertise_step_selection.dart`) — correctif D99 — PLUS
      // celles du Groupe C (ticket Project #7 PR 5/6, Roublard niveau >= 6
      // et/ou Barde, `draft.expertiseLevelNSkillChoices`) : les deux
      // ensembles sont fusionnés avant la rehausse, jamais deux appels
      // séparés (une même compétence ne pourrait de toute façon jamais
      // apparaître dans les deux, voir `domain/expertise_creation_planner
      // .dart::ExpertiseCreationPlanner.plan`, exclusion cumulative). Vide
      // pour toute autre classe, ou tant que rien n'est choisi.
      final expertiseSkillIds = <int>{
        for (final name in draft.expertiseSkillChoices) ?skillIdByName[name],
        for (final name in draft.expertiseLevelNSkillChoices)
          ?skillIdByName[name],
      };
      final skillRows = ExpertiseStepSelection.upgradeToExpertise(
        skillRows: rawSkillRows,
        expertiseSkillIds: expertiseSkillIds,
      );
      if (skillRows.isNotEmpty) {
        await _client.from('character_skill_proficiencies').insert([
          for (final row in skillRows)
            {
              'character_id': characterId,
              'skill_id': row.skillId,
              'proficiency': row.proficiency,
            },
        ]);
      }

      final toolRows = ToolProficiencyResolver.resolve(
        classToolNames: draft.classToolChoices,
        classGrantedToolNames: classOption.grantedToolNames,
        backgroundGrantedToolTexts: backgroundOption.toolOrLanguageGrantedTools,
        raceToolNames: draft.raceToolChoices,
        catalog: toolCatalog,
      );
      if (toolRows.isNotEmpty) {
        await _client.from('character_tool_proficiencies').insert([
          for (final row in toolRows)
            {
              'character_id': characterId,
              'tool_id': row.toolId,
              'custom_text': row.customText,
            },
        ]);
      }

      // `character_race_choices` : réaffichage précis, sur la fiche
      // personnage (carte "CHOIX DE RACE"), de la/des compétence(s)/outil(s)
      // venant du trait racial à choix — indispensable pour les races à
      // choix LIBRE (Demi-elfe/Forgelier/Kenku, `choices: null`) où
      // `character_skill_proficiencies`/`character_tool_proficiencies` seules
      // ne permettent pas de déduire la source après coup (voir la consigne
      // d'origine de cette table). Résolution par nom exact contre les
      // mêmes catalogues que ci-dessus ; un nom sans correspondance (ne
      // devrait pas arriver, voir [SkillProficiencyResolver]/
      // [ToolProficiencyResolver]) est ignoré plutôt que de faire échouer
      // toute la création. `skillIdByName` déjà calculé plus haut (voir
      // [expertiseSkillIds]), réutilisé tel quel ici.
      final raceSkillIds = <int>{
        for (final name in raceSkillNames) ?skillIdByName[name],
      };
      final toolIdByName = {
        for (final tool in toolCatalog.tools) tool.name: tool.id,
      };
      final raceToolIds = <int>{
        for (final name in draft.raceToolChoices) ?toolIdByName[name],
      };
      if (raceSkillIds.isNotEmpty || raceToolIds.isNotEmpty) {
        await _client.from('character_race_choices').insert([
          for (final skillId in raceSkillIds)
            {
              'character_id': characterId,
              'kind': 'competence',
              'skill_id': skillId,
              'tool_id': null,
            },
          for (final toolId in raceToolIds)
            {
              'character_id': characterId,
              'kind': 'outil',
              'skill_id': null,
              'tool_id': toolId,
            },
        ]);
      }

      // Commun toujours ajouté, en plus des langues bonus de l'historique
      // (règle 5e, jamais un choix — voir
      // `LanguageSelectionResolver.commonLanguageName`) : un `Set` dédoublonne
      // au cas où le catalogue la proposerait aussi par erreur parmi les
      // choix bonus.
      final languageIds = {
        ...LanguageSelectionResolver.resolve(
          languageNames: draft.backgroundLanguageChoices,
          catalog: languageCatalog,
        ),
        ?LanguageSelectionResolver.resolveCommonLanguageId(languageCatalog),
      };
      if (languageIds.isNotEmpty) {
        await _client.from('character_languages').insert([
          for (final languageId in languageIds)
            {'character_id': characterId, 'language_id': languageId},
        ]);
      }

      // Plafonné à [PreparedSpellsLimit.limitFor] (D79, `docs/dette-
      // technique.md`) : [SpellSelectionResolver.resolve] marque tout le
      // quota de sélection comme `'préparé'` pour une classe à préparation
      // (Clerc, Druide, Magicien, Paladin, Artificier), sans jamais tenir
      // compte du vrai modificateur de caractéristique final
      // ([finalAbilityScores], déjà calculé plus haut avec les bonus
      // raciaux) — l'excédent est rétrogradé à `'connu'` par
      // [SpellSelectionResolver.capToPreparedLimit], voir sa documentation.
      // Classe niveau 1 (la seule en jeu à la création) : `classLevel: 1`.
      //
      // GARDE-FOU (bug signalé par `regles-dnd`, ticket Project #7 PR 4/6) :
      // ce bloc historique n'est alimenté par l'UI (`draft.classCantripChoices`/
      // `draft.classLevelOneSpellChoices`) QUE pour un personnage mono-classe
      // de niveau 1 — `SpellsStepScreen` bascule entièrement sur
      // `MulticlassSpellsStepView` dès que `draft.totalLevel > 1`, sans
      // jamais appeler `setSpells`. Sans ce `if`, un joueur qui (a) choisit
      // ses sorts à `totalLevel == 1`, (b) revient en arrière à l'étape
      // "Niveau" pour monter le total au-delà de 1 (sans que
      // `classCantripChoices`/`classLevelOneSpellChoices` soient jamais vidés
      // par `setTotalLevel`), puis (c) revisite l'étape Sorts (qui alimente
      // alors `draft.multiclassSpellSelections[classOption.id]` À LA PLACE),
      // verrait les DEUX chemins écrire pour la MÊME classe de départ : soit
      // une violation de contrainte unique (même sort choisi deux fois), soit
      // plus de sorts connus/préparés que la RAW n'autorise. La boucle
      // généralisée plus bas ([MulticlassSpellcastingLoopPlanner.plan] via
      // `draft.multiclassSpellSelections`) couvre déjà la classe de départ
      // dès que `totalLevel > 1` (`allClasses` y inclut toujours
      // `draft.classId` en première entrée, y compris pour un mono-classe
      // niveau > 1) : ce bloc historique ne doit donc jamais s'exécuter dans
      // ce cas.
      if (draft.totalLevel <= 1) {
        final spellRows = SpellSelectionResolver.capToPreparedLimit(
          rows: SpellSelectionResolver.resolve(
            cantripNames: draft.classCantripChoices,
            levelOneSpellNames: draft.classLevelOneSpellChoices,
            catalog: spellCatalog,
            className: classOption.name,
          ),
          catalog: spellCatalog,
          className: classOption.name,
          classLevel: 1,
          abilityScores: finalAbilityScores,
        );
        if (spellRows.isNotEmpty) {
          await _client.from('character_spells').insert([
            for (final row in spellRows)
              {
                'character_id': characterId,
                'spell_id': row.spellId,
                'status': row.status.value,
                'source_class_id': draft.classId,
              },
          ]);
        }
      }

      // Sorts innés raciaux (`racial_innate_spells`, lignes sans choix de
      // lignée — voir `RacialInnateSpellRepository`) accordés dès le niveau 1
      // (le niveau du personnage à la création), ex. Thaumaturgie pour un
      // Tieffelin. Aucune lecture si le personnage a une race personnalisée
      // (`draft.raceId` nul). Écrits avec `status: 'inné'` et
      // `source_class_id: null` (jamais `draft.classId`, qui n'a aucun
      // rapport avec une race).
      //
      // TOUJOURS écrits, même si [spellRows] ci-dessus choisit DÉJÀ le même
      // sort côté classe (ex. un Haut-Elfe Magicien qui choisit Lumières
      // dansantes, déjà innée via sa race) : décision de Matthias du
      // 10/10/2026, pour la cohérence complète avec D43 du registre de
      // dette technique (`docs/dette-technique.md`) — un sort à la fois
      // inné (trait racial) et connu/préparé (classe) accorde RAW les deux
      // routes de lancement indépendamment (un lancer gratuit par repos
      // long EN PLUS de l'emplacement/la préparation), jamais une seule des
      // deux. Avant cette décision, un filtre ici empêchait d'écrire la
      // ligne 'inné' dans ce cas précis : même résultat que le bug D43
      // (le joueur ne reçoit jamais son lancer gratuit racial), par un
      // chemin différent (la ligne n'était simplement jamais créée, plutôt
      // que masquée à la lecture). Sans risque de conflit avec la ligne
      // ordinaire déjà insérée ci-dessus : deux lignes de statuts
      // différents pour le même sort, chacune sous son propre index unique
      // partiel (D10) — jamais la MÊME ligne insérée deux fois.
      //
      // [racialSpellIds] dédoublonne seulement entre elles les lignes
      // `racialGrants` (jamais contre [spellRows]) : un même sort ne doit
      // pas être inséré deux fois comme 'inné' si plusieurs grants raciaux
      // (race + sous-race, ex.) le désignaient tous les deux — l'index
      // unique partiel sur les lignes 'inné' ne tolérerait pas un doublon
      // de ce type.
      //
      // Un échec de cette lecture ne doit jamais empêcher la création du
      // personnage : avalé silencieusement, le joueur n'obtient simplement
      // pas le sort, comme s'il était introuvable.
      final raceId = draft.raceId;
      if (raceId != null) {
        try {
          final racialGrants = await _racialInnateSpellRepository
              .fetchApplicableGrants(
                raceId: raceId,
                subraceId: draft.subraceId,
                lineageId: lineageId,
                maxCharacterLevel: 1,
              );
          final racialSpellIds = {
            for (final grant in racialGrants) grant.spellId,
          };
          if (racialSpellIds.isNotEmpty) {
            await _client.from('character_spells').insert([
              for (final spellId in racialSpellIds)
                {
                  'character_id': characterId,
                  'spell_id': spellId,
                  'status': SpellStatus.innate.value,
                  'source_class_id': null,
                },
            ]);
          }
        } catch (_) {
          // Best-effort : voir le commentaire ci-dessus.
        }
      }

      // Caractéristique d'incantation des sorts innés raciaux (ticket Nexus
      // #384) : choisie avec le legs en 2024, Charisme pour le Tieffelin
      // 2014 (`draft.racialSpellcastingAbility`). Mise à jour séparée et
      // best-effort plutôt qu'une colonne de l'`insert` ci-dessus : une base
      // DeepCore sans la migration `20261225090000` (colonne absente,
      // 42703/PGRST204) ne doit jamais faire échouer la création — la fiche
      // retombe alors sur `ability_used_for_dc` et propose le choix plus
      // tard. Filtrée par `owner_id` (RLS `auth.uid() = owner_id`).
      final racialAbility = RacialSpellcastingAbility.parseStored(
        draft.racialSpellcastingAbility,
      );
      if (racialAbility != null) {
        try {
          await _client
              .from('characters')
              .update({'racial_spellcasting_ability': racialAbility})
              .eq('id', characterId)
              .eq('owner_id', ownerId);
        } on PostgrestException catch (error, stackTrace) {
          // Colonne absente : attendu tant que la migration n'est pas
          // appliquée. Toute autre erreur est tracée, sans faire échouer la
          // création (le personnage existe déjà ; la fiche proposera le choix).
          if (!isMissingColumnErrorCode(error.code)) {
            reportNonFatal(
              error,
              stackTrace,
              reason: 'createCharacter: racial_spellcasting_ability',
            );
          }
        } catch (error, stackTrace) {
          reportNonFatal(
            error,
            stackTrace,
            reason: 'createCharacter: racial_spellcasting_ability',
          );
        }
      }

      if (equipmentResolution.inventory.isNotEmpty) {
        await _client.from('character_inventory').insert([
          for (final line in equipmentResolution.inventory)
            {
              'character_id': characterId,
              'item_id': line.itemId,
              'custom_name': line.customName,
              'quantity': line.quantity,
              'equipped': line.equipped,
              'notes': null,
            },
        ]);
      }

      // Choix nommés de niveau 1 faits DIRECTEMENT à la création — correctif
      // D99 (`docs/dette-technique.md`) : jusqu'ici, seul le multiclassage
      // tardif via l'écran de montée de niveau proposait ces choix
      // (`character_class_options`, jamais écrite par [createCharacter]
      // avant ce correctif, pour un personnage créé directement dans une
      // classe de départ qui en a un dès le niveau 1). Résolution de la
      // ligne `class_features` concernée via le même principe déjà établi
      // côté montée de niveau : `choice_type` + `class_id` pour un choix de
      // CLASSE (Style de combat/Ennemi juré/Expertise, voir
      // `domain/class_choice_rules.dart`), `choice_type` SEUL (sans
      // `class_id`, toujours NULL sur une ligne de sous-classe — voir D85/D86
      // du registre de dette technique) pour un choix de SOUS-CLASSE
      // (Ancêtre draconique). Une ligne `class_features` introuvable (cas
      // défensif, ne devrait jamais arriver pour les 4 mécaniques couvertes)
      // n'écrit simplement rien, plutôt que de faire échouer toute la
      // création.
      final classFeatureChoiceValue = draft.classFeatureChoiceValue;
      if (classFeatureChoiceValue != null) {
        final kind = ClassChoiceRules.kindFor(classOption.id);
        if (kind != null) {
          final featureRows = await _client
              .from('class_features')
              .select('id')
              .eq('class_id', classOption.id)
              .eq('level', 1)
              .eq('choice_type', ClassChoiceRules.choiceTypeFor(kind))
              .limit(1);
          if (featureRows.isNotEmpty) {
            final classFeatureId = (featureRows.first['id'] as num).toInt();
            await _client.from('character_class_options').insert({
              'character_id': characterId,
              'class_feature_id': classFeatureId,
              'level': 1,
              'chosen_value': classFeatureChoiceValue,
            });
          }
        }
      }

      // Expertise du Roublard : une ligne `character_class_options` par
      // "emplacement" utilisé (compétence(s) + éventuellement la
      // substitution outils de voleur, RAW 2014 UNIQUEMENT — voir la doc de
      // classe d'`ExpertiseStepSelection`), même convention que les autres
      // choix à quota multiple de ce chantier (ex. manœuvres/disciplines
      // élémentaires côté montée de niveau) — jamais une seule ligne avec
      // les noms joints. Le bonus chiffré réel (`proficiency = 'expertise'`)
      // a déjà été appliqué plus haut sur `character_skill_proficiencies`
      // (voir [expertiseSkillIds]) : cette table-ci ne sert qu'à l'affichage
      // "CHOIX DE CLASSE" de la fiche, même rôle que pour Style de
      // combat/Ennemi juré.
      //
      // `draft.edition == '2014'` revérifié ici en plus du gating déjà fait
      // par `ClassChoiceStepScreen` (qui ne propose la tuile correspondante
      // que pour cette édition) : discipline défensive, même principe que
      // les autres revérifications serveur de ce fichier — un brouillon ne
      // devrait jamais arriver ici avec `expertiseThievesToolsSubstitution:
      // true` ET `edition: '2024'`, mais cette méthode ne doit jamais faire
      // confiance aveuglément à l'UI pour une règle RAW.
      if (draft.expertiseSkillChoices.isNotEmpty ||
          (draft.expertiseThievesToolsSubstitution &&
              draft.edition == '2014')) {
        final expertiseFeatureRows = await _client
            .from('class_features')
            .select('id')
            .eq('class_id', classOption.id)
            .eq('level', 1)
            .eq('choice_type', 'expertise')
            .limit(1);
        if (expertiseFeatureRows.isNotEmpty) {
          final expertiseFeatureId = (expertiseFeatureRows.first['id'] as num)
              .toInt();
          // La maîtrise d'outils de voleur est TOUJOURS accordée
          // automatiquement au Roublard (`ClassOption.grantedToolNames`,
          // jamais un choix) : premier (et seul) nom de cette liste plutôt
          // qu'une chaîne `'outils de voleur'` codée en dur, voir
          // `domain/expertise_step_selection.dart`.
          final thievesToolsName =
              draft.expertiseThievesToolsSubstitution &&
                  draft.edition == '2014' &&
                  classOption.grantedToolNames.isNotEmpty
              ? classOption.grantedToolNames.first
              : null;
          final expertiseOptionRows = [
            for (final name in draft.expertiseSkillChoices)
              {
                'character_id': characterId,
                'class_feature_id': expertiseFeatureId,
                'level': 1,
                'chosen_value': name,
              },
            if (thievesToolsName != null)
              {
                'character_id': characterId,
                'class_feature_id': expertiseFeatureId,
                'level': 1,
                'chosen_value': thievesToolsName,
              },
          ];
          if (expertiseOptionRows.isNotEmpty) {
            await _client
                .from('character_class_options')
                .insert(expertiseOptionRows);
          }
        }
      }

      // Second choix de niveau 1 propre à la SOUS-CLASSE (ex. Ancêtre
      // draconique du Lignage draconique, Ensorceleur) — voir
      // `domain/subclass_feature_choice.dart`. Résolu via `subclass_id` +
      // `choice_type` non nul ET différent de `'sous_classe'` (ce dernier
      // étant déjà le choix de sous-classe lui-même, jamais écrit ici),
      // générique plutôt qu'une liste de sous-classes codée en dur.
      final subclassFeatureChoiceValue = draft.subclassFeatureChoiceValue;
      final subclassId = draft.subclassId;
      if (subclassFeatureChoiceValue != null && subclassId != null) {
        final subclassFeatureRows = await _client
            .from('class_features')
            .select('id')
            .eq('subclass_id', subclassId)
            .eq('level', 1)
            .not('choice_type', 'is', null)
            .neq('choice_type', 'sous_classe')
            .limit(1);
        if (subclassFeatureRows.isNotEmpty) {
          final subclassFeatureId = (subclassFeatureRows.first['id'] as num)
              .toInt();
          await _client.from('character_class_options').insert({
            'character_id': characterId,
            'class_feature_id': subclassFeatureId,
            'level': 1,
            'chosen_value': subclassFeatureChoiceValue,
          });
        }
      }

      // Ticket Project #7 PR 4/6 : mêmes deux choix de niveau 1 que
      // ci-dessus (choix nommé de CLASSE, second choix de SOUS-CLASSE), mais
      // pour CHAQUE classe ADDITIONNELLE du build (`ClassLevelEntry`) —
      // boucle généralisée "Sous-classe"/"Choix nommé" du PR 2/6
      // (`domain/multiclass_choice_loop_planner.dart`). Vide pour un
      // personnage mono-classe (`draft.additionalClasses` vide), sans effet
      // sur le chemin historique. **Hors périmètre, assumé** (voir la doc de
      // classe de `MulticlassChoiceLoopPlanner`) : l'Expertise du Roublard
      // n'est jamais proposée/écrite pour une classe additionnelle, même
      // limite déjà documentée côté planification que côté écriture.
      for (final entry in draft.additionalClasses) {
        await _writeClassNamedChoice(
          characterId: characterId,
          classId: entry.classId,
          chosenValue: entry.classFeatureChoiceValue,
        );
        await _writeSubclassFeatureChoice(
          characterId: characterId,
          subclassId: entry.subclassId,
          chosenValue: entry.subclassFeatureChoiceValue,
        );
      }

      // Groupe A (ticket Project #7 PR 5/6, Manœuvres/Tirs arcaniques/
      // Runes/Disciplines élémentaires/Métamagie/Infusions,
      // `draft.classFeatureOptionChoices`, clé `classes.id`) : vide pour un
      // build sans aucune des 6 mécaniques, sans effet sur le chemin
      // historique. La mécanique déclenchée par chaque classe est
      // re-dérivée ici (jamais stockée dans le brouillon elle-même, voir
      // `ClassFeatureChoiceLoopPlanner`) via le nom de classe (Métamagie/
      // Infusions, aptitudes de CLASSE) ou le nom de la sous-classe choisie
      // (les 4 autres, aptitudes de SOUS-classe — résolu via `translations`,
      // même principe que [_resolveSubclassNameIfSorcerer]) : une classe
      // sans correspondance (ne devrait jamais arriver, voir
      // `ClassFeatureMechanics.matchFor`) n'écrit simplement rien.
      for (final classId in subclassIdByClassId.keys) {
        final chosenNames = draft.classFeatureOptionChoices[classId];
        if (chosenNames == null || chosenNames.isEmpty) continue;
        final className = classNameById[classId] ?? '';
        final subclassId = subclassIdByClassId[classId];
        final subclassName = subclassId == null
            ? null
            : await _resolveSubclassName(subclassId);
        final definition = ClassFeatureMechanics.matchFor(
          className: className,
          subclassName: subclassName,
        );
        if (definition == null) continue;
        await _writeClassFeatureOptionChoices(
          characterId: characterId,
          definition: definition,
          classId: classId,
          level: levelByClassId[classId] ?? 1,
          chosenNames: chosenNames,
        );
      }

      // Groupe C (ticket Project #7 PR 5/6, Expertise niveau >= 6 du
      // Roublard et/ou niveau >= 3/10 du Barde, `draft
      // .expertiseLevelNSkillChoices`/`expertiseLevelNThievesToolsSubstitution`)
      // : même table/même `choice_type = 'expertise'` que l'Expertise
      // niveau 1 du Roublard (voir plus haut), mais sans refaire la
      // rehausse `character_skill_proficiencies` (déjà faite plus haut,
      // fusionnée avec le niveau 1 — voir [expertiseSkillIds]). `level`
      // stocké = niveau FINAL de la classe qui déclenche cette étape
      // (Roublard si son niveau >= 6 est atteint dans ce build, sinon
      // Barde — même convention que le Groupe A, "niveau de la classe où
      // le choix est pris") : décision pragmatique de ce ticket en
      // l'absence d'attribution par compétence du pool combiné, signalée
      // au chef de projet dans le rapport de tâche.
      if (draft.expertiseLevelNSkillChoices.isNotEmpty ||
          draft.expertiseLevelNThievesToolsSubstitution) {
        final expertiseLevelNFeatureRows = await _client
            .from('class_features')
            .select('id')
            .eq('choice_type', 'expertise')
            .limit(1);
        if (expertiseLevelNFeatureRows.isNotEmpty) {
          final expertiseLevelNFeatureId =
              (expertiseLevelNFeatureRows.first['id'] as num).toInt();
          int? roguishLevel;
          int? bardLevel;
          String? roguishToolName;
          for (final classId in subclassIdByClassId.keys) {
            final name = classNameById[classId];
            final level = levelByClassId[classId];
            if (name == 'Roublard' && level != null && level >= 6) {
              roguishLevel = level;
            }
            if (name == 'Barde' && level != null) {
              bardLevel = level;
            }
          }
          for (final option in classCatalog.classes) {
            if (option.name == 'Roublard' &&
                option.grantedToolNames.isNotEmpty) {
              roguishToolName = option.grantedToolNames.first;
              break;
            }
          }
          final expertiseLevelNLevel = roguishLevel ?? bardLevel ?? 1;
          final thievesToolsName =
              draft.expertiseLevelNThievesToolsSubstitution &&
                  draft.edition == '2014' &&
                  roguishToolName != null
              ? roguishToolName
              : null;
          final expertiseLevelNRows = [
            for (final name in draft.expertiseLevelNSkillChoices)
              {
                'character_id': characterId,
                'class_feature_id': expertiseLevelNFeatureId,
                'level': expertiseLevelNLevel,
                'chosen_value': name,
              },
            if (thievesToolsName != null)
              {
                'character_id': characterId,
                'class_feature_id': expertiseLevelNFeatureId,
                'level': expertiseLevelNLevel,
                'chosen_value': thievesToolsName,
              },
          ];
          if (expertiseLevelNRows.isNotEmpty) {
            await _client
                .from('character_class_options')
                .insert(expertiseLevelNRows);
          }
        }
      }

      // Dons/augmentations de caractéristique (ticket Project #7 PR 4/6,
      // `draft.asiCardSelections`) : une ligne `character_ability_increases`
      // par caractéristique augmentée (mode allocation : 1 ou 2 lignes :
      // "+2"/une seule, ou "+1"/"+1" sur deux ; mode don : 0 ou 1 ligne, le
      // demi-don), PLUS une ligne `character_feats` par don choisi — même
      // mécanisme d'écriture que la montée de niveau existante
      // (`characters/data/character_repository.dart
      // ::_applyAbilityScoreImprovement`/`_applyFeatAbilityIncrease`), sans
      // le double `UPDATE` de celle-ci : [finalAbilityScores] porte déjà les
      // augmentations cumulées (voir plus haut), directement injectées dans
      // `character_ability_scores` par un simple `INSERT` au lieu d'un
      // `UPDATE` sur une ligne préexistante — une construction DIRECTE n'a
      // besoin d'aucune relecture intermédiaire du score "avant" augmentation
      // (il n'y a pas encore de ligne en base à ce stade).
      //
      // Vide pour un personnage sans aucun seuil ASI atteint (mono-classe
      // niveau < 4, ou multiclassage dont aucune classe n'atteint 4) :
      // [asiCardItems] est alors vide, cette boucle ne fait rien.
      for (final item in asiCardItems) {
        final selection =
            draft.asiCardSelections[item.cardKey] ?? const AsiCardSelection();
        if (selection.method == AsiCardMethod.feat) {
          final featId = selection.featId;
          if (featId == null) continue;
          await _client.from('character_feats').insert({
            'character_id': characterId,
            'feat_id': featId,
            'level_taken': item.classLevel,
          });
          final ability = selection.featAbility;
          if (ability != null) {
            await _client.from('character_ability_increases').insert({
              'character_id': characterId,
              'level': item.classLevel,
              'ability_id': ability,
              'increase': 1,
              'source': 'feat',
            });
          }
        } else {
          for (final allocation in selection.abilityAllocations.entries) {
            await _client.from('character_ability_increases').insert({
              'character_id': characterId,
              'level': item.classLevel,
              'ability_id': allocation.key,
              'increase': allocation.value,
              'source': 'asi',
            });
          }
        }
      }

      // Sorts par classe pour un build multiclasse (ticket Project #7 PR
      // 4/6, `draft.multiclassSpellSelections` — boucle généralisée "Sorts"
      // du PR 2/6, sections 5-6 de la spec visuelle) : généralise le bloc
      // [spellRows] ci-dessus (qui ne couvre QUE `classCantripChoices`/
      // `classLevelOneSpellChoices`, utilisés UNIQUEMENT pour un personnage
      // mono-classe niveau 1 — voir la doc de ces deux champs) à N'IMPORTE
      // QUELLE classe lanceuse "non-pacte" du build, classe de départ ET
      // additionnelles rangées dans la MÊME carte (`ClassSpellSelection`).
      // Vide pour un personnage mono-classe niveau 1, sans effet sur le
      // chemin historique.
      //
      // L'Occultiste (magie de pacte) PEUT apparaître ici comme n'importe
      // quelle autre classe (ses sorts/cantrips "Arcanes mystiques" ORDINAIRES
      // sont bien portés par ce même champ, voir
      // `presentation/multiclass_spells_step_view.dart::_WarlockItemView` —
      // seule sa faveur de pacte, elle, reste séparée : voir
      // [writtenSpellIdsByClassId]/le bloc "pacte" ci-dessous, pour ne jamais
      // réinsérer deux fois le même sort).
      final writtenSpellIdsByClassId = <int, Set<int>>{};
      for (final spellEntry in draft.multiclassSpellSelections.entries) {
        final classId = spellEntry.key;
        final selection = spellEntry.value;
        final className = classNameById[classId];
        final classLevel = levelByClassId[classId];
        if (className == null || className.isEmpty || classLevel == null) {
          continue;
        }
        final catalogForClass = await fetchSpellCatalog(classId: classId);
        final resolvedRows = SpellSelectionResolver.capToPreparedLimit(
          rows: SpellSelectionResolver.resolve(
            cantripNames: selection.cantrips,
            levelOneSpellNames: selection.spells,
            catalog: catalogForClass,
            className: className,
          ),
          catalog: catalogForClass,
          className: className,
          classLevel: classLevel,
          abilityScores: finalAbilityScores,
        );
        if (resolvedRows.isNotEmpty) {
          await _client.from('character_spells').insert([
            for (final row in resolvedRows)
              {
                'character_id': characterId,
                'spell_id': row.spellId,
                'status': row.status.value,
                'source_class_id': classId,
              },
          ]);
        }
        writtenSpellIdsByClassId[classId] = {
          for (final row in resolvedRows) row.spellId,
        };
      }

      // Faveur de pacte de l'Occultiste (ticket Project #7 PR 4/6,
      // `draft.warlockPactKey`/`warlockPactCantrips`) — toujours à part de la
      // boucle ci-dessus (RAW doc section 5.1), même mécanisme que la montée
      // de niveau existante (`character_repository.dart
      // ::LevelUpChoiceKind.pact`/`WarlockPactRewards`) : `null` tant que
      // l'Occultiste n'est pas dans le build ou n'a pas encore atteint le
      // niveau 3 (faveur de pacte), voir `domain/character_creation_draft
      // .dart::warlockPactKey`.
      final warlockPactKey = draft.warlockPactKey;
      if (warlockPactKey != null) {
        int? occultisteClassId;
        int? occultisteLevel;
        for (final id in classNameById.keys) {
          if (classNameById[id] == 'Occultiste') {
            occultisteClassId = id;
            occultisteLevel = levelByClassId[id];
            break;
          }
        }
        if (occultisteClassId != null) {
          // `choice_type = 'pacte'` est globalement unique dans toute la
          // base (même principe déjà établi côté montée de niveau pour
          // `'discipline_elementaire'`, voir le commentaire de
          // `CharacterRepository.applyLevelUp`) : pas besoin de filtrer par
          // `class_id`/`level`.
          final pactFeatureRows = await _client
              .from('class_features')
              .select('id')
              .eq('choice_type', 'pacte')
              .limit(1);
          if (pactFeatureRows.isNotEmpty) {
            await _client.from('character_class_options').insert({
              'character_id': characterId,
              'class_feature_id': (pactFeatureRows.first['id'] as num).toInt(),
              'level': occultisteLevel ?? 3,
              'chosen_value': warlockPactKey,
            });
          }

          final pact = WarlockPact.fromKey(warlockPactKey);
          final alreadyKnownSpellIds =
              writtenSpellIdsByClassId[occultisteClassId] ?? const <int>{};
          final extraSpellIds = <int>{};
          if (pact == WarlockPact.tome &&
              draft.warlockPactCantrips.isNotEmpty) {
            final allCantrips = await _warlockPactSpellRepository
                .fetchAllCantrips();
            final cantripIdByName = {
              for (final cantrip in allCantrips) cantrip.name: cantrip.id,
            };
            for (final name in draft.warlockPactCantrips) {
              final id = cantripIdByName[name];
              if (id != null) extraSpellIds.add(id);
            }
          } else if (pact == WarlockPact.chain) {
            final familiarSpellId = await _warlockPactSpellRepository
                .findFamiliarSpellId();
            if (familiarSpellId != null) extraSpellIds.add(familiarSpellId);
          }
          final newSpellIds = extraSpellIds.difference(alreadyKnownSpellIds);
          if (newSpellIds.isNotEmpty) {
            await _client.from('character_spells').insert([
              for (final spellId in newSpellIds)
                {
                  'character_id': characterId,
                  'spell_id': spellId,
                  'status': SpellStatus.known.value,
                  'source_class_id': occultisteClassId,
                },
            ]);
          }
        }
      }

      // Groupe B (ticket Project #7 PR 5/6, `InvocationsStepScreen`,
      // `draft.warlockInvocationChoices`) — toujours APRÈS la faveur de
      // pacte ci-dessus (dépendance d'ordre RAW déjà respectée côté
      // parcours, voir `docs/regles-choix-classe-avances.md` Groupe B),
      // sans effet sur cet ordre d'écriture lui-même. Vide si l'Occultiste
      // n'est pas dans le build ou que son quota est nul à ce niveau.
      // `invocations.id` résolu par nom contre [fetchInvocationCatalog],
      // rechargé ici (même principe que `catalogForClass` plus haut pour
      // `multiclassSpellSelections` : pas de paramètre dédié sur
      // [createCharacter] pour ce catalogue, peu coûteux à relire une
      // seconde fois).
      if (draft.warlockInvocationChoices.isNotEmpty) {
        final invocationCatalog = await fetchInvocationCatalog();
        final invocationIdByName = {
          for (final invocation in invocationCatalog)
            invocation.name: invocation.id,
        };
        final invocationIds = <int>{
          for (final name in draft.warlockInvocationChoices)
            if (invocationIdByName[name] case final id?) (id as num).toInt(),
        };
        if (invocationIds.isNotEmpty) {
          await _client.from('character_invocations').insert([
            for (final invocationId in invocationIds)
              {'character_id': characterId, 'invocation_id': invocationId},
          ]);
        }
      }

      return characterId;
    } on PostgrestException catch (error) {
      await _cleanupPartialCharacter(characterId);
      throw mapCharacterCreationError(
        error,
        fallbackMessage: _createCharacterErrorMessage,
      );
    } catch (error, stackTrace) {
      // Remonté à Crashlytics (dette D13) : création de personnage,
      // écriture multi-tables sans vraie transaction (voir la doc de
      // [createCharacter]) — un bug silencieux ici pourrait laisser une
      // ligne `characters` orpheline si le nettoyage ci-dessous échoue
      // lui-même.
      reportNonFatal(error, stackTrace);
      await _cleanupPartialCharacter(characterId);
      throw mapUnknownCharacterCreationError();
    }
  }

  /// Nom de [classId] dans [classCatalog], `null` si absent — ticket
  /// Project #7 PR 4/6, utilisé pour résoudre les classes ADDITIONNELLES
  /// d'un build multiclasse (`draft.additionalClasses`) dans
  /// [createCharacter].
  static String? _classNameFromCatalog(ClassCatalog classCatalog, int classId) {
    for (final option in classCatalog.classes) {
      if (option.id == classId) return option.name;
    }
    return null;
  }

  /// Dé de vie de [classId] dans [classCatalog], `null` si absent — même
  /// rationale que [_classNameFromCatalog].
  static int? _classHitDieFromCatalog(ClassCatalog classCatalog, int classId) {
    for (final option in classCatalog.classes) {
      if (option.id == classId) return option.hitDie;
    }
    return null;
  }

  /// Nom de [subclassId] si [className] est l'Ensorceleur (Résilience
  /// draconique, `HitPointBonusRules.sorcererClassName`/`draconicSubclassName`),
  /// `null` dans tous les autres cas (y compris [subclassId] `null`) — AUCUNE
  /// requête réseau n'est émise si [className] n'est pas l'Ensorceleur,
  /// même optimisation que le code d'origine (voir le rapport de la tâche
  /// qui a introduit ce fichier, ticket Project #7 PR 4/6 : généralisé de la
  /// seule classe de départ à N'IMPORTE QUELLE classe du build, la
  /// résolution elle-même restant identique).
  Future<String?> _resolveSubclassNameIfSorcerer({
    required String className,
    required int? subclassId,
  }) async {
    if (className != HitPointBonusRules.sorcererClassName ||
        subclassId == null) {
      return null;
    }
    final rows = await _client
        .from('translations')
        .select('value')
        .eq('entity_type', 'subclass')
        .eq('entity_id', '$subclassId')
        .eq('field_name', 'name')
        .eq('locale', 'fr');
    return rows.firstOrNull?['value'] as String?;
  }

  /// Écrit le choix nommé de niveau 1 (Style de combat du Guerrier/Ennemi
  /// juré du Rôdeur, `domain/class_choice_rules.dart`) de [classId] s'il en
  /// a un et que [chosenValue] n'est pas `null` — généralisation (ticket
  /// Project #7 PR 4/6) du bloc historique `draft.classFeatureChoiceValue`
  /// de [createCharacter] (classe de départ UNIQUEMENT), réutilisée aussi
  /// pour chaque classe ADDITIONNELLE du build (`ClassLevelEntry
  /// .classFeatureChoiceValue`). Ne fait rien si [classId] n'a pas ce choix
  /// (`ClassChoiceRules.kindFor` `null`, ex. Roublard — l'Expertise suit son
  /// propre point d'insertion, jamais couvert ici) ou si la ligne
  /// `class_features` correspondante est introuvable (défensif).
  Future<void> _writeClassNamedChoice({
    required String characterId,
    required int classId,
    required String? chosenValue,
  }) async {
    if (chosenValue == null) return;
    final kind = ClassChoiceRules.kindFor(classId);
    if (kind == null) return;
    final featureRows = await _client
        .from('class_features')
        .select('id')
        .eq('class_id', classId)
        .eq('level', 1)
        .eq('choice_type', ClassChoiceRules.choiceTypeFor(kind))
        .limit(1);
    if (featureRows.isEmpty) return;
    await _client.from('character_class_options').insert({
      'character_id': characterId,
      'class_feature_id': (featureRows.first['id'] as num).toInt(),
      'level': 1,
      'chosen_value': chosenValue,
    });
  }

  /// Écrit le second choix de niveau 1 propre à la sous-classe [subclassId]
  /// (ex. Ancêtre draconique du Lignage draconique, Ensorceleur) s'il en a
  /// un et que [chosenValue] n'est pas `null` — généralisation (ticket
  /// Project #7 PR 4/6) du bloc historique `draft.subclassFeatureChoiceValue`
  /// de [createCharacter] (classe de départ UNIQUEMENT), réutilisée aussi
  /// pour chaque classe ADDITIONNELLE du build (`ClassLevelEntry
  /// .subclassFeatureChoiceValue`/`.subclassId`). Ne fait rien si
  /// [subclassId] est `null` ou si la ligne `class_features` correspondante
  /// est introuvable (défensif).
  Future<void> _writeSubclassFeatureChoice({
    required String characterId,
    required int? subclassId,
    required String? chosenValue,
  }) async {
    if (chosenValue == null || subclassId == null) return;
    final subclassFeatureRows = await _client
        .from('class_features')
        .select('id')
        .eq('subclass_id', subclassId)
        .eq('level', 1)
        .not('choice_type', 'is', null)
        .neq('choice_type', 'sous_classe')
        .limit(1);
    if (subclassFeatureRows.isEmpty) return;
    await _client.from('character_class_options').insert({
      'character_id': characterId,
      'class_feature_id': (subclassFeatureRows.first['id'] as num).toInt(),
      'level': 1,
      'chosen_value': chosenValue,
    });
  }

  /// Nom (traduit) de la sous-classe [subclassId] — ticket Project #7 PR
  /// 5/6, utilisé par [createCharacter] pour résoudre la mécanique du
  /// Groupe A déclenchée par chaque classe du build
  /// (`ClassFeatureMechanics.matchFor`), même requête que
  /// [_resolveSubclassNameIfSorcerer] mais sans le gating par nom de
  /// classe (ici appelée pour N'IMPORTE QUELLE sous-classe candidate,
  /// Guerrier/Moine inclus).
  Future<String?> _resolveSubclassName(int subclassId) async {
    final rows = await _client
        .from('translations')
        .select('value')
        .eq('entity_type', 'subclass')
        .eq('entity_id', '$subclassId')
        .eq('field_name', 'name')
        .eq('locale', 'fr');
    return rows.firstOrNull?['value'] as String?;
  }

  /// Écrit les [chosenNames] d'une mécanique du Groupe A (ticket Project #7
  /// PR 5/6, `docs/spec-choix-classe-avances.md` section 1) pour [classId] —
  /// une ligne `character_class_options` par option choisie, `level`
  /// stocké = niveau FINAL de [classId] dans le build (jamais le niveau
  /// total du personnage ni le palier RAW où la mécanique apparaît pour la
  /// première fois — même règle que la Faveur de pacte, PR 4/6). Résolution
  /// de la ligne `class_features` : `choice_type` SEUL pour une aptitude de
  /// SOUS-classe (globalement unique dans toute la base, même principe que
  /// [CharacterRepository.fetchAvailableManeuvers] côté montée de niveau —
  /// `class_features.class_id` est NULL sur ces lignes, D85/D86 du registre
  /// de dette technique) ; `choice_type` + `class_id`, triée par `level`
  /// croissant (ancre la plus basse), pour une aptitude de CLASSE
  /// (Métamagie : 3 lignes existent, Infusions : 1 seule) — même principe
  /// que `CharacterRepository.fetchAvailableMetamagicOptions`. Ne fait rien
  /// si [chosenNames] est vide ou si la ligne `class_features`
  /// correspondante est introuvable (défensif).
  Future<void> _writeClassFeatureOptionChoices({
    required String characterId,
    required ClassFeatureMechanicDefinition definition,
    required int classId,
    required int level,
    required List<String> chosenNames,
  }) async {
    if (chosenNames.isEmpty) return;
    final rows = definition.isClassAptitude
        ? await _client
              .from('class_features')
              .select('id')
              .eq('class_id', classId)
              .eq('choice_type', definition.optionType)
              .order('level', ascending: true)
              .limit(1)
        : await _client
              .from('class_features')
              .select('id')
              .eq('choice_type', definition.optionType)
              .limit(1);
    if (rows.isEmpty) return;
    final featureId = (rows.first['id'] as num).toInt();
    await _client.from('character_class_options').insert([
      for (final name in chosenNames)
        {
          'character_id': characterId,
          'class_feature_id': featureId,
          'level': level,
          'chosen_value': name,
        },
    ]);
  }

  /// Nettoyage best-effort après un échec d'insert de table enfant survenu
  /// après que `characters` a déjà été créée — voir la documentation de
  /// [createCharacter] pour le rationale complet de ce compromis. Avale
  /// silencieusement une éventuelle erreur de suppression : elle ne doit
  /// jamais masquer l'erreur d'origine déjà en cours de propagation par
  /// l'appelant.
  Future<void> _cleanupPartialCharacter(String? characterId) async {
    if (characterId == null) return;
    try {
      await _client.from('characters').delete().eq('id', characterId);
    } catch (_) {
      // Best-effort : voir la documentation de [createCharacter].
    }
  }

  /// Récupère les lignes brutes de `translations` (colonnes réelles
  /// `entity_id`/`value`, PAS `name`) pour [entityType]/[fieldName] (`name`
  /// par défaut, `description`/`feature_name`/`feature_description` pour
  /// classes/historiques) dont l'identifiant est dans [entityIds]. Retourne
  /// une liste vide sans requête si [entityIds] est vide.
  ///
  /// Ne parse plus la réponse en `{entity_id: value}` (contrairement à
  /// avant l'introduction du cache) : cette étape de parsing fait
  /// maintenant partie du mapper `XRowMapper.parseTranslatedValues`, appelé
  /// depuis les méthodes `_mapXxxCatalogPayload`, pour rester le point
  /// unique de mapping partagé entre le chemin réseau et le chemin cache
  /// (voir la doc de classe de `SupabaseCharacterCreationRepository`).
  Future<List<Map<String, dynamic>>> _fetchTranslationRows({
    required String entityType,
    required Set<String> entityIds,
    String fieldName = 'name',
  }) async {
    if (entityIds.isEmpty) {
      return const [];
    }

    return await _client
        .from('translations')
        .select('entity_id, value')
        .eq('entity_type', entityType)
        .eq('field_name', fieldName)
        .eq('locale', _locale)
        .inFilter('entity_id', entityIds.toList());
  }

  /// Écrit [payload] (lignes brutes structurées, voir chaque
  /// `_mapXxxCatalogPayload`) dans [_cache] sous [key]. Best-effort : une
  /// écriture cache en échec (ex. disque plein) ne doit jamais faire
  /// échouer un fetch réseau qui a lui-même réussi — avalée silencieusement,
  /// même principe que [_cleanupPartialCharacter].
  Future<void> _writeCacheBestEffort(
    String key,
    Map<String, dynamic> payload,
  ) async {
    try {
      await _cache.put(key, payload);
    } catch (_) {
      // Best-effort : voir la documentation de cette méthode.
    }
  }

  /// Relit [key] depuis [_cache] et la passe par [mapPayload] (l'une des
  /// méthodes `_mapXxxCatalogPayload`, le même mapper que le chemin réseau)
  /// si une entrée existe. Retourne `null` si aucune entrée de cache
  /// n'existe, ou si la lecture/le mapping échoue (cache corrompu, format
  /// inattendu) — traité comme "pas de cache" par l'appelant, qui relance
  /// alors l'erreur réseau d'origine plutôt que de propager une erreur de
  /// cache qui masquerait la vraie cause.
  Future<T?> _mappedFromCache<T>(
    String key,
    T Function(Map<String, dynamic> payload) mapPayload,
  ) async {
    try {
      final cached = await _cache.get(key);
      if (cached is Map<String, dynamic>) {
        return mapPayload(cached);
      }
    } catch (_) {
      // Traité comme "pas de cache" — voir la documentation de cette
      // méthode.
    }
    return null;
  }

  /// Relit [key] depuis [_cache] via [ReferenceDataCache.getFresh]
  /// ([_catalogCacheTtl]) et la passe par [mapPayload] si une entrée fraîche
  /// existe — voir la doc de classe, point 1 ("cache d'abord si frais").
  /// Retourne `null` si aucune entrée fraîche n'existe (absente ou périmée)
  /// ou si la lecture/le mapping échoue (même traitement défensif que
  /// [_mappedFromCache]) : dans tous ces cas, l'appelant retombe simplement
  /// sur son comportement réseau-d'abord habituel, inchangé.
  Future<T?> _mappedFromFreshCache<T>(
    String key,
    T Function(Map<String, dynamic> payload) mapPayload,
  ) async {
    try {
      final cached = await _cache.getFresh(key, maxAge: _catalogCacheTtl);
      if (cached is Map<String, dynamic>) {
        return mapPayload(cached);
      }
    } catch (_) {
      // Traité comme "pas de cache frais" — voir la documentation de cette
      // méthode.
    }
    return null;
  }

  /// Normalise une valeur potentiellement issue de `jsonDecode` (types
  /// `dynamic` non garantis, notamment sur les maps imbriquées) ou
  /// directement d'une réponse PostgREST (`List<Map<String, dynamic>>` déjà
  /// bien typée) en `List<Map<String, dynamic>>`. Une valeur absente ou d'un
  /// type inattendu retombe sur une liste vide plutôt que de crasher — même
  /// principe défensif que les `XRowMapper.parseXxx` de ce dépôt.
  static List<Map<String, dynamic>> _rowsOf(Object? value) {
    if (value is! List) {
      return const [];
    }
    return value
        .whereType<Object>()
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList();
  }
}
