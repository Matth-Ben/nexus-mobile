import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/tile_surface.dart';
import '../../../../core/widgets/dashed_border_painter.dart';
import '../../../../core/widgets/display_text.dart';
import '../../../../core/widgets/portrait_frame.dart';
import '../../../../core/widgets/selection_checkbox.dart';
import '../../../../core/widgets/zero_hp_indicator.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_summary.dart';

/// Carte d'un personnage dans la liste d'accueil (`character_list_screen.dart`),
/// conforme au composant "Carte personnage" de
/// `docs/cahier-des-charges/10-design-system.md` section 4 et à la maquette
/// `01_liste_personnages.png`.
///
/// Trois variantes selon [CharacterSummary.isArchived]/[CharacterSummary.isDead]
/// (`docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md` section 2) —
/// voir [_StatusVariant] : normale, archivée (bordure pointillée, opacité
/// ~75 %, badge "ARCHIVÉ") et morte (fond assombri, badge "MORT", icône de
/// substitution dédiée quand le personnage n'a pas de portrait). Un
/// personnage à la fois mort ET archivé affiche les deux badges, la
/// variante "morte" primant sur le fond/la bordure (statut le plus sévère) —
/// combinaison non illustrée par la maquette, extension raisonnable plutôt
/// qu'un cas non géré.
///
/// N'affiche volontairement pas de puce "histoire associée" (visible sur la
/// maquette) : `character_campaigns` n'existe pas encore côté données
/// (Phase 4, voir `02-modele-donnees.md`) — voir la consigne de la tâche qui
/// a produit cet écran.
class CharacterCard extends StatelessWidget {
  const CharacterCard({
    required this.character,
    this.onTap,
    this.onLongPress,
    this.selectionMode = false,
    this.selected = false,
    super.key,
  });

  final CharacterSummary character;
  final VoidCallback? onTap;

  /// Appui long — volontairement un simple callback générique plutôt qu'un
  /// comportement interne au composant : hors [selectionMode], l'appelant y
  /// branche l'ouverture de `showCharacterCardActionSheet`
  /// (`character_list_screen.dart`), en [selectionMode] il y branche la même
  /// bascule de sélection que [onTap] (spec de la tâche "clic long pendant
  /// le mode sélection = identique au tap") — cette carte n'a donc jamais
  /// besoin de connaître la différence elle-même.
  final VoidCallback? onLongPress;

  /// `true` pendant le mode sélection multiple de `character_list_screen.dart` :
  /// affiche la case à cocher ([selected]) avant le portrait.
  final bool selectionMode;

  /// Sans effet si [selectionMode] est `false`. Remplace la couleur de
  /// bordure habituelle (normale/morte/pointillée archivée) par
  /// `AppColors.goldEnd` quand `true` (spec de la tâche).
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final isDead = character.isDead;
    final isArchived = character.isArchived;

    final nameColor = isDead ? AppColors.textOnWood : AppColors.textPrimary;
    final summaryColor = isDead
        ? AppColors.textOnWoodMuted
        : AppColors.textSecondary;

    // Couleur de bordure "normale"/"morte" (sans la variante pointillée
    // archivée, gérée séparément ci-dessous) — `goldEnd` prime dès que la
    // carte est sélectionnée (mode sélection multiple), quel que soit le
    // statut mort/vivant.
    final solidBorderColor = selected
        ? AppColors.goldEnd
        : (isDead ? AppColors.woodDark : AppColors.woodMedium);
    // Couleur de la bordure pointillée (variante "archivée") — `woodMedium`
    // par défaut, quel que soit le statut mort, même `goldEnd` que ci-dessus
    // une fois sélectionnée.
    final dashedBorderColor = selected
        ? AppColors.goldEnd
        : AppColors.woodMedium;

