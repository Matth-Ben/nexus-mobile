import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/signed_modifier_formatter.dart';
import '../../domain/speed_converter.dart';

/// Rangée "VIT. / CA / INIT. / INSP." en tête de l'onglet
/// "Personnage", juste sous la carte d'identité — voir
/// `docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md` section "Onglet
/// Personnage" et la maquette "Fiche — Personnage"
/// (`09-maquettes-captures.md`). Composant "Tuile de statistique" du design
/// système (section 4), 4 tuiles de largeur égale plutôt que défilables
/// (contrairement à `CharacterInventoryStatBoxesRow`, qui peut compter
/// jusqu'à 6 entrées) : toujours exactement 4 ici. Libellés abrégés
/// (demande utilisateur du 2026-09-24) pour tenir à 4 par rangée.
///
/// Réutilisée telle quelle par `SharedCharacterViewScreen` (vue en lecture
/// seule) avec [onTapInspiration]/[onTapArmorClass] à `null` — voir leur
/// documentation respective.
///
/// Libellés en mots complets ("VITESSE"/"CA"/"INITIATIVE"/"INSPIRATION",
/// ticket Project #7 #350, point 4 : valeur pixel-exacte du fichier source
/// de la maquette, `FicheV2.dc.html.html:41/45/49/53`) — contre les
/// abréviations ("VIT."/"INIT."/"INSP.") introduites par erreur au ticket
/// #340 (demande utilisateur du 2026-09-24, elle-même fondée sur une
/// lecture erronée de la maquette, jamais son fichier source) et jamais
/// corrigées depuis. Voir [_StatPill] pour le filet de sécurité `FittedBox`
/// qui absorbe le risque de débordement à grande échelle de police que ce
/// changement (mots plus longs) ne peut qu'aggraver.
class CharacterStatPillsRow extends StatelessWidget {
  const CharacterStatPillsRow({
    required this.speed,
    required this.armorClass,
    required this.armorClassBonus,
    required this.initiative,
    required this.inspiration,
    this.onTapInspiration,
    this.onTapInitiative,
    this.onTapArmorClass,
    super.key,
  });

  /// Vitesse de déplacement en PIEDS (`CharacterDetail.speed`, convertie en
  /// mètres à l'affichage par `SpeedConverter`), `null` si
  /// la race n'a pas pu être résolue — affiche un tiret plutôt qu'une
  /// fausse valeur.
  final int? speed;

  /// `CharacterDetail.armorClass`, déjà calculé par l'appelant (valeur RAW,
  /// sans [armorClassBonus]).
  final int armorClass;

  /// `CharacterDetail.armorClassBonus` — ajustement manuel persistant, voir
  /// sa documentation de classe. Additionné à [armorClass] pour la valeur
  /// affichée sur la tuile ; son signe est en plus affiché à part (suffixe
  /// `+N`/`−N`), uniquement si non nul — voir `_StatPill`.
  final int armorClassBonus;

  /// Bonus d'initiative (modificateur de Dextérité, D&D 5e), déjà calculé
  /// par l'appelant.
  final int initiative;

  /// Lance un jet d'initiative au tap — `null` désactive le tap.
  final VoidCallback? onTapInitiative;

  /// `CharacterDetail.inspiration`.
  final bool inspiration;

  /// Bascule le jeton d'Inspiration au tap sur cette tuile — `null` désactive
  /// le tap (vue en lecture seule) sans changer son rendu.
  final VoidCallback? onTapInspiration;

