import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'tap_target_extender.dart';

/// Une option de [PillFilterChips].
class PillFilterChipOption<T> {
  const PillFilterChipOption({
    required this.value,
    required this.label,
    this.key,
  });

  /// Valeur portée par cette puce, retournée par [PillFilterChips.onChanged].
  final T value;

  /// Libellé affiché, sur une seule ligne.
  final String label;

  /// Clé posée sur la puce.
  final Key? key;
}

/// Composant « puce de filtre pilule » (ticket Project #7 #377, T7 de
/// `docs/audit-maquettes-fiche-v3.md`, `V3Sac.dc.html:51-54`, ticket #416) :
/// rangée horizontale défilante de puces à sélection UNIQUE (exactement une
/// puce active à la fois), écart 6.
///
/// - [AppTypography.filterChip], padding 10×3, rayon 12, bordure 1,5, soit
///   21,3 de haut ; la puce grandit avec la police au lieu de couper.
/// - Non sélectionnée : sans fond, bordure [AppColors.dividerMuted], texte
///   [AppColors.textSecondary].
/// - Sélectionnée : [AppColors.primaryButtonGradient], bordure
///   [AppColors.woodLight], texte [AppColors.woodDark].
/// - Fondu de bord (largeur [PillFilterChipsState.fadeWidth], entièrement
///   effacé sur le dernier quart) du côté où des puces sont masquées : droite
///   au départ, gauche une fois défilé, aucun si tout tient.
/// - Zone de tap : la rangée ne s'agrandit pas. Chaque puce est un
///   [TapTargetExtender] de 44×44, servi par un `TapTargetHost` de l'écran qui
///   doit couvrir les écarts au-dessus et au-dessous de la rangée.
/// - À la sélection, la puce choisie est centrée dans la rangée (alignement
///   0,5) — seulement dans la rangée horizontale : la position de défilement
///   vertical de l'écran parent n'est pas touchée (appel sur la
///   [ScrollPosition] de la rangée plutôt que `Scrollable.ensureVisible`, qui
///   ferait aussi défiler tous les ancêtres défilants).
/// - Accessibilité : chaque puce est un bouton, avec son état sélectionné, dans
///   un groupe exclusif ; taper la puce déjà active ne fait rien.
///
/// Construction : `SingleChildScrollView` horizontal + `Row` (pas de
/// `ListView` à hauteur fixe, qui couperait le texte agrandi).
class PillFilterChips<T> extends StatefulWidget {
  const PillFilterChips({
    required this.options,
    required this.value,
    required this.onChanged,
    super.key,
  });

  /// Puces affichées, dans l'ordre.
  final List<PillFilterChipOption<T>> options;

  /// Valeur de la puce active. Doit correspondre à exactement un
  /// `option.value` de [options] (vérifié par un `assert` à chaque `build` :
  /// le constructeur `const` ne peut pas parcourir [options]).
  final T value;

  /// Appelé avec la valeur de la puce tapée, jamais pour la puce déjà active.
  final ValueChanged<T> onChanged;

  @override
  State<PillFilterChips<T>> createState() => PillFilterChipsState<T>();
}

/// État de [PillFilterChips] — public pour que les tests puissent lire
/// l'état des fondus de bord ([showsStartFade]/[showsEndFade]), qu'un
/// `ShaderMask` ne permet pas d'inspecter.
class PillFilterChipsState<T> extends State<PillFilterChips<T>> {
  /// Largeur du fondu de bord (`width:36px`), opaque à partir de 75 %.
  static const double fadeWidth = 36;
  static const double _chipGap = 6;

  final ScrollController _controller = ScrollController();
  bool _startFade = false;
  bool _endFade = false;

  /// `true` si des puces sont masquées à gauche (rangée défilée).
  @visibleForTesting
  bool get showsStartFade => _startFade;

  /// `true` si des puces sont masquées à droite.
  @visibleForTesting
  bool get showsEndFade => _endFade;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_syncFromController);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncFromController());
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_syncFromController)
      ..dispose();
    super.dispose();
  }

  void _syncFromController() {
    if (!mounted || !_controller.hasClients) return;
    final position = _controller.position;
    if (!position.hasContentDimensions || !position.hasPixels) return;
    _syncFades(position);
  }

  void _syncFades(ScrollMetrics metrics) {
    // Demi-pixel de tolérance : évite un fondu fantôme dû à un arrondi.
    final start = metrics.extentBefore > 0.5;
    final end = metrics.extentAfter > 0.5;
    if (start == _startFade && end == _endFade) return;
    setState(() {
      _startFade = start;
      _endFade = end;
    });
  }

  void _select(BuildContext chipContext, T value) {
    if (value == widget.value) return;
    widget.onChanged(value);
    final renderObject = chipContext.findRenderObject();
    if (renderObject == null || !_controller.hasClients) return;
    _controller.position.ensureVisible(
      renderObject,
      alignment: 0.5,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    assert(
      widget.options.where((option) => option.value == widget.value).length ==
          1,
      'PillFilterChips.value doit correspondre à exactement une '
      'PillFilterChipOption.value (sélection unique).',
    );
    // Le `ShaderMask` reste toujours dans l'arbre (dégradé entièrement opaque
    // quand aucun fondu n'est nécessaire) : l'insérer/le retirer recréerait
    // la rangée et perdrait sa position de défilement.
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) {
        if (notification.depth == 0) _syncFades(notification.metrics);
        return false;
      },
      child: ShaderMask(
        blendMode: BlendMode.dstIn,
        shaderCallback: (bounds) {
          final stop = bounds.width <= 0
              ? 0.0
              : (fadeWidth / bounds.width).clamp(0.0, 0.5);
          final start = _startFade ? Colors.transparent : Colors.black;
          final end = _endFade ? Colors.transparent : Colors.black;
          return LinearGradient(
            colors: [start, start, Colors.black, Colors.black, end, end],
            stops: [0, stop / 4, stop, 1 - stop, 1 - stop / 4, 1],
          ).createShader(bounds);
        },
        child: SingleChildScrollView(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < widget.options.length; i++) ...[
                if (i > 0) const SizedBox(width: _chipGap),
                Builder(
                  builder: (chipContext) {
                    final option = widget.options[i];
                    return _PillFilterChip(
                      key: option.key,
                      label: option.label,
                      selected: option.value == widget.value,
                      onTap: () => _select(chipContext, option.value),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PillFilterChip extends StatelessWidget {
  const _PillFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  static const double _radius = 12;
  static const double _borderWidth = 1.5;

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: TapTargetExtender(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(_radius),
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                gradient: selected ? AppColors.primaryButtonGradient : null,
                borderRadius: BorderRadius.circular(_radius),
                border: Border.all(
                  color: selected
                      ? AppColors.woodLight
                      : AppColors.dividerMuted,
                  width: _borderWidth,
                ),
              ),
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                style: selected
                    ? AppTypography.filterChip.copyWith(
                        color: AppColors.woodDark,
                      )
                    : AppTypography.filterChip,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
