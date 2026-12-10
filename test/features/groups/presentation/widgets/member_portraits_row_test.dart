// Tests de `MemberPortraitsRow` — rangée de portraits des membres d'un
// groupe affichée sur `_GroupRow` (`group_list_screen.dart`), ticket
// Project #7 "Liste de groupe : portraits des membres au lieu des pastilles
// de couleur, MJ exclu". Remplace l'ancien `MemberColorChipsRow` (puces de
// couleur purement décoratives) — voir la doc de classe du widget pour le
// rationale complet.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/widgets/dashed_border_painter.dart';
import 'package:personnages/core/widgets/portrait_frame.dart';
import 'package:personnages/features/groups/domain/group_member_preview.dart';
import 'package:personnages/features/groups/presentation/widgets/member_portraits_row.dart';

Future<void> _pump(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
}

GroupMemberPreview _player({String? membershipId, String? portraitUrl}) =>
    GroupMemberPreview(
      membershipId: membershipId ?? 'm-${UniqueKey()}',
      portraitUrl: portraitUrl,
    );

void main() {
  testWidgets('le MJ est filtré avant tout calcul de troncature, jamais '
      'affiché ni compté dans le dépassement', (tester) async {
    final members = [
      const GroupMemberPreview(membershipId: 'mj', isGameMaster: true),
      _player(membershipId: 'p1'),
      _player(membershipId: 'p2'),
    ];

    await _pump(tester, MemberPortraitsRow(members: members));

    expect(find.byType(PortraitFrame), findsNWidgets(2));
    expect(find.text('+1'), findsNothing);
  });

  testWidgets('un portrait par joueur restant, en PortraitFrame de taille 32, '
      'séparés horizontalement', (tester) async {
    final members = [_player(membershipId: 'p1'), _player(membershipId: 'p2')];

    await _pump(tester, MemberPortraitsRow(members: members));

    final frames = tester.widgetList<PortraitFrame>(find.byType(PortraitFrame));
    expect(frames, hasLength(2));
    for (final frame in frames) {
      expect(frame.size, 32);
    }
  });

  testWidgets(
    'un joueur sans portrait replie sur le motif pointillé neutre (icône '
    'person_outline), même traitement que `group_members_tab_body.dart`',
    (tester) async {
      await _pump(
        tester,
        MemberPortraitsRow(members: [_player(membershipId: 'p1')]),
      );

      final frame = tester.widget<PortraitFrame>(find.byType(PortraitFrame));
      expect(frame.portraitUrl, isNull);
      expect(frame.fallbackIcon, Icons.person_outline);
    },
  );

  testWidgets(
    'au-delà de 6 joueurs : 6 portraits visibles puis un badge pointillé '
    '"+N"',
    (tester) async {
      final members = [
        for (var i = 0; i < 8; i++) _player(membershipId: 'p$i'),
      ];

      await _pump(tester, MemberPortraitsRow(members: members));

      expect(find.byType(PortraitFrame), findsNWidgets(6));
      expect(find.text('+2'), findsOneWidget);
    },
  );

  testWidgets(
    'le badge de dépassement est en pointillé, textMuted, 11px, w700 — pas '
    '9px comme l\'ancien badge (sous le plancher d\'accessibilité)',
    (tester) async {
      final members = [
        for (var i = 0; i < 7; i++) _player(membershipId: 'p$i'),
      ];

      await _pump(tester, MemberPortraitsRow(members: members));

      // Les placeholders "sans portrait" (`PortraitFrame`) dessinent eux
      // aussi un motif pointillé `textMuted` : on cible donc spécifiquement
      // le `CustomPaint` ancêtre du badge "+N" dont le `painter` est bien
      // un `DashedBorderPainter`, pas n'importe quel ancêtre `CustomPaint`.
      final badgeAncestors = tester.widgetList<CustomPaint>(
        find.ancestor(of: find.text('+1'), matching: find.byType(CustomPaint)),
      );
      final badgePainter = badgeAncestors
          .map((widget) => widget.painter)
          .whereType<DashedBorderPainter>()
          .single;
      expect(badgePainter.color, AppColors.textMuted);
      final badgeText = tester.widget<Text>(find.text('+1'));
      expect(badgeText.style?.fontSize, 11);
      expect(badgeText.style?.fontWeight, FontWeight.w700);
      expect(badgeText.style?.color, AppColors.textMuted);
    },
  );

  testWidgets('exactement 6 joueurs : aucun badge de dépassement affiché', (
    tester,
  ) async {
    final members = [for (var i = 0; i < 6; i++) _player(membershipId: 'p$i')];

    await _pump(tester, MemberPortraitsRow(members: members));

    expect(find.byType(PortraitFrame), findsNWidgets(6));
    expect(find.textContaining('+'), findsNothing);
  });

  testWidgets('liste vide (ou uniquement un MJ) : aucun portrait ni badge', (
    tester,
  ) async {
    await _pump(
      tester,
      const MemberPortraitsRow(
        members: [GroupMemberPreview(membershipId: 'mj', isGameMaster: true)],
      ),
    );

    expect(find.byType(PortraitFrame), findsNothing);
    expect(find.textContaining('+'), findsNothing);
  });

  testWidgets('toute la rangée est exclue de la sémantique (répète le texte "X '
      'joueurs" déjà annoncé au-dessus)', (tester) async {
    await _pump(
      tester,
      MemberPortraitsRow(
        members: [
          _player(membershipId: 'p1'),
          _player(membershipId: 'p2'),
        ],
      ),
    );

    expect(
      find.ancestor(
        of: find.byType(PortraitFrame).first,
        matching: find.byType(ExcludeSemantics),
      ),
      findsOneWidget,
    );
  });
}
