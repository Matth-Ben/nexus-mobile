import '../../characters/domain/invocations_known_progression.dart';
import '../../characters/domain/warlock_pact.dart';

/// Données nécessaires à `InvocationsStepScreen` (Groupe B, ticket Project
/// #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 2) pour l'unique
/// itération possible de cet écran (jamais de boucle : un build ne contient
/// jamais deux fois l'Occultiste).
class InvocationsCreationItem {
  const InvocationsCreationItem({
    required this.classId,
    required this.classLevel,
    required this.quota,
    required this.knownPact,
    required this.knownCantripSpellIds,
  });

  final int classId;

  /// Niveau FINAL de l'Occultiste dans le build.
  final int classLevel;

  /// `InvocationsKnownProgression.invocationsKnownByLevel[classLevel]` —
  /// toujours strictement positif (voir [InvocationsCreationPlanner.plan]).
  final int quota;

  /// Pacte déjà résolu par la boucle généralisée "Sorts" (onglet "Pacte",
  /// AVANT cet écran — dépendance d'ordre RAW, voir
  /// `docs/regles-choix-classe-avances.md` Groupe B), `null` si l'Occultiste
  /// n'a pas encore atteint le niveau 3 (ne devrait jamais arriver ici, le
  /// quota d'invocations n'étant jamais positif avant le niveau 2 et le
  /// pacte étant résolu dès le niveau 3 — mais certaines invocations
  /// n'exigent aucun pacte précis, `null` reste un état valide pour elles).
  final WarlockPact? knownPact;

  /// `spells.id` des sorts mineurs déjà connus de l'Occultiste (classe
  /// lanceuse "Arcanes mystiques", boucle généralisée "Sorts") — pour
  /// `LevelUpInvocationOption.eligibilityFor`.
  final Set<int> knownCantripSpellIds;
}

/// Calcule l'unique itération du Groupe B — ticket Project #7 PR 5/6.
///
/// `null` si aucune classe du build n'est l'Occultiste, ou si son quota
/// d'invocations à son niveau final est nul (RAW doc table B1 : jamais avant
/// le niveau 2) — `InvocationsStepScreen` n'est alors jamais poussé, voir
/// `presentation/multiclass_spells_step_view.dart::_submit`.
abstract final class InvocationsCreationPlanner {
  static InvocationsCreationItem? plan({
    required int classId,
    required int classLevel,
    required String? warlockPactKey,
    required Set<int> knownCantripSpellIds,
  }) {
    final quota =
        InvocationsKnownProgression.invocationsKnownByLevel[classLevel] ?? 0;
    if (quota <= 0) return null;
    return InvocationsCreationItem(
      classId: classId,
      classLevel: classLevel,
      quota: quota,
      knownPact: WarlockPact.fromKey(warlockPactKey),
      knownCantripSpellIds: knownCantripSpellIds,
    );
  }
}
