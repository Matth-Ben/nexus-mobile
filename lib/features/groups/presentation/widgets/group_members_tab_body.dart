import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/display_text.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/info_banner.dart';
import '../../../../core/widgets/portrait_frame.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../characters/domain/signed_modifier_formatter.dart';
import '../../../characters/presentation/widgets/condition_chips.dart';
import '../../domain/character_vital_status.dart';
import '../../domain/group_detail.dart';
import '../../domain/group_member.dart';
import 'group_campaign_card.dart';
import 'group_invite_code_chip.dart';
import 'member_conditions_sheet.dart';

/// Callback "Exclure {personnage}" (owner uniquement, jamais sur sa propre
/// ligne) — la confirmation est gérée par l'appelant (`group_screen.dart`),
/// voir `GroupRepository.removeMember`.
typedef RemoveGroupMemberCallback = void Function(GroupMember member);

/// Contenu de l'onglet "Membres" de l'écran "Groupe" —
/// `docs/cahier-des-charges/12-partage-et-groupes.md` section 2.2, revu par
/// le recettage direction-artistique du 13/09.
///
/// Mise à jour temps réel silencieuse : ce widget est purement déclaratif
/// (aucun état local), reconstruit tel quel à chaque nouvelle valeur de
/// `groupDetailProvider` (voir `groupMembersRealtimeWatcherProvider`) — la
/// jauge PV de chaque membre ([_MemberHpGauge]) anime la transition entre
/// deux valeurs plutôt que de "sauter" brutalement, seul mécanisme
/// nécessaire ici pour éviter tout flash visuel. [_LiveUpdateIndicator] en
/// tête de liste rend ce comportement explicite pour le joueur plutôt que de
/// rester un détail d'implémentation invisible.
///
/// La carte « Campagne » ([GroupCampaignCard], étape 4 de Grimoire) le
/// précède quand le groupe a une campagne associée. `groups` n'étant pas
/// diffusée en temps réel, son titre est celui de la dernière lecture du
/// détail (ouverture de l'écran, rafraîchissement).
class GroupMembersTabBody extends StatelessWidget {
  const GroupMembersTabBody({
    required this.detail,
    required this.onRemoveMember,
    required this.onLeaveGroup,
    this.combatSection,
    this.removingUserIds = const {},
    super.key,
  });

  /// Membres ([GroupMember.userId]) dont l'exclusion est en cours, fournis
  /// par `group_screen.dart` (D232) : leur commande « Exclure » est
  /// désactivée et montre un indicateur. Vide hors exclusion.
  final Set<String> removingUserIds;

  /// Entrée « Lancer un combat » / bandeau « Pas de combat sans MJ » (voir
  /// `StartCombatSection`), fournie par `group_screen.dart` pour que cet
  /// onglet reste déclaratif et sans dépendance au combat.
  final Widget? combatSection;

  final GroupDetail detail;
  final RemoveGroupMemberCallback onRemoveMember;

  /// "Quitter le groupe" — affiché en pied de cet onglet pour les membres
  /// non-fondateurs uniquement (recettage direction-artistique du 13/09 :
  /// auparavant réservé aux non-fondateurs via l'icône déconnexion du
  /// header de `group_screen.dart`, qui reste par ailleurs inchangée).
  /// Décision explicite du chef de projet : ne PAS l'afficher au fondateur
  /// — `docs/cahier-des-charges/12-partage-et-groupes.md` ligne 60 ne
  /// documente que "Quitter un groupe (un membre) ou exclure un membre (le
  /// owner)", jamais un fondateur qui quitte son propre groupe, et
  /// `GroupRepository.leaveGroup` ne gère pas le transfert de
  /// `groups.owner_id` que ce cas supposerait. Un fondateur qui veut se
  /// détacher du groupe doit le dissoudre (`group_settings_screen.dart`,
  /// "ZONE DANGEREUSE").
  final VoidCallback onLeaveGroup;

