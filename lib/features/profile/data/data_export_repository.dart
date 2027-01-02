import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../characters/data/character_repository.dart';
import '../../characters/domain/character_detail.dart';
import '../../characters/domain/character_inventory_item.dart';
import '../../characters/domain/condition_type.dart';
import '../../groups/data/group_repository.dart';
import '../../groups/domain/group_summary.dart';

/// Passerelle "Export de mes données" (sheet
/// `presentation/widgets/export_data_sheet.dart`, tuile "Export de mes
/// données" de `presentation/profile_privacy_screen.dart`).
///
/// Volontairement une abstraction **dédiée**, plutôt qu'une méthode ajoutée
/// à `CharacterRepository` (`features/characters/data/character_repository.dart`,
/// déjà plus de 2000 lignes) : cette fonctionnalité n'a rien d'un accès
/// "personnage par personnage" habituel de ce dépôt (aucun écran ne
/// l'affiche, elle n'a pas besoin de connaître le cache hors-ligne de la
/// fiche personnage), et vit naturellement à côté du reste de
/// `features/profile/` (même feature que le reste de la tâche
/// "Confidentialité et données"). Elle **consomme** [CharacterRepository]
/// (déjà l'abstraction responsable de toute lecture de personnage) et
/// [GroupRepository] (déjà l'abstraction responsable de toute lecture de
/// groupe/note de groupe) plutôt que de dupliquer leurs requêtes PostgREST.
///
/// Abstraction (plutôt qu'une classe concrète directement injectée) pour
/// permettre aux tests de fournir un double sans jamais toucher à
/// `Supabase.instance.client`/au système de fichiers réel — même principe
/// que `AuthRepository`/`CharacterRepository`.
abstract class DataExportRepository {
  /// Récupère tous les personnages du joueur connecté (déjà résolus, y
  /// compris inventaire/sorts/histoire) via [CharacterRepository], son
  /// profil de compte (pseudo/avatar/e-mail, déjà résolus par la session
  /// Supabase Auth courante), ses groupes rejoints et, pour chacun d'eux,
  /// toutes les entrées de son carnet de notes personnel (via
  /// [GroupRepository.fetchGroupNoteEntries]) ; assemble un unique JSON,
  /// l'écrit dans un fichier temporaire, et retourne son chemin.
  ///
  /// Exclu volontairement de cet export (registre d'audit RGPD, décision
  /// chef de projet B1) : les signalements de bug (`bug_reports`), déjà
  /// publiés sur GitHub (voir `features/bug_report/`), sont hors périmètre
  /// de cet export.
  ///
  /// **Toujours des données réseau fraîches, jamais le cache local**
  /// (décision chef de projet, tâche "Confidentialité et données") : chaque
  /// personnage est relu via [CharacterRepository.fetchCharacterDetail],
  /// dont la stratégie est déjà "réseau d'abord" (voir sa documentation de
  /// classe) — un éventuel repli sur le cache ne peut donc survenir qu'en
  /// cas d'échec réseau complet pour ce personnage précis, jamais par
  /// choix. L'appelant (`export_data_sheet.dart`) vérifie de toute façon la
  /// connectivité *avant* d'appeler cette méthode (même garde que les
  /// autres écritures/lectures réseau de ce dépôt), ce qui rend ce repli un
  /// cas resté théorique en pratique.
  ///
  /// Propage telle quelle toute exception levée par [CharacterRepository]/
  /// [GroupRepository] (`CharacterFailure`/`GroupFailure` ou autre) —
  /// l'appelant n'affiche de toute façon qu'un message générique fixe quel
  /// que soit le détail de l'échec (spec direction-artistique de la tâche),
  /// même principe que `report_bug_sheet.dart`/`_genericErrorMessage`.
  Future<String> exportMyData();
}

class LocalFileDataExportRepository implements DataExportRepository {
  LocalFileDataExportRepository(
    this._characterRepository,
    this._groupRepository,
    this._client,
  );

  final CharacterRepository _characterRepository;
  final GroupRepository _groupRepository;

  /// Utilisé uniquement pour lire `auth.currentUser` (pseudo/avatar/e-mail
  /// déjà résolus par la session en cours, voir [_profileToJson]) — jamais
  /// pour une requête PostgREST/Storage, contrairement aux autres
  /// `Supabase*Repository` de ce dépôt qui injectent le même type pour un
  /// usage plus large.
  final SupabaseClient _client;

