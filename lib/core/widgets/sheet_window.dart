import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import 'display_text.dart';
import 'fixed_zone_sliver.dart';
import 'footer_scroll_view.dart';
import 'sheet_footer.dart';
import 'sheet_glyph.dart';
import 'sheet_round_button.dart';
import 'sheet_search_field.dart';
import 'system_bars.dart';
import 'tap_target_extender.dart';

/// Ouvre une fenêtre basse de la Fiche V3, dont [builder] renvoie une
/// [SheetWindow] : voile des planches, sous la barre d'état, hauteur au contenu.
///
/// Une fenêtre qui enregistre sans se fermer passe [enableDrag] à `false`
/// pendant toute sa vie : le glissement ignore [SheetWindow.closeEnabled].
Future<T?> showSheetWindow<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
}) => showModalBottomSheet<T>(
  context: context,
  builder: builder,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  elevation: 0,
  barrierColor: AppColors.sheetBarrier,
  isDismissible: isDismissible,
  enableDrag: enableDrag,
);

/// Cadre d'une fenêtre basse de la Fiche V3 (ticket Project #7 #417,
/// `V3SheetPV.dc.html:294-300`) : poignée, titre, croix, sous-titre et
/// [footer] fixes, [content] défilant.
///
/// - Hauteur au contenu, plafonnée à [topGap] sous la barre d'état et au-dessus
///   du clavier. [expand] : toujours cette hauteur maximale.
/// - S'il reste trop peu de place au contenu, il défile avec le pied (voir
///   [FooterScrollView]) ; l'en-tête reste fixe.
/// - Le cadre gère le clavier et la zone sûre du bas : le contenu n'ajoute
///   aucune marge, ni sur les côtés, ni en bas.
/// - Champs et tuiles y prennent le fond [AppColors.parchmentBg]
///   ([AppTheme.sheetWindow]) : rien à régler dans la fenêtre.
///
/// Un [TapTargetHost] par zone (en-tête, contenu, pied) : un hôte ignore le
/// rognage d'un défilement (dette D406).
///
/// [SheetWindow.search] : recherche fixe au-dessus d'une liste.
class SheetWindow extends StatelessWidget {
  const SheetWindow({
    required this.title,
    required this.content,
    this.subtitle,
    this.subtitleSemanticsLabel,
    this.footer,
    this.closeEnabled = true,
    this.expand = false,
    this.topGap = defaultTopGap,
    super.key,
  }) : search = null,
       counter = null;

  /// Fenêtre à hauteur maximale dont [search] et [counter] restent sous
  /// l'en-tête pendant que [list] défile (ticket Project #7 #418, § 2 de la
  /// spec, sans équivalent sur les planches).
  ///
  /// - [list] est un sliver sans marge : `SliverList.builder`, ou une
  ///   [SheetListPlaceholder] pour les états (chargement, erreur, vide). Le
  ///   cadre ne l'enveloppe pas d'un [TapTargetHost] : une ligne à petites
  ///   cibles porte le sien.
  /// - S'il reste trop peu de place à la liste, recherche et compteur défilent
  ///   avec elle (voir [FixedZoneSliver]).
  /// - [footer] reste toujours fixe : au bout d'une longue liste, ses boutons
  ///   seraient introuvables.
  const SheetWindow.search({
    required this.title,
    required SheetSearchField this.search,
    required Widget list,
    this.counter,
    this.subtitle,
    this.subtitleSemanticsLabel,
    this.footer,
    this.closeEnabled = true,
    this.topGap = defaultTopGap,
    super.key,
  }) : content = list,
       expand = true;

  /// Espace minimal au-dessus de la fenêtre (`V3SheetHistoire.dc.html:92`,
  /// `top:70px` sous une barre d'état de 50).
  static const double defaultTopGap = 20;

  /// Écart entre deux blocs de l'en-tête, et au-dessus du contenu.
  static const double _gap = 12;

  /// Part de [_gap] qui reste sous l'en-tête : la zone de toucher de la croix
  /// la déborde d'autant. Le reste, dans le défilement, laisse place à celle
  /// d'un sélecteur en tête du contenu.
  static const double _fixedGap = 8;

