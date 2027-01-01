import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'sheet_split_row.dart';
import 'tap_target_extender.dart';

/// Marges intérieures d'une [SheetCard], relevées dans les planches Fiche V3
/// (gauche et droite 12 partout).
enum SheetCardPadding {
  /// Carte de lignes de liste (défaut) : haut 9, bas 4 (`V3Perso.dc.html:158`,
  /// `V3Sac.dc.html:55`).
  list(EdgeInsets.fromLTRB(12, 9, 12, 4)),

  /// Carte de lignes de l'onglet Aptitudes : haut 9, bas 3
  /// (`V3Apt.dc.html`, `V3AptAptitudes.dc.html:35`).
  tight(EdgeInsets.fromLTRB(12, 9, 12, 3)),

  /// Carte de grille ou de puces : haut et bas 9 (`V3Perso.dc.html:126`).
  grid(EdgeInsets.fromLTRB(12, 9, 12, 9)),

  /// Carte aérée : haut 9, bas 10 (`V3Sorts.dc.html`).
  loose(EdgeInsets.fromLTRB(12, 9, 12, 10)),

  /// Carte d'une seule ligne sans en-tête : haut et bas 8
  /// (`V3Sac.dc.html:43`).
  inline(EdgeInsets.fromLTRB(12, 8, 12, 8));

  const SheetCardPadding(this.insets);

  final EdgeInsets insets;
}

/// Carte de contenu de la Fiche V3 (T2 de `docs/audit-maquettes-fiche-v3.md`,
/// ticket Project #7 #416) : `V3Perso.dc.html:126-130, :158-162`,
/// `V3Sac.dc.html:43, :55-59`, `V3Sorts.dc.html:43-60`.
///
/// Fond [AppColors.parchmentCard], bordure 2 [AppColors.woodLight]
/// ([AppBorders.card]), rayon [AppRadius.card], aucune ombre ; marges
/// [padding]. Si [title] est fourni, en-tête [SheetCardHeader] au-dessus de
/// [child] (titre Work Sans 10/800 en majuscules, jamais en police pixel :
/// T10).
///
/// La carte entière est un [TapTargetHost] : les cibles
/// [TapTargetExtender] qu'elle contient (lien d'en-tête, puces) gardent leur
/// zone de tap de 44×44 au bord d'un `Wrap` ou de l'en-tête, dans les limites
/// de la carte. Une cible dessinée sous le doigt garde le toucher, sauf sur la
/// bande étroite d'un [TapTargetExtender.overlap].
class SheetCard extends StatelessWidget {
  const SheetCard({
    required this.child,
    this.title,
    this.leading,
    this.trailing,
    this.padding = SheetCardPadding.list,
    super.key,
  }) : assert(
         title != null || (leading == null && trailing == null),
         'leading et trailing ne sont affichés que dans l’en-tête : title '
         'est requis',
       );

  /// Titre de la carte, affiché en majuscules ; `null` : pas d'en-tête.
  final String? title;

  /// Icône facultative avant le titre (12 dp, écart 6).
  final Widget? leading;

  /// À droite du titre : [SheetCardMeta] ou [SheetCardLink] en général.
  final Widget? trailing;

  final SheetCardPadding padding;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return TapTargetHost(
      child: Container(
        padding: padding.insets,
        decoration: BoxDecoration(
          color: AppColors.parchmentCard,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: AppColors.woodLight,
            width: AppBorders.card,
          ),
        ),
        child: title == null
            ? child
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SheetCardHeader(
                    title: title,
                    leading: leading,
                    trailing: trailing,
                  ),
                  child,
                ],
              ),
      ),
    );
  }
}

/// En-tête d'une [SheetCard] : titre à gauche, [trailing] à droite
/// (`justify-content:space-between; align-items:center`), marge basse 6.
///
/// Le titre garde sa largeur naturelle et [trailing] prend tout le reste, calé
/// à droite. Quand la place manque, le titre passe à la ligne entre deux mots
/// pour laisser [trailing] entier ; si cela ne suffit pas, [trailing] passe sous
/// le titre à 4, toujours à droite, en grande police
/// ([AppTypography.isStackedText]), et garde au moins 2/5 de la largeur sinon
/// ([SheetSplitRow]) : un lien reste toujours visible et cliquable. [trailing]
/// doit donc accepter d'être borné en largeur, comme [SheetCardMeta] et
/// [SheetCardLink].
class SheetCardHeader extends StatelessWidget {
  const SheetCardHeader({
    required this.title,
    this.leading,
    this.trailing,
    super.key,
  });

  /// Marge sous l'en-tête (`margin-bottom:6px`).
  static const double bottomGap = 6;

