import '../../../l10n/app_localizations.dart';
import '../domain/attunement_prerequisites.dart';
import '../domain/attunement_rules.dart';

/// Libellés d'harmonisation partagés par la feuille d'action d'objet, le
/// panneau « Infos » et la feuille de repos (ticket Nexus #379, spec
/// direction-artistique A/B) — même rôle que `custom_item_labels.dart`.

/// Prérequis lisible : termes joints par « ou » (« Barde ou Clerc ou
/// Druide »). Les noms de classes/espèces/objets sont ceux du contenu
/// (traduits côté DeepCore), les autres termes viennent des .arb.
String attunementPrerequisiteText(
  AppLocalizations l10n,
  AttunementPrerequisites prerequisites,
) {
  final parts = [for (final term in prerequisites.anyOf) _termText(l10n, term)];
  if (parts.isEmpty) return l10n.attunementPrerequisiteOther;
  return parts.reduce(
    (first, second) => l10n.attunementPrerequisiteJoin(first, second),
  );
}

String _termText(AppLocalizations l10n, AttunementPrerequisiteTerm term) =>
    switch (term.type) {
      AttunementTermType.characterClass =>
        term.referenceName ?? l10n.attunementPrerequisiteSomeClass,
      AttunementTermType.species =>
        term.referenceName ?? l10n.attunementPrerequisiteSomeSpecies,
      AttunementTermType.spellcaster => l10n.attunementPrerequisiteSpellcaster,
      AttunementTermType.alignment => l10n.attunementPrerequisiteAlignment,
      AttunementTermType.attunedToItem =>
        l10n.attunementPrerequisiteAttunedToItem(
          term.referenceName ?? l10n.attunementPrerequisiteSomeItem,
        ),
      AttunementTermType.unknown => l10n.attunementPrerequisiteOther,
    };

/// Texte du prérequis de [status], `null` si l'objet n'en a pas.
String? attunementStatusPrerequisiteText(
  AppLocalizations l10n,
  AttunementItemStatus status,
) {
  final prerequisites = status.prerequisites;
  return prerequisites == null
      ? null
      : attunementPrerequisiteText(l10n, prerequisites);
}

/// Ligne B1 : « Harmonisation : {prérequis} » ou « Harmonisation requise »,
/// suffixée « · à vérifier avec votre MJ » si non vérifiable.
String attunementLineText(AppLocalizations l10n, AttunementItemStatus status) {
  final prerequisite = attunementStatusPrerequisiteText(l10n, status);
  final base = prerequisite == null
      ? l10n.attunementRequiredLabel
      : l10n.attunementPrerequisiteLabel(prerequisite);
  return status.needsGmCheck ? '$base${l10n.attunementGmCheckSuffix}' : base;
}

/// Texte court de fin d'une action d'harmonisation désactivée (B3).
String? attunementBlockTrailingText(
  AppLocalizations l10n,
  AttunementItemStatus status,
) => switch (status.blockReason) {
  AttunementBlockReason.cap => l10n.itemActionSheetAttunementCapReachedLabel(
    status.cap,
  ),
  AttunementBlockReason.duplicate => l10n.attunementAlreadyAttunedTrailing,
  AttunementBlockReason.prerequisite =>
    l10n.attunementRequirementNotMetTrailing,
  null => null,
};

/// Explication d'une action d'harmonisation désactivée (B3) ; [restSheet] :
/// formulation de la feuille de repos pour le plafond (A6).
String? attunementBlockExplanation(
  AppLocalizations l10n,
  AttunementItemStatus status, {
  bool restSheet = false,
}) => switch (status.blockReason) {
  AttunementBlockReason.cap =>
    restSheet
        ? l10n.restSheetAttunementCapReached(status.count, status.cap)
        : l10n.attunementBlockedCapMessage(status.count, status.cap),
  AttunementBlockReason.duplicate => l10n.attunementBlockedDuplicateMessage,
  AttunementBlockReason.prerequisite =>
    l10n.attunementBlockedPrerequisiteMessage(
      attunementStatusPrerequisiteText(l10n, status) ??
          l10n.attunementPrerequisiteOther,
    ),
  null => null,
};