  /// Marge sous les boutons, clavier ouvert. Davantage sous un lien, voir
  /// [SheetFooter.roomBelow].
  static const double _keyboardGap = 12;

  /// Marge entre les boutons et la zone sûre du bas.
  static const double _safeAreaGap = 8;

  /// Titre en casse normale, affiché en majuscules. Un lecteur d'écran lit ce
  /// texte-ci.
  final String title;

  /// Contexte en une phrase courte (valeur actuelle, résumé). Une aide va en
  /// tête du contenu.
  final String? subtitle;

  /// Lu à la place de [subtitle] par un lecteur d'écran.
  final String? subtitleSemanticsLabel;

  /// Voir [SheetWindow.search].
  final SheetSearchField? search;

  /// Voir [SheetWindow.search].
  final Widget? counter;

  /// Un sliver si [search] est là.
  final Widget content;
  final SheetFooter? footer;

  /// `false` pendant un enregistrement : ni la croix, ni le voile, ni le retour
  /// du système ne ferment la fenêtre. Voir aussi [showSheetWindow] pour le
  /// glissement.
  final bool closeEnabled;

  final bool expand;
  final double topGap;

  @override
  Widget build(BuildContext context) {
    final search = this.search;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final restMargin = math.max(
      AppSpacing.sheetBottom,
      MediaQuery.viewPaddingOf(context).bottom + _safeAreaGap,
    );
    final keyboardGap = math.max(_keyboardGap, footer?.roomBelow ?? 0);
    // Marge sous les boutons, clavier compris : les boutons ne descendent
    // jamais pendant que le clavier monte.
    final bottomMargin =
        math.max(restMargin, keyboard + keyboardGap) - keyboard;

    return PopScope(
      canPop: closeEnabled,
      child: LayoutBuilder(
        builder: (context, constraints) => ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: math.max(0, constraints.maxHeight - topGap),
          ),
          child: SystemBars.onLight(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.parchmentCard,
                border: const Border(
                  top: BorderSide(
                    color: AppColors.woodLight,
                    width: AppBorders.cardEmphasis,
                  ),
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.sheet),
                ),
                boxShadow: AppShadows.sheet,
              ),
              // Au-dessus du parchemin, pour que l'encre d'appui s'y voie.
              child: Material(
                type: MaterialType.transparency,
                child: Padding(
                  padding: EdgeInsets.only(
                    top: AppBorders.cardEmphasis,
                    bottom: keyboard,
                  ),
                  child: Column(
                    mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SheetWindowHeader(
                        title: title,
                        subtitle: subtitle,
                        subtitleSemanticsLabel: subtitleSemanticsLabel,
                        closeEnabled: closeEnabled,
                      ),
                      Flexible(
                        fit: expand ? FlexFit.tight : FlexFit.loose,
                        child: Theme(
                          data: AppTheme.sheetWindow(Theme.of(context)),
                          child: search == null
                              ? _buildBody(bottomMargin)
                              : _buildSearchBody(search, bottomMargin),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(double bottomMargin) {
    const side = AppSpacing.sheetSide;
    const top = _gap - _fixedGap;
    final footer = this.footer;
    if (footer == null) {
      return SingleChildScrollView(
        child: TapTargetHost(
          child: Padding(
            padding: EdgeInsets.fromLTRB(side, top, side, bottomMargin),
            child: content,
          ),
        ),
      );
    }
    return FooterScrollView(
      content: TapTargetHost(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(side, top, side, 0),
          child: content,
        ),
      ),
      footer: _buildFooter(footer, bottomMargin),
    );
  }

  Widget _buildSearchBody(SheetSearchField search, double bottomMargin) {
    const side = AppSpacing.sheetSide;
    final counter = this.counter;
    final footer = this.footer;
    final listMargin = footer == null ? bottomMargin : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _ListMargin(
            bottom: listMargin,
            child: CustomScrollView(
              slivers: [
                FixedZoneSliver(
                  child: ColoredBox(
                    color: AppColors.parchmentCard,
                    child: TapTargetHost(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          side,
                          _gap - _fixedGap,
                          side,
                          AppSpacing.blockGap,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: AppSpacing.blockGap,
                          children: [search, ?counter],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(side, 0, side, listMargin),
                  sliver: content,
                ),
              ],
            ),
          ),
        ),
        if (footer != null) _buildFooter(footer, bottomMargin),
      ],
    );
  }

  Widget _buildFooter(SheetFooter footer, double bottomMargin) => TapTargetHost(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.sheetSide,
        0,
        AppSpacing.sheetSide,
        bottomMargin,
      ),
      child: footer,
    ),
  );
}

/// État à la place de la liste d'une [SheetWindow.search] (chargement, erreur,
/// hors ligne, aucun résultat) : centré dans la place qui reste, il défile s'il
/// n'y tient pas.
class SheetListPlaceholder extends StatelessWidget {
  const SheetListPlaceholder({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final margin = _ListMargin.of(context);
    return SliverLayoutBuilder(
      builder: (context, constraints) => SliverToBoxAdapter(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: math.max(
              0,
              constraints.viewportMainAxisExtent -
                  constraints.precedingScrollExtent -
                  margin,
            ),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// Marge sous la liste d'une [SheetWindow.search] : une [SheetListPlaceholder]
/// la laisse libre, sinon elle défilerait d'autant sans raison.
class _ListMargin extends InheritedWidget {
  const _ListMargin({required this.bottom, required super.child});

  final double bottom;

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ListMargin>()!.bottom;

  @override
  bool updateShouldNotify(_ListMargin oldWidget) => bottom != oldWidget.bottom;
}

/// Partie fixe d'une [SheetWindow], jusqu'à [SheetWindow._fixedGap] sous son
/// dernier bloc.
class _SheetWindowHeader extends StatelessWidget {
  const _SheetWindowHeader({
    required this.title,
    required this.subtitle,
    required this.subtitleSemanticsLabel,
    required this.closeEnabled,
  });

  static const Size _handleSize = Size(40, 4);
  static const double _closeDiameter = 28;
  static const double _closeGlyphSize = 12;

  /// Au-delà, le titre est coupé par une ellipse (un lecteur d'écran le lit en
  /// entier).
  static const int _titleMaxLines = 3;

  final String title;
  final String? subtitle;
  final String? subtitleSemanticsLabel;
  final bool closeEnabled;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return TapTargetHost(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.sheetSide,
          AppSpacing.sheetTop,
          AppSpacing.sheetSide,
          SheetWindow._fixedGap,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Repère du glissement : rien à lire ni à toucher.
            ExcludeSemantics(
              child: Center(
                child: SizedBox.fromSize(
                  size: _handleSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.dividerMuted,
                      borderRadius: BorderRadius.circular(
                        _handleSize.height / 2,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: SheetWindow._gap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildTitle()),
                const SizedBox(width: AppSpacing.sm),
                TapTargetExtender(
                  enabled: closeEnabled,
                  child: SheetRoundButton(
                    glyph: SheetGlyph.close,
                    diameter: _closeDiameter,
                    glyphSize: _closeGlyphSize,
                    semanticLabel: MaterialLocalizations.of(context)
                        .closeButtonTooltip,
                    onPressed: closeEnabled
                        ? () => Navigator.of(context).pop()
                        : null,
                  ),
                ),
              ],
            ),
            if (subtitle != null) ...[
              const SizedBox(height: SheetWindow._fixedGap),
              Text(
                subtitle,
                semanticsLabel: subtitleSemanticsLabel,
                style: AppTypography.sheetSubtitle,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Une ligne est centrée sur la croix. Un titre plus haut qu'elle agrandit la
  /// rangée, la croix reste en haut.
  Widget _buildTitle() => ConstrainedBox(
    constraints: const BoxConstraints(minHeight: _closeDiameter),
    child: Align(
      alignment: Alignment.centerLeft,
      heightFactor: 1,
      child: Semantics(
        container: true,
        header: true,
        child: DisplayText(
          title.toUpperCase(),
          semanticsLabel: title,
          maxLines: _titleMaxLines,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.pixelSheetTitle,
        ),
      ),
    ),
  );
}
