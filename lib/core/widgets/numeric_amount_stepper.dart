import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'amount_input.dart';
import 'sheet_control_surface.dart';
import 'sheet_glyph.dart';
import 'sheet_round_button.dart';

/// Montant d'une fenêtre (PV, monnaies, prix), `V3SheetPV.dc.html:308-311`
/// (tickets Project #7 #417 et #418) : ronds de 40 autour d'un champ numérique
/// (clavier numérique, chiffres seulement, vide = 0, borné à `[0, max]`). Un
/// appui long sur +/- répète l'action avec une accélération ([AmountRepeater]).
/// Pour un petit nombre sans saisie : `StepperCounter`.
///
/// Le champ fait 96×56 et sa valeur 30. Il s'élargit avec le nombre de
/// chiffres, dans la place disponible : au-delà, c'est la valeur qui rétrécit.
/// Elle s'agrandit jusqu'à ×1,5, moins si la place manque, et le champ avec
/// elle ; les ronds ne grandissent pas.
///
/// Toucher la valeur ouvre le clavier et la sélectionne : la saisie la
/// remplace.
///
/// Contrôlé : le parent possède [value] et le met à jour dans [onChanged].
/// Si [max] diminue sous la valeur courante, c'est au parent de la ramener
/// dans les bornes (le champ suit [value]).
///
/// Contient un `LayoutBuilder` : ne pas placer sous un `IntrinsicWidth`.
class NumericAmountStepper extends StatefulWidget {
  const NumericAmountStepper({
    required this.value,
    required this.max,
    required this.onChanged,
    required this.decrementLabel,
    required this.incrementLabel,
    this.fieldLabel,
    this.autofocus = false,
    super.key,
  });

  final int value;

  /// Borne haute incluse ; la borne basse est toujours 0.
  final int max;

  final ValueChanged<int> onChanged;

  /// Libellés d'accessibilité des boutons (fournis traduits par l'appelant,
  /// `core/widgets` n'embarque pas de textes).
  final String decrementLabel;
  final String incrementLabel;

  /// Libellé d'accessibilité du champ.
  final String? fieldLabel;

  final bool autofocus;

  @override
  State<NumericAmountStepper> createState() => _NumericAmountStepperState();
}

class _NumericAmountStepperState extends State<NumericAmountStepper> {
  late final TextEditingController _controller;
  final AmountRepeater _repeater = AmountRepeater();
  final FocusNode _focusNode = FocusNode();

  /// Dernière valeur connue, à jour même entre deux taps rapprochés avant
  /// que le parent ait reconstruit ce widget.
  late int _latest;

  @override
  void initState() {
    super.initState();
    _latest = widget.value;
    _controller = TextEditingController(text: _format(widget.value));
    _focusNode.addListener(_handleFocusChanged);
  }

  @override
  void didUpdateWidget(NumericAmountStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    _latest = widget.value;
    _syncText();
  }

  @override
  void dispose() {
    _repeater.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  /// Champ vide pour 0 (le hint "0" s'affiche), pour que la saisie d'un
  /// premier chiffre ne donne pas "05".
  static String _format(int value) => value == 0 ? '' : '$value';

  void _selectAll() => _controller.selection = TextSelection(
    baseOffset: 0,
    extentOffset: _controller.text.length,
  );

  void _handleFocusChanged() {
    if (_focusNode.hasFocus) _selectAll();
  }

  /// Le champ garde le focus quand le joueur ferme le clavier : le toucher de
  /// nouveau rouvre le clavier sans changer de focus.
  void _handleTap() {
    if (MediaQuery.viewInsetsOf(context).bottom == 0) _selectAll();
  }

  void _setText(int value) {
    final text = _format(value);
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  void _syncText() {
    // Le texte tel quel, jamais ramené à [max] : le champ garderait l'ancien
    // montant quand [max] baisse. Inchangé, il n'est pas réécrit : le curseur et
    // la sélection restent en place.
    if (_controller.text != _format(widget.value)) _setText(widget.value);
  }

  void _handleTextChanged(String text) {
    final parsed = parseAmountInput(text, max: widget.max);
    // Valeur écrêtée à max : le champ reflète la borne.
    if (text.isNotEmpty && _format(parsed) != text) _setText(parsed);
    if (parsed != _latest) {
      _latest = parsed;
      widget.onChanged(parsed);
    }
  }

  /// Applique [delta] (borné à `[0, max]`) ; `false` si la valeur n'a pas
  /// évolué (borne déjà atteinte).
  bool _step(int delta) {
    final next = (_latest + delta).clamp(0, widget.max);
    if (next == _latest) return false;
    _latest = next;
    widget.onChanged(next);
    return true;
  }

  /// Dernier pas de répétition appliqué : un retour haptique léger marque
  /// chaque changement de palier (1, 5, 10).
  int _lastRepeatStep = 1;

  void _startRepeat(int sign) {
    _lastRepeatStep = 1;
    _repeater.start((step) {
      // Borne atteinte : inutile de continuer à tourner sans effet.
      if (!_step(sign * step)) {
        _repeater.stop();
        return;
      }
      if (step != _lastRepeatStep) {
        _lastRepeatStep = step;
        HapticFeedback.selectionClick();
      }
    });
  }

  /// Les cases des ronds débordent leur dessin de 2 : 18 à l'œil.
  static const double _gap = 16;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => Row(
        mainAxisSize: MainAxisSize.min,
        spacing: _gap,
        children: [
          _RepeatButton(
            glyph: SheetGlyph.minus,
            semanticLabel: widget.decrementLabel,
            enabled: widget.value > 0,
            onStep: () => _step(-1),
            onRepeatStart: () => _startRepeat(-1),
            onRepeatStop: _repeater.stop,
          ),
          _buildField(
            context,
            maxWidth:
                constraints.maxWidth -
                2 * (_RepeatButtonState._tapTargetSize + _gap),
          ),
          _RepeatButton(
            glyph: SheetGlyph.plus,
            semanticLabel: widget.incrementLabel,
            enabled: widget.value < widget.max,
            onStep: () => _step(1),
            onRepeatStart: () => _startRepeat(1),
            onRepeatStop: _repeater.stop,
          ),
        ],
      ),
    );
  }

