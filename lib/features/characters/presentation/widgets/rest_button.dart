import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Bouton "Repos" de l'onglet "Personnage" — composant dédié (ticket
/// Project #7 #348, point 4, qui remplace `RestPillButton` du ticket #346
/// point 7) : rectangle à coins arrondis (`radius.md`), bordure PLEINE
/// 1.5px [AppColors.gaugeTrackBorder] (`#A08862`, exact —
/// `FicheV2.dc.html.html:124`), fond [AppColors.parchmentCardAlt]
/// (`#EADFC3`, exact), icône lune 12px + texte 11px/700 en
/// [AppColors.textSecondary] (`#6B4226`, exact), `gap:6px`. `RestPillButton`
/// (pilule à bordure POINTILLÉE) avait été spécifié depuis une capture
/// d'écran de la maquette plutôt que son fichier source — aucune des deux
/// caractéristiques ("pilule", "pointillée") n'est correcte.
///
/// La largeur n'est PAS fixée ici (contrairement à l'ancien `RestPillButton`,
/// qui imposait une hauteur minimale 48dp en pilule) : la maquette donne une
/// largeur `flex:1` (sans autre état actif) OU fixe 74px (avec au moins un
/// état actif, séparateur vertical en plus) — ce choix dépend du contenu du
/// reste de la ligne, donc reste à la charge de l'appelant
/// (`_RestAndConditionsRow`, `character_detail_screen.dart`) via
/// `Expanded`/`SizedBox`.
class RestButton extends StatelessWidget {
  const RestButton({required this.label, required this.onPressed, super.key});

  /// Libellé affiché tel quel (PAS converti en majuscules, contrairement à
  /// `SecondaryButton.label`).
  final String label;

  /// `null` désactive le bouton.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onPressed != null;
    final color = isEnabled ? AppColors.textSecondary : AppColors.textMuted;

    return Opacity(
      opacity: isEnabled ? 1 : 0.6,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: onPressed,
          child: Container(
            // 30 (ticket Project #7 #348, point 4 — valeur pixel-exacte de
            // la maquette, `FicheV2.dc.html.html:124` : `height:30px`),
            // contre 48 au ticket #346 (hérité du gabarit `SecondaryButton`,
            // jamais la bonne valeur ici). AUCUN padding horizontal (la
            // maquette source n'en spécifie pas — `justify-content:center`
            // directement dans la boîte de 74px, voir
            // `FicheV2Multi5.dc.html.html:161`) : un padding symétrique
            // (hérité par erreur de l'ancien `RestPillButton`) ferait
            // déborder "Repos"/icône une fois la largeur fixée à 74dp par
            // l'appelant (`_RestAndConditionsRow`), la bordure 1.5dp étant
            // déjà déduite automatiquement par `BoxDecoration.padding`.
            constraints: const BoxConstraints(minHeight: 30),
            decoration: BoxDecoration(
              color: AppColors.parchmentCardAlt,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.gaugeTrackBorder, width: 1.5),
            ),
            // `FittedBox` (filet de sécurité, même patron que les autres
            // tuiles pixel-exactes de ce dossier) : réduit seulement si le
            // contenu dépasse malgré tout la largeur fixe de 74dp (texte
            // système agrandi, locale plus longue). `Center` (pas
            // `Container.alignment`, qui forcerait ce `Container` à occuper
            // TOUTE la hauteur disponible du parent dès que celui-ci fournit
            // des contraintes bornées — comportement documenté de
            // `Container`, reproduit en test) : centre le contenu SANS
            // changer la taille du `Container` lui-même, qui reste calée
            // sur son enfant (`minHeight: 30` ci-dessus).
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bedtime, size: 12, color: color),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: AppTypography.body(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