  /// Partitionne [members] pour afficher le MJ volontaire en premier, sans
  /// jamais réordonner les autres membres entre eux — `List.sort()` n'est
  /// PAS utilisé ici : son tri n'est pas garanti stable en Dart, ce qui
  /// risquerait de réordonner aussi les membres qui ne sont pas concernés.
  /// Au plus un membre `isGameMaster` par groupe (contrainte posée côté
  /// base) : partitionner explicitement suffit, pas besoin d'un vrai tri. Un
  /// membre orphelin ([GroupMember.isAwaitingCharacter]) n'est PAS trié en
  /// première position — reste à sa position naturelle, contrairement au MJ
  /// volontaire.
  List<GroupMember> _orderedMembers(List<GroupMember> members) {
    GroupMember? gameMaster;
    final rest = <GroupMember>[];
    for (final member in members) {
      if (member.isGameMaster && gameMaster == null) {
        gameMaster = member;
      } else {
        rest.add(member);
      }
    }
    return gameMaster == null ? rest : [gameMaster, ...rest];
  }

  @override
  Widget build(BuildContext context) {
    final members = _orderedMembers(detail.members);
    final showBanner = detail.members.length == 1;

    return ListView(
      // Le bouton de dé flottant ne couvre jamais la fin de la liste.
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.pageBottom,
      ),
      children: [
        // Campagne associée (étape 4) : défile avec la liste, jamais de
        // bandeau fixe. Ni carte ni espace sans campagne à montrer.
        if (detail.hasCampaignCard) ...[
          GroupCampaignCard(
            title: detail.campaignTitle,
            summary: detail.campaignSummary,
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        const _LiveUpdateIndicator(),
        const SizedBox(height: AppSpacing.md),
        ?combatSection,
        if (showBanner) ...[
          const InfoBanner(
            icon: Icons.share_outlined,
            message:
                "Partage ce code pour inviter d'autres joueurs (touche-le "
                'pour le copier) :',
          ),
          const SizedBox(height: AppSpacing.sm),
          GroupInviteCodeChip(code: detail.inviteCode),
          const SizedBox(height: AppSpacing.md),
        ],
        for (final member in members) ...[
          _MemberCard(
            member: member,
            isSelf: member.userId == detail.currentUserId,
            // Sa propre fiche s'ouvre normalement (modifiable) ; celle des
            // autres membres en lecture seule. `null` pour un MJ sans
            // personnage (volontaire) : rien à ouvrir. `null` aussi pour la
            // ligne orpheline d'un AUTRE membre (rien à ouvrir non plus) —
            // mais SA PROPRE ligne orpheline rouvre l'écran de choix de
            // personnage (robustesse en cas de navigation profonde/retour
            // arrière, même si l'interception de `GroupScreen` intercepte
            // déjà avant l'accès à cet onglet en pratique).
            onOpen: member.isGameMaster
                ? null
                : member.isAwaitingCharacter
                ? (member.userId == detail.currentUserId
                      ? () => context.push(
                          '/groups/${detail.id}/reassign-character',
                        )
                      : null)
                : () => context.push(
                    member.userId == detail.currentUserId
                        ? '/characters/${member.characterId}'
                        : '/groups/${detail.id}/members/${member.characterId}',
                  ),
            canRemove: detail.isOwner && member.userId != detail.currentUserId,
            isRemoving: removingUserIds.contains(member.userId),
            onRemove: () => onRemoveMember(member),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        const SizedBox(height: AppSpacing.xs),
        const _PrivacyExplanation(),
        if (!detail.isOwner) ...[
          const SizedBox(height: AppSpacing.md),
          _LeaveGroupLink(onTap: onLeaveGroup),
        ],
      ],
    );
  }
}

/// "● Mis à jour en direct" en tête de liste — rend visible pour le joueur ce
/// que [GroupMembersTabBody] fait déjà silencieusement (Realtime). Puce verte
/// [AppColors.accentTeal] : pas de token "vert" dédié dans la palette, mais
/// même choix déjà fait pour la puce de succès de [InfoBanner.success]
/// (`core/widgets/info_banner.dart`, "Partage actif") — réutilisé ici pour la
/// même sémantique "état actif/à jour" plutôt qu'introduire une couleur en
/// dur.
class _LiveUpdateIndicator extends StatelessWidget {
  const _LiveUpdateIndicator();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.circle, size: 8, color: AppColors.accentTeal),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            'Mis à jour en direct',
            style: AppTypography.body(fontSize: 12, color: AppColors.textMuted),
          ),
        ),
      ],
    );
  }
}

