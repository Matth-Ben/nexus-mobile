import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import 'app_database.dart';
import 'app_database.dart' as drift_rows show PendingCharacterWrite;

/// Les quatorze types d'écriture rendus hors-ligne-capables — voir la doc de
/// classe de [PendingCharacterWrites]. [feat] ajouté ticket Project #7 #372
/// (suivi d'usage limité par repos pour les dons, même principe EXACT que
/// [classFeature]) ; [raceTrait] ajouté ticket Project #7 #373 (même principe
/// EXACT, pour les traits raciaux). Périmètre étendu le 09/10/2026 (D11 du
/// registre de dette technique, catégorie A « bloque la mise en production ») :
/// `castSpell`/`setInnateSpellUsesSpent`/`useClassFeature`/`applyRest`
/// rejoignent `hp` dans une vraie file persistée — avant cette
/// extension, ces quatre méthodes retournaient `WriteOutcome.queued` sans
/// jamais rien persister ni mettre en file (voir `data/character_repository
/// .dart` pour le détail) : l'intention du joueur était perdue, malgré un
/// message laissant croire le contraire. `applyLevelUp` reste volontairement
/// hors périmètre (branchement séparé sur ses propres fonctions
/// transactionnelles Postgres, voir D05 du registre) ;
/// `uploadPortrait`/`removePortrait` aussi (upload de fichier binaire, jamais
/// discuté par cette décision).
///
/// L'ancien kind `xp` (`'xp'`) a été retiré (ticket Project #7 #341, suivi XP
/// retiré de l'app mobile) : [fromStorageKey] renvoie `null` pour une entrée
/// locale `'xp'` laissée par une version antérieure de l'app (jamais
/// synchronisée avant la mise à jour), qui est alors ignorée silencieusement
/// comme tout kind inconnu — même politique que pour un kind écrit par une
/// version plus récente.
enum PendingCharacterWriteKind {
  hp('hp'),

  /// `SupabaseCharacterRepository.castSpell` — un emplacement de sort
  /// (classique ou de pacte). Plusieurs entrées possibles simultanément pour
  /// un même personnage (niveaux d'emplacement différents) : distinguées par
  /// [PendingCharacterWrite.targetId], voir sa documentation.
  spellSlot('spell_slot'),

  /// `SupabaseCharacterRepository.setInnateSpellUsesSpent` — un sort inné de
  /// niveau >= 1. Plusieurs entrées possibles (sorts innés différents),
  /// distinguées par `targetId` (`spellId`).
  innateSpell('innate_spell'),

  /// `SupabaseCharacterRepository.useClassFeature` — une aptitude de classe à
  /// usage limité. Plusieurs entrées possibles (aptitudes différentes),
  /// distinguées par `targetId` (`classFeatureId`).
  classFeature('class_feature'),

  /// `SupabaseCharacterRepository.useFeat` — un don à usage limité (ticket
  /// Project #7 #372). Même principe EXACT que [classFeature], pour
  /// `character_feat_uses` plutôt que `character_feature_uses`. Plusieurs
  /// entrées possibles (dons différents), distinguées par `targetId`
  /// (`featId`).
  feat('feat'),

  /// `SupabaseCharacterRepository.useRacialTrait` — un trait racial à usage
  /// limité (ticket Project #7 #373). Même principe EXACT que [feat], pour
  /// `character_race_trait_uses` plutôt que `character_feat_uses`. Plusieurs
  /// entrées possibles (traits différents), distinguées par `targetId`
  /// (`raceTraitLimitedUseId`).
  raceTrait('race_trait'),

  /// `SupabaseCharacterRepository.applyRest` — un repos court ou long. Au
  /// plus une entrée par personnage (`targetId` toujours vide, même principe
  /// que `hp` : un second repos mis en file avant la synchronisation du
  /// premier remplace son intention plutôt que de s'y ajouter — rejouer deux
  /// repos l'un après l'autre à partir d'un état serveur déjà périmé n'aurait
  /// aucun sens RAW).
  rest('rest'),

  /// `SupabaseCharacterConditionsRepository.setConditions` (P6b) : le tableau
  /// complet `characters.conditions` (clés canoniques + clés inconnues
  /// préservées). Au plus une entrée par personnage (`targetId` vide) :
  /// dernière écriture gagnante. Payload `{"conditions": [clés]}`.
  conditions('conditions'),

  /// `SupabaseCharacterRepository.adjustCurrency`/`addReward` sans objet
  /// (T3, P15) : totaux **absolus** des monnaies touchées. Au plus une entrée
  /// par personnage (`targetId` vide) : dernière écriture gagnante par
  /// monnaie. Payload `{"totals": {"currency_gp": n, ...}, "bases":
  /// {"currency_gp": n, ...}}` — `bases` = valeur serveur connue au premier
  /// enfilage, pour la détection de modification concurrente (F19/D178).
  currency('currency'),

