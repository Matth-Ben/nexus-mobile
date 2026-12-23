import 'dart:math';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../../l10n/app_localizations.dart';
import '../../../domain/dice3d/dice_flight_simulator.dart';
import '../../../domain/dice3d/die_geometries.dart';
import '../../../domain/dice3d/die_math.dart';
import '../../../domain/dice_roller.dart';
import 'dice_haptics.dart';
import 'die_flight.dart';
import 'die_flight_layer.dart';
import 'die_flight_runner.dart';
import 'die_motion.dart';
import 'die_painter.dart';
import 'die_shader_cache.dart';
import 'die_skin.dart';

/// Construit la piste d'un lancer (remplace la simulation dans les tests) ;
/// `null` = la simulation a échoué (repli niveau 0).
typedef DiceFlightTrackBuilder = DiceFlightTrack? Function(
  DiceFlightLayout layout,
  List<Quat> targets,
  double duration,
);

/// Annonce d'accessibilité du résultat d'un jet (remplaçable dans les tests).
typedef DiceRollAnnouncer = void Function(BuildContext context, String text);

/// Annonce par défaut (lecteur d'écran) d'un résultat de jet.
void defaultDiceRollAnnouncer(BuildContext context, String text) {
  SemanticsService.sendAnnouncement(
    View.of(context),
    text,
    Directionality.of(context),
  );
}

