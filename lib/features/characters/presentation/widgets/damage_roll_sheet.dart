import 'dart:math';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/dice3d/dice_flight_simulator.dart';
import '../../domain/dice3d/die_geometries.dart';
import '../../domain/dice_roller.dart';
import '../../domain/signed_modifier_formatter.dart';
import 'dice/dice_haptics.dart';
import 'dice/die_flight.dart';
import 'dice/die_flight_layer.dart';
import 'dice/die_flight_runner.dart';
import 'dice/die_motion.dart';
import 'dice/die_shader_cache.dart';
import 'dice/die_skin.dart';
import 'dice/die_static_face.dart';
import 'dice_roll_sheet.dart' show DiceFlightTrackBuilder, DiceRollAnnouncer;

/// Ouvre le "mini lancer de dé virtuel" d'un jet de dégâts (arme équipée,
/// arme de pacte — voir `roll_damage_link.dart`) : même coquille que
/// [showDiceRollSheet] (`SheetHeaderBar`, fond parchemin, dé animé en plein
/// écran), mais **jamais** de sélecteur Normal/Avantage/Désavantage ni de
/// halo "20/1 naturel" (RAW incontestable : un jet de dégâts n'a jamais
/// d'avantage/désavantage) — ticket "Dé 3D façon Baldur's Gate 3", PR 2/2.
///
/// [rolls] : un ou plusieurs lancers de dégâts, lancés **successivement**
/// dans la même feuille (jet mixte, ex. 1d8 tranchant + 1d6 feu) — jamais
/// combinés en un seul total, chaque type de dégâts reste distinct. Chaque
/// lancer suit sa propre règle d'affichage selon son nombre de dés :
/// - 1 ou 2 dés du même type (y compris un d100, qui compte comme 2 dés
///   d10) : dé(s) animé(s) en 3D, comme un d20.
/// - 3 dés ou plus : repli groupé immédiat (pas de simulation physique à N
///   corps), pastilles statiques compactes + une ligne de total agrégé.
///
/// Jamais de valeur de retour (contrairement à [showDiceRollSheet]/
/// `useResultLabel`) : un jet de dégâts n'alimente aucun état du
/// personnage, c'est un pur confort de jeu local.
///
/// [floorTotalAtZero] (paramètre explicite, ticket Project #7 #378) :
/// `true` pour un vrai jet de DÉGÂTS — un total brut négatif s'affiche « = 0 »
/// suivi de « Les dégâts ne descendent jamais sous 0. » (décision de
/// Matthias du 23/12/2026) ; `false` pour le lancer libre
/// (`free_dice_roll_sheet.dart`), qui réutilise cette feuille sans être un
/// jet de dégâts et garde ses totaux négatifs.
Future<void> showDamageRollSheet(
  BuildContext context, {
  required String label,
  required List<DamageRollSpec> rolls,
  required bool floorTotalAtZero,
  @visibleForTesting Random? random,
  @visibleForTesting DiceRollAnnouncer? announcer,
  @visibleForTesting DieSkin skin = DieSkin.defaultSkin,
  @visibleForTesting DieShaderCache? shaderCache,
  @visibleForTesting VoidCallback? paintProbe,
  @visibleForTesting Random? flightRandom,
  @visibleForTesting DiceFlightTrackBuilder? trackBuilder,
  @visibleForTesting DiceHapticPlayer? haptics,
}) {
  assert(rolls.isNotEmpty, 'showDamageRollSheet : au moins un lancer.');
  (shaderCache ?? DieShaderCache.shared).preload(skin.shaderId);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.62,
    ),
    builder: (sheetContext) => _DamageRollSheetContent(
      label: label,
      rolls: rolls,
      floorTotalAtZero: floorTotalAtZero,
      random: random,
      announcer: announcer ?? _defaultAnnouncer,
      skin: skin,
      shaderCache: shaderCache,
      paintProbe: paintProbe,
      flightRandom: flightRandom,
      trackBuilder: trackBuilder,
      haptics: haptics,
    ),
  );
}

