import '../../../core/rules/spell_status.dart';
import '../../../core/utils/french_text_normalizer.dart';
import '../../characters/domain/character_class_feature.dart';
import '../../characters/domain/character_detail.dart';
import '../../characters/domain/character_detail_class_row.dart';
import '../../characters/domain/character_gallery_photo.dart';
import '../../characters/domain/character_inventory_item.dart';
import '../../characters/domain/character_journal_entry.dart';
import '../../characters/domain/character_skill_row.dart';
import '../../characters/domain/currency_kind.dart';
import '../../characters/domain/character_spell_entry.dart';
import '../../characters/domain/character_spell_slot.dart';
import '../../characters/domain/class_feature_use_rules.dart';
import '../../characters/domain/condition_type.dart';
import '../../characters/domain/custom_armor_properties.dart';
import '../../characters/domain/prepared_spells_limit.dart';
import '../../characters/domain/spell_duration.dart';
import '../../characters/domain/spell_grant_source.dart';
import '../../characters/domain/weapon_slot.dart';
import 'shared_character_skill_catalog.dart';

/// Convertit le jsonb renvoyé par `public.get_shared_character(p_token)`
/// (dépôt web, `supabase/migrations/20260908090000_add_character_share_token.sql`
/// et ses migrations de suivi `093000`/`094500`/`100000`/`103000`) en
/// [CharacterDetail] — le même modèle déjà utilisé par la fiche personnage
/// authentifiée (`features/characters/data/character_repository.dart
/// ::fetchCharacterDetail`), pour réutiliser telles quelles les cartes/
/// calculateurs déjà validés de cet onglet (grille de caractéristiques,
/// jets de sauvegarde, sorts groupés par niveau, inventaire...) plutôt que
/// de dupliquer toute la présentation pour ce second modèle.
///
/// [json] est le `Map<String, dynamic>` renvoyé tel quel par
/// `SupabaseClient.rpc('get_shared_character', params: {'p_token': token})`
/// — jamais `null` en entrée (l'appelant, `CharacterSharingRepository
/// .fetchSharedCharacter`, traite déjà un résultat RPC `null` comme "aucun
/// personnage partagé sous ce token" avant d'appeler cette fonction).
///
/// Écarts assumés avec [CharacterDetail] tel que rempli par la fiche
/// authentifiée (voir le commentaire d'en-tête de la migration
/// `20260908090000` côté dépôt web pour le rationale complet de ces
/// exclusions) :
/// - [CharacterDetail.adventures] : toujours vide. `get_shared_character`
///   n'inclut jamais `character_campaigns`/`stories` (fuite d'information
///   vers un lecteur anonyme, hors périmètre de "montrer la fiche") — la vue
///   partagée n'affiche donc jamais la carte "Aventures", contrairement à la
///   fiche authentifiée.
/// - [CharacterDetail.skills] : reconstruit à partir des 18 compétences
///   D&D 5e (voir [SharedCharacterSkillCatalog]), le RPC ne renvoyant que les
///   compétences effectivement maîtrisées (voir sa doc de classe).
/// - [CharacterDetail.racialTraits]/[CharacterDetail.feats] (ajoutés à
///   `CharacterDetail` pour les cartes "TRAITS RACIAUX"/"DONS" de l'onglet
///   "Aptitudes", audit chef de projet) : `get_shared_character`/
///   `get_group_member_character` (dépôt web) ne renvoient à ce jour AUCUNE
///   des données nécessaires (`races.traits`/`subraces.traits`,
///   `character_feats` + descriptions) — ces deux champs restent donc à leur
///   défaut (liste vide) ici, les deux cartes ne s'affichent jamais sur la
///   vue partagée/vue d'un membre du groupe, contrairement à la fiche du
///   propriétaire. **Gap backend connu, signalé au chef de projet plutôt que
///   deviné** : combler ce manque nécessite d'étendre les RPC côté dépôt web
///   (hors périmètre de ce dépôt), pas une correction côté mapper.
///
/// [CharacterDetail.galleryPhotos]/[CharacterDetail.journalEntries] sont, eux,
/// bien renvoyés par le RPC (`photos`/`journal_entries`, ajoutés par
/// `20260909180000_add_photos_journal_to_shared_character.sql`) : la galerie
/// et le journal de campagne sont visibles dans la vue en lecture seule, au
/// même titre que les 9 champs *_text déjà exposés.
CharacterDetail mapSharedCharacterJson(Map<String, dynamic> json) {
  final character = _mapOf(json['character']) ?? const {};
  final classes = _listOfMaps(json['classes']);

  return CharacterDetail(
    id: character['id'] as String? ?? '',
    name: character['name'] as String? ?? '',
    portraitUrl: character['portrait_url'] as String?,
    raceName: character['race_name'] as String?,
    subraceName: character['subrace_name'] as String?,
    raceCustomText: character['race_custom_text'] as String?,
    backgroundName: character['background_name'] as String?,
    alignmentName: character['alignment_name'] as String?,
    classes: [for (final row in classes) _mapClassRow(row)],
    currentHp: _asInt(character['current_hp']),
    maxHp: _asInt(character['max_hp']),
    temporaryHp: _asInt(character['temporary_hp']),
    isDead: character['is_dead'] == true,
    inspiration: character['inspiration'] == true,
    // P6 : `characters.conditions` (incluse dans le JSON de
    // `build_character_sheet_json`) — lecture tolérante, absente d'un ancien
    // payload = aucune condition.
    conditions: ConditionType.parse(character['conditions']),
    speed: character['race_speed'] is num
        ? (character['race_speed'] as num).toInt()
        : null,
    // `armor_class_bonus` : voir la doc de classe de
    // `CharacterDetail.armorClassBonus`. Repli à 0 si absent de la réponse
    // RPC (version antérieure du RPC côté dépôt web pas encore mise à jour
    // pour exposer cette colonne) — même garde défensive que
    // [inspiration]/[isDead] ci-dessus pour un ancien payload.
    armorClassBonus: character['armor_class_bonus'] is num
        ? (character['armor_class_bonus'] as num).toInt()
        : 0,
    // `active_weapon_slot` (ticket Project #7 #369) : repli
    // `WeaponSlot.principal` si absent de la réponse RPC — gap backend connu
    // (`build_shared_character_json`, dépôt web, n'expose pas encore cette
    // colonne au moment de ce ticket, voir la doc de classe de
    // `CharacterDetail.activeWeaponSlot`), même garde défensive que
    // [armorClassBonus]/[inspiration] ci-dessus pour un ancien payload RPC.
    activeWeaponSlot:
        WeaponSlot.fromValue(character['active_weapon_slot'] as String?) ??
        WeaponSlot.principal,
    abilityScores: _mapAbilityScores(json['ability_scores']),
    skills: _mapSkills(json['skill_proficiencies']),
    // Tri alphabétique (demande utilisateur, 2026-10-03), même règle que
    // `character_repository.dart::_mapCharacterDetailPayload` côté fiche du
    // propriétaire — cohérence entre les deux vues de la même donnée.
    classFeatures: _mapClassFeatures(json)
      ..sort((a, b) => FrenchTextNormalizer.compare(a.name, b.name)),
    armorProficiencyNames: _mergedProficiencyNames(
      classes,
      'armor_proficiencies',
    ),
    weaponProficiencyNames: _mergedProficiencyNames(
      classes,
      'weapon_proficiencies',
    ),
    toolProficiencyNames: [
      for (final row in _listOfMaps(json['tool_proficiencies']))
        _toolLabel(row),
    ],
    knownLanguageNames: [
      for (final row in _listOfMaps(json['languages']))
        if (row['language_name'] is String) row['language_name'] as String,
    ],
    spells: _mapSpellsWithGrants(json),
    spellSlots: [
      for (final row in _listOfMaps(json['spell_slots']))
        _mapSpellSlot(row, isPact: false),
    ],
    pactSpellSlot: _firstPactSlot(json['pact_slots']),
    currencyGp: _asInt(character['currency_gp']),
    currencyPp: _asInt(character['currency_pp']),
    currencyEp: _asInt(character['currency_ep']),
    currencySp: _asInt(character['currency_sp']),
    currencyCp: _asInt(character['currency_cp']),
    inventory: [
      for (final row in _listOfMaps(json['inventory'])) _mapInventoryItem(row),
    ],
    sexe: character['sexe'] as String? ?? '',
    age: character['age'] as String? ?? '',
    height: character['height'] as String? ?? '',
    weight: character['weight'] as String? ?? '',
    eyes: character['eyes'] as String? ?? '',
    skin: character['skin'] as String? ?? '',
    hair: character['hair'] as String? ?? '',
    appearanceText: character['appearance_text'] as String? ?? '',
    traitsText: character['traits_text'] as String? ?? '',
    idealsText: character['ideals_text'] as String? ?? '',
    bondsText: character['bonds_text'] as String? ?? '',
    flawsText: character['flaws_text'] as String? ?? '',
    backstoryText: character['backstory_text'] as String? ?? '',
    alliesText: character['allies_text'] as String? ?? '',
    featuresText: character['features_text'] as String? ?? '',
    treasureText: character['treasure_text'] as String? ?? '',
    // adventures : jamais renvoyé par get_shared_character, voir la doc de
    // classe de cette fonction ci-dessus — reste au défaut (liste vide).
    galleryPhotos: _mapGalleryPhotos(json['photos']),
    journalEntries: _mapJournalEntries(json['journal_entries']),
  );
}