/// Carte d'un membre. Grande taille de texte (D232, à partir de
/// [AppTypography.isLargeText], ×1,4) : la jauge PV occupe seule la largeur de
/// la colonne, la fraction et la puce PV temporaires passent dessous, et
/// « Exclure » descend en pied de carte (lien icône + texte, aligné à droite),
/// pour toutes les cartes (personnage, MJ, orpheline). Sous le seuil, rendu
/// habituel : « Exclure » en icône 48×48 sur la rangée du nom, lue en dernier
/// (voir [_readBeforeRemoveButton]).
class _MemberCard extends StatelessWidget {
  const _MemberCard({
    required this.member,
    required this.isSelf,
    required this.onOpen,
    required this.canRemove,
    required this.isRemoving,
    required this.onRemove,
  });

  final GroupMember member;
  final bool isSelf;

  /// Ouvre la fiche du personnage (la sienne, ou celle d'un autre membre en
  /// lecture seule) — `null` pour un MJ sans personnage
  /// ([GroupMember.isGameMaster]) et pour la ligne orpheline d'un AUTRE
  /// membre : rien à ouvrir. Pour SA PROPRE ligne orpheline
  /// ([GroupMember.isAwaitingCharacter]), rouvre l'écran de choix de
  /// personnage — voir `GroupMembersTabBody.build`.
  final VoidCallback? onOpen;
  final bool canRemove;

  /// Exclusion de ce membre en cours : « Exclure » désactivé, avec indicateur.
  final bool isRemoving;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final largeText = AppTypography.isLargeText(context);

    // Carte MJ volontaire : jamais de `Material`/`InkWell` (pas de zone de
    // tap morte, rien à ouvrir), jamais le fond/la bordure "MORT", jamais de
    // jauge PV factice (voir [_buildGameMasterCard]).
    if (member.isGameMaster) return _buildGameMasterCard(largeText: largeText);

    // Carte "en attente d'un personnage" (voir
    // [GroupMember.isAwaitingCharacter]) : même discipline que la carte MJ
    // (jamais le fond/la bordure "MORT", jamais de jauge PV factice) — mais
    // SA PROPRE ligne reste tappable ([onOpen] non `null` dans ce cas
    // uniquement, voir `GroupMembersTabBody.build`).
    if (member.isAwaitingCharacter) {
      return _buildAwaitingCharacterCard(largeText: largeText);
    }

    final isDead = member.vitalStatus == CharacterVitalStatus.dead;
    final nameColor = isDead ? AppColors.textMuted : AppColors.textPrimary;