void _defaultAnnouncer(BuildContext context, String text) {
  // Même mécanisme que `dice_roll_sheet.dart::_defaultAnnouncer` (dupliqué
  // ici tel quel, non exporté par ce fichier) : import différé pour éviter
  // un cycle entre les deux feuilles.
  SemanticsService.sendAnnouncement(
    View.of(context),
    text,
    Directionality.of(context),
  );
}

/// Un lancer déjà résolu (dés déjà tirés) : [values] sont les tirages BRUTS
/// (1 par dé pour un lancer classique, [tensDie, unitsDie] pour un d100).
class _ResolvedRoll {
  _ResolvedRoll({
    required this.spec,
    required this.values,
    required this.floorAtZero,
    this.d100,
  });

  final DamageRollSpec spec;
  final List<int> values;

  /// Voir `showDamageRollSheet.floorTotalAtZero`.
  final bool floorAtZero;

  /// Non `null` seulement si `spec.sides == 100`.
  final D100RollResult? d100;

  bool get isD100 => d100 != null;

  /// Animé en 3D (1 ou 2 dés, y compris la paire d'un d100) ou repli groupé
  /// (3 dés ou plus).
  bool get animated => values.length <= 2;

  int get diceTotal => d100?.diceTotal ?? values.fold(0, (a, b) => a + b);
  int get rawTotal => diceTotal + spec.modifier;

  /// `true` si le total affiché a été ramené à 0 (jet de dégâts seulement).
  bool get isFloored => floorAtZero && rawTotal < 0;

  int get total => isFloored ? 0 : rawTotal;

  static _ResolvedRoll roll(
    DamageRollSpec spec,
    Random? random, {
    required bool floorAtZero,
  }) {
    if (spec.sides == 100) {
      final r = DiceRoller.rollD100(modifier: spec.modifier, random: random);
      return _ResolvedRoll(
        spec: spec,
        values: [r.tensDie, r.unitsDie],
        floorAtZero: floorAtZero,
        d100: r,
      );
    }
    final r = DiceRoller.rollDamage(
      count: spec.count,
      sides: spec.sides,
      modifier: spec.modifier,
      random: random,
    );
    return _ResolvedRoll(spec: spec, values: r.dice, floorAtZero: floorAtZero);
  }
}

class _DamageRollSheetContent extends StatefulWidget {
  const _DamageRollSheetContent({
    required this.label,
    required this.rolls,
    required this.floorTotalAtZero,
    required this.announcer,
    required this.skin,
    this.random,
    this.shaderCache,
    this.paintProbe,
    this.flightRandom,
    this.trackBuilder,
    this.haptics,
  });

  final String label;
  final List<DamageRollSpec> rolls;
  final bool floorTotalAtZero;
  final DiceRollAnnouncer announcer;
  final Random? random;
  final DieSkin skin;
  final DieShaderCache? shaderCache;
  final VoidCallback? paintProbe;
  final Random? flightRandom;
  final DiceFlightTrackBuilder? trackBuilder;
  final DiceHapticPlayer? haptics;

  @override
  State<_DamageRollSheetContent> createState() =>
      _DamageRollSheetContentState();
}