/// Tri du plus récent au plus ancien — même règle que
/// `CharacterDetailRowMapper.parseGalleryPhotos` côté fiche authentifiée
/// (`jsonb_agg` ne garantit aucun ordre côté RPC, voir la doc de classe de
/// cette fonction-là).
List<CharacterGalleryPhoto> _mapGalleryPhotos(dynamic raw) {
  final photos = <CharacterGalleryPhoto>[];
  for (final row in _listOfMaps(raw)) {
    final id = row['id'] as String?;
    final url = row['url'] as String?;
    final createdAt = DateTime.tryParse(row['created_at'] as String? ?? '');
    if (id == null || url == null || createdAt == null) continue;
    photos.add(CharacterGalleryPhoto(id: id, url: url, createdAt: createdAt));
  }
  photos.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return photos;
}

/// Même règle que [_mapGalleryPhotos].
List<CharacterJournalEntry> _mapJournalEntries(dynamic raw) {
  final entries = <CharacterJournalEntry>[];
  for (final row in _listOfMaps(raw)) {
    final id = row['id'] as String?;
    final body = row['body'] as String?;
    final createdAt = DateTime.tryParse(row['created_at'] as String? ?? '');
    if (id == null || body == null || createdAt == null) continue;
    entries.add(
      CharacterJournalEntry(id: id, body: body, createdAt: createdAt),
    );
  }
  entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return entries;
}