  /// `setSpellPrepared` (T5a, P15) : état **absolu** d'un sort (`targetId` =
  /// `spellId`). Payload `{"prepared": bool}` ; deux changements du même sort
  /// se fusionnent, dernière valeur gagnante. Une ancienne clé `favorite`
  /// (système de favoris retiré) est ignorée ; une ligne sans `prepared` est
  /// invalide et supprimée de la file sans écriture. Pas de base serveur : un
  /// booléen n'a pas besoin de détection de conflit (T8).
  spellState('spell_state'),

  /// `setInventoryItemEquipped`/`equipWeaponToSlot`/`setInventoryItemAttuned`
  /// (T5a, P15) : état **absolu** d'un objet (`targetId` = identifiant de la
  /// ligne `character_inventory`). Payload `{"equipped": bool?, "weaponSlot":
  /// "principal"|"secondaire"|null?, "attuned": bool?}` ; fusion champ par
  /// champ, dernière valeur gagnante. Chaque objet porte son propre état
  /// (équiper une arme à la place d'une autre = une ligne par objet).
  inventoryState('inventory_state'),

  /// `setInspiration`/`setArmorClassBonus` (T5a, P15) : réglages absolus du
  /// personnage. Au plus une entrée par personnage (`targetId` vide). Payload
  /// `{"inspiration": bool?, "armorClassBonus": int?}`, fusion champ par champ.
  characterFlags('character_flags'),

  /// `addJournalEntry`/`updateJournalEntry`/`removeJournalEntry` (T4, P15) :
  /// état voulu d'une entrée du journal de campagne (`targetId` = UUID de
  /// l'entrée, généré côté client à l'ajout). Payload `{"body", "createdAt"}`
  /// (ajout pas encore synchronisé), `{"body"}` (modification) ou
  /// `{"deleted": true}` (suppression) ; dernière valeur gagnante, fusion dans
  /// `domain/offline_journal_writes.dart`.
  journalEntry('journal_entry'),

  /// `SupabaseCharacterRepository.investMagicalTinkeringProperty` ("Bricolage
  /// magique" de l'Artificier, ticket Project #7 #374) : l'investissement
  /// voulu dans un objet d'inventaire (`targetId` = `inventoryItemId`, l'objet
  /// qui reçoit la propriété). Payload `{"inventoryItemId", "createdAt",
  /// "removedInventoryItemId"?}` — voir `domain/offline_magical_tinkering_writes
  /// .dart`. Plusieurs entrées possibles (objets différents), "dernière
  /// valeur gagnante" pour le même objet. Jamais touché par
  /// `SupabaseCharacterRepository.applyRest` (plafond de concurrence pur,
  /// jamais rechargé par repos).
  magicalTinkering('magical_tinkering'),

  /// `addCustomInventoryItem`/`removeInventoryItem` (T5b-1, P15) : état voulu
  /// d'une ligne `character_inventory` (`targetId` = UUID de la ligne, généré
  /// côté client à l'ajout). Payload `{"op": "add", "customName", "quantity",
  /// ...}` (ajout d'un objet personnalisé pas encore synchronisé, qui absorbe
  /// l'état équipé/set/harmonisé fusionné depuis) ou `{"op": "delete"}`
  /// (retrait) ; fusion dans `domain/offline_inventory_writes.dart`. Rejoué
  /// avant `inventoryState` d'une même cible (ordre `queuedAt` puis `kind`).
  /// T5b-3 : porte aussi l'usage d'un objet (op `quantity` absolue + `base`
  /// pour la détection de conflit), fusionné dans l'ajout en file s'il y en a un.
  inventoryItem('inventory_item');

  const PendingCharacterWriteKind(this.storageKey);

  /// Valeur stockée telle quelle dans `PendingCharacterWrites.kind`.
  final String storageKey;

  /// `null` si [value] n'est pas un kind connu de cette version de l'app
  /// (ligne écrite par une version plus récente, ou plus ancienne) : jamais
  /// d'exception, un kind inconnu est ignoré par les lectures de la file au
  /// lieu de faire échouer toute la synchro (ou le démarrage de l'app).
  static PendingCharacterWriteKind? fromStorageKey(String value) {
    for (final kind in PendingCharacterWriteKind.values) {
      if (kind.storageKey == value) return kind;
    }
    return null;
  }
}

/// Une entrée abandonnée (D34/D186) au moment où elle est consommée : le
/// message à montrer au joueur ET le personnage concerné, pour que l'appelant
/// puisse invalider la fiche de ce personnage (sans quoi l'écran garde
/// l'ancienne superposition optimiste).
class AbandonedWrite {
  const AbandonedWrite({
    required this.characterId,
    required this.kindKey,
    required this.message,
    this.targetId = '',
    this.payload = const {},
  });

  final String characterId;

