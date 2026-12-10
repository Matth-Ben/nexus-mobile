import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/dashed_border_painter.dart';
import '../../../../core/widgets/portrait_frame.dart';
import '../../domain/group_member_preview.dart';

/// Rangée des portraits des membres d'un groupe — recettage direction-
/// artistique du ticket Project #7 "Liste de groupe : portraits des membres
/// au lieu des pastilles de couleur, MJ exclu", écran "Groupes — Liste"
/// (`group_list_screen.dart::_GroupRow`). Remplace [MemberColorChipsRow]
/// (puces de couleur purement décoratives, sans lien avec les vrais
/// membres) : [members] vient désormais réellement de la RPC
/// `api_v1.my_groups_overview` (`GroupSummary.members`), déjà minimisée
/// côté serveur (jamais de nom/identifiant de compte/rôle/classe).
///
/// Le MJ ([GroupMemberPreview.isGameMaster]) est filtré avant tout calcul de
/// troncature — décision DA actée, aucun indice visuel de remplacement pour
/// lui. Au-delà de [maxVisible] joueurs restants, un badge pointillé "+N"
/// remplace le reste de la rangée plutôt que de l'allonger indéfiniment.
///
/// Toute la rangée est enveloppée dans [ExcludeSemantics] : les portraits
/// répètent une information déjà annoncée par le texte "X joueurs" affiché
/// au-dessus (voir `_GroupRow`) — sans cette exclusion, N nœuds "image" sans
/// libellé pollueraient le lecteur d'écran.
class MemberPortraitsRow extends StatelessWidget {
  const MemberPortraitsRow({
    required this.members,
    this.maxVisible = 6,
    super.key,
  });

  final List<GroupMemberPreview> members;

  /// Au-delà de ce nombre de joueurs (hors MJ), un badge pointillé "+N"
  /// remplace le reste des portraits — même borne que l'ancien
  /// `MemberColorChipsRow`.
  final int maxVisible;

  @override
  Widget build(BuildContext context) {
    final players = members.where((member) => !member.isGameMaster).toList();
    final visible = players.take(maxVisible).toList();
    final overflow = players.length - visible.length;

    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final member in visible) ...[
            PortraitFrame(
              portraitUrl: member.portraitUrl,
              size: 32,
              fallbackIcon: Icons.person_outline,
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
          if (overflow > 0) _PortraitOverflowBadge(count: overflow),
        ],
      ),
    );
  }
}

/// Badge pointillé "+N" — joueurs au-delà de [MemberPortraitsRow.maxVisible].
class _PortraitOverflowBadge extends StatelessWidget {
  const _PortraitOverflowBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: const DashedBorderPainter(color: AppColors.textMuted),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.md),
          color: Colors.transparent,
        ),
        alignment: Alignment.center,
        child: Text(
          '+$count',
          style: AppTypography.body(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textMuted,
          ),
        ),
      ),
    );
  }
}