Map<String, dynamic>? _mapOf(dynamic value) =>
    value is Map<String, dynamic> ? value : null;

List<Map<String, dynamic>> _listOfMaps(dynamic value) {
  if (value is! List) return const [];
  return [
    for (final item in value)
      if (item is Map<String, dynamic>) item,
  ];
}

int _asInt(dynamic value) => value is num ? value.toInt() : 0;

CharacterDetailClassRow _mapClassRow(Map<String, dynamic> row) {
  return CharacterDetailClassRow(
    classId: row['class_id'],
    className: row['class_name'] as String? ?? 'Classe',
    level: _asInt(row['level']),
    isPrimary: row['is_primary'] == true,
    savingThrowProficiencies: _stringList(row['saving_throw_proficiencies']),
    hitDie: row['hit_die'] is num ? (row['hit_die'] as num).toInt() : null,
    hitDiceSpent: _asInt(row['hit_dice_spent']),
    armorProficiencies: _stringList(row['armor_proficiencies']),
    weaponProficiencies: _stringList(row['weapon_proficiencies']),
  );
}

List<String> _stringList(dynamic value) {
  if (value is! List) return const [];
  return value.whereType<String>().toList(growable: false);
}

/// Fusionne les tokens de maîtrise ([field], 'armor_proficiencies' ou
/// 'weapon_proficiencies') de toutes les classes, dédupliqués — même
/// principe que `character_detail_row_mapper.dart::mergeArmorProficiencyNames`/
/// `mergeWeaponProficiencyNames` côté fiche authentifiée, mais sans la
/// restriction "classe principale d'abord puis tokens RAW de multiclassage
/// pour les secondaires" : `get_shared_character` renvoie déjà directement
/// les tokens de CHAQUE classe telle quelle (`cl.armor_proficiencies`/
/// `cl.weapon_proficiencies`, sans distinction primaire/secondaire), donc
/// une simple union suffit ici.
List<String> _mergedProficiencyNames(
  List<Map<String, dynamic>> classes,
  String field,
) {
  final merged = <String>{};
  for (final row in classes) {
    merged.addAll(_stringList(row[field]));
  }
  return merged.toList(growable: false);
}

