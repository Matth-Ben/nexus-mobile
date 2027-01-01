import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';

/// Couleur des icônes de la barre d'état et de la barre de navigation du
/// système, derrière lesquelles l'app dessine (ticket Project #7 #419).
///
/// Flutter lit le style au centre de chaque barre, à l'endroit peint le plus
/// haut : une surface qui touche le bord de l'écran y pose donc le sien
/// (`WoodHeaderSurface`, `BottomTabBar`, `SceneScaffold`, `SheetWindow`), et il
/// disparaît avec elle. Ailleurs vaut celui de la racine (`AppBootstrap`), pour
/// une page parchemin.
///
/// Android 9 et moins n'affiche pas l'app derrière la barre de navigation :
/// elle reste opaque, en [AppColors.woodDark].
class SystemBars extends StatelessWidget {
  /// Icônes claires, sur le bois ou la scène.
  const SystemBars.onDark({required this.child, super.key})
    : _icons = Brightness.light;

  /// Icônes foncées, sur le parchemin.
  const SystemBars.onLight({required this.child, super.key})
    : _icons = Brightness.dark;

  final Brightness _icons;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Sans affichage derrière la barre, le système ne signale aucune marge.
    final behindNavigationBar = MediaQuery.viewPaddingOf(context).bottom > 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: _icons,
        // iOS attend la luminosité du fond, pas celle des icônes.
        statusBarBrightness: _icons == Brightness.light
            ? Brightness.dark
            : Brightness.light,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarColor: behindNavigationBar
            ? Colors.transparent
            : AppColors.woodDark,
        systemNavigationBarIconBrightness: behindNavigationBar
            ? _icons
            : Brightness.light,
        // Sinon Android voile la barre quand elle porte trois boutons.
        systemNavigationBarContrastEnforced: false,
      ),
      child: child,
    );
  }
}

extension NavigationBarInsets on EdgeInsets {
  /// Marge intérieure d'un défilement ou d'un pied fixe qui descend jusqu'au
  /// bas de l'écran : la barre de navigation en plus, pour que le dernier
  /// élément s'arrête au-dessus d'elle. Rien en plus clavier ouvert, ni sous
  /// une `SafeArea`.
  EdgeInsets aboveNavigationBar(BuildContext context) =>
      copyWith(bottom: bottom + MediaQuery.paddingOf(context).bottom);
}