    final card = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDead
            ? AppColors.woodDark
            // 94 % d'opacité sur fond "scène", comme spécifié au design
            // système pour ce composant.
            : TileSurface.of(context).withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppRadius.md),
        // Bordure pointillée (variante "archivée") dessinée séparément par
        // [DashedBorderPainter] ci-dessous plutôt qu'ici : `Border` ne
        // supporte pas nativement un tracé pointillé, même limitation déjà
        // documentée sur `PortraitFrame`/`_JoinStoryButton`.
        border: isArchived
            ? null
            : Border.all(
                color: solidBorderColor,
                width: AppBorders.cardEmphasis,
              ),
        boxShadow: const [
          BoxShadow(
            color: AppColors.woodDark,
            blurRadius: 0,
            spreadRadius: AppBorders.cardEmphasisHalo,
          ),
          BoxShadow(
            color: AppColors.cardDiffuseShadow,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (selectionMode) ...[
            SizedBox(
              height: 64,
              child: Align(
                alignment: Alignment.center,
                child: SelectionCheckbox(checked: selected),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          PortraitFrame(
            portraitUrl: character.portraitUrl,
            fallbackIcon: isDead ? Icons.mood_bad : Icons.person_outline,
            classThemeColor: _classThemeColor(character.className),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  character.name,
                  style: AppTypography.body(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: nameColor,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                CharacterCardDetails(
                  character: character,
                  summaryColor: summaryColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final inkWell = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Opacity(
          // ~75 % d'opacité pour la variante "archivée" (design système) —
          // sans effet pour une carte normale/morte.
          opacity: isArchived ? 0.75 : 1,
          child: isArchived
              ? CustomPaint(
                  painter: DashedBorderPainter(color: dashedBorderColor),
                  child: card,
                )
              : card,
        ),
      ),
    );

    // `Semantics(selected: ...)` seulement en mode sélection : hors de ce
    // mode, [selected] vaut toujours `false` et n'a aucune signification
    // sémantique à porter (spec de la tâche).
    return selectionMode
        ? Semantics(selected: selected, child: inkWell)
        : inkWell;
  }

  /// Couleur thématique du placeholder de portrait (`PortraitFrame`), selon
  /// la classe du personnage (recettage direction artistique du 13/09) :
  /// Magicien(ne) → `accentTeal`, Guerrier → `accentBrick`, Clerc →
  /// `accentBlue`. Toutes les autres classes (Roublard, Barbare, Paladin,
  /// etc.) et les personnages sans classe résolue gardent `null`, qui
  /// préserve le motif pointillé neutre existant sur `PortraitFrame`.
  ///
  /// [className] provient de la table de référence `classes`
  /// (`character_repository.dart` via `_fetchTranslatedNames`), jamais
  /// genré : la consigne d'origine (recettage) mentionnait "Magicienne", qui
  /// ne correspond à aucune valeur réellement stockée par ce dépôt (voir par
  /// ex. `CharacterClass.wizard.frenchName` dans
  /// `core/rules/character_class.dart`, `'Magicien'`) — adapté ici vers
  /// `'Magicien'` pour que le mapping soit
  /// effectif ; validé avec le chef de projet.
  Color? _classThemeColor(String? className) {
    return switch (className) {
      'Magicien' => AppColors.accentTeal,
      'Guerrier' => AppColors.accentBrick,
      'Clerc' => AppColors.accentBlue,
      _ => null,
    };
  }
}

/// Ce que [CharacterCard] dit d'un personnage sous son nom : race, classe et
/// niveau, puis PV et CA en jeu, ou son statut (archivé, mort). À part pour la
/// carte « Choisir ton rôle » de la création de groupe.
class CharacterCardDetails extends StatelessWidget {
  const CharacterCardDetails({
    required this.character,
    this.summaryColor = AppColors.textSecondary,
    super.key,
  });

  final CharacterSummary character;
  final Color summaryColor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDead = character.isDead;
    final isArchived = character.isArchived;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xs,
      children: [
        Text(
          _summaryLine(l10n, character),
          style: AppTypography.body(fontSize: 13, color: summaryColor),
        ),
        // PV/CA (P18) : seulement en jeu (ni mort ni archivé).
        if (!isDead && !isArchived && _hasVitals(character))
          _VitalsLine(character: character),
        if (isArchived || isDead)
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (isArchived) _StatusBadge.archived(l10n),
              if (isDead) _StatusBadge.dead(l10n),
            ],
          ),
      ],
    );
  }

  /// `true` si au moins un des éléments PV/CA est affichable (valeurs non
  /// nulles) — sinon la ligne est omise.
  static bool _hasVitals(CharacterSummary character) =>
      (character.currentHp != null && character.maxHp != null) ||
      character.armorClass != null;

  /// "Race · Classe · Niv. X", en omettant les segments non résolus (race
  /// personnalisée ou personnage sans classe enregistrée) plutôt que
  /// d'afficher "null".
  String _summaryLine(AppLocalizations l10n, CharacterSummary character) {
    final segments = [
      if (character.raceName != null) character.raceName!,
      if (character.className != null) character.className!,
      l10n.characterLevelAbbreviation(character.level),
    ];
    return segments.join(' · ');
  }
}