Map<String, int> _mapAbilityScores(dynamic value) {
  final result = <String, int>{};
  for (final row in _listOfMaps(value)) {
    final abilityId = row['ability_id'] as String?;
    final score = row['score'];
    if (abilityId != null && score is num) {
      result[abilityId] = score.toInt();
    }
  }
  return result;
}

/// Reconstruit les 18 [CharacterSkillRow] (voir la doc de classe de
/// [mapSharedCharacterJson]) : une ligne par compétence de
/// [SharedCharacterSkillCatalog], 'aucune' par défaut, écrasée par la
/// maîtrise réelle si [value] porte une ligne pour ce nom de compétence.
/// [CharacterSkillRow.id] n'est ici qu'un entier synthétique (index+1) —
/// jamais un vrai `skills.id` : vérifié qu'aucun appelant
/// (`SkillBonusCalculator`/`CharacterSkillsCard`) ne s'en sert pour autre
/// chose qu'un affichage/une clé de widget (voir leur documentation).
List<CharacterSkillRow> _mapSkills(dynamic value) {
  final proficiencyByName = <String, String>{};
  for (final row in _listOfMaps(value)) {
    final name = row['skill_name'] as String?;
    final proficiency = row['proficiency'] as String?;
    if (name != null && proficiency != null) {
      proficiencyByName[name] = proficiency;
    }
  }

  final result = <CharacterSkillRow>[];
  var index = 0;
  SharedCharacterSkillCatalog.abilityKeyBySkillName.forEach((name, abilityKey) {
    index++;
    result.add(
      CharacterSkillRow(
        id: index,
        name: name,
        abilityId: abilityKey,
        proficiency: proficiencyByName[name] ?? 'aucune',
      ),
    );
  });
  return result;
}

/// Mêmes totaux et même regroupement que la fiche du propriétaire
/// (`ClassFeatureUseRules`, ticket Nexus #444). Le serveur n'indique pas la
/// classe de chaque aptitude : elle est retrouvée par son nom parmi les classes
/// du personnage, sans ambiguïté puisqu'il n'envoie aucune aptitude de
/// sous-classe (le « Conduit divin » du Paladin en est une).
List<CharacterClassFeature> _mapClassFeatures(Map<String, dynamic> json) {
  final levelByClassName = <String, int>{
    for (final row in _listOfMaps(json['classes']))
      if (row['class_name'] case final String name) name: _asInt(row['level']),
  };
  return ClassFeatureUseRules.collapseTiers([
    for (final row in _listOfMaps(json['class_features']))
      () {
        final className = ClassFeatureUseRules.classNameFor(
          row['name'] as String? ?? '',
          levelByClassName.keys,
        );
        return (
          className: className,
          feature: _mapClassFeature(
            row,
            className: className,
            classLevel: levelByClassName[className] ?? 0,
          ),
        );
      }(),
  ]);
}

CharacterClassFeature _mapClassFeature(
  Map<String, dynamic> row, {
  required String? className,
  required int classLevel,
}) {
  final uses = ClassFeatureUseRules.usesAt(
    className: className,
    name: row['name'] as String?,
    level: classLevel,
    staticMax: row['uses_max'] is num ? (row['uses_max'] as num).toInt() : null,
  );
  final usesMax = uses.max;
  final usesRemaining = row['uses_remaining'] is num
      ? (row['uses_remaining'] as num).toInt()
      : null;

  return CharacterClassFeature(
    id: _asInt(row['id']),
    name: row['name'] as String? ?? 'Aptitude',
    level: _asInt(row['level']),
    usesMax: usesMax,
    usesRemaining: usesMax == null || usesRemaining == null
        ? null
        : CharacterClassFeature.clampRemaining(usesRemaining, usesMax),
    isUnlimited: uses.unlimited,
    restType: row['rest_type'] as String?,
    description: row['description'] as String? ?? '',
  );
}

String _toolLabel(Map<String, dynamic> row) {
  final customText = row['custom_text'] as String?;
  if (customText != null && customText.trim().isNotEmpty) {
    return customText;
  }
  return row['tool_name'] as String? ?? 'Outil';
}

