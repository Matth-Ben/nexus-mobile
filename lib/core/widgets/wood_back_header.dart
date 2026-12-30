import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'display_text.dart';

/// Bandeau bois plein en tête d'écran, avec un bouton retour et un titre en
/// majuscules (`font.display`) — voir
/// `docs/cahier-des-charges/10-design-system.md` section 6.
///
/// Extrait de `_Header` (`features/character_creation/presentation/race_step_screen.dart`,
/// étape 1/9 "Race") en composant partagé (`core/widgets/`) à l'occasion de
/// la fiche personnage (`features/characters/presentation/character_detail_screen.dart`,
/// bandeau "FICHE"), qui a besoin exactement du même habillage sans barre de
/// progression — pour ne pas dupliquer ce pattern une 3ᵉ fois. [title] est
/// paramétrable ("CRÉATION", "FICHE", "RECADRAGE"...) là où l'original avait
/// "CRÉATION" en dur.
class WoodBackHeader extends StatelessWidget {
  const WoodBackHeader({
    required this.title,
    required this.onBack,
    this.trailing,
    this.titleContent,
    this.flushTrailing = false,
    super.key,
  });

  /// Libellé affiché à droite de la flèche retour, déjà en majuscules
  /// (`font.display` ne transforme pas la casse automatiquement — voir
  /// `AppTypography`). Reste utilisé comme étiquette d'accessibilité
  /// (`Semantics.label`) même quand [titleContent] est fourni — voir
  /// [titleContent].
  final String title;

  final VoidCallback onBack;

  /// Widget optionnel affiché à l'extrémité droite du bandeau (ex. un
  /// `IconButton` "Ajouter une récompense" sur l'onglet "Inventaire" de la
  /// fiche personnage, `presentation/character_detail_screen.dart`) — `null`
  /// par défaut, comportement inchangé pour tous les usages existants
  /// (`CRÉATION`/`FICHE`/`RECADRAGE`...). [title] reste enveloppé dans un
  /// `Expanded` que [trailing] soit fourni ou non, pour ne rien changer à sa
  /// position/son ellipsis quand ce dernier est absent.
  final Widget? trailing;

  /// Contenu optionnel qui remplace le `DisplayText(title, ...)` par défaut,
  /// à la même position (même `Expanded`, aligné à gauche de la flèche
  /// retour, centré verticalement) — ticket Project #7, correctif visuel de
  /// l'onglet "Personnage" (nom du personnage + sous-titre Race/Classe/
  /// Niveau au lieu du titre générique "FICHE", voir
  /// `character_detail_screen.dart`). `null` par défaut : comportement
  /// inchangé pour tous les autres usages (les 3 autres onglets de la fiche,
  /// `CRÉATION`, `RECADRAGE`...). [title] reste l'étiquette d'accessibilité
  /// annoncée pour tout le bandeau, que [titleContent] soit fourni ou non —
  /// décision de Matthias du 14/12/2026 : le nom/sous-titre visuels ne
  /// remplacent pas l'annonce "FICHE" pour un lecteur d'écran.
  final Widget? titleContent;

  /// `true` : [trailing] va jusqu'au bord droit de l'écran et porte ses propres
  /// marges, pour des zones de tap de 44 collées au bord (onglet Sac,
  /// `V3Sac.dc.html:25`, ticket Project #7 #416).
  final bool flushTrailing;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.woodMedium,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.xs,
            flushTrailing ? 0 : AppSpacing.sm,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: AppColors.textOnWood,
                ),
              ),
              Expanded(
                child: titleContent != null
                    ? Semantics(
                        container: true,
                        label: title,
                        excludeSemantics: true,
                        child: titleContent,
                      )
                    : DisplayText(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.display(
                          fontSize: 11,
                          color: AppColors.textOnWood,
                        ),
                      ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
