import '../domain/character_adventure.dart';
import '../domain/character_class_choice.dart';
import '../domain/character_class_feature.dart';
import '../domain/character_detail.dart';
import '../domain/character_detail_class_row.dart';
import '../domain/character_feat_summary.dart';
import '../domain/character_gallery_photo.dart';
import '../domain/character_inventory_item.dart';
import '../domain/character_journal_entry.dart';
import '../domain/character_racial_trait.dart';
import '../domain/character_skill_row.dart';
import '../domain/character_spell_entry.dart';
import '../domain/character_spell_slot.dart';
import '../domain/condition_type.dart';
import '../domain/known_infusion.dart';
import '../domain/magical_tinkering_property.dart';
import '../domain/multiclass_proficiencies.dart';
import '../domain/pact_weapon_option.dart';
import '../domain/spell_grant_source.dart';
import '../domain/subclass_spell_grant_resolver.dart';
import '../domain/weapon_slot.dart';

/// Fonctions de mapping pures entre la ligne brute `characters` (avec ses
/// relations imbriquées `character_classes`/`character_ability_scores`)
/// renvoyée par PostgREST et [CharacterDetail].
///
/// Dédié à la fiche personnage plutôt que réutilisé/étendu depuis
/// `character_row_mapper.dart` (liste des personnages) : même principe de
/// résolution des noms via `translations`, mais un jeu de colonnes bien plus
/// large — voir le commentaire de classe de `RaceRowMapper`
/// (`character_creation/data/race_row_mapper.dart`) pour le rationale
/// détaillé de cette duplication systématique dans ce dépôt.
///
/// `character_classes.classes.saving_throw_proficiencies` est embarqué via
/// une vraie relation de clé étrangère (`character_classes.class_id ->
/// classes.id`), contrairement à `race_id`/`subrace_id`/`background_id`/
/// `alignment_id`/`class_id` eux-mêmes : leurs *noms* restent résolus via la
/// table polymorphe `translations`, que PostgREST ne peut pas embarquer
/// automatiquement (voir `character_repository.dart`).
abstract final class CharacterDetailRowMapper {
  static List<Map<String, dynamic>> classRowsOf(Map<String, dynamic> row) {
    final raw = row['character_classes'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  static List<Map<String, dynamic>> abilityScoreRowsOf(
    Map<String, dynamic> row,
  ) {
    final raw = row['character_ability_scores'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  static Set<String> collectRaceIds(Map<String, dynamic> row) =>
      _singletonIdSet(row['race_id']);

  static Set<String> collectSubraceIds(Map<String, dynamic> row) =>
      _singletonIdSet(row['subrace_id']);

  /// Parse la colonne jsonb `traits` (`races.traits`/`subraces.traits`,
  /// liste de `{name, description}`) en `List<CharacterRacialTrait>`, ordre
  /// authored préservé TEL QUEL (pas de tri). Une entrée sans `name`
  /// exploitable est ignorée ; `null`/type inattendu retombe sur une liste
  /// vide plutôt que de crasher — même règles que
  /// `RaceRowMapper.parseTraits` (`character_creation/data/
  /// race_row_mapper.dart`), dupliqué ici pour ne jamais coupler les deux
  /// fonctionnalités entre elles (voir la doc de classe de
  /// [CharacterRacialTrait]).
  /// Choisit, pour une ligne brute `races`/`subraces` donnée, entre
  /// `traits_2024` et `traits` — chantier "différenciation 2014/2024 pour
  /// les races" (24/10/2026) : `traits_2024` si le personnage est en
  /// édition 2024 ([edition]) ET que cette race/sous-race a effectivement
  /// un contenu 2024 distinct (colonne non nulle) ; sinon [traits]
  /// (comportement 2014 inchangé, ou race/sous-race sans contenu 2024
  /// propre, ex. Orc/Aasimar/Goliath qui n'ont que `traits`). `entityRow`
  /// `null` (personnage sans race/sans sous-race) retombe sur `null`, lu par
  /// [parseRaceTraits] comme une liste vide — même règle que l'appel direct
  /// à `entityRow?['traits']` d'avant ce chantier.
  static dynamic preferredTraitsRaw(
    Map<String, dynamic>? entityRow, {
    required String edition,
  }) {
    if (entityRow == null) return null;
    if (edition == '2024') {
      final traits2024 = entityRow['traits_2024'];
      if (traits2024 != null) return traits2024;
    }
    return entityRow['traits'];
  }

  /// Lignes `race_trait_limited_uses` d'une race (ou d'une sous-race) qui
  /// valent pour un personnage d'édition [edition] — seul point de filtrage par
  /// édition, commun à la lecture de la fiche et au repos.
  ///
  /// Suit le texte réellement affiché ([preferredTraitsRaw]) :
  /// - [has2024Traits] (la race a un texte 2024) : seulement les lignes de
  ///   [edition] ;
  /// - sinon le même texte sert aux deux éditions, donc son compteur aussi,
  ///   quelle que soit l'édition où il est enregistré. L'Aasimar, créé en 2014
  ///   faute de texte 2024, n'avait sinon jamais ses compteurs, enregistrés en
  ///   2024 (ticket Nexus #444). Un trait présent dans les deux éditions ne
  ///   garde que la ligne de [edition].
  static List<Map<String, dynamic>> limitedUseRowsFor(
    List<Map<String, dynamic>> rows, {
    required String edition,
    required bool has2024Traits,
  }) {
    final own = [
      for (final row in rows)
        if (row['edition'] == edition) row,
    ];
    if (has2024Traits) return own;
    final ownNames = {for (final row in own) row['trait_name']};
    return [
      ...own,
      for (final row in rows)
        if (row['edition'] != edition && !ownNames.contains(row['trait_name']))
          row,
    ];
  }

  /// [limitedUseCatalog] : lignes brutes `race_trait_limited_uses` (`id,
  /// trait_name, uses_per_rest, counter_kind, min_level`) déjà filtrées par
  /// l'appelant à la race/sous-race/édition de CE personnage (voir
  /// [limitedUseRowsFor] et
  /// `SupabaseCharacterRepository._buildCharacterDetailPayload`) — jamais la
  /// table entière. [usesRemaining] : `{race_trait_limited_use_id:
  /// uses_remaining}` déjà résolue depuis les lignes brutes
  /// `character_race_trait_uses` embarquées sous `characters` (voir
  /// [raceTraitUsesRowsOf]/[parseRaceTraitUsesRemaining]). Vides par défaut
  /// (comportement historique inchangé pour tout appelant qui ne les
  /// fournit pas encore — tout trait retombe alors sur
  /// [CharacterRacialTrait.isPassive]).
  ///
  /// Rattachement ticket Project #7 #373 : pour chaque trait `{name,
  /// description}` du jsonb, une correspondance de nom EXACTE (repli
  /// insensible à la casse/aux espaces superflus, même discipline que
  /// `RacialSpellBadgeResolver.resolve`) dans [limitedUseCatalog] — jamais
  /// `trait_name` utilisé comme clé d'affichage, seulement pour retrouver la
  /// bonne ligne. Une correspondance dont `counter_kind != 'repos'` (ex.
  /// futur `plafond_concurrence`/`pool_variable`) est ignorée ici : ce trait
  /// reste affiché passif par cette carte, même filtre que
  /// `SupabaseCharacterRepository._rechargedRaceTraitAmount`/la RPC
  /// `apply_rest` (voir leur documentation). Aucune correspondance, ou
  /// `uses_per_rest->>'amount'` non exploitable : trait passif, même
  /// convention que [CharacterFeatSummary]/[CharacterClassFeature].
  static List<CharacterRacialTrait> parseRaceTraits(
    dynamic raw, {
    List<Map<String, dynamic>> limitedUseCatalog = const [],
    Map<String, int> usesRemaining = const {},
  }) {
    if (raw is! List) {
      return const [];
    }
    final traits = <CharacterRacialTrait>[];
    for (final item in raw) {
      if (item is Map) {
        final name = item['name'] as String?;
        if (name == null) continue;

        final match = _matchingRaceTraitLimitedUse(limitedUseCatalog, name);
        var id = 0;
        int? maxUses;
        String? restType;
        int? minLevel;
        if (match != null && match['counter_kind'] == 'repos') {
          final usesPerRest = match['uses_per_rest'];
          if (usesPerRest is Map) {
            final amount = usesPerRest['amount'];
            if (amount is num) {
              maxUses = amount.toInt();
              final rawRestType = usesPerRest['rest_type'];
              if (rawRestType is String && rawRestType.isNotEmpty) {
                restType = rawRestType;
              }
            }
          }
          if (maxUses != null) {
            id = (match['id'] as num).toInt();
            minLevel = (match['min_level'] as num?)?.toInt();
          }
        }

        traits.add(
          CharacterRacialTrait(
            name: name,
            description: item['description'] as String? ?? '',
            id: id,
            usesMax: maxUses,
            restType: restType,
            minLevel: minLevel,
            usesRemaining: maxUses != null
                ? usesRemaining[id.toString()]
                : null,
          ),
        );
      }
    }
    return traits;
  }

  /// Correspondance de nom EXACTE (insensible à la casse/aux espaces
  /// superflus) entre [traitName] (`CharacterRacialTrait.name`, lu depuis le
  /// jsonb `races.traits`/`traits_2024`) et `race_trait_limited_uses
  /// .trait_name` dans [catalog] — voir la documentation de [parseRaceTraits].
  /// `null` si aucune ligne ne correspond (immense majorité des traits).
  static Map<String, dynamic>? _matchingRaceTraitLimitedUse(
    List<Map<String, dynamic>> catalog,
    String traitName,
  ) {
    final normalized = traitName.trim().toLowerCase();
    if (normalized.isEmpty) return null;
    for (final row in catalog) {
      final candidate = row['trait_name'];
      if (candidate is String && candidate.trim().toLowerCase() == normalized) {
        return row;
      }
    }
    return null;
  }

  /// Lignes brutes `character_race_trait_uses` (`race_trait_limited_use_id,
  /// uses_remaining`), embarquées dans [row] au même titre que
  /// [featUsesRowsOf] pour `character_feat_uses` — ticket Project #7 #373.
  /// Liste vide pour un ancien cache hors-ligne écrit avant l'ajout de cette
  /// relation (jamais de crash, voir [parseRaceTraitUsesRemaining]).
  static List<Map<String, dynamic>> raceTraitUsesRowsOf(
    Map<String, dynamic> row,
  ) {
    final raw = row['character_race_trait_uses'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  /// `{race_trait_limited_use_id: uses_remaining}` depuis les lignes brutes
  /// `character_race_trait_uses` embarquées sous `characters` (voir
  /// [raceTraitUsesRowsOf]) — même principe EXACT que [parseFeatUsesRemaining].
  static Map<String, int> parseRaceTraitUsesRemaining(
    List<Map<String, dynamic>> rows,
  ) {
    final result = <String, int>{};
    for (final row in rows) {
      final id = row['race_trait_limited_use_id'];
      final usesRemaining = row['uses_remaining'];
      if (id != null && usesRemaining is num) {
        result[id.toString()] = usesRemaining.toInt();
      }
    }
    return result;
  }

  static Set<String> collectBackgroundIds(Map<String, dynamic> row) =>
      _singletonIdSet(row['background_id']);

  static Set<String> collectAlignmentIds(Map<String, dynamic> row) =>
      _singletonIdSet(row['alignment_id']);

  static Set<String> collectClassIds(Map<String, dynamic> row) {
    final ids = <String>{};
    for (final classRow in classRowsOf(row)) {
      final id = classRow['class_id'];
      if (id != null) {
        ids.add(id.toString());
      }
    }
    return ids;
  }

  static Set<String> _singletonIdSet(dynamic id) =>
      id != null ? {id.toString()} : const {};

  /// Identifiants de sous-classe (`character_classes.subclass_id`), une
  /// ligne peut ne pas en avoir (`null`, personnage n'ayant pas encore choisi
  /// de sous-classe) — voir [CharacterDetailClassRow.subclassName].
  static Set<String> collectSubclassIds(Map<String, dynamic> row) {
    final ids = <String>{};
    for (final classRow in classRowsOf(row)) {
      final id = classRow['subclass_id'];
      if (id != null) {
        ids.add(id.toString());
      }
    }
    return ids;
  }

  /// Sous-classes choisies avec le niveau de LEUR classe (`character_classes
  /// .level` de la ligne qui porte le `subclass_id`, jamais le niveau total)
  /// et l'origine des sorts accordés déduite du nom de classe — entrée de
  /// `SubclassSpellGrantResolver`. Une ligne sans `subclass_id` est ignorée.
  static List<SubclassProgress> collectSubclassProgress(
    Map<String, dynamic> row, {
    required Map<String, String> classNames,
  }) {
    final progress = <SubclassProgress>[];
    for (final classRow in classRowsOf(row)) {
      final subclassId = classRow['subclass_id'];
      if (subclassId is! num) continue;
      final classId = classRow['class_id'];
      progress.add(
        SubclassProgress(
          subclassId: subclassId.toInt(),
          classLevel: (classRow['level'] as num?)?.toInt() ?? 0,
          source: SpellGrantSource.forClassName(
            classId == null ? '' : classNames[classId.toString()] ?? '',
          ),
        ),
      );
    }
    return progress;
  }

  /// Parse les lignes brutes `subclass_spells`. Une ligne incomplète est
  /// ignorée.
  static List<SubclassSpellGrant> parseSubclassSpellGrants(
    List<Map<String, dynamic>> rows,
  ) {
    final grants = <SubclassSpellGrant>[];
    for (final grantRow in rows) {
      final subclassId = grantRow['subclass_id'];
      final spellId = grantRow['spell_id'];
      final classLevel = grantRow['class_level'];
      if (subclassId is! num || spellId is! num || classLevel is! num) {
        continue;
      }
      grants.add(
        SubclassSpellGrant(
          subclassId: subclassId.toInt(),
          spellId: spellId.toInt(),
          classLevel: classLevel.toInt(),
        ),
      );
    }
    return grants;
  }

  /// Identifiants de classe en `int` (pas stringifiés), pour interroger
  /// `class_features.class_id` (`.inFilter`) — distinct de [collectClassIds]
  /// qui stringifie pour `translations.entity_id` (`text`). Une ligne sans
  /// `class_id` exploitable est ignorée.
  static Set<int> collectClassIdsRaw(Map<String, dynamic> row) {
    final ids = <int>{};
    for (final classRow in classRowsOf(row)) {
      final id = classRow['class_id'];
      if (id is num) {
        ids.add(id.toInt());
      }
    }
    return ids;
  }

  /// `{class_id (stringifié): level}` — sert à
  /// `ClassFeatureRowMapper.filterAttained` pour ne garder que les aptitudes
  /// dont le niveau est atteint par la classe correspondante du personnage.
  /// Une classe apparaissant deux fois (ne devrait pas arriver) garde le
  /// niveau de sa dernière occurrence.
  static Map<String, int> collectClassLevels(Map<String, dynamic> row) {
    final levels = <String, int>{};
    for (final classRow in classRowsOf(row)) {
      final classId = classRow['class_id'];
      if (classId == null) continue;
      levels[classId.toString()] = (classRow['level'] as num?)?.toInt() ?? 0;
    }
    return levels;
  }

  /// Identifiants de sous-classe en `int` (pas stringifiés), pour
  /// interroger `class_features.subclass_id` (`.inFilter`) — distinct de
  /// [collectSubclassIds] qui stringifie pour `translations.entity_id`
  /// (`text`). Une ligne sans `subclass_id` exploitable est ignorée. Voir
  /// `SupabaseCharacterRepository._buildCharacterDetailPayload`.
  static Set<int> collectSubclassIdsRaw(Map<String, dynamic> row) {
    final ids = <int>{};
    for (final classRow in classRowsOf(row)) {
      final id = classRow['subclass_id'];
      if (id is num) {
        ids.add(id.toInt());
      }
    }
    return ids;
  }

  /// `{subclass_id (stringifié): level}` — même principe que
  /// [collectClassLevels], mais la clé est le `subclass_id` et la valeur le
  /// niveau de LA CLASSE qui porte cette sous-classe (`character_classes
  /// .level` de la ligne où `subclass_id` est renseigné) : une sous-classe
  /// n'a pas de niveau propre, elle progresse au même rythme que sa classe.
  /// Sert à `ClassFeatureRowMapper.filterAttained` pour les aptitudes de
  /// sous-classe (`class_features.subclass_id` non nul). Une sous-classe
  /// apparaissant deux fois (ne devrait pas arriver, une sous-classe est
  /// propre à une classe) garde le niveau de sa dernière occurrence.
  static Map<String, int> collectSubclassLevels(Map<String, dynamic> row) {
    final levels = <String, int>{};
    for (final classRow in classRowsOf(row)) {
      final subclassId = classRow['subclass_id'];
      if (subclassId == null) continue;
      levels[subclassId.toString()] = (classRow['level'] as num?)?.toInt() ?? 0;
    }
    return levels;
  }

  /// `{subclass_id (stringifié): nom de LA CLASSE qui la porte}` — même
  /// principe que [collectSubclassLevels], pour
  /// `ClassFeatureRowMapper.ownerClassNameOf`. [classRows] : lignes
  /// `character_classes`. Une classe sans nom résolu n'y contribue pas.
  static Map<String, String> subclassClassNamesOf(
    List<Map<String, dynamic>> classRows, {
    required Map<String, String> classNames,
  }) {
    final names = <String, String>{};
    for (final classRow in classRows) {
      final subclassId = classRow['subclass_id'];
      final className = classNames[classRow['class_id']?.toString()];
      if (subclassId == null || className == null) continue;
      names[subclassId.toString()] = className;
    }
    return names;
  }

  /// Édition de règles du personnage (`characters.edition`), `'2014'` par
  /// défaut si la colonne est absente/nulle — même défaut que
  /// `CharacterDetail.edition` et `SupabaseCharacterRepository
  /// ._fetchCharacterEdition`. Sert à
  /// `ClassFeatureRowMapper.filterAttained` (`SupabaseCharacterRepository
  /// ._buildCharacterDetailPayload`/`_mapCharacterDetailPayload`) pour ne
  /// jamais afficher, sur la carte "APTITUDES DE CLASSE", une ligne
  /// `class_features` spécifique à l'AUTRE édition que celle de ce
  /// personnage.
  static String editionOf(Map<String, dynamic> row) =>
      (row['edition'] as String?) ?? '2014';

  static List<Map<String, dynamic>> skillProficiencyRowsOf(
    Map<String, dynamic> row,
  ) {
    final raw = row['character_skill_proficiencies'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  static List<Map<String, dynamic>> toolProficiencyRowsOf(
    Map<String, dynamic> row,
  ) {
    final raw = row['character_tool_proficiencies'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  /// Identifiants d'outils (`character_tool_proficiencies.tool_id`) à
  /// résoudre via `translations`, en `int` (pour `.inFilter`) — une ligne de
  /// maîtrise d'outil personnalisée (`tool_id` nul, `custom_text` renseigné)
  /// n'a rien à résoudre et est donc ignorée ici.
  static Set<int> collectToolIds(List<Map<String, dynamic>> rows) {
    final ids = <int>{};
    for (final row in rows) {
      final toolId = row['tool_id'];
      if (toolId is num) {
        ids.add(toolId.toInt());
      }
    }
    return ids;
  }

  /// Noms d'outils affichables : `custom_text` si renseigné (maîtrise
  /// d'outil hors catalogue), sinon le nom résolu via `translations`
  /// (`toolNames`, voir [collectToolIds]), sinon un libellé générique. Une
  /// ligne sans `tool_id` ni `custom_text` exploitable (ne devrait pas
  /// arriver, contrainte `character_tool_proficiencies_tool_or_custom` côté
  /// base) est ignorée plutôt que de crasher.
  static List<String> parseToolProficiencyNames(
    List<Map<String, dynamic>> rows, {
    required Map<String, String> toolNames,
  }) {
    final names = <String>[];
    for (final row in rows) {
      final customText = row['custom_text'] as String?;
      if (customText != null) {
        names.add(customText);
        continue;
      }
      final toolId = row['tool_id'];
      if (toolId is num) {
        names.add(toolNames[toolId.toInt().toString()] ?? 'Outil #$toolId');
      }
    }
    return names;
  }

  static List<Map<String, dynamic>> languageRowsOf(Map<String, dynamic> row) {
    final raw = row['character_languages'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  /// Identifiants de langues (`character_languages.language_id`) à résoudre
  /// via `translations`, en `int`.
  static Set<int> collectLanguageIds(List<Map<String, dynamic>> rows) {
    final ids = <int>{};
    for (final row in rows) {
      final languageId = row['language_id'];
      if (languageId is num) {
        ids.add(languageId.toInt());
      }
    }
    return ids;
  }

  /// Noms de langues déjà résolus (`languageNames`, voir
  /// [collectLanguageIds]). Une ligne sans `language_id` exploitable est
  /// ignorée.
  static List<String> parseLanguageNames(
    List<Map<String, dynamic>> rows, {
    required Map<String, String> languageNames,
  }) {
    final names = <String>[];
    for (final row in rows) {
      final languageId = row['language_id'];
      if (languageId is num) {
        names.add(
          languageNames[languageId.toInt().toString()] ?? 'Langue #$languageId',
        );
      }
    }
    return names;
  }

  static List<Map<String, dynamic>> characterSpellRowsOf(
    Map<String, dynamic> row,
  ) {
    final raw = row['character_spells'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  static List<Map<String, dynamic>> campaignRowsOf(Map<String, dynamic> row) {
    final raw = row['character_campaigns'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  /// Construit les [CharacterAdventure] de la carte "Aventures"
  /// (`character_campaigns`, déjà embarquée sous `characters` via une
  /// relation de clé étrangère réelle, `stories` embarquée avec elle) —
  /// [resolveCoverUrl] est injecté plutôt qu'appelé en dur sur un
  /// `SupabaseClient` : ce mapper reste pur/testable sans réseau, même
  /// principe que le reste de ce fichier (voir `character_repository.dart`
  /// pour l'implémentation réelle passée par l'appelant,
  /// `SupabaseCharacterRepository._resolveStoryCoverUrl`).
  ///
  /// Une ligne dont `stories` est `null` est omise silencieusement plutôt
  /// que d'afficher une aventure sans titre — voir la documentation de
  /// classe de [CharacterAdventure] pour la limite RLS connue qui peut
  /// produire ce cas (le joueur peut lire sa propre ligne
  /// `character_campaigns`, mais pas encore la ligne `stories` associée tant
  /// que la policy manquante côté dépôt web n'existe pas).
  static List<CharacterAdventure> parseAdventures(
    Map<String, dynamic> row, {
    required String? Function(String? path) resolveCoverUrl,
  }) {
    final adventures = <CharacterAdventure>[];
    for (final campaignRow in campaignRowsOf(row)) {
      final id = campaignRow['id'] as String?;
      final storyId = campaignRow['story_id'] as String?;
      final story = campaignRow['stories'] as Map<String, dynamic>?;
      if (id == null || storyId == null || story == null) continue;
      final title = story['title'] as String?;
      if (title == null) continue;
      adventures.add(
        CharacterAdventure(
          characterCampaignId: id,
          storyId: storyId,
          storyTitle: title,
          storyCoverUrl: resolveCoverUrl(story['cover_image_path'] as String?),
          gmDisplayName: story['gm_display_name'] as String?,
        ),
      );
    }
    return adventures;
  }

  /// Construit les [CharacterGalleryPhoto] de la carte "Galerie" de l'onglet
  /// "Histoire" (`character_photos`, déjà embarquée sous `characters` via
  /// une relation de clé étrangère réelle). Triées du plus récent au plus
  /// ancien (`created_at` décroissant) : ni `character_photos` ni le
  /// `jsonb_agg` de `get_shared_character` ne garantissent d'ordre, le tri
  /// est donc fait ici plutôt que supposé côté serveur — voir
  /// `shared_character_mapper.dart` pour le même tri côté partage en lecture
  /// seule. Une ligne sans `id`/`url`/`created_at` exploitable est ignorée
  /// plutôt que de faire échouer tout le mapping (ne devrait pas arriver,
  /// ces 3 colonnes sont `not null` côté base).
  static List<CharacterGalleryPhoto> parseGalleryPhotos(
    Map<String, dynamic> row,
  ) {
    final raw = row['character_photos'] as List<dynamic>?;
    final rows = raw?.cast<Map<String, dynamic>>() ?? const [];
    final photos = <CharacterGalleryPhoto>[];
    for (final photoRow in rows) {
      final id = photoRow['id'] as String?;
      final url = photoRow['url'] as String?;
      final createdAt = DateTime.tryParse(
        photoRow['created_at'] as String? ?? '',
      );
      if (id == null || url == null || createdAt == null) continue;
      photos.add(CharacterGalleryPhoto(id: id, url: url, createdAt: createdAt));
    }
    photos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return photos;
  }

  /// Construit les [CharacterJournalEntry] de la carte "Journal de campagne"
  /// de l'onglet "Histoire" (`character_journal_entries`) — mêmes règles de
  /// tri/robustesse que [parseGalleryPhotos].
  static List<CharacterJournalEntry> parseJournalEntries(
    Map<String, dynamic> row,
  ) {
    final raw = row['character_journal_entries'] as List<dynamic>?;
    final rows = raw?.cast<Map<String, dynamic>>() ?? const [];
    final entries = <CharacterJournalEntry>[];
    for (final entryRow in rows) {
      final id = entryRow['id'] as String?;
      final body = entryRow['body'] as String?;
      final createdAt = DateTime.tryParse(
        entryRow['created_at'] as String? ?? '',
      );
      if (id == null || body == null || createdAt == null) continue;
      entries.add(
        CharacterJournalEntry(id: id, body: body, createdAt: createdAt),
      );
    }
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  static List<Map<String, dynamic>> featureUsesRowsOf(
    Map<String, dynamic> row,
  ) {
    final raw = row['character_feature_uses'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  /// Lignes brutes `character_magical_tinkering_properties`
  /// (`inventory_item_id, created_at`), embarquées dans [row] au même titre
  /// que [featureUsesRowsOf] — ticket Project #7 #374, "Bricolage magique"
  /// de l'Artificier. Liste vide pour un personnage sans aucune propriété
  /// active, ou pour un ancien cache hors-ligne écrit avant l'ajout de cette
  /// relation (jamais de crash) — voir
  /// `data/magical_tinkering_row_mapper.dart::MagicalTinkeringRowMapper.parse`
  /// pour la suite du mapping.
  static List<Map<String, dynamic>> magicalTinkeringRowsOf(
    Map<String, dynamic> row,
  ) {
    final raw = row['character_magical_tinkering_properties'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  static List<Map<String, dynamic>> classOptionRowsOf(
    Map<String, dynamic> row,
  ) {
    final raw = row['character_class_options'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  /// Construit les [CharacterClassChoice] de la carte "CHOIX DE CLASSE" à
  /// partir des lignes brutes `character_class_options` (voir
  /// [classOptionRowsOf]) — [featureNames] est la même map déjà résolue pour
  /// la carte "APTITUDES DE CLASSE" (`class_features`/`translations`,
  /// `field_name = 'name'`) : les 2 seules aptitudes qui produisent une
  /// ligne `character_class_options` ("Style de combat"/"Ennemi juré", voir
  /// `data/character_repository.dart::_applyChoice`) sont déjà attaintes au
  /// niveau où le choix a été fait, donc déjà présentes dans cette map —
  /// aucune requête `translations` supplémentaire nécessaire. Une ligne dont
  /// `class_feature_id` ne résout à aucun nom (ne devrait pas arriver) est
  /// ignorée plutôt que d'afficher un libellé vide.
  static List<CharacterClassChoice> parseClassChoices(
    List<Map<String, dynamic>> rows, {
    required Map<String, String> featureNames,
  }) {
    final choices = <CharacterClassChoice>[];
    for (final row in rows) {
      final classFeatureId = row['class_feature_id'];
      final chosenValue = row['chosen_value'] as String?;
      if (classFeatureId == null || chosenValue == null) continue;
      final featureName = featureNames[classFeatureId.toString()];
      if (featureName == null) continue;
      choices.add(
        CharacterClassChoice(
          featureName: featureName,
          chosenValue: chosenValue,
        ),
      );
    }
    return choices;
  }

  /// Lignes brutes `public.character_infused_items`
  /// (`character_class_option_id, inventory_id`), embarquées dans [row] au
  /// même titre que [magicalTinkeringRowsOf] — ticket Project #7 #375 (lève
  /// D93). Liste vide pour un personnage sans infusion assignée, ou pour un
  /// ancien cache hors-ligne écrit avant l'ajout de cette relation.
  static List<Map<String, dynamic>> infusedItemRowsOf(
    Map<String, dynamic> row,
  ) {
    final raw = row['character_infused_items'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  /// Construit les [KnownInfusion] (sheet "Gérer mes infusions",
  /// `presentation/widgets/infusion_management_sheet.dart`) à partir des
  /// lignes `character_class_options` dont `class_feature_id ==
  /// [infusionFeatureId]` (voir [classOptionRowsOf], et
  /// `data/character_repository.dart` pour la résolution de
  /// [infusionFeatureId] via `choice_type = 'infusion'`) et des lignes
  /// [infusedItemRows] ([infusedItemRowsOf]), jointes par
  /// `character_class_option_id`. [infusionFeatureId] `null` (ligne
  /// `class_features` introuvable, cas défensif) donne toujours une liste
  /// vide — même rationale que `fetchKnownInfusionNames`. Une ligne
  /// `character_class_options` sans `id` (ne devrait pas arriver, colonne
  /// `not null`) est ignorée plutôt que de produire un identifiant
  /// inexploitable pour `setCharacterInfusedItem`.
  ///
  /// [attunementClassOptionIds] : `class_options.id` des infusions dont
  /// `requires_attunement` est vrai (ticket Nexus #379, D349, voir
  /// [parseAttunementClassOptionIds]) — vide pour un ancien cache ou une base
  /// DeepCore sans cette colonne.
  static List<KnownInfusion> parseKnownInfusions(
    List<Map<String, dynamic>> classOptionRows,
    List<Map<String, dynamic>> infusedItemRows, {
    required Object? infusionFeatureId,
    Set<int> attunementClassOptionIds = const {},
    Set<String> replicaAttunementOptionIds = const {},
  }) {
    if (infusionFeatureId == null) return const [];
    final assignedInventoryIdByOption = <String, String>{};
    for (final row in infusedItemRows) {
      final optionId = row['character_class_option_id'] as String?;
      final inventoryId = row['inventory_id'] as String?;
      if (optionId != null && inventoryId != null) {
        assignedInventoryIdByOption[optionId] = inventoryId;
      }
    }
    final infusions = <KnownInfusion>[];
    for (final row in classOptionRows) {
      if (row['class_feature_id']?.toString() != infusionFeatureId.toString()) {
        continue;
      }
      final id = row['id'] as String?;
      final chosenValue = row['chosen_value'] as String?;
      if (id == null || chosenValue == null) continue;
      final classOptionId = (row['class_option_id'] as num?)?.toInt();
      infusions.add(
        KnownInfusion(
          characterClassOptionId: id,
          name: chosenValue,
          classOptionId: classOptionId,
          assignedInventoryItemId: assignedInventoryIdByOption[id],
          requiresAttunement:
              classOptionId != null &&
              attunementClassOptionIds.contains(classOptionId),
          replicaRequiresAttunement: replicaAttunementOptionIds.contains(id),
        ),
      );
    }
    return infusions;
  }

  /// `class_options.id` des lignes `{id, requires_attunement}` dont
  /// `requires_attunement` est vrai (ticket Nexus #379). Tolérant : ligne
  /// sans `id` entier ignorée.
  static Set<int> parseAttunementClassOptionIds(
    List<Map<String, dynamic>> rows,
  ) => {
    for (final row in rows)
      if (row['requires_attunement'] == true && row['id'] is num)
        (row['id'] as num).toInt(),
  };

  /// `character_class_options.id` des lignes `character_infused_items` dont
  /// `replica_requires_attunement` est vrai (« Réplique d'objet magique »,
  /// ticket Nexus #379, migration DeepCore `20261224090000`).
  static Set<String> parseReplicaAttunementOptionIds(
    List<Map<String, dynamic>> rows,
  ) => {
    for (final row in rows)
      if (row['replica_requires_attunement'] == true &&
          row['character_class_option_id'] is String)
        row['character_class_option_id'] as String,
  };

  /// `class_options.id` (catalogue) des infusions connues de [row]
  /// (`character_class_options.class_option_id` non nul), pour lire
  /// `class_options.requires_attunement`.
  static Set<int> collectInfusionClassOptionIds(Map<String, dynamic> row) => {
    for (final option in classOptionRowsOf(row))
      if (option['class_option_id'] is num)
        (option['class_option_id'] as num).toInt(),
  };

  static List<Map<String, dynamic>> raceChoiceRowsOf(Map<String, dynamic> row) {
    final raw = row['character_race_choices'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  /// Noms de compétences accordées par le trait racial à choix, carte
  /// "CHOIX DE RACE" (`character_race_choices.kind = 'competence'`, voir
  /// [raceChoiceRowsOf]) — [skillNames] est la même map déjà résolue pour
  /// les 18 [CharacterSkillRow] de la carte "LES 18 COMPÉTENCES" (`skills`
  /// est une table de référence à peuplement fixe, lue intégralement),
  /// aucune requête `translations` supplémentaire nécessaire ici. Une ligne
  /// `kind != 'competence'` ou dont `skill_id` ne résout à aucun nom (ne
  /// devrait pas arriver) est ignorée plutôt que d'afficher un libellé vide.
  static List<String> parseRaceSkillChoiceNames(
    List<Map<String, dynamic>> rows, {
    required Map<String, String> skillNames,
  }) {
    final names = <String>[];
    for (final row in rows) {
      if (row['kind'] != 'competence') continue;
      final skillId = row['skill_id'];
      if (skillId is! num) continue;
      final name = skillNames[skillId.toInt().toString()];
      if (name != null) names.add(name);
    }
    return names;
  }

  /// Même principe que [parseRaceSkillChoiceNames], pour les outils
  /// (`character_race_choices.kind = 'outil'`) — [toolNames] est la même map
  /// déjà résolue pour la carte "MAÎTRISES D'OUTILS" (voir
  /// [parseToolProficiencyNames]) : chaque outil accordé par un trait
  /// racial à choix écrit aussi une ligne `character_tool_proficiencies`
  /// (voir `character_creation/data/character_creation_repository.dart
  /// ::createCharacter`), donc déjà couvert par cette map sans requête
  /// supplémentaire.
  static List<String> parseRaceToolChoiceNames(
    List<Map<String, dynamic>> rows, {
    required Map<String, String> toolNames,
  }) {
    final names = <String>[];
    for (final row in rows) {
      if (row['kind'] != 'outil') continue;
      final toolId = row['tool_id'];
      if (toolId is! num) continue;
      final name = toolNames[toolId.toInt().toString()];
      if (name != null) names.add(name);
    }
    return names;
  }

  static List<Map<String, dynamic>> featRowsOf(Map<String, dynamic> row) {
    final raw = row['character_feats'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  /// Lignes brutes `character_feat_uses` (`feat_id, uses_remaining`),
  /// embarquées dans [row] au même titre que [featureUsesRowsOf] pour
  /// `character_feature_uses` — ticket Project #7 #372. Liste vide pour un
  /// ancien cache hors-ligne écrit avant l'ajout de cette relation (jamais
  /// de crash, voir [parseFeatUsesRemaining]).
  static List<Map<String, dynamic>> featUsesRowsOf(Map<String, dynamic> row) {
    final raw = row['character_feat_uses'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  /// `{feat_id: uses_remaining}` depuis les lignes brutes
  /// `character_feat_uses` embarquées sous `characters` (voir
  /// [featUsesRowsOf]) — même principe que
  /// `ClassFeatureRowMapper.parseUsesRemaining`. Une ligne sans
  /// `feat_id`/`uses_remaining` exploitable est ignorée.
  static Map<String, int> parseFeatUsesRemaining(
    List<Map<String, dynamic>> rows,
  ) {
    final result = <String, int>{};
    for (final row in rows) {
      final featId = row['feat_id'];
      final usesRemaining = row['uses_remaining'];
      if (featId != null && usesRemaining is num) {
        result[featId.toString()] = usesRemaining.toInt();
      }
    }
    return result;
  }

  /// `{feat_id: uses_per_rest->>'amount'}` depuis les lignes brutes `feats`
  /// (`id, uses_per_rest`, voir
  /// `SupabaseCharacterRepository._buildCharacterDetailPayload`) — ticket
  /// Project #7 #372. `null` (don absent de la map) pour un don sans usage
  /// limité (`uses_per_rest` nul côté base) ou dont `amount` n'est pas
  /// exploitable — c'est à [parseFeats] de retomber sur un don passif dans
  /// ce cas, même convention que [parseFeatActivations].
  static Map<String, int> parseFeatUsesMax(List<Map<String, dynamic>> rows) {
    final result = <String, int>{};
    for (final row in rows) {
      final id = row['id'];
      if (id == null) continue;
      final usesPerRest = row['uses_per_rest'];
      if (usesPerRest is! Map) continue;
      final amount = usesPerRest['amount'];
      if (amount is num) {
        result[id.toString()] = amount.toInt();
      }
    }
    return result;
  }

  /// `{feat_id: uses_per_rest->>'rest_type'}` — même principe que
  /// [parseFeatUsesMax], pour le type de repos qui recharge le don.
  static Map<String, String> parseFeatRestTypes(
    List<Map<String, dynamic>> rows,
  ) {
    final result = <String, String>{};
    for (final row in rows) {
      final id = row['id'];
      if (id == null) continue;
      final usesPerRest = row['uses_per_rest'];
      if (usesPerRest is! Map) continue;
      final restType = usesPerRest['rest_type'];
      if (restType is String && restType.isNotEmpty) {
        result[id.toString()] = restType;
      }
    }
    return result;
  }

  /// Identifiants de dons (`character_feats.feat_id`) à résoudre via
  /// `translations` (`entity_type = 'feat'`).
  static Set<String> collectFeatIds(List<Map<String, dynamic>> rows) => {
    for (final row in rows)
      if (row['feat_id'] case final num featId) featId.toInt().toString(),
  };

  /// Parse les lignes brutes `feats` (`id, prerequisites`, voir
  /// `SupabaseCharacterRepository._buildCharacterDetailPayload`) en
  /// `{feat_id: prerequisiteText}` — même extraction que
  /// `LevelUpFeatRowMapper.prerequisiteTextFor`
  /// (`domain/level_up_feat_option.dart`), dupliquée ici pour ne jamais
  /// coupler la fiche personnage à l'étape "Choix à faire" de la montée de
  /// niveau. Une ligne sans `prerequisites->>'text'` exploitable est
  /// absente de la map (pas d'entrée `null`).
  static Map<String, String> parseFeatPrerequisiteTexts(
    List<Map<String, dynamic>> rows,
  ) {
    final texts = <String, String>{};
    for (final row in rows) {
      final id = row['id'];
      if (id == null) continue;
      final prerequisites = row['prerequisites'];
      if (prerequisites is Map) {
        final text = prerequisites['text'];
        if (text is String && text.isNotEmpty) {
          texts[id.toString()] = text;
        }
      }
    }
    return texts;
  }

  /// `{feat_id: activation}` depuis les lignes brutes `feats` (`id,
  /// activation`, voir `SupabaseCharacterRepository._buildCharacterDetailPayload`)
  /// — ticket Project #7 #371, panneau "Infos" d'un don
  /// (`presentation/widgets/feat_info_panel.dart`). Une ligne sans
  /// `activation` exploitable (ancien cache hors ligne écrit avant cette
  /// colonne) est absente de la map plutôt qu'une entrée `null` — c'est à
  /// [parseFeats] de retomber sur `'passive'` dans ce cas (même convention
  /// que [parseFeatPrerequisiteTexts]).
  static Map<String, String> parseFeatActivations(
    List<Map<String, dynamic>> rows,
  ) {
    final result = <String, String>{};
    for (final row in rows) {
      final id = row['id'];
      if (id == null) continue;
      final activation = row['activation'];
      if (activation is String && activation.isNotEmpty) {
        result[id.toString()] = activation;
      }
    }
    return result;
  }

  /// `{feat_id: reaction_trigger}` — même principe que
  /// [parseFeatActivations], pour `feats.reaction_trigger`.
  static Map<String, String> parseFeatReactionTriggers(
    List<Map<String, dynamic>> rows,
  ) {
    final result = <String, String>{};
    for (final row in rows) {
      final id = row['id'];
      if (id == null) continue;
      final reactionTrigger = row['reaction_trigger'];
      if (reactionTrigger is String && reactionTrigger.isNotEmpty) {
        result[id.toString()] = reactionTrigger;
      }
    }
    return result;
  }

  /// `{feat_id: range}` — même principe que [parseFeatActivations], pour
  /// `feats.range`.
  static Map<String, String> parseFeatRanges(List<Map<String, dynamic>> rows) {
    final result = <String, String>{};
    for (final row in rows) {
      final id = row['id'];
      if (id == null) continue;
      final range = row['range'];
      if (range is String && range.isNotEmpty) {
        result[id.toString()] = range;
      }
    }
    return result;
  }

  /// Construit les [CharacterFeatSummary] des dons déjà possédés
  /// (`character_feats`, voir [featRowsOf]) — [names]/[descriptions] déjà
  /// résolus via `translations` (`entity_type = 'feat'`), [prerequisiteTexts]
  /// via [parseFeatPrerequisiteTexts]. Triées par niveau d'acquisition
  /// croissant (`character_feats.level_taken`, donnée facilement
  /// disponible, voir la consigne d'origine de ce chantier) ; une ligne sans
  /// `level_taken` connu (ancien cache hors-ligne écrit avant l'introduction
  /// de cette colonne — ne devrait pas arriver en pratique, colonne `not
  /// null`) est repoussée en fin de liste plutôt que de faire planter le
  /// tri. Un id sans nom résolu (ne devrait pas arriver) retombe sur un
  /// libellé générique ("Don #12") plutôt que de crasher ou de l'omettre.
  ///
  /// [activations]/[reactionTriggers]/[ranges] (ticket Project #7 #371,
  /// voir [parseFeatActivations]) : vides par défaut (comportement
  /// historique inchangé pour tout appelant qui ne les fournit pas encore —
  /// `activation` retombe alors sur `'passive'`, `reactionTrigger`/`range`
  /// restent `null`).
  ///
  /// [usesMax]/[restType] (ticket Project #7 #372, voir [parseFeatUsesMax]/
  /// [parseFeatRestTypes]) et [usesRemaining] (voir
  /// [parseFeatUsesRemaining]) : vides par défaut (comportement historique
  /// inchangé pour tout appelant qui ne les fournit pas encore — don
  /// toujours passif dans ce cas, voir [CharacterFeatSummary.isPassive]).
  /// Même convention que `ClassFeatureRowMapper.toCharacterClassFeature` :
  /// [usesRemaining] n'est lu pour ce don que si [usesMax] en a une valeur
  /// (jamais pour un don passif, même sans ligne existante).
  static List<CharacterFeatSummary> parseFeats(
    List<Map<String, dynamic>> rows, {
    required Map<String, String> names,
    required Map<String, String> descriptions,
    required Map<String, String> prerequisiteTexts,
    Map<String, String> activations = const {},
    Map<String, String> reactionTriggers = const {},
    Map<String, String> ranges = const {},
    Map<String, int> usesMax = const {},
    Map<String, String> restTypes = const {},
    Map<String, int> usesRemaining = const {},
  }) {
    final sortedRows = [...rows]
      ..sort((a, b) {
        final levelA = (a['level_taken'] as num?)?.toInt();
        final levelB = (b['level_taken'] as num?)?.toInt();
        if (levelA == null && levelB == null) return 0;
        if (levelA == null) return 1;
        if (levelB == null) return -1;
        return levelA.compareTo(levelB);
      });

    final feats = <CharacterFeatSummary>[];
    for (final row in sortedRows) {
      final featId = row['feat_id'];
      if (featId == null) continue;
      final key = featId.toString();
      final maxUses = usesMax[key];
      feats.add(
        CharacterFeatSummary(
          id: (featId as num).toInt(),
          name: names[key] ?? 'Don #$key',
          description: descriptions[key] ?? '',
          prerequisiteText: prerequisiteTexts[key],
          activation: activations[key] ?? 'passive',
          reactionTrigger: reactionTriggers[key],
          range: ranges[key],
          usesMax: maxUses,
          restType: restTypes[key],
          usesRemaining: maxUses != null ? usesRemaining[key] : null,
        ),
      );
    }
    return feats;
  }

  static List<Map<String, dynamic>> invocationRowsOf(Map<String, dynamic> row) {
    final raw = row['character_invocations'] as List<dynamic>?;
    return raw?.cast<Map<String, dynamic>>() ?? const [];
  }

  /// Identifiants d'invocation (`character_invocations.invocation_id`) à
  /// résoudre via `translations` (`entity_type = 'invocation'`), en `int`.
  static Set<int> collectInvocationIds(List<Map<String, dynamic>> rows) {
    final ids = <int>{};
    for (final row in rows) {
      final invocationId = row['invocation_id'];
      if (invocationId is num) {
        ids.add(invocationId.toInt());
      }
    }
    return ids;
  }

  /// Noms d'invocations connues déjà résolus (carte "INVOCATIONS CONNUES") —
  /// même principe que [parseLanguageNames]. Une ligne sans `invocation_id`
  /// exploitable est ignorée.
  static List<String> parseInvocationNames(
    List<Map<String, dynamic>> rows, {
    required Map<String, String> invocationNames,
  }) {
    final names = <String>[];
    for (final row in rows) {
      final invocationId = row['invocation_id'];
      if (invocationId is num) {
        names.add(
          invocationNames[invocationId.toInt().toString()] ??
              'Invocation #$invocationId',
        );
      }
    }
    return names;
  }

  /// Parse les lignes brutes `character_spell_slots` (slot_level,
  /// slots_total, slots_used) embarquées sous `characters`. Une ligne sans
  /// `slot_level` exploitable est ignorée.
  static List<CharacterSpellSlot> parseSpellSlots(Map<String, dynamic> row) {
    final raw = row['character_spell_slots'] as List<dynamic>?;
    final rows = raw?.cast<Map<String, dynamic>>() ?? const [];
    final slots = <CharacterSpellSlot>[];
    for (final slotRow in rows) {
      final level = (slotRow['slot_level'] as num?)?.toInt();
      if (level == null) continue;
      slots.add(
        CharacterSpellSlot(
          level: level,
          total: (slotRow['slots_total'] as num?)?.toInt() ?? 0,
          used: (slotRow['slots_used'] as num?)?.toInt() ?? 0,
        ),
      );
    }
    return slots;
  }

  /// Parse la ligne brute `character_pact_slots` (relation 1-1, clé primaire
  /// = clé étrangère `character_id` seule) embarquée sous `characters` —
  /// `null` si le personnage n'a pas de ligne (pas d'Occultiste, ou jamais
  /// recalculée depuis, voir la doc de [CharacterDetail.pactSpellSlot]).
  ///
  /// Défensif sur la forme JSON reçue : PostgREST renvoie un objet unique
  /// pour cette relation 1-1 (vérifié contre le stack Supabase local), mais
  /// ce parseur accepte aussi un tableau à un seul élément par prudence
  /// (cardinalité potentiellement ambiguë selon les versions de PostgREST),
  /// même discipline défensive que le reste de ce fichier — jamais de crash
  /// sur un type inattendu.
  static CharacterSpellSlot? parsePactSpellSlot(Map<String, dynamic> row) {
    final raw = row['character_pact_slots'];
    Map<String, dynamic>? pactRow;
    if (raw is Map) {
      pactRow = raw.cast<String, dynamic>();
    } else if (raw is List && raw.isNotEmpty) {
      final first = raw.first;
      if (first is Map) {
        pactRow = first.cast<String, dynamic>();
      }
    }
    if (pactRow == null) return null;

    final level = (pactRow['slot_level'] as num?)?.toInt();
    if (level == null) return null;

    return CharacterSpellSlot(
      level: level,
      total: (pactRow['slots_total'] as num?)?.toInt() ?? 0,
      used: (pactRow['slots_used'] as num?)?.toInt() ?? 0,
      isPact: true,
    );
  }

  /// Parse `classes.saving_throw_proficiencies` (jsonb, ex. `["wis",
  /// "cha"]`) embarqué sous la clé `classes` d'une ligne `character_classes`.
  /// `null`/type inattendu retombe sur une liste vide plutôt que de crasher.
  static List<String> parseSavingThrowProficiencies(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<String>().toList();
  }

  /// Parse `classes.armor_proficiencies` (jsonb, tokens FR prêts à
  /// l'affichage, ex. `["légère", "intermédiaire", "boucliers"]`) embarqué
  /// sous la clé `classes` d'une ligne `character_classes` — même modèle que
  /// [parseSavingThrowProficiencies], `null`/type inattendu retombe sur une
  /// liste vide plutôt que de crasher.
  static List<String> parseArmorProficiencies(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<String>().toList();
  }

  /// Même principe que [parseArmorProficiencies], pour
  /// `classes.weapon_proficiencies`.
  static List<String> parseWeaponProficiencies(dynamic raw) {
    if (raw is! List) return const [];
    return raw.whereType<String>().toList();
  }

  /// Fusionne les maîtrises d'armures de toutes les classes du personnage
  /// (multiclassage RAW 5e : jamais retirées une fois acquises) en une seule
  /// liste dédupliquée, sans distinguer la classe d'origine — d'abord les
  /// tokens propres de la classe primaire ([CharacterDetailClassRow.armorProficiencies],
  /// dans l'ordre du tableau source), puis pour chaque classe secondaire
  /// (dans l'ordre de [classes], c'est-à-dire l'ordre `character_classes`
  /// renvoyé par PostgREST), les tokens que le multiclassage dans cette
  /// classe ajoute en plus (`MulticlassProficiencies.multiclassArmorProficiencyTokensFor`),
  /// uniquement s'ils ne sont pas déjà présents (dédoublonnage par égalité de
  /// chaîne exacte). Liste vide si [classes] est vide.
  static List<String> mergeArmorProficiencyNames(
    List<CharacterDetailClassRow> classes,
  ) => _mergeProficiencyNames(
    classes,
    primaryTokensOf: (row) => row.armorProficiencies,
    multiclassTokensFor:
        MulticlassProficiencies.multiclassArmorProficiencyTokensFor,
  );

  /// Même principe que [mergeArmorProficiencyNames], pour
  /// [CharacterDetailClassRow.weaponProficiencies]/
  /// `MulticlassProficiencies.multiclassWeaponProficiencyTokensFor`.
  static List<String> mergeWeaponProficiencyNames(
    List<CharacterDetailClassRow> classes,
  ) => _mergeProficiencyNames(
    classes,
    primaryTokensOf: (row) => row.weaponProficiencies,
    multiclassTokensFor:
        MulticlassProficiencies.multiclassWeaponProficiencyTokensFor,
  );

  static List<String> _mergeProficiencyNames(
    List<CharacterDetailClassRow> classes, {
    required List<String> Function(CharacterDetailClassRow primary)
    primaryTokensOf,
    required List<String> Function(String className) multiclassTokensFor,
  }) {
    if (classes.isEmpty) return const [];
    var primaryIndex = classes.indexWhere((row) => row.isPrimary);
    if (primaryIndex == -1) primaryIndex = 0;

    final merged = <String>[];
    for (final token in primaryTokensOf(classes[primaryIndex])) {
      if (!merged.contains(token)) merged.add(token);
    }
    for (var i = 0; i < classes.length; i++) {
      if (i == primaryIndex) continue;
      for (final token in multiclassTokensFor(classes[i].className)) {
        if (!merged.contains(token)) merged.add(token);
      }
    }
    return merged;
  }

  /// Construit les [CharacterDetailClassRow] d'un personnage à partir de ses
  /// lignes `character_classes` brutes et des noms de classe déjà résolus.
  /// Une ligne sans `class_id` exploitable est ignorée plutôt que de faire
  /// échouer tout le mapping.
  static List<CharacterDetailClassRow> parseClasses(
    Map<String, dynamic> row, {
    required Map<String, String> classNames,
    Map<String, String> subclassNames = const {},
  }) {
    final rows = <CharacterDetailClassRow>[];
    for (final classRow in classRowsOf(row)) {
      final classId = classRow['class_id'];
      if (classId == null) continue;
      final key = classId.toString();
      final nestedClass = classRow['classes'] as Map<String, dynamic>?;
      final subclassId = classRow['subclass_id'];
      rows.add(
        CharacterDetailClassRow(
          classId: classId as Object,
          className: classNames[key] ?? 'Classe #$key',
          level: (classRow['level'] as num?)?.toInt() ?? 0,
          isPrimary: classRow['is_primary'] == true,
          savingThrowProficiencies: parseSavingThrowProficiencies(
            nestedClass?['saving_throw_proficiencies'],
          ),
          hitDie: (nestedClass?['hit_die'] as num?)?.toInt(),
          hitDiceSpent: (classRow['hit_dice_spent'] as num?)?.toInt() ?? 0,
          armorProficiencies: parseArmorProficiencies(
            nestedClass?['armor_proficiencies'],
          ),
          weaponProficiencies: parseWeaponProficiencies(
            nestedClass?['weapon_proficiencies'],
          ),
          subclassName: subclassId != null
              ? subclassNames[subclassId.toString()]
              : null,
          subclassId: subclassId is num ? subclassId.toInt() : null,
        ),
      );
    }
    return rows;
  }

  /// Parse les lignes `character_ability_scores` (`ability_id`/`score`) en
  /// `{ability_id: score}`. Une ligne sans `ability_id`/`score` exploitable
  /// est ignorée plutôt que de faire échouer tout le mapping.
  static Map<String, int> parseAbilityScores(Map<String, dynamic> row) {
    final scores = <String, int>{};
    for (final scoreRow in abilityScoreRowsOf(row)) {
      final abilityId = scoreRow['ability_id'] as String?;
      final score = (scoreRow['score'] as num?)?.toInt();
      if (abilityId != null && score != null) {
        scores[abilityId] = score;
      }
    }
    return scores;
  }

  /// Construit un [CharacterDetail] à partir de la ligne brute `characters`
  /// et des noms déjà résolus (`translations`) — clés en `String`, voir
  /// [collectRaceIds]/[collectSubraceIds]/[collectClassIds]/
  /// [collectBackgroundIds]/[collectAlignmentIds].
  ///
  /// Les listes de l'onglet "Compétences" ([skills]/[classFeatures]/
  /// [toolProficiencyNames]/[knownLanguageNames]/[spells]/[spellSlots]) et
  /// [inventory] (onglet "Inventaire") sont déjà entièrement construites par
  /// l'appelant (voir `SupabaseCharacterRepository.fetchCharacterDetail`,
  /// `CharacterSkillRowMapper`/`ClassFeatureRowMapper`/
  /// `CharacterSpellRowMapper`/`CharacterInventoryRowMapper`) : elles ont
  /// chacune besoin d'une requête PostgREST supplémentaire
  /// (`skills`/`class_features`/`spells`/résolution des noms d'objets via
  /// `translations`) que ce mapper pur, sans accès réseau, ne peut pas faire
  /// lui-même — toutes optionnelles (défaut liste vide) pour ne pas casser
  /// les tests existants de [toCharacterDetail] qui ne les fournissent pas
  /// encore. La monnaie (`currency_gp`/`pp`/`ep`/`sp`/`cp`) et les 9 champs
  /// texte de l'onglet "Histoire" (`appearance_text`/`traits_text`/...), à
  /// l'inverse, sont de simples colonnes de `characters` : résolues
  /// directement ici, même règle que [currentHp].
  ///
  /// `armorProficiencyNames`/`weaponProficiencyNames` (cartes "MAÎTRISES
  /// D'ARMURES"/"MAÎTRISES D'ARMES") sont un cas à part : ni une simple
  /// colonne de `characters`, ni une liste apportée par une requête
  /// séparée de l'appelant — elles sont entièrement calculées ici à partir
  /// de [parseClasses] (déjà embarqué via `character_classes(classes(...))`,
  /// aucun accès réseau supplémentaire nécessaire), voir
  /// [mergeArmorProficiencyNames]/[mergeWeaponProficiencyNames].
  static CharacterDetail toCharacterDetail(
    Map<String, dynamic> row, {
    required Map<String, String> raceNames,
    required Map<String, String> subraceNames,
    required Map<String, String> classNames,
    required Map<String, String> backgroundNames,
    required Map<String, String> alignmentNames,
    Map<String, String> subclassNames = const {},
    List<CharacterSkillRow> skills = const [],
    List<CharacterClassFeature> classFeatures = const [],
    List<MagicalTinkeringProperty> magicalTinkeringActiveProperties = const [],
    List<KnownInfusion> knownInfusions = const [],
    List<CharacterRacialTrait> racialTraits = const [],
    List<CharacterClassChoice> classChoices = const [],
    List<String> raceSkillChoiceNames = const [],
    List<String> raceToolChoiceNames = const [],
    List<String> toolProficiencyNames = const [],
    List<String> knownLanguageNames = const [],
    List<CharacterSpellEntry> spells = const [],
    List<CharacterSpellSlot> spellSlots = const [],
    List<String> knownInvocationNames = const [],
    List<String> featNames = const [],
    List<CharacterFeatSummary> feats = const [],
    List<CharacterInventoryItem> inventory = const [],
    List<CharacterAdventure> adventures = const [],
    PactWeaponOption? pactWeapon,
    int? speed,
  }) {
    final raceId = row['race_id'];
    final subraceId = row['subrace_id'];
    final backgroundId = row['background_id'];
    final alignmentId = row['alignment_id'];
    final parsedClasses = parseClasses(
      row,
      classNames: classNames,
      subclassNames: subclassNames,
    );

    return CharacterDetail(
      id: row['id'] as String,
      name: row['name'] as String,
      edition: editionOf(row),
      portraitUrl: row['portrait_url'] as String?,
      raceName: raceId != null ? raceNames[raceId.toString()] : null,
      raceId: raceId is num ? raceId.toInt() : null,
      subraceName: subraceId != null
          ? subraceNames[subraceId.toString()]
          : null,
      subraceId: subraceId is num ? subraceId.toInt() : null,
      lineageId: row['lineage_id'] is num
          ? (row['lineage_id'] as num).toInt()
          : null,
      raceCustomText: row['race_custom_text'] as String?,
      backgroundName: backgroundId != null
          ? backgroundNames[backgroundId.toString()]
          : null,
      backgroundCustomText: row['background_custom_text'] as String?,
      alignmentName: alignmentId != null
          ? alignmentNames[alignmentId.toString()]
          : null,
      alignmentId: alignmentId is num ? alignmentId.toInt() : null,
      classes: parsedClasses,
      classChoices: classChoices,
      raceSkillChoiceNames: raceSkillChoiceNames,
      raceToolChoiceNames: raceToolChoiceNames,
      currentHp: (row['current_hp'] as num?)?.toInt() ?? 0,
      maxHp: (row['max_hp'] as num?)?.toInt() ?? 0,
      temporaryHp: (row['temporary_hp'] as num?)?.toInt() ?? 0,
      isDead: (row['is_dead'] as bool?) ?? false,
      isArchived: (row['is_archived'] as bool?) ?? false,
      inspiration: (row['inspiration'] as bool?) ?? false,
      // Lecture tolérante (clé inconnue ignorée, colonne absente = vide) —
      // le cache drift stocke la ligne PostgREST brute : un ancien cache sans
      // `conditions` donne simplement une liste vide.
      conditions: ConditionType.parse(row['conditions']),
      unknownConditionKeys: ConditionType.unknownKeys(row['conditions']),
      // Défaut `0` si absente/`null` (même discipline défensive que
      // [edition] pour une ligne cachée écrite avant l'introduction de cette
      // colonne, voir la doc de classe de `CharacterDetail.armorClassBonus`).
      armorClassBonus: (row['armor_class_bonus'] as num?)?.toInt() ?? 0,
      // Défaut `WeaponSlot.principal` si absente/`null`/valeur inconnue —
      // même discipline défensive que [armorClassBonus]/[edition] ci-dessus,
      // voir la doc de classe de `CharacterDetail.activeWeaponSlot`.
      activeWeaponSlot:
          WeaponSlot.fromValue(row['active_weapon_slot'] as String?) ??
          WeaponSlot.principal,
      speed: speed,
      shareToken: row['share_token'] as String?,
      abilityScores: parseAbilityScores(row),
      skills: skills,
      classFeatures: classFeatures,
      magicalTinkeringActiveProperties: magicalTinkeringActiveProperties,
      knownInfusions: knownInfusions,
      racialTraits: racialTraits,
      armorProficiencyNames: mergeArmorProficiencyNames(parsedClasses),
      weaponProficiencyNames: mergeWeaponProficiencyNames(parsedClasses),
      toolProficiencyNames: toolProficiencyNames,
      knownLanguageNames: knownLanguageNames,
      spells: spells,
      spellSlots: spellSlots,
      pactSpellSlot: parsePactSpellSlot(row),
      knownInvocationNames: knownInvocationNames,
      featNames: featNames,
      feats: feats,
      pactWeapon: pactWeapon,
      currencyGp: (row['currency_gp'] as num?)?.toInt() ?? 0,
      currencyPp: (row['currency_pp'] as num?)?.toInt() ?? 0,
      currencyEp: (row['currency_ep'] as num?)?.toInt() ?? 0,
      currencySp: (row['currency_sp'] as num?)?.toInt() ?? 0,
      currencyCp: (row['currency_cp'] as num?)?.toInt() ?? 0,
      inventory: inventory,
      sexe: (row['sexe'] as String?) ?? '',
      age: (row['age'] as String?) ?? '',
      height: (row['height'] as String?) ?? '',
      weight: (row['weight'] as String?) ?? '',
      eyes: (row['eyes'] as String?) ?? '',
      skin: (row['skin'] as String?) ?? '',
      hair: (row['hair'] as String?) ?? '',
      appearanceText: (row['appearance_text'] as String?) ?? '',
      traitsText: (row['traits_text'] as String?) ?? '',
      idealsText: (row['ideals_text'] as String?) ?? '',
      bondsText: (row['bonds_text'] as String?) ?? '',
      flawsText: (row['flaws_text'] as String?) ?? '',
      backstoryText: (row['backstory_text'] as String?) ?? '',
      alliesText: (row['allies_text'] as String?) ?? '',
      featuresText: (row['features_text'] as String?) ?? '',
      treasureText: (row['treasure_text'] as String?) ?? '',
      adventures: adventures,
      galleryPhotos: parseGalleryPhotos(row),
      journalEntries: parseJournalEntries(row),
    );
  }
}