  final String title;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final trailing = this.trailing;
    // Nœud à part (`container`) : sinon le rôle d'en-tête s'étend à tout le
    // texte de la carte, lu d'un bloc comme un titre.
    final titleText = Semantics(
      container: true,
      header: true,
      child: Text(title.toUpperCase(), style: AppTypography.cardTitle),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: bottomGap),
      child: Row(
        children: [
          if (leading != null) ...[
            IconTheme.merge(
              data: const IconThemeData(
                size: 12,
                color: AppColors.textSecondary,
              ),
              child: leading,
            ),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: trailing == null
                ? titleText
                : SheetSplitRow(
                    wrapGap: AppTypography.isStackedText(context) ? 4 : null,
                    start: titleText,
                    end: trailing,
                  ),
          ),
        ],
      ),
    );
  }
}

/// Méta à droite d'un titre de carte (« 6 objets ») :
/// [AppTypography.cardMeta], une ligne sauf si [wraps]. Nœud à part, lu juste
/// après le titre.
class SheetCardMeta extends StatelessWidget {
  const SheetCardMeta(this.text, {this.wraps = false, super.key});

  final String text;

  /// `true` : passe à la ligne au lieu d'être coupé par une ellipse (compteur
  /// d'une fenêtre, à lire en entier en grande police).
  final bool wraps;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: Text(
        text,
        maxLines: wraps ? null : 1,
        overflow: wraps ? null : TextOverflow.ellipsis,
        // En grande police, la méta passe sous le titre, calée à gauche.
        textAlign: wraps && !AppTypography.isStackedText(context)
            ? TextAlign.end
            : null,
        style: AppTypography.cardMeta,
      ),
    );
  }
}

/// Lien à droite d'un titre de carte (« Gérer › ») : même style que
/// [SheetCardMeta], sans padding visible ; zone de tap étendue à 44×44 par
/// [TapTargetExtender] (Q2). [label] porte déjà son « › » (texte localisé).
/// Pour un lecteur d'écran : un bouton à part du reste de la carte, ou un
/// simple texte si [onTap] est `null`.
///
/// La zone de 44×44 centrée sur le lien dépasse de quelques dp le bord haut de
/// la carte (le lien est à 11 dp du bord) : cette part-là n'est pas garantie,
/// elle dépend de ce qui entoure la carte (dette D406, voir [TapTargetHost]).
class SheetCardLink extends StatelessWidget {
  const SheetCardLink({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TapTargetExtender(
      enabled: onTap != null,
      child: Semantics(
        container: true,
        button: onTap != null,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.cardMeta,
            ),
          ),
        ),
      ),
    );
  }
}

/// Libellé de groupe à l'intérieur d'une carte (« SET PRINCIPAL ») :
/// [AppTypography.groupLabel] en majuscules, marges 3 en haut et 1 en bas
/// (`V3Perso.dc.html:163`), [trailing] facultatif calé à droite.
///
/// [first] : premier bloc sous l'en-tête de la carte. Sa marge haute se fond
/// dans les 6 de [SheetCardHeader.bottomGap] (marges CSS fusionnées).
///
/// En grande police ([AppTypography.isStackedText]), [trailing] passe sous le
/// libellé, calé à gauche, à 4. Il doit accepter d'être borné en largeur.
///
/// Un élément à part pour un lecteur d'écran, comme les lignes qui suivent ;
/// un bouton placé dans [trailing] y reste distinct s'il a son propre nœud. Avec
/// [semanticsLabel], lu à la place de [label], le libellé est un en-tête, séparé
/// de [trailing].
class SheetCardGroupLabel extends StatelessWidget {
  const SheetCardGroupLabel(
    this.label, {
    this.trailing,
    this.first = false,
    this.semanticsLabel,
    super.key,
  });

  final String label;
  final String? semanticsLabel;
  final Widget? trailing;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    final semanticsLabel = this.semanticsLabel;
    Widget text = Text(label.toUpperCase(), style: AppTypography.groupLabel);
    if (semanticsLabel != null) {
      text = Semantics(
        container: true,
        header: true,
        label: semanticsLabel,
        excludeSemantics: true,
        child: text,
      );
    }
    final Widget content;
    if (trailing == null) {
      content = text;
    } else if (AppTypography.isStackedText(context)) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [text, trailing],
      );
    } else {
      content = SheetSplitRow(start: text, end: trailing);
    }
    return Semantics(
      container: true,
      child: Padding(
        padding: EdgeInsets.only(top: first ? 0 : 3, bottom: 1),
        child: content,
      ),
    );
  }
}