  /// Cible de l'entrée abandonnée (`PendingCharacterWrite.targetId`) et son
  /// payload décodé (vide si illisible) : servent à composer l'alerte
  /// persistée (ex. niveau de l'emplacement de sort concerné).
  final String targetId;
  final Map<String, dynamic> payload;

  /// `PendingCharacterWriteKind.storageKey` tel que stocké (peut être un kind
  /// inconnu de cette version).
  final String kindKey;
  final String message;
}

/// Une écriture à mettre en file par [PendingCharacterWriteQueue.enqueueAll] —
/// mêmes champs que [PendingCharacterWriteQueue.enqueue].
class PendingWriteRequest {
  const PendingWriteRequest({
    required this.characterId,
    required this.ownerId,
    required this.kind,
    required this.targetId,
    required this.payload,
  });

  final String characterId;
  final String ownerId;
  final PendingCharacterWriteKind kind;
  final String targetId;
  final Map<String, dynamic> payload;
}

/// Une ligne de [PendingCharacterWrites] déjà décodée — voir
/// [PendingCharacterWriteQueue.allForOwner]/[PendingCharacterWriteQueue.forCharacter].
class PendingCharacterWrite {
  const PendingCharacterWrite({
    required this.characterId,
    required this.ownerId,
    required this.kind,
    required this.targetId,
    required this.payload,
    required this.rawPayload,
    required this.queuedAt,
  });

  final String characterId;
  final String ownerId;
  final PendingCharacterWriteKind kind;

  /// Discriminant qui distingue plusieurs entrées [kind] en attente pour le
  /// **même** personnage — nécessaire depuis que ce `kind` peut couvrir
  /// plusieurs ressources indépendantes (ex. deux sorts différents lancés
  /// hors ligne), contrairement à `hp`/`rest` qui restent à une seule
  /// valeur par personnage (voir leur documentation sur
  /// [PendingCharacterWriteKind]). Fait partie de la clé primaire de
  /// [PendingCharacterWrites] au même titre que `characterId`/`kind` — voir
  /// sa documentation de classe.
  ///
  /// Chaîne vide (jamais `null` : colonne de clé primaire) pour `hp`/
  /// `rest`, qui n'en ont pas besoin. Sinon :
  /// - [PendingCharacterWriteKind.spellSlot] : `'<std|pact>_<slotLevel>'`
  ///   (ex. `'std_3'`, `'pact_2'`) — voir `SupabaseCharacterRepository
  ///   ._spellSlotTargetId`. Un même niveau d'emplacement classique et de
  ///   pacte ne doit jamais partager une entrée : ce sont deux tables
  ///   distinctes (`character_spell_slots`/`character_pact_slots`).
  /// - [PendingCharacterWriteKind.innateSpell] : `spellId` (`character_spells
  ///   .spell_id`), tel quel converti en chaîne.
  /// - [PendingCharacterWriteKind.classFeature] : `classFeatureId`
  ///   (`character_feature_uses.class_feature_id`), tel quel converti en
  ///   chaîne.
  final String targetId;

  /// `{"currentHp": ..., "temporaryHp": ...}` pour [PendingCharacterWriteKind.hp],
  /// `{"slotLevel": ..., "slotsUsed": ..., "isPactSlot": ...}` pour
  /// [PendingCharacterWriteKind.spellSlot],
  /// `{"spellId": ..., "usesSpent": ...}` pour
  /// [PendingCharacterWriteKind.innateSpell],
  /// `{"classFeatureId": ..., "usesRemaining": ...}` pour
  /// [PendingCharacterWriteKind.classFeature],
  /// `{"type": "short"|"long", "className": ..., "hitDiceSpentByClassId":
  /// {classId: count}, "appliedGain": ..., "hitDiceRecoveredByClassId":
  /// {classId: count}}` pour [PendingCharacterWriteKind.rest] (clés
  /// `classId` en chaîne — `character_classes.class_id`, voir
  /// `domain/hit_dice_pool.dart::HitDicePool.classId` — décision chef de
  /// projet du 10/10/2026, suivi des dés de vie par classe plutôt que la
  /// seule classe primaire) — voir
  /// `SupabaseCharacterRepository.updateHp`/`addXp`/`castSpell`/
  /// `setInnateSpellUsesSpent`/`useClassFeature`/`applyRest`.
  final Map<String, dynamic> payload;

  /// [payload] tel que stocké (texte JSON exact de la colonne `payload`) et
  /// horodatage de mise en file tel que stocké (précision : la seconde) —
  /// ensemble, ils identifient cette version précise de l'entrée, voir
  /// [PendingCharacterWriteQueue.removeIfUnchanged].
  final String rawPayload;
  final DateTime queuedAt;
}

