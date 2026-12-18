import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_identity_formatter.dart';

/// Contenu du bandeau bois de l'onglet "Personnage" (ticket Project #7,
/// correctif visuel recettage #340) : nom du personnage + sous-titre
/// Race/Classe/Niveau, affichés DANS `WoodBackHeader` lui-même (via son
/// paramètre `titleContent`) à la place du titre générique "FICHE" —
/// décision de Matthias du 14/12/2026, remplace l'ancien `_CharacterHeader`
/// (bloc séparé fond parchemin, centré, inséré en tête du corps défilant de
/// cet onglet, retiré par ce correctif). Reprend le même formateur
/// `CharacterIdentityFormatter` que l'ancien bloc pour le sous-titre, mais
/// SEULEMENT sa 1ʳᵉ ligne (Race · Classe · Niveau) : la 2ᵉ ligne
/// ("Historique : X · Alignement", [CharacterIdentityFormatter.subtitleLine2])
/// n'a pas de place dans ce bandeau sur une seule ligne de hauteur fixe,
/// contrairement à l'ancien bloc qui pouvait grandir librement dans le corps
/// défilant — absente ici, écart signalé plutôt qu'improvisé (pas couverte
/// par la spec visuelle de ce correctif).
///
/// Extrait en composant public (ticket Project #7 #361) : réutilisé À
/// L'IDENTIQUE par la fiche authentifiée (`character_detail_screen.dart`) ET
/// la vue partagée/MJ en lecture seule d'un AUTRE joueur
/// (`shared_character_view_screen.dart`) — sans cette extraction, le nom du
/// personnage partagé disparaîtrait purement et simplement de cet écran
/// (régression visible) : depuis le 14/12/2026, le nom/sous-titre ne vivent
/// plus dans le corps défilant, seulement dans ce bandeau bois.
class CharacterHeaderTitleContent extends StatelessWidget {
  const CharacterHeaderTitleContent({required this.detail, super.key});

  final CharacterDetail detail;

  @override
  Widget build(BuildContext context) {
    final subtitle = CharacterIdentityFormatter.subtitleLine1(detail);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          detail.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.body(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textOnWood,
          ),
        ),
        if (subtitle.isNotEmpty)
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body(
              fontSize: 11,
              color: AppColors.textOnWoodMuted,
            ),
          ),
      ],
    );
  }
}
