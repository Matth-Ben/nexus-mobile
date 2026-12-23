import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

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

  /// Clé posée sur la zone de tap de la puce (tests, ancrage).
  final Key? key;
}

/// Composant « puce de filtre pilule » (ticket Project #7 #377, spec
/// `direction-artistique` #366 §8) : rangée horizontale défilante de puces à
/// sélection UNIQUE (exactement une puce active à la fois).
///
/// - Coins [AppRadius.pill], hauteur visuelle 32 px (minimale : avec un
///   texte agrandi, la puce grandit en hauteur au lieu de couper), zone de
///   tap d'au moins 44×44 px (marge transparente autour du visuel).
/// - Non sélectionnée : fond [AppColors.parchmentCard], bordure 2 px
///   [AppColors.woodLight], texte [AppColors.textSecondary] en 700.
/// - Sélectionnée : fond [AppColors.goldEnd] uni, bordure 2 px
///   [AppColors.woodDark], texte [AppColors.woodDark] en 800.
/// - Fondu de bord (largeur [AppSpacing.lg], vers transparent) du côté où
///   des puces sont masquées : droite au départ, gauche une fois défilé,
///   aucun si tout tient.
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
  /// Largeur du fondu de bord.
  static const double fadeWidth = AppSpacing.lg;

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
          return LinearGradient(
            colors: [
              _startFade ? Colors.transparent : Colors.black,
              Colors.black,
              Colors.black,
              _endFade ? Colors.transparent : Colors.black,
            ],
            stops: [0, stop, 1 - stop, 1],
          ).createShader(bounds);
        },
        child: SingleChildScrollView(
          controller: _controller,
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < widget.options.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.xs),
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

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Zone de tap minimale du design système (section 7, Accessibilité).
  static const double _tapTargetSize = 44;
  static const double _visualHeight = 32;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.pill),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: _tapTargetSize,
              minWidth: _tapTargetSize,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Padding(
                // Marge transparente : complète la zone de tap au-delà du
                // visuel de 32 px sans l'agrandir.
                padding: const EdgeInsets.symmetric(
                  vertical: (_tapTargetSize - _visualHeight) / 2,
                ),
                child: Container(
                  // Hauteur minimale (et non fixe) : le texte agrandi n'est
                  // pas coupé, la puce grandit.
                  constraints: const BoxConstraints(minHeight: _visualHeight),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.goldEnd
                        : AppColors.parchmentCard,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    border: Border.all(
                      color: selected
                          ? AppColors.woodDark
                          : AppColors.woodLight,
                      width: AppBorders.card,
                    ),
                  ),
                  // Facteurs 1 : centre le libellé dans les 32 px minimum sans
                  // étirer la puce à toute la hauteur disponible (ce que
                  // ferait `Container.alignment` sous une contrainte bornée).
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      label,
                      maxLines: 1,
                      softWrap: false,
                      style: AppTypography.body(
                        fontSize: 13,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w700,
                        color: selected
                            ? AppColors.woodDark
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