    final portrait = PortraitFrame(portraitUrl: member.portraitUrl, size: 64);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: _buildCard(
          context,
          isDead: isDead,
          nameColor: nameColor,
          portrait: portrait,
          largeText: largeText,
        ),
      ),
    );
  }

  /// Commande « Exclure » de ce membre : lien de pied de carte en grande
  /// taille de texte ([asLink]), icône sur la rangée du nom sinon (lue après
  /// la colonne d'informations, voir [_readBeforeRemoveButton]).
  Widget _removeButton({required bool asLink}) {
    return _RemoveMemberButton(
      key: ValueKey('removeMember-${member.userId}'),
      memberName: member.name,
      isRemoving: isRemoving,
      asLink: asLink,
      sortKey: asLink ? null : const OrdinalSortKey(1),
      onRemove: onRemove,
    );
  }

  /// Ordre de lecture sous le seuil de grande taille de texte (D232) : le
  /// nom, les PV, la CA et le statut sont lus avec la carte elle-même (un
  /// seul nœud pour le lecteur d'écran) ; les états ([ConditionsZone]) forment
  /// le seul nœud distinct de la colonne. « Exclure », en haut à droite, serait
  /// lu avant eux : clé 0 ici, 1 sur le bouton. En grande taille de texte, le
  /// lien est en pied de carte : l'ordre naturel suffit.
  Widget _readBeforeRemoveButton(Widget child, {required bool largeText}) {
    if (largeText || !canRemove) return child;
    return Semantics(
      container: true,
      sortKey: const OrdinalSortKey(0),
      child: child,
    );
  }

  /// Bouton « Exclure » en fin de rangée du nom, sous le seuil seulement.
  List<Widget> _trailingRemoveButton({required bool largeText}) => [
    if (canRemove && !largeText) _removeButton(asLink: false),
  ];

  /// Lien « Exclure » en pied de carte, aligné à droite, à partir du seuil de
  /// grande taille de texte (après le badge de statut éventuel).
  List<Widget> _removeFooter({required bool largeText}) => [
    if (canRemove && largeText) ...[
      const SizedBox(height: AppSpacing.xs),
      Align(
        alignment: AlignmentDirectional.centerEnd,
        child: _removeButton(asLink: true),
      ),
    ],
  ];

  Widget _buildCard(
    BuildContext context, {
    required bool isDead,
    required Color nameColor,
    required Widget portrait,
    required bool largeText,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: isDead ? AppColors.deadCardBackground : AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: isDead ? AppColors.accentBrick : AppColors.woodLight,
          width: isDead ? AppBorders.cardEmphasis : AppBorders.card,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Portrait désaturé pour la variante "MORT" (recettage
              // direction-artistique du 13/09) : `PortraitFrame` n'a pas de
              // paramètre dédié, enveloppé d'un `ColorFiltered` en niveaux de
              // gris plutôt que de lui ajouter un paramètre pour un unique usage.
              isDead
                  ? ColorFiltered(
                      colorFilter: const ColorFilter.matrix(_greyscaleMatrix),
                      child: portrait,
                    )
                  : portrait,
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Ligne 1 : le nom seul ; le badge de statut est sous la carte,
                    // sur toute sa largeur (voir `_buildCard`).
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: member.name,
                            style: AppTypography.body(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: nameColor,
                            ),
                          ),
                          if (isSelf)
                            TextSpan(
                              text: ' (toi)',
                              style: AppTypography.body(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    _buildHpLine(largeText: largeText),
                    // Conditions actives (P6) : pastilles compactes en lecture
                    // seule, sans zone de tap propre (la carte reste tappable) ;
                    // seule « +N » ouvre la feuille de tous les états (V3-5) ;
                    // aucune ligne — donc aucune hauteur en plus — sans condition.
                    if (member.conditions.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.xs),
                      _readBeforeRemoveButton(
                        largeText: largeText,
                        ConditionsZone(
                          conditions: member.conditions,
                          maxFullChips: 2,
                          compact: true,
                          onTapMore: () => showMemberConditionsSheet(
                            context,
                            member.name,
                            member.conditions,
                          ),
                        ),
                      ),
                    ],
                    if (member.armorClass != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      // Ligne 3 : "CA {valeur}" (+ suffixe signé du bonus manuel
                      // si actif) — spec direction-artistique, voir
                      // `GroupMember.armorClass`/`armorClassBonus`. Jamais
                      // tappable individuellement, texte seul (pas d'icône),
                      // même style que l'ancienne ligne "résumé race/classe/
                      // niveau" (`CharacterCard._summaryLine`), retirée de cet
                      // onglet par le recettage direction-artistique du 13/09.
                      _ArmorClassLine(
                        armorClass: member.armorClass!,
                        armorClassBonus: member.armorClassBonus ?? 0,
                      ),
                    ],
                  ],
                ),
              ),
              ..._trailingRemoveButton(largeText: largeText),
            ],
          ),
          // Badge « MORT » / « INCONSCIENT » sur sa propre ligne, pleine
          // largeur de la carte : la colonne du nom (≈ 128 dp sur 320 dp, à
          // côté du portrait et du bouton Exclure) est trop étroite pour le
          // mot entier.
          if (member.vitalStatus != CharacterVitalStatus.alive) ...[
            const SizedBox(height: AppSpacing.xs),
            _StatusBadge(status: member.vitalStatus!),
          ],
          ..._removeFooter(largeText: largeText),
        ],
      ),
    );
  }

  /// Ligne des PV. Sous le seuil de grande taille de texte : jauge et
  /// fraction sur la même ligne (recettage direction-artistique du 13/09) ;
  /// la puce PV temporaires passe dessous (D232 : à côté, elle débordait de
  /// la carte dès ×1,0 sur 320 dp avec « Exclure », et ne laissait qu'une
  /// jauge de quelques dp sur 360 dp). À partir du seuil : jauge seule sur
  /// toute la largeur de la colonne, puis fraction et puce dans un `Wrap`.
  Widget _buildHpLine({required bool largeText}) {
    final fraction = Text(
      '${member.currentHp}/${member.maxHp}',
      style: AppTypography.body(fontSize: 13, fontWeight: FontWeight.w700),
    );
    final temporaryHp = member.temporaryHp ?? 0;
    final chip = temporaryHp > 0 ? _TemporaryHpChip(amount: temporaryHp) : null;

    if (largeText) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            child: _MemberHpGauge(ratio: member.hpRatio),
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [fraction, ?chip],
          ),
        ],
      );
    }

    final gaugeRow = Row(
      children: [
        Expanded(child: _MemberHpGauge(ratio: member.hpRatio)),
        const SizedBox(width: AppSpacing.sm),
        fraction,
      ],
    );
    if (chip == null) return gaugeRow;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        gaugeRow,
        const SizedBox(height: AppSpacing.xs),
        chip,
      ],
    );
  }

  /// Carte d'un membre MJ volontaire (voir la doc de classe de
  /// [GroupMember]) : portrait dédié (`Icons.visibility_outlined` sur fond
  /// `wood.medium`, jamais le motif pointillé neutre qui signifierait
  /// "personnage sans portrait"), libellé "MJ - {nom}" (recettage
  /// direction-artistique : préfixe `'MJ - '` en gras `textSecondary`, nom
  /// inchangé en `textPrimary` — remplace l'ancien badge pilule
  /// [_GameMasterBadge], retiré), ligne PV remplacée par un texte neutre —
  /// **jamais** de valeur factice (0/0 serait lu comme "MJ en train de
  /// mourir", contre-sens grave). Fond de carte "vivant" normal, jamais
  /// `deadCardBackground`. Pas de `Material`/`InkWell` : aucune zone de tap,
  /// rien à ouvrir pour un MJ volontaire. Le bouton "Exclure" (logique de
  /// permission inchangée) suit la même règle que les autres cartes (D232).
  Widget _buildGameMasterCard({required bool largeText}) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PortraitFrame(
                portraitUrl: null,
                fallbackIcon: Icons.visibility_outlined,
                classThemeColor: AppColors.woodMedium,
                size: 64,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'MJ - ',
                            style: AppTypography.body(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          TextSpan(
                            text: member.name,
                            style: AppTypography.body(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (isSelf)
                            TextSpan(
                              text: ' (toi)',
                              style: AppTypography.body(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Ne suit pas ses PV ici.',
                      style: AppTypography.body(
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              ..._trailingRemoveButton(largeText: largeText),
            ],
          ),
          ..._removeFooter(largeText: largeText),
        ],
      ),
    );
  }

  /// Carte d'un membre orphelin (voir [GroupMember.isAwaitingCharacter]) :
  /// portrait dédié (`Icons.hourglass_empty_rounded` sur fond
  /// `accentViolet`), nom de compte + éventuel " (toi)" (jamais de badge sur
  /// cette ligne, contrairement à [_buildGameMasterCard] avant son
  /// recettage), ligne d'état "En attente d'un personnage" à la place de la
  /// ligne PV — spec visuelle validée par direction-artistique. Même
  /// discipline que [_buildGameMasterCard] : fond "vivant" normal, jamais
  /// `deadCardBackground`, jamais de jauge PV factice. Pas de
  /// `Material`/`InkWell` pour les AUTRES membres regardant cette carte
  /// (rien à ouvrir) — [onOpen] n'est non-`null` que pour sa propre ligne
  /// (voir `GroupMembersTabBody.build`), géré ici de la même façon que
  /// [_buildGameMasterCard] gère son absence de zone de tap : si [onOpen]
  /// est fourni, la carte entière devient tappable. « Exclure » : même règle
  /// que les autres cartes (D232).
  Widget _buildAwaitingCharacterCard({required bool largeText}) {
    final card = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PortraitFrame(
                portraitUrl: null,
                fallbackIcon: Icons.hourglass_empty_rounded,
                classThemeColor: AppColors.accentViolet,
                size: 64,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: member.name,
                            style: AppTypography.body(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (isSelf)
                            TextSpan(
                              text: ' (toi)',
                              style: AppTypography.body(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textMuted,
                              ),
                            ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        const Icon(
                          Icons.hourglass_empty_rounded,
                          size: 16,
                          color: AppColors.accentViolet,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        // `Flexible` (D232) : sans lui, la ligne débordait de la
                        // carte dès ×1,0 sur 320 dp (de 42 px, 86 px avec
                        // « Exclure »).
                        Flexible(
                          child: Text(
                            "En attente d'un personnage",
                            style: AppTypography.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              ..._trailingRemoveButton(largeText: largeText),
            ],
          ),
          ..._removeFooter(largeText: largeText),
        ],
      ),
    );

    if (onOpen == null) return card;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: card,
      ),
    );
  }
}

