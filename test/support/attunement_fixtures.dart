import 'package:personnages/features/characters/domain/attunement_prerequisites.dart';
import 'package:personnages/features/characters/domain/attunement_rules.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';

/// État d'harmonisation de [item] pour un personnage harmonisé à [count]
/// objets sur [cap] (ticket Nexus #379) — pour les tests de widgets qui
/// ouvrent la feuille d'action ou le panneau « Infos » sans fiche complète.
/// Le blocage suit les règles de `AttunementRules.statusOf` : plafond, puis
/// [blockReason] explicite (doublon, prérequis).
AttunementItemStatus attunementStatusFor(
  CharacterInventoryItem item, {
  int count = 0,
  int cap = AttunementRules.baseCap,
  AttunementPrerequisites? prerequisites,
  AttunementPrerequisiteStatus? prerequisiteStatus,
  AttunementBlockReason? blockReason,
  String? sameNameAttunedItemName,
}) {
  final attunable = item.effectiveRequiresAttunement;
  final candidate = attunable && !item.isAttuned;
  return AttunementItemStatus(
    attunable: attunable,
    attuned: item.isAttuned,
    invalid: item.isAttuned && item.attunementInvalid,
    prerequisites: prerequisites ?? item.attunementPrerequisites,
    prerequisiteStatus:
        prerequisiteStatus ??
        (item.isCustom
            ? AttunementPrerequisiteStatus.unverifiable
            : AttunementPrerequisiteStatus.met),
    count: count,
    cap: cap,
    blockReason: !candidate
        ? null
        : count >= cap
        ? AttunementBlockReason.cap
        : blockReason,
    sameNameAttunedItemName: sameNameAttunedItemName,
  );
}