  /// Ouvre la feuille d'ajustement de CA (`armor_class_bonus_sheet.dart`) au
  /// tap sur la tuile "CA" — `null` désactive le tap (vue en lecture seule,
  /// `SharedCharacterViewScreen`) sans changer son rendu, même convention
  /// que [onTapInspiration]/[onTapInitiative].
  final VoidCallback? onTapArmorClass;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: _StatPill(
            label: l10n.characterStatPillsSpeedLabel,
            value: speed != null
                ? l10n.characterStatPillsSpeedValue(
                    SpeedConverter.feetToMetres(speed!),
                  )
                : '—',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatPill(
            label: l10n.characterStatPillsArmorClassLabel,
            value: '${armorClass + armorClassBonus}',
            valueSuffix: armorClassBonus != 0
                ? SignedModifierFormatter.format(armorClassBonus)
                : null,
            onTap: onTapArmorClass,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatPill(
            label: l10n.characterStatPillsInitiativeLabel,
            value: SignedModifierFormatter.format(initiative),
            onTap: onTapInitiative,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatPill(
            label: l10n.characterStatPillsInspirationLabel,
            value: inspiration ? '✓' : '—',
            emphasized: inspiration,
            onTap: onTapInspiration,
          ),
        ),
      ],
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    this.valueSuffix,
    this.emphasized = false,
    this.onTap,
  });

  final String label;
  final String value;

  /// Suffixe signé affiché à côté de [value] (tuile "CA" avec
  /// `armorClassBonus != 0` uniquement) — `null` laisse le rendu
  /// strictement identique à avant l'introduction de l'ajustement manuel de
  /// CA (pas de changement visuel pour les autres tuiles, ni pour la CA
  /// quand le bonus est nul).
  final String? valueSuffix;

  /// Bordure dorée d'emphase (voir "INSPIRATION" active sur la maquette) —
  /// `false` pour Vitesse/CA/Initiative.
  final bool emphasized;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      // 46 (contre 72, ticket Project #7 #348, point 2) — valeur
      // pixel-exacte extraite du fichier source de la maquette
      // (`FicheV2.dc.html.html:40-55` : `height:46px`) : le passage à 72 au
      // ticket #346 (point 6) était une sur-correction basée sur une
      // capture d'écran approximative, dans le sens inverse de l'erreur du
      // ticket #340 (44, contre la vraie valeur 46 — déjà proche, pas la
      // cause de la sur-correction).
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
        horizontal: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: emphasized ? AppColors.goldEnd : AppColors.woodLight,
          width: emphasized ? AppBorders.cardEmphasis : AppBorders.card,
        ),
        // Aucune ombre (ticket Project #7 #348, point 6) : la maquette ne
        // porte pas de `box-shadow` sur ces tuiles — l'ancienne
        // `shadow.element-pop` (ombre diffuse floutée, ticket #346 point 11)
        // leur avait été appliquée à tort, depuis une capture d'écran qui ne
        // montrait pas la différence entre élément ombré et non ombré.
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // `FittedBox` (V3-2) : à grande taille de police, le libellé
          // (« INITIATIVE », « INSPIRATION », mots complets depuis le ticket
          // Project #7 #350 point 4 — contre les abréviations « INIT. »/
          // « INSP. » d'avant ce correctif, déjà couvertes par ce filet) est
          // réduit pour tenir sur la largeur de la tuile au lieu d'être
          // tronqué en « INITIA… ». Il n'est réduit que s'il déborde (rendu
          // inchangé sinon) — vérifié aux échelles d'accessibilité x2,0/x3,0
          // par `character_stat_pills_row_test.dart` avec les mots complets,
          // pas seulement les abréviations d'avant ce correctif.
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              // 8 (contre 11, ticket Project #7 #348, point 2) — valeur
              // pixel-exacte de la maquette (`FicheV2.dc.html.html:41` :
              // `font-size:8px; font-weight:700; letter-spacing:0.3px`),
              // contre 11 au ticket #340 (approximation initiale, jamais
              // corrigée par le ticket #346 qui n'avait touché que la
              // valeur, pas le libellé).
              style: AppTypography.body(
                fontSize: 8,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ).copyWith(letterSpacing: 0.3),
            ),
          ),
          const SizedBox(height: 2),
          // Même réduction pour la valeur (« 9 m », « +3 ») : plus de
          // débordement de la tuile « VIT. » à x3,0 (V3-2).
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: AppTypography.body(
                    // 15 (contre 24, ticket Project #7 #348, point 2) —
                    // valeur pixel-exacte extraite du fichier source de la
                    // maquette (`FicheV2.dc.html.html:42` : `font-size:
                    // 15px`) : le passage à 24 au ticket #346 (point 6)
                    // était une sur-correction basée sur une capture
                    // d'écran approximative.
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (valueSuffix != null) ...[
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    valueSuffix!,
                    style: AppTypography.body(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.accentTeal,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: content,
      ),
    );
  }
}