/// Commande « Exclure {member} » — logique de permission gérée par l'appelant
/// ([_MemberCard]), partagée à l'identique entre les cartes personnage, MJ et
/// orpheline. Deux gabarits (D232) : icône seule 48×48 en fin de rangée du
/// nom, ou, en grande taille de texte ([asLink]), lien de pied de carte calqué
/// sur [_LeaveGroupLink] (icône 24, écart `xs`, « Exclure » en `body`
/// 13/700 `accentBrick`, cible d'au moins 48×48). Lecteur d'écran :
/// « Exclure {nom} », ou « {nom} : exclusion en cours » pendant l'exclusion
/// ([isRemoving]) : commande désactivée (texte du lien en `textMuted`),
/// indicateur de 20 dp à la place de l'icône, sans changer l'emprise.
class _RemoveMemberButton extends StatelessWidget {
  const _RemoveMemberButton({
    required this.memberName,
    required this.isRemoving,
    required this.asLink,
    required this.sortKey,
    required this.onRemove,
    super.key,
  });

  final String memberName;
  final bool isRemoving;
  final bool asLink;

  /// Place dans l'ordre de lecture de la carte (voir
  /// `_MemberCard._readBeforeRemoveButton`).
  final SemanticsSortKey? sortKey;
  final VoidCallback onRemove;