class _DamageRollSheetContentState extends State<_DamageRollSheetContent>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  int _rollIndex = 0;
  late _ResolvedRoll _roll = _rollAt(0);
  bool _started = false;

  /// Contrôleur unique, réutilisé par tous les lancers de cette feuille :
  /// vol 3D (1 400 ms + 120 ms pour un second dé) pour un lancer animé,
  /// fondu court (200 ms) pour un repli groupé.
  late final AnimationController _controller;

  bool _settled = false;
  bool _starting = false;
  _ResolvedRoll? _announcedFor;

  OverlayEntry? _entry;
  ValueNotifier<DiceFlightConfig>? _flightConfig;
  final ValueNotifier<bool> _settledNotifier = ValueNotifier<bool>(false);

  late final DiceHapticsDriver _haptics = DiceHapticsDriver(
    widget.haptics ?? const SystemDiceHapticPlayer(),
  );

  DiceFlightTrack? _track;
  double _durationSeconds = DiceFlightLayout.durationFor(1);
  DieSkipState _skipState = DieSkipState();
  bool _overlayFailed = false;

  _ResolvedRoll _rollAt(int index) => _ResolvedRoll.roll(
    widget.rolls[index],
    widget.random,
    floorAtZero: widget.floorTotalAtZero,
  );

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..addStatusListener(_onStatus);
    _controller.addListener(_onTick);
    WidgetsBinding.instance.addObserver(this);
    // L'insertion réelle (`overlay.insert`) est reportée après la frame par
    // `_startRoll` lui-même, jamais ici : rien à montrer avant le premier
    // lancer (`didChangeDependencies`, qui tourne après `initState`).
  }

  bool get _animationsDisabled => MediaQuery.disableAnimationsOf(context);
  bool get _accessibleNavigation => MediaQuery.accessibleNavigationOf(context);
  bool get _reducedMotion => _animationsDisabled || _accessibleNavigation;
  bool get _isRolling => !_settled;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _startRoll();
    } else if (_reducedMotion && _controller.isAnimating) {
      _controller.value = 1;
    }
  }

  void _insertOverlayIfNeeded() {
    // Rien à montrer tant qu'aucun lancer animé n'a encore démarré (ex. le
    // premier lancer d'une feuille mixte est un repli groupé) : `_startRoll`
    // rappelle cette méthode dès qu'un lancer animé démarre réellement.
    if (!mounted || _overlayFailed || _entry != null || _flightConfig == null) {
      return;
    }
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) {
      _failOverlay();
      return;
    }
    _entry = OverlayEntry(
      builder: (_) => DiceFlightLayer(
        progress: _controller,
        config: _flightConfig!,
        settled: _settledNotifier,
        onSkip: _skip,
      ),
    );
    overlay.insert(_entry!);
  }

  void _onOverlayFailure() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _failOverlay());
  }

  void _failOverlay() {
    if (!mounted || _overlayFailed) return;
    _removeEntry();
    setState(() => _overlayFailed = true);
    _controller.value = 1;
    _settle();
  }

  void _removeEntry() {
    _entry?.remove();
    _entry?.dispose();
    _entry = null;
  }

  @override
  void didChangeMetrics() {
    if (!_roll.animated) return;
    if (_controller.isAnimating) _controller.value = 1;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _flightConfig == null) return;
      _flightConfig!.value = _buildFlightConfig();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _removeEntry();
    _controller.dispose();
    _flightConfig?.dispose();
    _settledNotifier.dispose();
    super.dispose();
  }

  DiceFlightConfig _buildFlightConfig() {
    final view = View.of(context);
    final dpr = view.devicePixelRatio;
    final roll = _roll;
    final kind = roll.isD100 ? DieKind.d10 : DieKind.fromSides(roll.spec.sides);
    final layout = DiceFlightLayout.compute(
      view.physicalSize / dpr,
      paddingTop: view.padding.top / dpr,
      paddingBottom: view.padding.bottom / dpr,
      count: roll.values.length,
    );
    final duration = DiceFlightLayout.durationFor(roll.values.length);
    final targets = [
      for (final value in roll.values) kind.orientationForValue(value),
    ];
    final random = widget.flightRandom ?? Random();
    DiceFlightTrack? track;
    try {
      track =
          widget.trackBuilder?.call(layout, targets, duration) ??
          (widget.trackBuilder == null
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
        DieTimeline.totalDuration(roll.values.length).inMilliseconds / 1000;
    return DiceFlightConfig(
      values: roll.values,
      kind: kind,
      skin: widget.skin,
      layout: layout,
      track: track,
      skip: _skipState,
      flightRandom: random,
      shaderCache: widget.shaderCache,
      paintProbe: widget.paintProbe,
      onFailure: _onOverlayFailure,
      labelKind: roll.isD100
          ? DieFlightLabelKind.tensUnits
          : DieFlightLabelKind.none,
      primaryFlags: roll.isD100 ? const [true, false] : null,
    );
  }

  /// Lance l'animation (ou le fondu immédiat du repli groupé) du lancer
  /// courant.
  void _startRoll() {
    final roll = _roll;
    _starting = true;
    _settled = false;
    _settledNotifier.value = false;
    _skipState = DieSkipState();

    if (!roll.animated) {
      // Repli groupé (3 dés ou plus) : jamais de simulation physique à N
      // corps (décision actée) — affichage immédiat, éventuellement un
      // fondu court (~200 ms), jamais de suspense.
      _controller.duration = const Duration(milliseconds: 200);
      _removeEntry();
      if (_reducedMotion) {
        _controller.value = 1;
        _settle();
      } else {
        _controller.forward(from: 0);
      }
      _starting = false;
      return;
    }

    final config = _buildFlightConfig();
    if (_flightConfig == null) {
      _flightConfig = ValueNotifier(config);
    } else {
      _flightConfig!.value = config;
    }
    // Jamais `overlay.insert()` synchrone ici : `_startRoll` tourne depuis
    // `didChangeDependencies` (donc pendant la construction du premier
    // frame) pour le premier lancer — `OverlayState.insert` appelle son
    // propre `setState`, interdit pendant une construction en cours (voir
    // `dice_roll_sheet.dart::_insertOverlay`, le même report après la frame).
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _insertOverlayIfNeeded(),
    );
    _controller.duration = Duration(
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
    if (_reducedMotion || _overlayFailed) {
      _controller.value = 1;
      _settle();
    } else {
      _controller.forward(from: 0);
    }
    _starting = false;
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) _settle();
  }

  void _onTick() {
    if (_roll.animated && _controller.isAnimating && !_skipState.active) {
      _haptics.tick(_controller.value * _durationSeconds);
    }
  }

  void _settle() {
    if (_settled) return;
    _settled = true;
    _settledNotifier.value = true;
    if (_roll.animated) _haptics.settle();
    if (!_starting && mounted) setState(() {});
    _announceAfterFrame();
  }

  void _skip() {
    if (!_roll.animated) return;
    if (!_controller.isAnimating || _skipState.active) return;
    _skipState.begin(_controller.value);
    _haptics.cancelImpacts();
    _controller.animateTo(
      1,
      duration: const Duration(milliseconds: DieSkipState.durationMs),
      curve: Curves.linear,
    );
  }

  void _announceAfterFrame() {
    final roll = _roll;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_settled || !identical(roll, _roll)) return;
      if (identical(_announcedFor, roll)) return;
      _announcedFor = roll;
      widget.announcer(
        context,
        _semanticsLabel(AppLocalizations.of(context)!, roll),
      );
    });
  }

  void _nextRoll() {
    if (_isRolling) return;
    if (_rollIndex >= widget.rolls.length - 1) return;
    setState(() {
      _rollIndex++;
      _roll = _rollAt(_rollIndex);
      _startRoll();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final roll = _roll;
    final hasNext = _rollIndex < widget.rolls.length - 1;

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
                child: Semantics(
                  liveRegion: true,
                  container: true,
                  label: _settled ? _semanticsLabel(l10n, roll) : '',
                  child: ExcludeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (roll.animated)
                          _AnimatedRollBody(
                            key: ValueKey('roll-$_rollIndex'),
                            roll: roll,
                            controller: _controller,
                            overlayFailed: _overlayFailed,
                            durationSeconds: _durationSeconds,
                          )
                        else
                          _GroupedRollBody(
                            key: ValueKey('roll-$_rollIndex'),
                            roll: roll,
                            controller: _controller,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (hasNext)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: PrimaryButton(
                  key: const Key('damageRollNextButton'),
                  label: l10n.rollDamageActionLabel(
                    widget.rolls[_rollIndex + 1].notation,
                  ),
                  onPressed: _isRolling ? null : _nextRoll,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Corps d'un lancer animé (1 ou 2 dés, y compris la paire d'un d100) :
/// repli statique si la couche plein écran échoue, puis formule en fondu.
class _AnimatedRollBody extends StatelessWidget {
  const _AnimatedRollBody({
    required this.roll,
    required this.controller,
    required this.overlayFailed,
    required this.durationSeconds,
    super.key,
  });

  final _ResolvedRoll roll;
  final AnimationController controller;
  final bool overlayFailed;
  final double durationSeconds;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (overlayFailed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.sm,
              children: [
                for (final value in roll.values) DieStaticFace(value: value),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.md),
        FadeTransition(
          opacity: controller.drive(
            CurveTween(curve: _EndFadeCurve(durationSeconds)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _FormulaText(_formula(AppLocalizations.of(context)!, roll)),
              if (roll.isFloored) const _FloorNote(),
            ],
          ),
        ),
      ],
    );
  }
}

/// Repli groupé (3 dés ou plus) : pastilles statiques compactes + une ligne
/// de total agrégé, affichage immédiat (jamais de suspense).
class _GroupedRollBody extends StatelessWidget {
  const _GroupedRollBody({
    required this.roll,
    required this.controller,
    super.key,
  });

  final _ResolvedRoll roll;
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: controller,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final value in roll.values)
                ExcludeSemantics(
                  child: DieStaticFace(value: value, compact: true),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _FormulaText(_formula(AppLocalizations.of(context)!, roll)),
          if (roll.isFloored) const _FloorNote(),
        ],
      ),
    );
  }
}

