import 'magical_tinkering_property.dart';

/// Écriture "Utiliser" de "Bricolage magique" (Artificier, ticket Project
/// #7 #374) rendue hors-ligne-capable, même principe que
/// `offline_journal_writes.dart` : une ligne de file `magicalTinkering`
/// porte l'investissement voulu (`targetId` = `inventoryItemId`, l'objet
/// qui REÇOIT la propriété), payload `{"inventoryItemId", "createdAt" :
/// ISO 8601, "removedInventoryItemId"?}`.
///
/// Contrairement au journal (`JournalWriteOp.add`/`.update`/`.delete`), une
/// seule "opération" existe ici (investir) : aucune fusion dédiée n'est
/// nécessaire entre deux écritures successives pour la MÊME cible — la file
/// (`PendingCharacterWriteQueue.enqueue`) applique déjà "dernière valeur
/// gagnante" par `(characterId, kind, targetId)`. Deux invests vers des
/// objets DIFFÉRENTS pendant la même fenêtre hors ligne produisent deux
/// lignes de file distinctes, appliquées dans l'ordre par
/// [applyMagicalTinkeringWrite] (voir
/// `SupabaseCharacterRepository._withPendingWrites`).
abstract final class MagicalTinkeringPayloadKeys {
  static const inventoryItemId = 'inventoryItemId';
  static const removedInventoryItemId = 'removedInventoryItemId';
  static const createdAt = 'createdAt';
}

/// Un investissement voulu : [inventoryItemId] reçoit la propriété (ou la
/// réinvestit, date mise à jour), [removedInventoryItemId] est l'effet le
/// plus ancien éteint en même temps si le plafond était déjà atteint
/// (`null` sinon — plafond pas encore atteint, ou réinvestissement dans un
/// objet déjà actif, voir `MagicalTinkeringState.isActiveFor`).
class MagicalTinkeringWrite {
  const MagicalTinkeringWrite({
    required this.inventoryItemId,
    required this.createdAt,
    this.removedInventoryItemId,
  });

  final String inventoryItemId;
  final DateTime createdAt;
  final String? removedInventoryItemId;

  Map<String, dynamic> toPayload() => {
    MagicalTinkeringPayloadKeys.inventoryItemId: inventoryItemId,
    MagicalTinkeringPayloadKeys.createdAt: createdAt.toUtc().toIso8601String(),
    if (removedInventoryItemId != null)
      MagicalTinkeringPayloadKeys.removedInventoryItemId:
          removedInventoryItemId,
  };
}

/// Un `targetId` de file `magicalTinkering` doit être l'identifiant
/// (`character_inventory.id`, uuid) de l'objet investi — jamais vide, même
/// discipline défensive que `isValidInventoryTargetId`.
bool isValidMagicalTinkeringTargetId(String targetId) => targetId.isNotEmpty;

/// Analyse stricte d'un payload `magicalTinkering` ; `null` s'il est
/// invalide (pas un objet, `inventoryItemId`/`createdAt` absents ou de type
/// inattendu, `createdAt` pas une date lisible). Les clés inconnues sont
/// ignorées — même discipline que [JournalWrite]'s
/// `parseJournalPayload`.
MagicalTinkeringWrite? parseMagicalTinkeringPayload(Object? raw) {
  if (raw is! Map) return null;
  final inventoryItemId = raw[MagicalTinkeringPayloadKeys.inventoryItemId];
  if (inventoryItemId is! String || inventoryItemId.isEmpty) return null;
  final createdAtRaw = raw[MagicalTinkeringPayloadKeys.createdAt];
  if (createdAtRaw is! String) return null;
  final createdAt = DateTime.tryParse(createdAtRaw);
  if (createdAt == null) return null;
  final removedRaw = raw[MagicalTinkeringPayloadKeys.removedInventoryItemId];
  return MagicalTinkeringWrite(
    inventoryItemId: inventoryItemId,
    createdAt: createdAt,
    removedInventoryItemId: removedRaw is String && removedRaw.isNotEmpty
        ? removedRaw
        : null,
  );
}

/// Superpose [write] à la liste [current] des propriétés actives (surcouche
/// optimiste de `SupabaseCharacterRepository._withPendingWrites`, et écriture
/// réelle de `investMagicalTinkeringProperty`) : retire
/// [MagicalTinkeringWrite.removedInventoryItemId] si présent, puis
/// ajoute/remplace l'entrée de [MagicalTinkeringWrite.inventoryItemId] avec
/// sa nouvelle date — un réinvestissement dans un objet déjà actif remplace
/// sa ligne (jamais un doublon) plutôt que d'en ajouter une seconde. Le
/// résultat reste trié par ancienneté croissante, même contrat que
/// `MagicalTinkeringRowMapper.parse`.
List<MagicalTinkeringProperty> applyMagicalTinkeringWrite(
  List<MagicalTinkeringProperty> current,
  MagicalTinkeringWrite write,
) {
  final result = [
    for (final property in current)
      if (property.inventoryItemId != write.removedInventoryItemId &&
          property.inventoryItemId != write.inventoryItemId)
        property,
    MagicalTinkeringProperty(
      inventoryItemId: write.inventoryItemId,
      createdAt: write.createdAt,
    ),
  ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return result;
}