/// Sorts de `spells` (lignes `character_spells`) fusionnés avec
/// `subclass_spells` (sorts toujours préparés accordés par une sous-classe,
/// déjà filtrés par niveau de classe côté RPC) — même règle que la fiche du
/// propriétaire : un sort déjà choisi ET accordé n'apparaît qu'une fois,
/// marqué accordé ; un sort accordé sans ligne `character_spells` est ajouté
/// (`isPersisted: false`).
List<CharacterSpellEntry> _mapSpellsWithGrants(Map<String, dynamic> json) {
  final classNameById = <int, String>{
    for (final row in _listOfMaps(json['classes']))
      _asInt(row['class_id']): row['class_name'] as String? ?? '',
  };
  final grants = <int, SpellGrantSource>{};
  final grantRows = <int, Map<String, dynamic>>{};
  for (final row in _listOfMaps(json['subclass_spells'])) {
    final spellId = _asInt(row['spell_id']);
    grants.putIfAbsent(
      spellId,
      () => SpellGrantSource.forClassName(
        classNameById[_asInt(row['class_id'])] ?? '',
      ),
    );
    grantRows.putIfAbsent(spellId, () => row);
  }

  // Même dérivation que la fiche du propriétaire
  // (`CharacterSpellRowMapper.toCharacterSpellEntries`) : un sort d'une
  // classe à sorts connus ne se prépare pas. `source_class_id` n'est lu que
  // s'il est renvoyé par le RPC (contenu non vérifiable depuis ce dépôt) ;
  // absent, chaque sort est d'origine inconnue et la règle retombe sur les
  // classes du personnage (`json['classes']`).
  final classes = [
    for (final row in _listOfMaps(json['classes'])) _mapClassRow(row),
  ];
  final sourceClassIds = <int, Set<int>>{};
  for (final row in _listOfMaps(json['spells'])) {
    final sourceClassId = row['source_class_id'];
    if (sourceClassId is num) {
      sourceClassIds
          .putIfAbsent(_asInt(row['spell_id']), () => {})
          .add(sourceClassId.toInt());
    }
  }
  bool requiresPreparation(Map<String, dynamic> row) =>
      PreparedSpellsLimit.spellRequiresPreparation(
        classes: classes,
        sourceClassIds: sourceClassIds[_asInt(row['spell_id'])] ?? const {},
      );

  final result = <CharacterSpellEntry>[];
  final seen = <int>{};
  for (final row in _listOfMaps(json['spells'])) {
    final rowSourceClassIds =
        sourceClassIds[_asInt(row['spell_id'])] ?? const {};
    final entry = _mapSpell(
      row,
      requiresPreparation: requiresPreparation(row),
      sourceClassIds: rowSourceClassIds,
    );
    seen.add(entry.id);
    final grant = grants[entry.id];
    result.add(
      grant == null
          ? entry
          : _mapSpell(
              row,
              grantSource: grant,
              status: SpellStatus.prepared,
              requiresPreparation: requiresPreparation(row),
              sourceClassIds: rowSourceClassIds,
            ),
    );
  }
  for (final entry in grantRows.entries) {
    if (seen.contains(entry.key)) continue;
    result.add(
      _mapSpell(
        entry.value,
        grantSource: grants[entry.key],
        status: SpellStatus.prepared,
        isPersisted: false,
        requiresPreparation: requiresPreparation(entry.value),
        sourceClassIds: sourceClassIds[entry.key] ?? const {},
      ),
    );
  }
  return result;
}