/// Petite abstraction de lecture/écriture au-dessus du DAO drift généré
/// (`AppDatabase`/`PendingCharacterWrites`), même principe que
/// `ReferenceDataCache` au-dessus de `CachedReferenceEntries` : les
/// consommateurs (`SupabaseCharacterRepository`,
/// `PendingCharacterWriteSyncer`) n'ont jamais à connaître le détail de la
/// table drift sous-jacente.
class PendingCharacterWriteQueue {
  /// [now] : horloge injectable (`DateTime.now` par défaut, comportement
  /// inchangé), pour rendre testables les arbitrages par horodatage
  /// ([enqueue]).
  PendingCharacterWriteQueue(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  /// Seuil de refus non rejouables **consécutifs** (D34 du registre de dette
  /// technique) avant d'abandonner une entrée plutôt que de la retenter
  /// indéfiniment — voir [recordNonRetryableFailure].
  ///
  /// Choix de 5, documenté ici plutôt que deviné en silence : la synchro est
  /// déclenchée à chaque démarrage de l'app et à chaque retour de
  /// connectivité (`CharacterWriteSyncCoordinator`), donc un réseau instable
  /// peut produire plusieurs tentatives en quelques minutes sans qu'aucune
  /// ne soit un vrai nouvel essai indépendant. 5 laisse largement le temps de
  /// distinguer un refus réellement non rejouable (contrainte, RLS — qui, par
  /// nature, échoue de façon identique à chaque tentative) d'un faux positif
  /// de classification, sans pour autant laisser une entrée invalide masquer
  /// indéfiniment la valeur serveur dans la fiche (voir
  /// `SupabaseCharacterRepository._withPendingWrites`).
  static const int abandonAfterConsecutiveFailures = 5;

  /// Verrou en mémoire par `(characterId, kind, targetId)`, partagé entre
  /// `SupabaseCharacterRepository.updateHp`/`addXp` (écriture en ligne) et
  /// `PendingCharacterWriteSyncer.sync` (écriture de la file) — D33 du
  /// registre de dette technique.
  ///
  /// Sans lui, les deux chemins peuvent envoyer au serveur, au même instant,
  /// un `PATCH` du même type pour le même personnage (ex. réseau revenu
  /// pendant que le joueur ajuste ses PV en ligne alors que la synchro de la
  /// file est aussi en vol) : l'ordre d'arrivée réseau n'étant pas garanti,
  /// celui qui arrive en second écrase celui qui arrive en premier même s'il
  /// est plus ancien, et la valeur affichée peut régresser silencieusement.
  ///
  /// [runExclusive] sérialise les appels concurrents pour une même clé :
  /// pendant qu'un appel est en cours pour `(characterId, kind, targetId)`, tout
  /// nouvel appel pour la même clé attend qu'il se termine (succès ou échec)
  /// avant de démarrer à son tour — jamais deux écritures du même type en vol
  /// en même temps pour le même personnage. Deux clés différentes
  /// (personnage ou type différents) ne s'attendent jamais entre elles.
  ///
  /// Verrou **en mémoire seulement** (une simple `Map`, pas une table drift) :
  /// il ne protège que les appels concurrents au sein du même processus —
  /// déjà suffisant ici, puisque le dépôt et le synchroniseur partagent
  /// toujours la même instance de cette file (voir les providers `keepAlive`
  /// de `character_providers.dart`/`cache_providers.dart`), donc le même
  /// isolat principal de l'app.
  final Map<String, Future<void>> _writeLocks = {};

  /// Exécute [action] en exclusivité pour la clé `(characterId, kind,
  /// targetId)` — voir la documentation de [_writeLocks]. [targetId] fait
  /// partie de la clé depuis l'extension du 09/10/2026 (D11) : deux sorts
  /// différents du même personnage (même `kind` `spellSlot`, `targetId`
  /// différent) ne doivent jamais s'attendre l'un l'autre, contrairement à
  /// deux écritures visant la MÊME entrée (même trio). Toujours chaîne vide
  /// pour `hp`/`rest` (voir [PendingCharacterWrite.targetId]), donc
  /// comportement inchangé pour ces trois types. Les appels concurrents pour
  /// la même clé sont mis en file (ordre d'appel, FIFO) ; un appel qui échoue
  /// libère quand même le verrou pour le suivant (ni blocage, ni perte de
  /// l'erreur : elle continue de remonter normalement à l'appelant de
  /// [runExclusive]).
  Future<T> runExclusive<T>({
    required String characterId,
    required PendingCharacterWriteKind kind,
    required String targetId,
    required Future<T> Function() action,
  }) => _runExclusive('$characterId|${kind.storageKey}|$targetId', action);

  /// Exécute [action] en exclusivité pour un **périmètre** [scope] couvrant
  /// plusieurs cibles d'un même personnage (ex. les emplacements d'armure et
  /// de bouclier, décision n° 37 : deux objets différents qui ne doivent pas
  /// être équipés en même temps). Même FIFO que [runExclusive], clé distincte
  /// (`#` ne commence jamais un `storageKey`) : n'attend jamais un verrou de
  /// [runExclusive], et inversement. Non réentrant : l'appelant ne doit jamais
  /// reprendre le même périmètre dans [action].
  Future<T> runExclusiveScope<T>({
    required String characterId,
    required String scope,
    required Future<T> Function() action,
  }) => _runExclusive('$characterId|#$scope', action);

  /// Nombre de clés de verrou actuellement tenues ou attendues (toutes clés
  /// confondues) : 0 une fois tous les appels terminés, l'entrée de chaque
  /// clé étant retirée par le dernier appelant.
  @visibleForTesting
  int get heldLockCount => _writeLocks.length;

  Future<T> _runExclusive<T>(String key, Future<T> Function() action) async {
    final previous = _writeLocks[key];
    final gate = Completer<void>();
    _writeLocks[key] = gate.future;
    try {
      if (previous != null) {
        await previous;
      }
      return await action();
    } finally {
      gate.complete();
      // Ne retire l'entrée que si personne n'a pris la suite entre-temps —
      // sinon on supprimerait la référence que le prochain appelant attend.
      if (identical(_writeLocks[key], gate.future)) {
        _writeLocks.remove(key);
      }
    }
  }

  /// Upsert sur `(characterId, kind, targetId)` : le mécanisme de
  /// coalescing — [payload] déjà mis en attente pour ce
  /// personnage/type/cible est remplacé, jamais accumulé. Toutes les méthodes
  /// qui appellent [enqueue] écrivent des valeurs absolues (pas des deltas),
  /// donc seule la toute dernière valeur en attente pour une même cible a
  /// besoin d'être un jour synchronisée — [targetId] (voir sa documentation
  /// sur [PendingCharacterWrite]) garantit que seule la bonne cible (le bon
  /// sort, la bonne aptitude...) est remplacée, jamais une autre entrée du
  /// même [kind] pour le même personnage.
  ///
  /// `queuedAt` sert aussi de numéro de version de l'entrée (voir
  /// [removeIfUnchanged]) : il est stocké à la seconde, donc un remplacement
  /// fait dans la même seconde que la mise en file précédente garderait le
  /// même horodatage. Chaque remplacement le fait donc avancer d'au moins
  /// une seconde par rapport à l'entrée remplacée (lecture + écriture dans
  /// une même transaction) — quitte à le placer légèrement dans le futur,
  /// sans conséquence : il n'est lu nulle part ailleurs.
  Future<void> enqueue({
    required String characterId,
    required String ownerId,
    required PendingCharacterWriteKind kind,
    required String targetId,
    required Map<String, dynamic> payload,
  }) => _db.transaction(
    () => _upsert(
      characterId: characterId,
      ownerId: ownerId,
      kind: kind,
      targetId: targetId,
      payload: payload,
    ),
  );

  /// Met en file **plusieurs** écritures en une seule transaction drift : tout
  /// ou rien (T5b-2). Sert au butin hors ligne (monnaie + N objets) : si l'app
  /// est tuée, ou si l'un des enfilages échoue, aucune des écritures n'est
  /// conservée — jamais un butin à moitié en file. Chaque entrée suit les
  /// règles d'[enqueue] (upsert, `queuedAt` avancé, compteur d'échecs remis à
  /// zéro).
  Future<void> enqueueAll(List<PendingWriteRequest> requests) {
    if (requests.isEmpty) return Future<void>.value();
    return _db.transaction(() async {
      for (final request in requests) {
        await _upsert(
          characterId: request.characterId,
          ownerId: request.ownerId,
          kind: request.kind,
          targetId: request.targetId,
          payload: request.payload,
        );
      }
    });
  }

  /// Corps d'[enqueue], **sans** transaction propre : l'appelant ouvre la
  /// transaction (une seule pour [enqueueAll]).
  Future<void> _upsert({
    required String characterId,
    required String ownerId,
    required PendingCharacterWriteKind kind,
    required String targetId,
    required Map<String, dynamic> payload,
  }) async {
    final existing =
        await (_db.select(_db.pendingCharacterWrites)..where(
              (row) =>
                  row.ownerId.equals(ownerId) &
                  row.characterId.equals(characterId) &
                  row.kind.equals(kind.storageKey) &
                  row.targetId.equals(targetId),
            ))
            .getSingleOrNull();

    var queuedAt = _now();
    if (existing != null) {
      final earliest = existing.queuedAt.add(const Duration(seconds: 1));
      if (queuedAt.isBefore(earliest)) {
        queuedAt = earliest;
      }
    }

    await _db
        .into(_db.pendingCharacterWrites)
        .insertOnConflictUpdate(
          PendingCharacterWritesCompanion.insert(
            characterId: characterId,
            ownerId: ownerId,
            kind: kind.storageKey,
            targetId: Value(targetId),
            payload: jsonEncode(payload),
            queuedAt: queuedAt,
            // Remet à zéro le compteur d'échecs (D34) : une entrée mise en
            // file ici est une **nouvelle** valeur saisie par le joueur
            // (même upsert que [existing] remplacée ci-dessus), jamais un
            // simple renvoi de la même valeur — elle mérite un budget de
            // tentatives neuf, même si l'entrée qu'elle remplace avait déjà
            // été abandonnée. Sans ce reset explicite,
            // `insertOnConflictUpdate` laisserait `failureCount`/`abandoned`
            // de l'ancienne ligne tels quels (colonnes absentes de ce
            // companion) : la nouvelle valeur du joueur serait alors
            // ignorée pour toujours par `forCharacter`/`allForOwner`
            // (filtrées sur `abandoned`), sans jamais repartir.
            failureCount: const Value(0),
            abandoned: const Value(false),
            lastFailureMessage: const Value(null),
          ),
        );
  }

  /// Retire [write] de la file **seulement si elle y est encore telle
  /// qu'elle a été lue** (même compte, même horodatage de mise en file, même
  /// contenu) — en une seule instruction SQL, donc sans fenêtre entre la
  /// vérification et la suppression. Retourne `true` si une ligne a été
  /// retirée.
  ///
  /// Seule façon de retirer une entrée : entre la lecture d'une entrée et
  /// son retrait, l'appelant attend toujours une réponse réseau
  /// (`PendingCharacterWriteSyncer.sync` écrit l'entrée lue ;
  /// `SupabaseCharacterRepository.updateHp`/`addXp` écrivent en ligne une
  /// valeur qui la rend périmée), pendant laquelle le joueur peut mettre en
  /// file une nouvelle valeur pour la même clé. Un retrait sur la seule clé
  /// `(characterId, kind, targetId)` supprimerait alors cette valeur plus récente,
  /// jamais envoyée : ajustement perdu sans message.
  ///
  /// [ownerId] fait partie du filtre (et de la clé primaire depuis le schéma
  /// v5) : un compte ne retire jamais l'entrée en attente d'un autre compte
  /// du même appareil.
  Future<bool> removeIfUnchanged(PendingCharacterWrite write) async {
    final removed =
        await (_db.delete(_db.pendingCharacterWrites)..where(
              (row) =>
                  row.characterId.equals(write.characterId) &
                  row.ownerId.equals(write.ownerId) &
                  row.kind.equals(write.kind.storageKey) &
                  row.targetId.equals(write.targetId) &
                  row.queuedAt.equals(write.queuedAt) &
                  row.payload.equals(write.rawPayload),
            ))
            .go();
    return removed > 0;
  }

  /// Écritures en attente de [ownerId] pour le seul personnage [characterId]
  /// — au plus une par `(kind, targetId)` (clé primaire `(characterId, kind,
  /// targetId)`, voir la doc de classe de [PendingCharacterWrites]). Lu par
  /// `SupabaseCharacterRepository.fetchCharacterDetail`, qui les superpose à
  /// la fiche relue (serveur ou cache) : tant qu'une écriture n'est pas
  /// synchronisée, c'est elle, pas la valeur serveur, que le joueur doit
  /// voir et dont tout nouvel ajustement doit repartir. Exception assumée :
  /// [PendingCharacterWriteKind.rest] n'est jamais superposée ainsi (voir
  /// `SupabaseCharacterRepository._withPendingWrites`) — rejouer côté client
  /// tout ce qu'un repos recalcule (emplacements de sorts, dés de vie...)
  /// dupliquerait une grande partie de la logique serveur pour un gain
  /// cantonné au cas déjà couvert par l'état optimiste local de l'écran
  /// (`character_detail_screen.dart`, tant qu'il reste monté).
  ///
  /// Même cloisonnement par compte que [allForOwner]. Contrairement à
  /// [allForOwner], une ligne dont le `kind` est inconnu de cette version de
  /// l'app est ignorée au lieu de lever une erreur : elle ne peut de toute
  /// façon pas être superposée, et ne doit jamais empêcher d'afficher la
  /// fiche.
  ///
  /// Une entrée abandonnée (D34, voir la doc de classe de
  /// [PendingCharacterWrites]) n'est jamais renvoyée ici : elle ne doit plus
  /// masquer la valeur serveur dans la fiche une fois qu'elle a cessé d'être
  /// retentée.
  Future<List<PendingCharacterWrite>> forCharacter({
    required String ownerId,
    required String characterId,
  }) async {
    final rows =
        await (_db.select(_db.pendingCharacterWrites)
              ..where(
                (row) =>
                    row.ownerId.equals(ownerId) &
                    row.characterId.equals(characterId) &
                    row.abandoned.equals(false),
              )
              ..orderBy(_replayOrder))
            .get();
    return _decode(rows);
  }

  /// Ordre de rejeu, déterministe : mise en file (`queuedAt`, qui avance à
  /// chaque remplacement, voir [enqueue]), puis clé primaire pour départager
  /// deux entrées de même horodatage. Ne dépend jamais de l'ordre de parcours
  /// physique de la table SQLite.
  static List<OrderingTerm Function($PendingCharacterWritesTable)>
  get _replayOrder => [
    (row) => OrderingTerm.asc(row.queuedAt),
    (row) => OrderingTerm.asc(row.characterId),
    (row) => OrderingTerm.asc(row.kind),
    (row) => OrderingTerm.asc(row.targetId),
  ];

  /// Décode des lignes en [PendingCharacterWrite] ; une ligne dont le `kind`
  /// est inconnu de cette version, ou dont le payload est illisible, est
  /// ignorée (jamais d'exception : elle ne doit pas empêcher de synchroniser
  /// ou d'afficher le reste).
  List<PendingCharacterWrite> _decode(
    List<drift_rows.PendingCharacterWrite> stored,
  ) {
    final writes = <PendingCharacterWrite>[];
    for (final row in stored) {
      final kind = PendingCharacterWriteKind.fromStorageKey(row.kind);
      if (kind == null) continue;
      final Map<String, dynamic> payload;
      try {
        payload = Map<String, dynamic>.from(jsonDecode(row.payload) as Map);
      } catch (_) {
        continue;
      }
      writes.add(
        PendingCharacterWrite(
          characterId: row.characterId,
          ownerId: row.ownerId,
          kind: kind,
          targetId: row.targetId,
          payload: payload,
          rawPayload: row.payload,
          queuedAt: row.queuedAt,
        ),
      );
    }
    return writes;
  }

  /// Toutes les écritures en attente appartenant à [ownerId] — jamais celles
  /// d'un autre compte, même sur le même appareil (voir la doc de classe de
  /// [PendingCharacterWrites] pour le rationale de ce filtre). Même exclusion
  /// des entrées abandonnées que [forCharacter] : `PendingCharacterWriteSyncer
  /// .sync` ne doit plus jamais les retenter une fois abandonnées.
  Future<List<PendingCharacterWrite>> allForOwner(String ownerId) async {
    final rows =
        await (_db.select(_db.pendingCharacterWrites)
              ..where(
                (row) =>
                    row.ownerId.equals(ownerId) & row.abandoned.equals(false),
              )
              ..orderBy(_replayOrder))
            .get();
    return _decode(rows);
  }

  /// Compte un refus **non rejouable** (contrainte, RLS — voir
  /// `PendingCharacterWriteSyncer._isNonRetryable`) pour [write] : incrémente
  /// son compteur d'échecs et, au-delà de [abandonAfterConsecutiveFailures],
  /// marque l'entrée abandonnée avec [reason] comme message à afficher au
  /// joueur (consommé plus tard par [consumeAbandonedMessages]). Retourne
  /// `true` si cet appel vient de déclencher l'abandon.
  ///
  /// [write] doit être la version **tout juste relue** avant la tentative
  /// refusée (voir `PendingCharacterWriteSyncer.sync`,
  /// `_currentVersionOf`) : comme [removeIfUnchanged], cette méthode ne
  /// touche qu'à la ligne qui correspond encore exactement à [write] (même
  /// compte, même horodatage, même contenu) — si elle a été remplacée par une
  /// valeur plus récente entre-temps, l'échec appartient à une version déjà
  /// périmée et ne doit pas pénaliser la nouvelle valeur du joueur ; dans ce
  /// cas, ne fait rien et retourne `false`.
  Future<bool> recordNonRetryableFailure({
    required PendingCharacterWrite write,
    required String reason,
  }) {
    return _db.transaction(() async {
      final row =
          await (_db.select(_db.pendingCharacterWrites)..where(
                (row) =>
                    row.characterId.equals(write.characterId) &
                    row.ownerId.equals(write.ownerId) &
                    row.kind.equals(write.kind.storageKey) &
                    row.targetId.equals(write.targetId) &
                    row.queuedAt.equals(write.queuedAt) &
                    row.payload.equals(write.rawPayload),
              ))
              .getSingleOrNull();
      if (row == null) return false;

      final failureCount = row.failureCount + 1;
      final abandoned = failureCount >= abandonAfterConsecutiveFailures;
      await (_db.update(_db.pendingCharacterWrites)..where(
            (row) =>
                row.characterId.equals(write.characterId) &
                row.ownerId.equals(write.ownerId) &
                row.kind.equals(write.kind.storageKey) &
                row.targetId.equals(write.targetId) &
                row.queuedAt.equals(write.queuedAt) &
                row.payload.equals(write.rawPayload),
          ))
          .write(
            PendingCharacterWritesCompanion(
              failureCount: Value(failureCount),
              abandoned: Value(abandoned),
              lastFailureMessage: abandoned
                  ? Value(reason)
                  : const Value.absent(),
            ),
          );
      return abandoned;
    });
  }

  /// Purge **toutes** les entrées de [ownerId] (D31 du registre de dette
  /// technique : cache local jamais purgé à la déconnexion/suppression de
  /// compte), y compris celles déjà abandonnées (D34) qu'[allForOwner] ne
  /// renvoie jamais — un message d'abandon pas encore consommé n'a plus de
  /// joueur à qui s'afficher une fois le compte déconnecté/supprimé,
  /// contrairement à [consumeAbandonedMessages] qui les traite comme
  /// consommables.
  ///
  /// Appelante prévue : [SupabaseAuthRepository.signOut]/[deleteAccount]
  /// (`features/auth/data/auth_repository.dart`), **seulement** après avoir
  /// vérifié via [allForOwner] (suivant une tentative de synchronisation)
  /// qu'aucune écriture active n'est plus en attente pour [ownerId] — cette
  /// méthode elle-même ne fait aucune vérification de ce genre, elle
  /// supprime sans condition, y compris une écriture non encore synchronisée
  /// si l'appelant ne l'a pas garanti en amont.
  ///
  /// Purge aussi, dans la même transaction, le reste de l'état de synchro
  /// local du compte (T2 du chantier hors-ligne) : ses alertes de synchro
  /// ([SyncAlerts]) et sa date de dernière synchro ([SyncStates]).
  Future<void> removeAllForOwner(String ownerId) async {
    await _db.transaction(() async {
      await (_db.delete(
        _db.pendingCharacterWrites,
      )..where((row) => row.ownerId.equals(ownerId))).go();
      await (_db.delete(
        _db.syncAlerts,
      )..where((row) => row.ownerId.equals(ownerId))).go();
      await (_db.delete(
        _db.syncStates,
      )..where((row) => row.ownerId.equals(ownerId))).go();
    });
  }

  /// Nombre d'écritures **actives** (non abandonnées) en attente de [ownerId],
  /// en direct : pour tout son compte, ou pour le seul [characterId] si
  /// fourni. Alimente le bandeau de synchro (liste = total du compte, fiche =
  /// ce personnage) ; une entrée abandonnée n'est jamais comptée.
  Stream<int> watchPendingCount(String ownerId, {String? characterId}) {
    final query = _db.select(_db.pendingCharacterWrites)
      ..where((row) {
        final base = row.ownerId.equals(ownerId) & row.abandoned.equals(false);
        return characterId == null
            ? base
            : base & row.characterId.equals(characterId);
      });
    return query.watch().map((rows) => rows.length);
  }

  /// Messages des entrées abandonnées de [ownerId] (toutes, tous personnages
  /// confondus) — à afficher **une seule fois** : chaque appel supprime
  /// définitivement les lignes renvoyées, elles ne sont donc jamais signalées
  /// deux fois (voir `CharacterWriteSyncCoordinator`, seul appelant prévu,
  /// qui les affiche par un `SnackBar` global dès qu'il en reçoit).
  Future<List<String>> consumeAbandonedMessages({
    required String ownerId,
  }) async {
    final abandoned = await consumeAbandoned(ownerId: ownerId);
    return [for (final entry in abandoned) entry.message];
  }

  /// Comme [consumeAbandonedMessages], mais renvoie aussi le personnage de
  /// chaque entrée abandonnée (D186) : l'appelant doit invalider la fiche de
  /// ces personnages — une entrée abandonnée cesse d'être superposée à la
  /// fiche ([forCharacter]), mais une fiche déjà affichée ne le sait pas
  /// tant qu'elle n'est pas relue.
  Future<List<AbandonedWrite>> consumeAbandoned({required String ownerId}) {
    return _db.transaction(() async {
      final rows =
          await (_db.select(_db.pendingCharacterWrites)
                ..where(
                  (row) =>
                      row.ownerId.equals(ownerId) & row.abandoned.equals(true),
                )
                ..orderBy(_replayOrder))
              .get();
      if (rows.isEmpty) return const <AbandonedWrite>[];

      await (_db.delete(_db.pendingCharacterWrites)..where(
            (row) => row.ownerId.equals(ownerId) & row.abandoned.equals(true),
          ))
          .go();

      return [
        for (final row in rows)
          AbandonedWrite(
            characterId: row.characterId,
            kindKey: row.kind,
            message: row.lastFailureMessage ?? _fallbackAbandonMessage,
            targetId: row.targetId,
            payload: _decodePayloadOrEmpty(row.payload),
          ),
      ];
    });
  }
}

Map<String, dynamic> _decodePayloadOrEmpty(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
  } catch (_) {
    // Payload illisible : alerte de repli.
  }
  return const {};
}

/// Repli si [PendingCharacterWrites.lastFailureMessage] est resté vide alors
/// que la ligne est abandonnée — ne devrait jamais arriver en pratique
/// (`recordNonRetryableFailure` le renseigne toujours au moment de
/// l'abandon), gardé par robustesse plutôt que de risquer un message vide.
const _fallbackAbandonMessage =
    "Une modification restée en attente a été refusée par le serveur et n'a "
    'pas pu être enregistrée.';
