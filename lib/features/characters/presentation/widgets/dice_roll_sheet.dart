import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/display_text.dart';
import '../../../../core/widgets/pixel_icon.dart';
import '../../../../core/widgets/pixel_icons/die_result_pixel_icons.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/dice_roller.dart';
import 'dice/d20_roll_sheet_state.dart';
import 'dice/d20_roll_widgets.dart';
import 'dice/dice_haptics.dart';
import 'dice/die_shader_cache.dart';
import 'dice/die_skin.dart';
import 'dice/die_static_face.dart';

// Typedefs historiquement déclarés ici (importés par `damage_roll_sheet.dart`
// et les tests) : déplacés dans `dice/d20_roll_sheet_state.dart` (ticket
// Project #7 #378), réexportés pour ne rien casser.
export 'dice/d20_roll_sheet_state.dart'
    show DiceFlightTrackBuilder, DiceRollAnnouncer;

/// Ouvre le "mini lancer de dé virtuel" d'un jet de compétence, de
/// caractéristique, de sauvegarde ou d'initiative — voir
/// `docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md`, section
/// "Onglet Compétences" : "Jets de compétences/caractéristiques directement
/// lançables depuis la fiche". Tire immédiatement un d20 **en mode normal** à
/// l'ouverture (relançable via "Relancer"), affiche le total (d20 +
/// [modifier]) — jamais écrit en base, jamais partagé avec personne d'autre :
/// un pur confort de jeu local, comme un vrai dé qu'on lance sur la table.
///
/// Le joueur peut choisir Normal / Avantage / Désavantage (P2, 11/11/2026) :
/// choix saisi, jamais déduit, non persisté (retour à Normal à chaque
/// ouverture) ; changer de mode ne relance pas, "Relancer" l'applique.
///
/// Le dé est animé en 3D (P2b, prototype d20) : le résultat est tiré par
/// [DiceRoller] **avant** l'animation (1 400 ms, un tap la saute), qui n'est
/// qu'un habillage ; le texte, la région `liveRegion` et l'annonce n'arrivent
/// qu'une fois le dé posé (immédiatement si les animations sont coupées).
/// [skin] : apparence du dé (défaut [DieSkin.defaultSkin]), aucun sélecteur
/// dans l'UI pour l'instant.
///
/// [label] : nom de la compétence ("Athlétisme"), de la caractéristique
/// ("Force") ou de la sauvegarde affiché en titre. Aucune distinction de
/// traitement entre les cas — le bonus de maîtrise éventuel est déjà reflété
/// dans [modifier] par l'appelant. Ces jets ne sont pas des attaques : on
/// affiche "20 naturel"/"1 naturel", jamais "critique" (RAW).
///
/// [useResultLabel] (optionnel, combat de groupe — saisie d'initiative) : si
/// fourni, un bouton primaire « Utiliser {total} » (libellé construit par
/// l'appelant à partir du total d20 ± modificateur) apparaît une fois le dé
/// posé ; il ferme la feuille et **renvoie le total**. « Relancer » reste
/// possible avant. Sans [useResultLabel] (tous les autres appelants), rien ne
/// change : aucun bouton en plus, le futur se termine toujours à `null`.
Future<int?> showDiceRollSheet(
  BuildContext context, {
  required String label,
  required int modifier,
  String Function(int total)? useResultLabel,
  @visibleForTesting Random? random,
  @visibleForTesting DiceRollAnnouncer announcer = defaultDiceRollAnnouncer,
  @visibleForTesting DieSkin skin = DieSkin.defaultSkin,
  @visibleForTesting DieShaderCache? shaderCache,
  @visibleForTesting VoidCallback? paintProbe,
  @visibleForTesting Random? flightRandom,
  @visibleForTesting DiceFlightTrackBuilder? trackBuilder,
  @visibleForTesting DiceHapticPlayer? haptics,
}) {
  // Chargement du shader pendant l'ouverture de la feuille, jamais pendant
  // l'animation (ne lève jamais : un échec = rendu de niveau 1).
  (shaderCache ?? DieShaderCache.shared).preload(skin.shaderId);
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    // Le dé vole sur la page entière : la feuille laisse de la place (62 % de
    // la hauteur au plus).
    // `maxWidth` 640 : conserve la contrainte M3 par défaut des feuilles.
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.62,
    ),
    builder: (sheetContext) => _DiceRollSheetContent(
      label: label,
      modifier: modifier,
      useResultLabel: useResultLabel,
      random: random,
      announcer: announcer,
      skin: skin,
      shaderCache: shaderCache,
      paintProbe: paintProbe,
      flightRandom: flightRandom,
      trackBuilder: trackBuilder,
      haptics: haptics,
    ),
  );
}