CharacterSpellEntry _mapSpell(
  Map<String, dynamic> row, {
  SpellGrantSource? grantSource,
  SpellStatus? status,
  bool isPersisted = true,
  bool requiresPreparation = true,
  Set<int> sourceClassIds = const {},
}) {
  return CharacterSpellEntry(
    id: _asInt(row['spell_id']),
    name: row['spell_name'] as String? ?? 'Sort',
    level: _asInt(row['level']),
    school: row['school'] as String? ?? '',
    status: status ?? SpellStatus.fromValue(row['status'] as String?),
    castingTime: row['casting_time'] as String? ?? '',
    range: row['range'] as String? ?? '',
    // `build_character_sheet_json` n'expose pas encore cette colonne :
    // absente, retombe sur `null` (pas de ligne « Déclencheur » affichée) —
    // même repli que `ritual`/`spellDuration` ci-dessous.
    reactionTrigger: row['reaction_trigger'] as String?,
    components: _mapOf(row['components']) ?? const {},
    duration: row['duration'] as String? ?? '',
    concentration: row['concentration'] == true,
    // `build_character_sheet_json` n'expose pas encore ces colonnes : absentes,
    // elles retombent sur « pas un rituel » et « durée inconnue ».
    ritual: row['ritual'] == true,
    spellDuration: SpellDuration.fromColumns(
      kind: row['duration_kind'],
      value: row['duration_value'],
      unit: row['duration_unit'],
      concentration: row['concentration'] == true,
    ),
    description: row['description'] as String? ?? '',
    grantSource: grantSource,
    isPersisted: isPersisted,
    requiresPreparation: requiresPreparation,
    // Vue partagée (lecture seule, jamais de bascule de préparation) : la
    // ventilation par classe de `PreparedSpellsLimit.limitsByClass` n'est
    // pas affichée ici à ce jour (voir la doc de classe de ce fichier), mais
    // reporté tel quel pour rester cohérent avec la fiche du propriétaire
    // si un futur écran venait à en avoir besoin.
    sourceClassIds: sourceClassIds,
    // Renvoyé par le RPC depuis l'ajout du compteur de sort inné ; absent
    // (réponse d'une version antérieure) ou inexploitable : 0, usage
    // disponible. Lu ligne par ligne : cette vue produit une entrée par
    // ligne `character_spells`.
    innateUsesSpent: switch (row['innate_uses_spent']) {
      final num value when value > 0 => value.toInt(),
      _ => 0,
    },
  );
}

CharacterSpellSlot _mapSpellSlot(
  Map<String, dynamic> row, {
  required bool isPact,
}) {
  return CharacterSpellSlot(
    level: _asInt(row['slot_level']),
    total: _asInt(row['slots_total']),
    used: _asInt(row['slots_used']),
    isPact: isPact,
  );
}

/// `character_pact_slots` porte au plus une ligne par personnage
/// (Occultiste) — même hypothèse que
/// `character_detail_row_mapper.dart::parsePactSpellSlot` côté fiche
/// authentifiée.
CharacterSpellSlot? _firstPactSlot(dynamic value) {
  final rows = _listOfMaps(value);
  if (rows.isEmpty) return null;
  return _mapSpellSlot(rows.first, isPact: true);
}

CharacterInventoryItem _mapInventoryItem(Map<String, dynamic> row) {
  final itemId = row['item_id'] is num ? (row['item_id'] as num).toInt() : null;
  final quantity = _asInt(row['quantity']);
  // Objet personnalisé : `custom_weight` (kg/unité, P7) ; clé absente d'une
  // ancienne réponse -> `null`.
  final weight = itemId != null ? row['weight'] : row['custom_weight'];
  final unitWeight = weight is num ? weight.toDouble() : null;
  final hasKnownWeight = unitWeight != null && quantity > 0;

  final String name;
  if (itemId != null) {
    name = row['item_name'] as String? ?? 'Objet #$itemId';
  } else {
    name = row['custom_name'] as String? ?? 'Objet personnalisé';
  }

  return CharacterInventoryItem(
    id: row['id'] as String? ?? '',
    itemId: itemId,
    name: name,
    category: row['category'] as String?,
    quantity: quantity,
    equipped: row['equipped'] == true,
    totalWeight: hasKnownWeight ? unitWeight * quantity : null,
    unitWeight: unitWeight,
    costAmount: _costAmount(row['cost']),
    description: itemId != null
        ? row['description'] as String?
        : row['custom_description'] as String?,
    rarity: row['rarity'] as String?,
    // Objet personnalisé : `custom_requires_attunement` (P7).
    requiresAttunement: itemId != null
        ? row['requires_attunement'] == true
        : row['custom_requires_attunement'] == true,
    isAttuned: row['is_attuned'] == true,
    consumable: row['consumable'] == true,
    notes: row['notes'] as String?,
    weaponProperties: itemId != null
        ? _mapWeaponProperties(_mapOf(row['weapon_properties']))
        : _mapCustomWeaponProperties(row),
    // Armure/bouclier personnalisé (P7) : mêmes propriétés qu'une armure du
    // catalogue, pour que la CA de la fiche partagée soit identique.
    armorProperties: itemId != null
        ? _mapArmorProperties(_mapOf(row['armor_properties']))
        : customArmorPropertiesOf(
            kind: row['custom_kind'] as String?,
            acBase: row['custom_ac_base'] is num
                ? (row['custom_ac_base'] as num).toInt()
                : null,
            armorCategory: row['custom_armor_category'] as String?,
          ),
    // Colonnes P7 (lecture seule), clés absentes d'une ancienne réponse
    // tolérées.
    customKind: itemId == null ? row['custom_kind'] as String? : null,
    magicBonus: itemId == null && row['custom_magic_bonus'] is num
        ? (row['custom_magic_bonus'] as num).toInt()
        : 0,
    customAcBase: itemId == null && row['custom_ac_base'] is num
        ? (row['custom_ac_base'] as num).toInt()
        : null,
    customArmorCategory: itemId == null
        ? row['custom_armor_category'] as String?
        : null,
    customRequiresAttunement:
        itemId == null && row['custom_requires_attunement'] == true,
    customWeaponCategory: itemId == null
        ? row['custom_weapon_category'] as String?
        : null,
    customWeaponRange: itemId == null
        ? row['custom_weapon_range'] as String?
        : null,
    // Surcharge de prix (spec du prix d'un objet modifiable) : exposée par
    // `build_character_sheet_json` indépendamment de `item_id`, même règle
    // que côté fiche authentifiée (`CharacterInventoryRowMapper`).
    priceOverrideAmount: row['price_override_amount'] is num
        ? row['price_override_amount'] as num
        : null,
    priceOverrideCurrency: currencyKindFromCode(row['price_override_currency']),
  );
}