  /// Cible tactile minimale (D232, `10-design-system.md` §7).
  static const double _minTapTarget = 48;

  /// Taille de l'icône, que l'indicateur « en cours » occupe aussi.
  static const double _iconSize = 24;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final label = isRemoving
        ? l10n.groupMemberRemoveInProgress(memberName)
        : l10n.groupMemberRemoveLabel(memberName);
    final onTap = isRemoving ? null : onRemove;
    final leading = isRemoving
        ? const SizedBox.square(
            dimension: _iconSize,
            child: Center(
              child: SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.woodMedium,
                ),
              ),
            ),
          )
        : const Icon(
            Icons.person_remove_outlined,
            size: _iconSize,
            color: AppColors.accentBrick,
          );

    final control = asLink
        ? _buildLink(context, leading: leading, onTap: onTap)
        : SizedBox.square(
            dimension: _minTapTarget,
            child: IconButton(tooltip: label, onPressed: onTap, icon: leading),
          );

    return Semantics(
      container: true,
      button: true,
      enabled: !isRemoving,
      label: label,
      sortKey: sortKey,
      onTap: onTap,
      excludeSemantics: true,
      // Désactivée, la commande garde le toucher : sinon il passerait à la
      // carte, qui ouvrirait la fiche du membre en cours d'exclusion.
      child: isRemoving
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {},
              child: control,
            )
          : control,
    );
  }

  Widget _buildLink(
    BuildContext context, {
    required Widget leading,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: _minTapTarget,
            minWidth: _minTapTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                leading,
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text(
                    AppLocalizations.of(context)!.groupMemberRemoveAction,
                    style: AppTypography.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      // Désactivé pendant l'exclusion : plus en couleur
                      // d'action.
                      color: isRemoving
                          ? AppColors.textMuted
                          : AppColors.accentBrick,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Matrice `ColorFilter` en niveaux de gris (coefficients de luminance
/// standard Rec. 601) — voir son usage sur le portrait de [_MemberCard]
/// quand [CharacterVitalStatus.dead].
const List<double> _greyscaleMatrix = <double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0, //
];

/// Pilule de statut "INCONSCIENT"/"MORT" — voir
/// `docs/cahier-des-charges/12-partage-et-groupes.md` section 2.2 :
/// `alertBannerBackground`, `font.display` 11px minimum `accentBrick`.
/// [CharacterVitalStatus.alive] n'est jamais passé ici (voir
/// [GroupMembersTabBody], qui ne rend ce badge que si le statut n'est pas
/// "vivant"). Depuis le recettage direction-artistique du 13/09,
/// "INCONSCIENT" a ses propres tokens ([AppColors.statusUnconsciousBackground]/
/// [AppColors.statusUnconsciousAccent]) plutôt que de partager ceux de
/// "MORT" ([AppColors.alertBannerBackground]/[AppColors.accentBrick],
/// inchangés) — jugés insuffisamment distinctifs entre les deux statuts.
class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final CharacterVitalStatus status;

  @override
  Widget build(BuildContext context) {
    final isDead = status == CharacterVitalStatus.dead;
    final background = isDead
        ? AppColors.alertBannerBackground
        : AppColors.statusUnconsciousBackground;
    final accent = isDead
        ? AppColors.accentBrick
        : AppColors.statusUnconsciousAccent;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: accent, width: isDead ? AppBorders.card : 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!isDead) ...[
            Icon(Icons.warning_amber_rounded, size: 14, color: accent),
            const SizedBox(width: 4),
          ],
          DisplayText(
            isDead ? 'MORT' : 'INCONSCIENT',
            style: AppTypography.display(fontSize: 11, color: accent),
          ),
        ],
      ),
    );
  }
}