class _DiceRollSheetContent extends StatefulWidget {
  const _DiceRollSheetContent({
    required this.label,
    required this.modifier,
    required this.announcer,
    required this.skin,
    this.useResultLabel,
    this.random,
    this.shaderCache,
    this.paintProbe,
    this.flightRandom,
    this.trackBuilder,
    this.haptics,
  });

  final String label;
  final int modifier;

  /// `null` : feuille classique, sans bouton « Utiliser ».
  final String Function(int total)? useResultLabel;
  final DiceRollAnnouncer announcer;

  /// Injectable uniquement pour les tests (`DiceRoller.rollD20` documente le
  /// même besoin) — `null` en production, `Random()` non déterministe.
  final Random? random;

  final DieSkin skin;
  final DieShaderCache? shaderCache;
  final VoidCallback? paintProbe;

  /// `Random` de la trajectoire du dé (cosmétique, distinct de [random]).
  final Random? flightRandom;

  /// Remplace la simulation (tests : piste fixe ou échec simulé).
  final DiceFlightTrackBuilder? trackBuilder;

  /// Retour haptique (remplaçable dans les tests).
  final DiceHapticPlayer? haptics;

  @override
  State<_DiceRollSheetContent> createState() => _DiceRollSheetContentState();
}

class _DiceRollSheetContentState extends State<_DiceRollSheetContent>
    with
        SingleTickerProviderStateMixin,
        WidgetsBindingObserver,
        D20RollSheetMixin<_DiceRollSheetContent> {
  @override
  int get rollModifier => widget.modifier;

  @override
  Random? get rollRandom => widget.random;

  @override
  DieSkin get rollSkin => widget.skin;

  @override
  DieShaderCache? get rollShaderCache => widget.shaderCache;

  @override
  VoidCallback? get rollPaintProbe => widget.paintProbe;

  @override
  Random? get rollFlightRandom => widget.flightRandom;

  @override
  DiceFlightTrackBuilder? get rollTrackBuilder => widget.trackBuilder;

  @override
  DiceHapticPlayer? get rollHapticPlayer => widget.haptics;

  @override
  DiceRollAnnouncer get rollAnnouncer => widget.announcer;

  @override
  String rollAnnouncement(AppLocalizations l10n, RollResult result) =>
      _semanticsLabel(l10n, result);

  Widget _rerollRow(AppLocalizations l10n) => Wrap(
    alignment: WrapAlignment.center,
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: [
      SecondaryButton(
        label: l10n.diceRollSheetRerollButton,
        surface: SecondaryButtonSurface.parchment,
        // Inactif pendant le lancer.
        onPressed: isRolling ? null : reroll,
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final result = rollResult;
    final isNatural20 = result.isNaturalTwenty;
    final isNatural1 = result.isNaturalOne;

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(color: AppColors.parchmentBg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeaderBar(title: widget.label.toUpperCase()),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RollModeSelector(
                      mode: rollMode,
                      // Changer de mode ne relance pas : seul "Relancer"
                      // applique le nouveau mode.
                      onChanged: (mode) => setState(() => rollMode = mode),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Région live : vide tant que le dé roule, le libellé complet
                    // n'arrive (et n'est annoncé) qu'une fois le dé posé.
                    DiceResultLiveRegion(
                      key: resultKey,
                      settled: rollSettled,
                      label: _semanticsLabel(l10n, result),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Repli : si la couche plein écran échoue, l'ancien
                          // dé statique reprend sa place dans la feuille.
                          if (rollOverlayFailed)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: AppSpacing.md,
                              ),
                              child: DieStaticFace(
                                value: result.kept,
                                emphasis: isNatural20
                                    ? DieStaticFaceEmphasis.naturalTwenty
                                    : isNatural1
                                    ? DieStaticFaceEmphasis.naturalOne
                                    : DieStaticFaceEmphasis.none,
                              ),
                            ),
                          const SizedBox(height: AppSpacing.md),
                          // La formule (source de vérité) apparaît en fondu
                          // en fin de lancer.
                          FadeTransition(
                            opacity: rollController.drive(
                              CurveTween(
                                curve: DiceEndFadeCurve(rollDurationSeconds),
                              ),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                RollResultDetail(result: result),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  l10n.diceRollResultMode(
                                    rollModeName(l10n, result.mode),
                                  ),
                                  textAlign: TextAlign.center,
                                  style: AppTypography.body(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                if (isNatural20 || isNatural1) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  _NaturalBanner(isTwenty: isNatural20),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Avec `useResultLabel`, les actions sont dans un pied fixe
                    // (jamais sous le pli à ×2,0/×3,0) ; sinon, comme avant,
                    // « Relancer » reste dans la zone défilante.
                    if (widget.useResultLabel == null) ...[
                      const SizedBox(height: AppSpacing.lg),
                      _rerollRow(l10n),
                    ],
                  ],
                ),
              ),
            ),
            if (widget.useResultLabel != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Column(
                  key: const Key('diceRollFooter'),
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    PrimaryButton(
                      key: const Key('diceRollUseResult'),
                      label: widget.useResultLabel!(result.total),
                      // Inactif pendant le lancer : le total n'est connu du
                      // joueur qu'une fois le dé posé.
                      onPressed: isRolling
                          ? null
                          : () => Navigator.of(context).pop(result.total),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _rerollRow(l10n),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Libellé complet du résultat, lu par les lecteurs d'écran et annoncé au
/// tirage : « Résultat : d20 17, plus 3, total 20, 20 naturel ».
String _semanticsLabel(AppLocalizations l10n, RollResult result) {
  final dice = rollDiceSemantics(l10n, result);
  final parts = [
    l10n.diceRollSemanticsResult(
      result.kept,
      rollModifierSemantics(l10n, result.modifier),
      result.total,
    ),
    ?dice,
    if (result.isNaturalTwenty) l10n.diceRollSheetNatural20.toLowerCase(),
    if (result.isNaturalOne) l10n.diceRollSheetNatural1.toLowerCase(),
  ];
  return parts.join(', ');
}

/// "20 naturel" / "1 naturel" : icône + texte (jamais la couleur seule). Pas
/// de « critique » : ce mot n'a de sens RAW que pour une attaque.
class _NaturalBanner extends StatelessWidget {
  const _NaturalBanner({required this.isTwenty});

  final bool isTwenty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final color = isTwenty ? AppColors.goldEnd : AppColors.accentBrick;

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      children: [
        // Icône pixel provisoire (P2b) : étoile / crâne, jamais la couleur
        // seule (la mention texte suit).
        PixelIcon(
          key: ValueKey(isTwenty ? 'natural-icon-star' : 'natural-icon-skull'),
          matrix:
              kDieResultPixelMatrices[isTwenty ? kDieStarKey : kDieSkullKey]!,
          size: 16,
          color: color,
        ),
        DisplayText(
          isTwenty ? l10n.diceRollSheetNatural20 : l10n.diceRollSheetNatural1,
          textAlign: TextAlign.center,
          style: AppTypography.display(fontSize: 11, color: color),
        ),
      ],
    );
  }
}