/// « Les dégâts ne descendent jamais sous 0. » — sous la formule d'un jet de
/// dégâts dont le total brut était négatif (ticket Project #7 #378).
class _FloorNote extends StatelessWidget {
  const _FloorNote();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Text(
        AppLocalizations.of(context)!.damageRollSheetFloorNote,
        textAlign: TextAlign.center,
        style: AppTypography.body(fontSize: 12, color: AppColors.textSecondary),
      ),
    );
  }
}

class _FormulaText extends StatelessWidget {
  const _FormulaText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: AppTypography.body(fontSize: 20, fontWeight: FontWeight.w800),
    );
  }
}

/// Ligne de formule (côté affiché), identique pour le corps animé et le
/// repli groupé — voir la documentation des clés `.arb` correspondantes.
String _formula(AppLocalizations l10n, _ResolvedRoll roll) {
  final spec = roll.spec;
  final modifier = SignedModifierFormatter.format(spec.modifier);
  final base = switch ((roll.isD100, roll.animated)) {
    (true, _) => l10n.damageRollSheetFormulaD100(
      roll.d100!.tensValue,
      roll.d100!.unitsValue,
      modifier,
      roll.total,
    ),
    (false, true) => l10n.damageRollSheetFormula(
      spec.notation,
      roll.values.join(', '),
      modifier,
      roll.total,
    ),
    (false, false) => l10n.damageRollSheetGroupedFormula(
      spec.notation,
      modifier,
      roll.total,
    ),
  };
  final type = spec.damageType;
  return type == null ? base : '$base $type';
}

