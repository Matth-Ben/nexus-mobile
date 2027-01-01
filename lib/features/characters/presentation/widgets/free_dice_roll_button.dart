import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/d20_glyph.dart';
import '../../../../l10n/app_localizations.dart';
import 'free_dice_roll_sheet.dart';

/// Bouton rond flottant "dé libre" (ticket "Bouton dé libre fixe (lancer un
/// dé hors sort/arme)", feu vert de Matthias 11/12/2026) : permet de lancer
/// n'importe quel dé indépendamment de tout sort ou de toute arme — ouvre
/// [showFreeDiceRollSheet].
///
/// Posé via `Scaffold.floatingActionButton` + [location] (se cale
/// automatiquement au-dessus de `bottomNavigationBar`) sur la fiche personnage
/// (`character_detail_screen.dart`), l'écran de groupe (`group_screen.dart`)
/// et la vue partagée en lecture seule
/// (`shared_character_view_screen.dart`) — jamais sur les écrans liste
/// (`character_list_screen.dart`/`group_list_screen.dart`).
///
/// Construit à la main plutôt qu'avec le widget Material `FloatingActionButton`
/// (son élévation/ombre par défaut ne respecte pas le vocabulaire visuel de
/// l'app) : même famille que `PrimaryButton` (`core/widgets/primary_button
/// .dart`, dégradé `primaryButtonGradient`, bordure `woodLight`, ombre
/// `primaryButtonShadow`), mais circulaire : 50 dp, bord de 2,5, dé brun
/// (`V3Perso.dc.html:292`, ticket Project #7 #419).
///
/// Jamais gaté par un `readOnly`/`actionsDisabled` quelconque de l'appelant :
/// même principe que `RollDamageLink` (voir sa doc de classe) — les jets de
/// d20/dégâts existants sont déjà disponibles sans restriction en vue
/// partagée en lecture seule, un dé libre reste cohérent avec ce principe.
class FreeDiceRollButton extends StatelessWidget {
  const FreeDiceRollButton({super.key});

  /// À 14 du bord droit et 16 au-dessus de la barre d'onglets.
  static const FloatingActionButtonLocation location =
      _FreeDiceRollButtonLocation();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: l10n.freeDiceRollButtonLabel,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.primaryButtonGradient,
          border: Border.all(color: AppColors.woodLight, width: 2.5),
          boxShadow: const [
            BoxShadow(
              color: AppColors.primaryButtonShadow,
              offset: Offset(0, 3),
            ),
          ],
        ),
        // Sous le décor, l'encre serait cachée : l'appui ne se verrait pas.
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => showFreeDiceRollSheet(context),
            child: const SizedBox.square(
              dimension: AppSpacing.diceButton,
              child: Center(
                child: D20Glyph(size: 26, body: AppColors.woodLight),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// `endFloat`, à 14 du bord droit au lieu de 16.
class _FreeDiceRollButtonLocation extends FloatingActionButtonLocation {
  const _FreeDiceRollButtonLocation();

  static const double _right = 14;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) =>
      FloatingActionButtonLocation.endFloat
          .getOffset(scaffoldGeometry)
          .translate(kFloatingActionButtonMargin - _right, 0);
}