/// Badge pill "ARCHIVÉ"/"MORT" — voir
/// `docs/cahier-des-charges/10-design-system.md` section 4, "Carte
/// personnage" et la maquette `01_liste_personnages.png`. "ARCHIVÉ" en
/// `parchment.card-alt`/`textSecondary` (neutre), "MORT" en `accent.brick`
/// (même couleur que le "Bandeau d'alerte inline"/bouton destructif) avec un
/// texte clair pour rester lisible sur ce fond saturé.
class _StatusBadge extends StatelessWidget {
  _StatusBadge.archived(AppLocalizations l10n)
    : _label = l10n.characterCardArchivedBadge,
      _background = AppColors.parchmentCardAlt,
      _foreground = AppColors.textSecondary;

  _StatusBadge.dead(AppLocalizations l10n)
    : _label = l10n.characterCardDeadBadge,
      _background = AppColors.accentBrick,
      _foreground = AppColors.textOnWood;

  final String _label;
  final Color _background;
  final Color _foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.woodLight, width: 1),
      ),
      child: DisplayText(
        _label,
        style: AppTypography.display(fontSize: 11, color: _foreground),
      ),
    );
  }
}

/// Ligne « PV 12/20 · CA 15 » de la carte (P18) : deux éléments dans un
/// `Wrap` (retour à la ligne à 320 dp / police ×2,0, sans troncature), icône
/// 16 px décorative + texte `font.body` 13 px gras, sans fond ni bordure ni
/// jauge. À 0 PV (personnage non mort) : [ZeroHpIndicator] remplace « PV
/// x/y ». Un `Semantics(label)` par élément, le texte visible exclu.
class _VitalsLine extends StatelessWidget {
  const _VitalsLine({required this.character});

  final CharacterSummary character;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentHp = character.currentHp;
    final maxHp = character.maxHp;
    final armorClass = character.armorClass;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (currentHp != null && maxHp != null)
          if (currentHp <= 0)
            Semantics(
              label: l10n.characterCardZeroHpSemantics(maxHp),
              excludeSemantics: true,
              child: const ZeroHpIndicator(),
            )
          else
            _VitalsItem(
              icon: Icons.favorite_border,
              text: l10n.characterCardHpValue(currentHp, maxHp),
              semanticsLabel: l10n.characterCardHpSemantics(currentHp, maxHp),
            ),
        if (armorClass != null)
          _VitalsItem(
            icon: Icons.shield_outlined,
            text: l10n.characterCardArmorClassValue(armorClass),
            semanticsLabel: l10n.characterCardArmorClassSemantics(armorClass),
          ),
      ],
    );
  }
}

class _VitalsItem extends StatelessWidget {
  const _VitalsItem({
    required this.icon,
    required this.text,
    required this.semanticsLabel,
  });

  final IconData icon;
  final String text;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(
              text,
              style: AppTypography.body(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