/// Jauge PV 12px animée — calque de `CharacterVitalsCard`'s `_HpGauge`
/// (dégradé selon seuil : vert >50 %, orange 25-50 %, rouge <25 %), avec une
/// transition `TweenAnimationBuilder` (~220ms) entre deux valeurs de
/// [ratio] : contrairement à la fiche personnage (variations déclenchées par
/// une action locale immédiate), les changements ici arrivent de façon
/// asynchrone via Supabase Realtime — l'animation évite tout "flash" visuel
/// au moment de la mise à jour silencieuse (voir la doc de classe de
/// [GroupMembersTabBody]).
class _MemberHpGauge extends StatelessWidget {
  const _MemberHpGauge({required this.ratio});

  final double ratio;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Container(
        height: 12,
        decoration: BoxDecoration(
          color: AppColors.gaugeTrack,
          border: Border.all(color: AppColors.gaugeTrackBorder),
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: ratio, end: ratio),
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          builder: (context, value, child) {
            return FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: value,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: _gradientFor(value)),
              ),
            );
          },
        ),
      ),
    );
  }

  LinearGradient _gradientFor(double ratio) {
    if (ratio > 0.5) {
      return const LinearGradient(
        colors: [AppColors.hpHealthyStart, AppColors.hpHealthyEnd],
      );
    }
    if (ratio >= 0.25) {
      return const LinearGradient(
        colors: [AppColors.hpCautionStart, AppColors.hpCautionEnd],
      );
    }
    return const LinearGradient(
      colors: [AppColors.hpCriticalStart, AppColors.hpCriticalEnd],
    );
  }
}