  @override
  Future<String> exportMyData() async {
    final summaries = await _characterRepository.fetchCharacters();

    final characters = <Map<String, dynamic>>[];
    for (final summary in summaries) {
      final detail = await _characterRepository.fetchCharacterDetail(
        summary.id,
      );
      characters.add(_characterDetailToJson(detail));
    }

    final groupSummaries = await _groupRepository.fetchMyGroups();
    // `GroupSummary.memberCount` est best-effort (voir sa doc) : retombe
    // silencieusement à 0 si la RPC `api_v1.my_groups_overview` échoue, ce
    // qui est acceptable pour un badge d'écran mais pas pour ce document
    // figé téléchargé par le joueur. `fetchGroupMemberCounts` relit donc le
    // même agrégat via un chemin qui propage l'échec (comme documenté par
    // `exportMyData`, toute exception fait échouer l'export entier plutôt
    // que de produire un JSON silencieusement faux).
    final memberCounts = await _groupRepository.fetchGroupMemberCounts();
    final groups = <Map<String, dynamic>>[];
    for (final group in groupSummaries) {
      groups.add(await _groupSummaryToJson(group, memberCounts[group.id] ?? 0));
    }

    final payload = <String, dynamic>{
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'profile': _profileToJson(),
      'characters': characters,
      'groups': groups,
    };

    // Nom de fichier horodaté — même rationale que les portraits/avatars
    // (`SupabaseCharacterRepository.uploadPortrait`) : évite toute collision
    // si un joueur relance l'export plusieurs fois de suite sans redémarrer
    // l'app (répertoire temporaire jamais nettoyé automatiquement par ce
    // dépôt entre deux exports).
    final directory = await getTemporaryDirectory();
    final file = File(
      '${directory.path}/nexus-jdr-export-'
      '${DateTime.now().millisecondsSinceEpoch}.json',
    );
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(payload),
    );
    return file.path;
  }

  /// Pseudo/avatar/e-mail du compte connecté — tous déjà disponibles sur la
  /// session Supabase Auth en cours (`user_metadata['full_name']`/
  /// `['avatar_url']`, voir `AuthRepository.updateDisplayName`/
  /// `updateAvatar`), jamais une requête réseau séparée.
  Map<String, dynamic> _profileToJson() {
    final user = _client.auth.currentUser;
    final metadata = user?.userMetadata ?? const <String, dynamic>{};
    return {
      'email': user?.email,
      'displayName': metadata['full_name'] as String?,
      'avatarUrl': metadata['avatar_url'] as String?,
    };
  }

  /// Un groupe rejoint, avec la liste complète de son carnet de notes
  /// personnel (`group_journal_entries`) — `notes` est omise plutôt
  /// qu'incluse vide si le joueur n'a jamais rien enregistré pour ce
  /// groupe : un export lu par le joueur gagne à ne pas lister une clé
  /// vide sans information.
  ///
  /// [GroupRepository.fetchGroupNoteEntries] filtre déjà par
  /// `auth.uid() = user_id` côté RLS — contrairement à l'ancien
  /// `fetchGroupNote`, plus besoin de résoudre le personnage du joueur
  /// connecté dans ce groupe (`GroupDetail.currentMember`, une requête
  /// réseau en moins) : un MJ sans personnage (`GroupMember.isGameMaster`)
  /// ou un membre orphelin (`GroupMember.isAwaitingCharacter`) voit donc
  /// systématiquement TOUTES ses entrées dans son export, jamais seulement
  /// la première — point RGPD sensible sur ce module, voir le correctif
  /// F02(a) qui avait déjà dû corriger un trou similaire sur l'ancienne
  /// note unique.
  Future<Map<String, dynamic>> _groupSummaryToJson(
    GroupSummary group,
    int memberCount,
  ) async {
    final json = <String, dynamic>{
      'id': group.id,
      'name': group.name,
      'memberCount': memberCount,
      'founderId': group.founderId,
    };

    final entries = await _groupRepository.fetchGroupNoteEntries(group.id);
    if (entries.isNotEmpty) {
      json['notes'] = [
        for (final entry in entries)
          {
            'id': entry.id,
            'title': entry.title,
            'body': entry.body,
            'createdAt': entry.createdAt.toUtc().toIso8601String(),
          },
      ];
    }

    return json;
  }
}