/// Libellé d'accessibilité du résultat — « Dégâts : d6 4, d6 2, d6 6, plus
/// 3, total 15[, dégâts tranchant] ».
String _semanticsLabel(AppLocalizations l10n, _ResolvedRoll roll) {
  final spec = roll.spec;
  final parts = <String>[
    if (roll.isD100)
      l10n.damageRollSheetSemanticsD100(
        roll.d100!.tensValue,
        roll.d100!.unitsValue,
      )
    else
      for (final value in roll.values)
        l10n.damageRollSheetSemanticsDie(spec.sides, value),
    if (spec.modifier != 0)
      spec.modifier < 0
          ? l10n.diceRollSemanticsModifierMinus(-spec.modifier)
          : l10n.diceRollSemanticsModifierPlus(spec.modifier),
    l10n.damageRollSheetSemanticsTotal(roll.total),
    if (spec.damageType != null) l10n.damageRollSemanticsType(spec.damageType!),
  ];
  final label = '${l10n.damageRollSheetResultLead} ${parts.join(', ')}';
  return roll.isFloored ? '$label. ${l10n.damageRollSheetFloorNote}' : label;
}

/// Fondu de la formule : derniers 200 ms du contrôleur unique (dupliqué
/// depuis `dice_roll_sheet.dart`, même rationale de duplication que le reste
/// de ce dépôt pour un si petit utilitaire).
class _EndFadeCurve extends Curve {
  const _EndFadeCurve(this.totalSeconds);

  final double totalSeconds;

  @override
  double transformInternal(double t) =>
      ((t * totalSeconds - (totalSeconds - 0.2)) / 0.2).clamp(0.0, 1.0);
}