/// Mécanique commune des feuilles qui lancent un **d20** animé en 3D (jet de
/// compétence/caractéristique/sauvegarde de `dice_roll_sheet.dart`, jet
/// d'attaque d'arme de `weapon_attack_sheet.dart`, ticket Project #7 #378) :
/// tirage avant l'animation ([DiceRoller.rollD20Check]), couche plein écran
/// du dé dans l'`Overlay` racine, saut au tap, haptique, repli statique si la
/// couche échoue, annonce du résultat une fois le dé posé.
///
/// Extraite de `dice_roll_sheet.dart`, avec deux ajouts : défilement vers
/// le résultat une fois le dé posé ([resultKey]) et masquage de la couche
/// du dé pendant qu'une autre feuille de dés est empilée
/// ([setDiceOverlayHidden]) ;
/// la feuille fournit ses paramètres ([rollModifier], points d'injection de
/// test) et le texte annoncé ([rollAnnouncement]).
///
/// Mode ([rollMode]) : jamais persisté, Normal à chaque ouverture ; le
/// changer ne relance pas, seul [reroll] l'applique (P2, 11/11/2026).
mixin D20RollSheetMixin<T extends StatefulWidget>
    on State<T>, TickerProvider, WidgetsBindingObserver {
  /// Modificateur ajouté au d20.
  int get rollModifier;

  /// Injectable uniquement pour les tests — `null` en production.
  Random? get rollRandom;

  DieSkin get rollSkin;
  DieShaderCache? get rollShaderCache;
  VoidCallback? get rollPaintProbe;

  /// `Random` de la trajectoire du dé (cosmétique, distinct de [rollRandom]).
  Random? get rollFlightRandom;

  /// Remplace la simulation (tests : piste fixe ou échec simulé).
  DiceFlightTrackBuilder? get rollTrackBuilder;

  /// Retour haptique (remplaçable dans les tests).
  DiceHapticPlayer? get rollHapticPlayer;

  DiceRollAnnouncer get rollAnnouncer;

  /// Texte annoncé (et porté par la région live) une fois le dé posé.
  String rollAnnouncement(AppLocalizations l10n, RollResult result);

  /// Mode choisi pour le PROCHAIN jet.
  RollMode rollMode = RollMode.normal;

  /// Tiré avant toute animation : l'animation ne fait que converger vers lui.
  late RollResult rollResult = _roll();

  /// Contrôleur unique de l'animation (1 400 ms, + 120 ms pour le second dé).
  late final AnimationController rollController;

  bool _settled = false;
  bool _started = false;
  bool _starting = false;
  RollResult? _announcedFor;

  OverlayEntry? _entry;
  ValueNotifier<DiceFlightConfig>? _flightConfig;
  final ValueNotifier<bool> _settledNotifier = ValueNotifier<bool>(false);

  /// `true` : la couche du dé est masquée (une autre feuille de dés est
  /// empilée par-dessus, jamais deux jeux de dés à l'écran).
  final ValueNotifier<bool> _overlayHidden = ValueNotifier<bool>(false);

  late final DiceHapticsDriver _haptics = DiceHapticsDriver(
    rollHapticPlayer ?? const SystemDiceHapticPlayer(),
  );

  DiceFlightTrack? _track;
  double _durationSeconds = DiceFlightLayout.durationFor(1);
  DieSkipState _skipState = DieSkipState();
  bool _overlayFailed = false;

  /// `true` une fois le dé posé : texte, région live et annonce suivent.
  bool get rollSettled => _settled;

  bool get isRolling => !_settled;

  /// La couche n'a pas pu être posée ou dessinée : la feuille réaffiche le
  /// dé statique.
  bool get rollOverlayFailed => _overlayFailed;

  /// Durée du lancer courant (fondu de fin de la formule).
  double get rollDurationSeconds => _durationSeconds;

  /// Clé à poser sur la région du résultat (`DiceResultLiveRegion`) : une
  /// fois le dé posé, la zone défilante y est amenée si le résultat est sous
  /// le pli (grande police, décision `direction-artistique` du 23/12/2026),
  /// sans effet s'il est déjà visible.
  final GlobalKey resultKey = GlobalKey(debugLabel: 'diceRollResult');

  /// Masque (ou réaffiche) le dé posé dans la couche racine.
  void setDiceOverlayHidden(bool hidden) => _overlayHidden.value = hidden;

  @override
  void initState() {
    super.initState();
    rollController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..addStatusListener(_onStatus);
    // Contrôleur linéaire : seules courbes = ressort et orientation de la
    // simulation (aucune courbe ici).
    rollController.addListener(_onTick);
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _insertOverlay());
  }

  DiceFlightConfig _buildFlightConfig() {
    final view = View.of(context);
    final dpr = view.devicePixelRatio;
    final result = rollResult;
    final layout = DiceFlightLayout.compute(
      view.physicalSize / dpr,
      paddingTop: view.padding.top / dpr,
      paddingBottom: view.padding.bottom / dpr,
      count: result.dice.length,
    );
    final duration = DiceFlightLayout.durationFor(result.dice.length);
    final targets = [
      for (final value in result.dice) DieKind.d20.orientationForValue(value),
    ];
    final random = rollFlightRandom ?? Random();
    DiceFlightTrack? track;
    try {
      track =
          rollTrackBuilder?.call(layout, targets, duration) ??
          (rollTrackBuilder == null
              ? DiceFlightSimulator.simulate(
                  layout.arena(targets, duration),
                  random,
                )
              : null);
    } on Object catch (error) {
      if (kDebugMode) debugPrint('Simulation du dé échouée : $error');
    }
    _track = track;
    _skipState = DieSkipState();
    _durationSeconds =
        track?.duration ??
        DieTimeline.totalDuration(result.dice.length).inMilliseconds / 1000;
    final natural = result.isNaturalTwenty
        ? DieNatural.twenty
        : result.isNaturalOne
        ? DieNatural.one
        : DieNatural.none;
    return DiceFlightConfig(
      values: result.dice,
      kind: DieKind.d20,
      skin: rollSkin,
      layout: layout,
      track: track,
      skip: _skipState,
      flightRandom: random,
      shaderCache: rollShaderCache,
      paintProbe: rollPaintProbe,
      onFailure: _onOverlayFailure,
      discardedIndex: result.discardedIndex,
      natural: natural,
      labelKind: result.dice.length == 2
          ? DieFlightLabelKind.keptDiscarded
          : DieFlightLabelKind.none,
      primaryFlags: result.dice.length == 2
          ? [result.discardedIndex != 0, result.discardedIndex != 1]
          : null,
    );
  }

  bool get _animationsDisabled => MediaQuery.disableAnimationsOf(context);

  bool get _accessibleNavigation => MediaQuery.accessibleNavigationOf(context);

  bool get _reducedMotion => _animationsDisabled || _accessibleNavigation;

  void _insertOverlay() {
    if (!mounted || _overlayFailed || _entry != null) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      _failOverlay();
      return;
    }
    _entry = OverlayEntry(
      builder: (_) => ValueListenableBuilder<bool>(
        valueListenable: _overlayHidden,
        builder: (context, hidden, child) =>
            Offstage(offstage: hidden, child: child),
        child: DiceFlightLayer(
          progress: rollController,
          config: _flightConfig!,
          settled: _settledNotifier,
          onSkip: _skip,
        ),
      ),
    );
    overlay.insert(_entry!);
  }

  void _onOverlayFailure() {
    // Appelé depuis la phase de dessin : on attend la fin de l'image.
    WidgetsBinding.instance.addPostFrameCallback((_) => _failOverlay());
  }

  void _failOverlay() {
    if (!mounted || _overlayFailed) return;
    _removeEntry();
    setState(() => _overlayFailed = true);
    rollController.value = 1;
    _settle();
  }

  void _removeEntry() {
    _entry?.remove();
    _entry?.dispose();
    _entry = null;
  }

  @override
  void didChangeMetrics() {
    // Changement de métriques en vol : saut à l'état posé et repos recalculé
    // pour la nouvelle taille d'écran.
    if (rollController.isAnimating) rollController.value = 1;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _flightConfig == null) return;
      _flightConfig!.value = _buildFlightConfig();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _startRoll();
    } else if (_reducedMotion && rollController.isAnimating) {
      // Les animations viennent d'être coupées en cours de lancer : pose
      // immédiate.
      rollController.value = 1;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // La couche plein écran disparaît avec la feuille.
    _removeEntry();
    rollController.dispose();
    _flightConfig?.dispose();
    _settledNotifier.dispose();
    _overlayHidden.dispose();
    super.dispose();
  }

  RollResult _roll() => DiceRoller.rollD20Check(
    mode: rollMode,
    modifier: rollModifier,
    random: rollRandom,
  );

  /// Relance avec [rollMode] (inactif pendant le lancer).
  void reroll() {
    if (isRolling) return;
    setState(() {
      rollResult = _roll();
      _startRoll();
    });
  }

  void _startRoll() {
    _starting = true;
    _settled = false;
    _settledNotifier.value = false;
    final config = _buildFlightConfig();
    if (_flightConfig == null) {
      _flightConfig = ValueNotifier(config);
    } else {
      _flightConfig!.value = config;
    }
    rollController.duration = Duration(
      milliseconds: (_durationSeconds * 1000).round(),
    );
    _haptics.start(
      DiceHapticsPlan.build(
        impacts: _track?.impacts ?? const [],
        duration: _durationSeconds,
        reducedMotion: _animationsDisabled,
        accessibleNavigation: _accessibleNavigation,
      ),
    );
    // Couche en échec : pas de vol, pose immédiate (le dé statique ne doit
    // pas révéler le résultat avant le fondu).
    if (_reducedMotion || _overlayFailed) {
      rollController.value = 1;
      // Déjà à 1 (relance) : aucun changement de statut n'est notifié.
      _settle();
    } else {
      rollController.forward(from: 0);
    }
    _starting = false;
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _settle();
  }

  void _onTick() {
    if (rollController.isAnimating && !_skipState.active) {
      _haptics.tick(rollController.value * _durationSeconds);
    }
  }

  void _settle() {
    if (_settled) return;
    _settled = true;
    _settledNotifier.value = true;
    _haptics.settle();
    if (!_starting && mounted) setState(() {});
    _announceAfterFrame();
    _revealResultAfterFrame();
  }

  /// Après la frame (comme l'annonce) : amène le résultat dans la zone
  /// visible s'il est sous le pli, jamais d'effet s'il l'est déjà
  /// (`keepVisibleAtEnd`). Instantané si le mouvement est réduit.
  void _revealResultAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_settled) return;
      final resultContext = resultKey.currentContext;
      if (resultContext == null) return;
      // Résultat plus haut que la zone visible (×3 avec pied fixe) : son
      // haut (la formule et le total) passe avant son bas, sinon le total
      // sortirait par le haut.
      final box = resultContext.findRenderObject();
      final viewport = Scrollable.maybeOf(resultContext)?.position;
      final tallerThanViewport =
          box is RenderBox &&
          viewport != null &&
          viewport.hasViewportDimension &&
          box.size.height > viewport.viewportDimension;
      Scrollable.ensureVisible(
        resultContext,
        alignmentPolicy: tallerThanViewport
            ? ScrollPositionAlignmentPolicy.explicit
            : ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: _reducedMotion
            ? Duration.zero
            : const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    });
  }

  /// Tap pendant le lancer : glissement doux de 160 ms vers l'état posé.
  void _skip() {
    if (!rollController.isAnimating || _skipState.active) return;
    _skipState.begin(rollController.value);
    _haptics.cancelImpacts();
    rollController.animateTo(
      1,
      duration: const Duration(milliseconds: DieSkipState.durationMs),
      curve: Curves.linear,
    );
  }

  void _announceAfterFrame() {
    final roll = rollResult;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_settled || identical(_announcedFor, roll)) return;
      if (!identical(roll, rollResult)) return;
      _announcedFor = roll;
      rollAnnouncer(
        context,
        rollAnnouncement(AppLocalizations.of(context)!, roll),
      );
    });
  }
}
