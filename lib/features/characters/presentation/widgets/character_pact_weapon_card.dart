import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_badge.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/sheet_glyph_link.dart';
import '../../../../core/widgets/sheet_list_row.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/pact_weapon_option.dart';
import '../item_glyphs.dart';
import 'character_name_tag_chip.dart';
import 'roll_damage_link.dart';

/// Carte « ARME DE PACTE » de l'onglet « Personnage » (Occultiste, Pacte de
/// la lame), absente des planches V3 : lignes et pastilles de
/// `CharacterEquippedWeaponsCard` (ticket Project #7 #420).
///
/// Toucher l'arme lance ses dégâts, y compris en lecture seule : rien n'est
/// écrit.
///
/// L'arme de pacte n'est PAS un objet d'inventaire (ni poids porté, ni
/// « ÉQUIPÉ ») : cette carte affiche seulement la forme courante
/// (`CharacterDetail.pactWeapon`, [weapon]) et le lien qui ouvre la
/// feuille de choix. L'appelant décide de la monter (Pacte de la lame
/// uniquement) — y compris en vue partagée en lecture seule
/// (`shared_character_view_screen.dart`), à condition de passer
/// `readOnly: true` (voir [readOnly]).
///
/// [onChangeForm] `null` : lien verrouillé (écriture d'inventaire en
/// cours) — sans effet quand [readOnly] est vrai (le lien n'est alors pas
/// rendu du tout, voir sa documentation).
class CharacterPactWeaponCard extends StatelessWidget {
  const CharacterPactWeaponCard({
    required this.weapon,
    required this.hasCursedBlade,
    required this.onChangeForm,
    this.readOnly = false,
    super.key,
  });

  /// Forme courante, `null` si aucune n'a encore été choisie.
  final PactWeaponOption? weapon;

  /// Sous-classe Lame maudite : ajoute la ligne sur le Charisme.
  final bool hasCursedBlade;

  final VoidCallback? onChangeForm;

  /// `true` en vue partagée en lecture seule : le lien "Choisir une
  /// forme"/"Changer de forme" n'est alors pas rendu du tout, plutôt que
  /// rendu désactivé (`onChangeForm: null` seul laisserait une affordance
  /// d'édition visible, à proscrire en lecture seule).
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final current = weapon;
    return SheetCard(
      title: l10n.characterPactWeaponCardTitle,
      trailing: readOnly
          ? null
          : SheetGlyphLink(
              glyph: SheetGlyph.swap,
              label: current == null
                  ? l10n.characterPactWeaponCardChooseFormButton
                  : l10n.characterPactWeaponCardChangeFormButton,
              onTap: onChangeForm,
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (current != null) _WeaponRow(current),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                if (current == null)
                  const _EmptyWeapon()
                else
                  Wrap(
                    spacing: AppSpacing.chipGap,
                    runSpacing: AppSpacing.chipGap,
                    children: [
                      CharacterNameTagChip(
                        name: l10n.characterPactWeaponCardMagicWeaponChip,
                      ),
                      CharacterNameTagChip(
                        name: l10n.characterPactWeaponCardProficientChip,
                      ),
                    ],
                  ),
                if (hasCursedBlade) const _CursedBladeLine(),
                Text(
                  l10n.characterPactWeaponCardReminderText,
                  style: AppTypography.rowSubtitle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WeaponRow extends StatelessWidget {
  const _WeaponRow(this.weapon);

  final PactWeaponOption weapon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dice = weapon.damageDice;
    final damage = weapon.damageLabel;
    final properties = weapon.propertiesLabel;
    final subtitle = [?weapon.damageType, ?properties].join(' · ');
    final roll = dice == null
        ? null
        : RollDamageLink.maybe(
            label: l10n.itemInfoPanelDamageLabel,
            dice: dice,
            damageType: weapon.damageType,
          );
    return SheetListRow(
      leading: SheetRowIconTile.glyph(
        glyph: weaponGlyphOf(null),
        color: AppColors.accentBrick,
      ),
      title: weapon.name,
      subtitle: subtitle.isEmpty
          ? null
          : '${subtitle[0].toUpperCase()}${subtitle.substring(1)}',
      // Les dés sont dans le libellé de la ligne.
      trailing: [
        if (dice != null)
          ExcludeSemantics(
            child: SheetBadge(dice, variant: SheetBadgeVariant.filled),
          ),
      ],
      onTap: roll == null ? null : () => roll.open(context),
      semanticsLabel: [
        if (damage == null)
          l10n.characterPactWeaponCardSemanticLabel(weapon.name)
        else
          l10n.characterPactWeaponCardSemanticLabelWithDamage(
            weapon.name,
            damage,
          ),
        ?properties,
        if (roll != null) l10n.rollDamageLinkLabel,
      ].join(', '),
    );
  }
}

class _EmptyWeapon extends StatelessWidget {
  const _EmptyWeapon();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.characterPactWeaponCardEmptyTitle,
          style: AppTypography.rowTitle,
        ),
        Text(
          l10n.characterPactWeaponCardEmptyDescription,
          style: AppTypography.rowSubtitle,
        ),
      ],
    );
  }
}

class _CursedBladeLine extends StatelessWidget {
  const _CursedBladeLine();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        // Centré sur la première ligne du texte.
        const Padding(
          padding: EdgeInsets.only(top: 0.5),
          child: SheetGlyphIcon(
            SheetGlyph.info,
            size: 12,
            color: AppColors.accentTeal,
          ),
        ),
        Expanded(
          child: Text(
            l10n.characterPactWeaponCardCursedBladeText,
            style: AppTypography.rowSubtitle,
          ),
        ),
      ],
    );
  }
}