  static const Size _minFieldSize = Size(96, 56);
  static const double _fieldPadding = 8;
  static const double _maxTextScale = 1.5;

  /// Place que Flutter garde à droite de la valeur pour le curseur : la même à
  /// gauche, pour qu'elle soit centrée.
  static const double _caretMargin = 3;

  Widget _buildField(BuildContext context, {required double maxWidth}) {
    final style = AppTypography.amountValue;
    final valueWidth = _valueWidth(style, Directionality.of(context));
    final width = math.max(_minFieldSize.width, valueWidth + 2 * _fieldPadding);
    final maxScale = math.min(
      _maxTextScale,
      width <= maxWidth
          ? maxWidth / width
          // Les marges ne rétrécissent pas : elles contiennent le cadre et le
          // curseur.
          : (maxWidth - 2 * _fieldPadding) / valueWidth,
    );
    final fontSize = MediaQuery.textScalerOf(context)
        .clamp(maxScaleFactor: maxScale)
        .scale(style.fontSize!);
    final growth = math.max(1, fontSize / style.fontSize!);
    final size = Size(
      math.min(maxWidth, width * growth),
      _minFieldSize.height * growth,
    );
    // Le cadre d'un `TextField` suit son texte : ces marges lui donnent la
    // hauteur voulue, valeur au milieu.
    final verticalPadding = (size.height - fontSize * style.height!) / 2;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.card),
      borderSide: BorderSide(color: color, width: AppBorders.card),
    );
    return SizedBox.fromSize(
      size: size,
      child: MediaQuery.withClampedTextScaling(
        maxScaleFactor: maxScale,
        child: Semantics(
          label: widget.fieldLabel,
          textField: true,
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            autofocus: widget.autofocus,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: amountInputFormatters(max: widget.max),
            onChanged: _handleTextChanged,
            onTap: _handleTap,
            style: style,
            decoration: InputDecoration(
              hint: Padding(
                padding: const EdgeInsets.only(right: _caretMargin),
                child: Text(
                  '0',
                  textAlign: TextAlign.center,
                  style: style.copyWith(color: AppColors.textMuted),
                ),
              ),
              fillColor: AppColors.parchmentBg,
              filled: true,
              isDense: true,
              contentPadding: EdgeInsets.fromLTRB(
                _caretMargin,
                verticalPadding,
                0,
                verticalPadding,
              ),
              enabledBorder: border(AppColors.woodLight),
              focusedBorder: border(AppColors.woodMedium),
            ),
          ),
        ),
      ),
    );
  }

  /// Largeur de la valeur à la taille de police ×1. Mesurée sur « 4 », le
  /// chiffre le plus large de Work Sans : elle ne change qu'avec le nombre de
  /// chiffres.
  double _valueWidth(TextStyle style, TextDirection textDirection) {
    final painter = TextPainter(
      text: TextSpan(text: '4' * '${widget.value}'.length, style: style),
      textDirection: textDirection,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}

class _RepeatButton extends StatefulWidget {
  const _RepeatButton({
    required this.glyph,
    required this.semanticLabel,
    required this.enabled,
    required this.onStep,
    required this.onRepeatStart,
    required this.onRepeatStop,
  });

  final SheetGlyph glyph;
  final String semanticLabel;
  final bool enabled;
  final VoidCallback onStep;
  final VoidCallback onRepeatStart;
  final VoidCallback onRepeatStop;

  @override
  State<_RepeatButton> createState() => _RepeatButtonState();
}

class _RepeatButtonState extends State<_RepeatButton> {
  static const double _tapTargetSize = 44;
  static const double _roundSize = 40;
  static const double _glyphSize = 16;

  /// Tap ou appui long en cours.
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  void didUpdateWidget(_RepeatButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _pressed) _pressed = false;
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: widget.enabled ? 1 : SheetControlSurface.disabledOpacity,
      child: Semantics(
        button: true,
        enabled: widget.enabled,
        label: widget.semanticLabel,
        excludeSemantics: true,
        onTap: widget.enabled ? widget.onStep : null,
        child: Listener(
          onPointerDown: (_) => _setPressed(true),
          onPointerUp: (_) => _setPressed(false),
          onPointerCancel: (_) => _setPressed(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.enabled ? widget.onStep : null,
            onLongPressStart: widget.enabled
                ? (_) => widget.onRepeatStart()
                : null,
            onLongPressEnd: (_) => widget.onRepeatStop(),
            onLongPressCancel: widget.onRepeatStop,
            child: SizedBox.square(
              dimension: _tapTargetSize,
              child: Center(
                child: SheetRoundGlyph(
                  glyph: widget.glyph,
                  diameter: _roundSize,
                  glyphSize: _glyphSize,
                  pressed: _pressed && widget.enabled,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