/// Sérialise un [CharacterDetail] en `Map` JSON-safe — aucune de ces classes
/// domaine n'est `json_serializable` (contrairement au modèle de personnage
/// de `character_creation/`, généré depuis le schéma Supabase) : la plupart
/// sont d'ailleurs de simples classes (pas même `freezed`, voir leur
/// documentation de classe respective, ex. `CharacterInventoryItem`), donc
/// jamais de `toJson()` déjà généré à réutiliser ici. Structure raisonnable
/// pour un export lisible par le joueur, pas un contrat d'API figé.
///
/// Changement de format (ticket Project #7 #341, 12/12/2026) : la clé `xp`
/// a été retirée (suivi XP retiré de l'app mobile) — un export produit par
/// une version antérieure la portait encore, un import/une relecture externe
/// de ce JSON ne doit donc pas en dépendre.
Map<String, dynamic> _characterDetailToJson(CharacterDetail detail) {
  return {
    'id': detail.id,
    'name': detail.name,
    'portraitUrl': detail.portraitUrl,
    'race': {
      'name': detail.raceName,
      'subraceName': detail.subraceName,
      'customText': detail.raceCustomText,
    },
    'backgroundName': detail.backgroundName,
    'alignmentName': detail.alignmentName,
    'classes': [
      for (final classRow in detail.classes)
        {
          'classId': classRow.classId,
          'className': classRow.className,
          'level': classRow.level,
          'isPrimary': classRow.isPrimary,
          'hitDie': classRow.hitDie,
          'savingThrowProficiencies': classRow.savingThrowProficiencies,
        },
    ],
    'totalLevel': detail.totalLevel,
    'currentHp': detail.currentHp,
    'maxHp': detail.maxHp,
    'temporaryHp': detail.temporaryHp,
    // P6 : conditions actives (clés serveur), donnée du joueur.
    'conditions': ConditionType.toStorage(detail.conditions),
    'abilityScores': detail.abilityScores,
    'skills': [
      for (final skill in detail.skills)
        {
          'id': skill.id,
          'name': skill.name,
          'abilityId': skill.abilityId,
          'proficiency': skill.proficiency,
        },
    ],
    'classFeatures': [
      for (final feature in detail.classFeatures)
        {
          'id': feature.id,
          'name': feature.name,
          'level': feature.level,
          'usesMax': feature.usesMax,
          'usesRemaining': feature.usesRemaining,
          'isUnlimited': feature.isUnlimited,
          'restType': feature.restType,
          'description': feature.description,
        },
    ],
    'toolProficiencyNames': detail.toolProficiencyNames,
    'knownLanguageNames': detail.knownLanguageNames,
    'spells': [
      // Seules les lignes réellement stockées (`character_spells`) : les sorts
      // accordés par une sous-classe sont dérivés, pas une donnée du joueur.
      for (final spell in detail.spells.where((spell) => spell.isPersisted))
        {
          'id': spell.id,
          'name': spell.name,
          'level': spell.level,
          'school': spell.school,
          'status': (spell.storedStatus ?? spell.status).value,
          'castingTime': spell.castingTime,
          'range': spell.range,
          'components': spell.components,
          'duration': spell.duration,
          'concentration': spell.concentration,
          'description': spell.description,
        },
    ],
    'spellSlots': [
      for (final slot in detail.spellSlots)
        {'level': slot.level, 'total': slot.total, 'used': slot.used},
    ],
    'currency': {
      'gp': detail.currencyGp,
      'pp': detail.currencyPp,
      'ep': detail.currencyEp,
      'sp': detail.currencySp,
      'cp': detail.currencyCp,
    },
    'inventory': [
      for (final item in detail.inventory) _inventoryItemToJson(item),
    ],
    'appearance': {
      'sexe': detail.sexe,
      'age': detail.age,
      'height': detail.height,
      'weight': detail.weight,
      'eyes': detail.eyes,
      'skin': detail.skin,
      'hair': detail.hair,
    },
    'story': {
      'appearanceText': detail.appearanceText,
      'traitsText': detail.traitsText,
      'idealsText': detail.idealsText,
      'bondsText': detail.bondsText,
      'flawsText': detail.flawsText,
      'backstoryText': detail.backstoryText,
      'alliesText': detail.alliesText,
      'featuresText': detail.featuresText,
      'treasureText': detail.treasureText,
    },
    'adventures': [
      for (final adventure in detail.adventures)
        {
          'characterCampaignId': adventure.characterCampaignId,
          'storyId': adventure.storyId,
          'storyTitle': adventure.storyTitle,
          'storyCoverUrl': adventure.storyCoverUrl,
        },
    ],
  };
}

Map<String, dynamic> _inventoryItemToJson(CharacterInventoryItem item) {
  return {
    'id': item.id,
    'itemId': item.itemId,
    'name': item.name,
    'category': item.category,
    'quantity': item.quantity,
    'equipped': item.equipped,
    'totalWeight': item.totalWeight,
    'unitWeight': item.unitWeight,
    'costAmount': item.costAmount,
    'description': item.description,
    'rarity': item.rarity,
    'requiresAttunement': item.requiresAttunement,
    'consumable': item.consumable,
    'notes': item.notes,
    'customKind': item.customKind,
    'customMagicBonus': item.magicBonus,
    'customAcBase': item.customAcBase,
    'customArmorCategory': item.customArmorCategory,
    'customRequiresAttunement': item.customRequiresAttunement,
    'customWeaponCategory': item.customWeaponCategory,
    'customWeaponRange': item.customWeaponRange,
    'weaponProperties': item.weaponProperties == null
        ? null
        : {
            'damageDice': item.weaponProperties!.damageDice,
            'damageType': item.weaponProperties!.damageType,
            'properties': item.weaponProperties!.properties,
            'rangeNormal': item.weaponProperties!.rangeNormal,
            'rangeMax': item.weaponProperties!.rangeMax,
          },
    'armorProperties': item.armorProperties == null
        ? null
        : {
            'acBase': item.armorProperties!.acBase,
            'acDexBonus': item.armorProperties!.acDexBonus,
            'strengthRequirement': item.armorProperties!.strengthRequirement,
            'stealthDisadvantage': item.armorProperties!.stealthDisadvantage,
          },
  };
}