/// Ligne 3 "CA {valeur}" (+ suffixe signé du bonus manuel si actif) — voir
/// `GroupMember.armorClass`/`armorClassBonus`. Jamais affichée pour le MJ
/// volontaire ni pour la carte orpheline, voir `_MemberCard._buildCard`
/// (seul appelant).
class _ArmorClassLine extends StatelessWidget {
  const _ArmorClassLine({
    required this.armorClass,
    required this.armorClassBonus,
  });

  final int armorClass;
  final int armorClassBonus;

  @override
  Widget build(BuildContext context) {
    if (armorClassBonus == 0) {
      return Text(
        'CA $armorClass',
        style: AppTypography.body(fontSize: 13, color: AppColors.textSecondary),
      );
    }

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'CA $armorClass ',
            style: AppTypography.body(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          TextSpan(
            text: SignedModifierFormatter.format(armorClassBonus),
            style: AppTypography.body(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.accentTeal,
            ),
          ),
        ],
      ),
    );
  }
}

class _TemporaryHpChip extends StatelessWidget {
  const _TemporaryHpChip({required this.amount});

  final int amount;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.parchmentCardAlt,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: AppColors.accentTeal, width: 1),
      ),
      child: Text(
        '+$amount PV temp.',
        style: AppTypography.body(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.accentTeal,
        ),
      ),
    );
  }
}

/// Texte explicatif en pied de liste (recettage direction-artistique du
/// 13/09) — rappelle explicitement ce que la RLS de groupe autorise déjà à
/// lire côté serveur (voir la doc de classe de `GroupRepository`), pour que
/// le joueur n'en déduise pas à tort que le reste de la fiche d'un
/// coéquipier est visible ici.
class _PrivacyExplanation extends StatelessWidget {
  const _PrivacyExplanation();

  @override
  Widget build(BuildContext context) {
    return Text(
      'Touche un membre pour voir sa fiche complète, en lecture seule. '
      'Personne ne peut modifier le personnage d\u2019un autre.',
      textAlign: TextAlign.center,
      style: AppTypography.body(fontSize: 12, color: AppColors.textMuted),
    );
  }
}

/// Lien "Quitter le groupe" — voir la documentation de
/// [GroupMembersTabBody.onLeaveGroup]. Calque `_ClaimCurrencyLink`
/// (`group_treasure_tab_body.dart`) pour le gabarit "lien texte" (zone de tap
/// 44px min-height, icône + libellé `body` 700/13), en `AppColors.accentBrick`
/// plutôt que `textSecondary` : seul lien de cet onglet à déclencher une
/// action de départ du groupe (même famille de couleur que le bouton
/// destructif de la boîte de confirmation qui suit ce tap — voir
/// `_GroupScreenState._confirmLeaveGroup`).
class _LeaveGroupLink extends StatelessWidget {
  const _LeaveGroupLink({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: _LeaveGroupLinkLabel(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LeaveGroupLinkLabel extends StatelessWidget {
  const _LeaveGroupLinkLabel();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.logout, size: 14, color: AppColors.accentBrick),
        const SizedBox(width: 4),
        // `Flexible` (D232) : sans lui, le lien débordait de 104 px à ×3,0
        // sur 320 dp.
        Flexible(
          child: Text(
            'Quitter le groupe',
            // Sur deux lignes à ×3,0 : centrées comme le lien.
            textAlign: TextAlign.center,
            style: AppTypography.body(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.accentBrick,
            ),
          ),
        ),
      ],
    );
  }
}