/// Équivalent de [_mapWeaponProperties] pour un objet personnalisé "Arme"
/// (`custom_damage_dice`/`custom_damage_type`/`custom_properties`, colonnes
/// directes sur `character_inventory` plutôt qu'une relation
/// `weapon_properties` jointe par `item_id`) — voir
/// `CharacterInventoryRowMapper.parseCustomWeaponProperties` côté fiche
/// authentifiée, même règle de résolution dupliquée ici (RPC à plat, pas la
/// même forme de ligne).
CharacterInventoryWeaponProperties? _mapCustomWeaponProperties(
  Map<String, dynamic> row,
) {
  final damageDice = row['custom_damage_dice'] as String?;
  final damageType = row['custom_damage_type'] as String?;
  if (damageDice == null && damageType == null) return null;

  final properties = row['custom_properties'];
  return CharacterInventoryWeaponProperties(
    damageDice: damageDice,
    damageType: damageType,
    properties: properties is List
        ? properties.whereType<String>().toList()
        : const [],
  );
}

double? _costAmount(dynamic raw) {
  if (raw is! Map) return null;
  final amount = raw['amount'];
  return amount is num ? amount.toDouble() : null;
}

CharacterInventoryWeaponProperties? _mapWeaponProperties(
  Map<String, dynamic>? raw,
) {
  // `jsonb_build_object(...)` du RPC produit toujours un objet, même quand
  // aucune ligne `weapon_properties` ne correspond (les valeurs sont alors
  // toutes `null`, jamais l'objet entier) : `damage_dice` sert de sentinelle
  // "aucune arme" — même garde que `damage_type`/`properties` vides
  // simultanément, ceinture et bretelles plutôt qu'une seule condition.
  if (raw == null) return null;
  final hasContent =
      raw['damage_dice'] != null ||
      raw['damage_type'] != null ||
      (raw['properties'] is List && (raw['properties'] as List).isNotEmpty);
  if (!hasContent) return null;

  final properties = raw['properties'];
  final range = _mapOf(raw['range']);

  return CharacterInventoryWeaponProperties(
    damageDice: raw['damage_dice'] as String?,
    damageType: raw['damage_type'] as String?,
    properties: properties is List
        ? properties.whereType<String>().toList()
        : const [],
    rangeNormal: (range?['normal'] as num?)?.toDouble(),
    rangeMax: (range?['max'] as num?)?.toDouble(),
  );
}

CharacterInventoryArmorProperties? _mapArmorProperties(
  Map<String, dynamic>? raw,
) {
  if (raw == null) return null;
  final acBase = raw['ac_base'];
  if (acBase is! num) return null;

  return CharacterInventoryArmorProperties(
    acBase: acBase.toInt(),
    acDexBonus: raw['ac_dex_bonus'] as String? ?? 'aucun',
    strengthRequirement: (raw['strength_requirement'] as num?)?.toInt(),
    stealthDisadvantage: raw['stealth_disadvantage'] == true,
  );
}
