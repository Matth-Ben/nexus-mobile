import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/dice_type_badge.dart';
import '../../../../l10n/app_localizations.dart';
import 'free_dice_roll_sheet.dart';

/// Bouton rond flottant "dé libre" (ticket "Bouton dé libre fixe (lancer un
/// dé hors sort/arme)", feu vert de Matthias 11/12/2026) : permet de lancer
/// n'importe quel dé indépendamment de tout sort ou de toute arme — ouvre
/// [showFreeDiceRollSheet].
///
/// Posé via `Scaffold.floatingActionButton` +
/// `FloatingActionButtonLocation.endFloat` (se cale automatiquement
/// au-dessus de `bottomNavigationBar`) sur la fiche personnage
/// (`character_detail_screen.dart`), l'écran de groupe (`group_screen.dart`)
/// et la vue partagée en lecture seule
/// (`shared_character_view_screen.dart`) — jamais sur les écrans liste
/// (`character_list_screen.dart`/`group_list_screen.dart`).
///
/// Construit à la main plutôt qu'avec le widget Material `FloatingActionButton`
/// (son élévation/ombre par défaut ne respecte pas le vocabulaire visuel de
/// l'app) : même famille que `PrimaryButton` (`core/widgets/primary_button
/// .dart`, dégradé `primaryButtonGradient`, bordure `woodLight`, ombre
/// `primaryButtonShadow`), mais circulaire.
///
/// Jamais gaté par un `readOnly`/`actionsDisabled` quelconque de l'appelant :
/// même principe que `RollDamageLink` (voir sa doc de classe) — les jets de
/// d20/dégâts existants sont déjà disponibles sans restriction en vue
/// partagée en lecture seule, un dé libre reste cohérent avec ce principe.
class FreeDiceRollButton extends StatelessWidget {
  const FreeDiceRollButton({super.key});

  static const double _diameter = 56;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label: l10n.freeDiceRollButtonLabel,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: () => showFreeDiceRollSheet(context),
          child: Container(
            width: _diameter,
            height: _diameter,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.primaryButtonGradient,
              border: Border.all(
                color: AppColors.woodLight,
                width: AppBorders.card,
              ),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.primaryButtonShadow,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: const CustomPaint(
              size: Size(28, 28),
              painter: DiceShapePainter(sides: 20),
            ),
          ),
        ),
      ),
    );
  }
}
