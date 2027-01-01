// Tests de `SheetCard` et de son en-tête (T2 de
// `docs/audit-maquettes-fiche-v3.md`, ticket Project #7 #416) :
// `V3Perso.dc.html:126-130, :158-162`, `V3Sac.dc.html:43, :55-59`.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/sheet_card.dart';

import 'display_scale_helpers.dart';

BoxDecoration _cardDecoration(WidgetTester tester) {
  final container = tester.widget<Container>(
    find
        .descendant(
          of: find.byType(SheetCard),
          matching: find.byType(Container),
        )
        .first,
  );
  return container.decoration! as BoxDecoration;
}

EdgeInsets _cardPadding(WidgetTester tester) {
  final container = tester.widget<Container>(
    find
        .descendant(
          of: find.byType(SheetCard),
          matching: find.byType(Container),
        )
        .first,
  );
  return container.padding! as EdgeInsets;
}

Future<void> _pump(WidgetTester tester, Widget child) {
  return tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Padding(padding: const EdgeInsets.all(16), child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('fond, bordure 2 woodLight, rayon 8, sans ombre', (tester) async {
    await _pump(tester, const SheetCard(title: 'Titre', child: Text('corps')));

    final decoration = _cardDecoration(tester);
    expect(decoration.color, AppColors.parchmentCard);
    expect(decoration.borderRadius, BorderRadius.circular(8));
    expect(AppRadius.card, 8);
    final border = decoration.border! as Border;
    expect(border.top.color, AppColors.woodLight);
    expect(border.top.width, 2);
    expect(decoration.boxShadow, isNull);
  });

  testWidgets('padding par variante (gauche/droite 12)', (tester) async {
    const expected = {
      SheetCardPadding.list: EdgeInsets.fromLTRB(12, 9, 12, 4),
      SheetCardPadding.tight: EdgeInsets.fromLTRB(12, 9, 12, 3),
      SheetCardPadding.grid: EdgeInsets.fromLTRB(12, 9, 12, 9),
      SheetCardPadding.loose: EdgeInsets.fromLTRB(12, 9, 12, 10),
      SheetCardPadding.inline: EdgeInsets.fromLTRB(12, 8, 12, 8),
    };
    for (final entry in expected.entries) {
      await _pump(
        tester,
        SheetCard(padding: entry.key, child: const Text('x')),
      );
      expect(_cardPadding(tester), entry.value, reason: '${entry.key}');
    }
    // Défaut : liste.
    await _pump(tester, const SheetCard(child: Text('x')));
    expect(_cardPadding(tester), expected[SheetCardPadding.list]);
  });

  testWidgets('titre en majuscules, Work Sans 10/800, marge basse 6', (
    tester,
  ) async {
    await _pump(
      tester,
      const SheetCard(
        title: 'Jets de sauvegarde',
        child: SizedBox(key: ValueKey('body'), height: 10),
      ),
    );

    expect(find.text('Jets de sauvegarde'), findsNothing);
    final title = tester.widget<Text>(find.text('JETS DE SAUVEGARDE'));
    expect(title.style, AppTypography.cardTitle);
    expect(title.style!.fontFamily, 'WorkSans');
    expect(title.style!.fontSize, 10);
    expect(title.style!.fontWeight, FontWeight.w800);
    expect(title.style!.letterSpacing, 0.3);

    final header = tester.getRect(find.byType(SheetCardHeader));
    final body = tester.getRect(find.byKey(const ValueKey('body')));
    final titleRect = tester.getRect(find.text('JETS DE SAUVEGARDE'));
    expect(body.top - titleRect.bottom, 6);
    expect(header.bottom, body.top);
  });

  test('leading ou trailing sans titre : refusé (il ne s’afficherait pas)', () {
    const child = SizedBox();
    expect(
      () => SheetCard(trailing: const SheetCardMeta('4'), child: child),
      throwsAssertionError,
    );
    expect(
      () => SheetCard(leading: const Icon(Icons.bookmark), child: child),
      throwsAssertionError,
    );
  });

  testWidgets('sans titre : pas d’en-tête', (tester) async {
    await _pump(tester, const SheetCard(child: Text('corps')));
    expect(find.byType(SheetCardHeader), findsNothing);
  });

  testWidgets('méta à droite en cardMeta', (tester) async {
    await _pump(
      tester,
      const SheetCard(
        title: 'Équipé',
        trailing: SheetCardMeta('6 objets'),
        child: SizedBox(height: 10),
      ),
    );

    final meta = tester.widget<Text>(find.text('6 objets'));
    expect(meta.style, AppTypography.cardMeta);
    final card = tester.getRect(find.byType(SheetCard));
    final metaRect = tester.getRect(find.text('6 objets'));
    // Calé à droite, contre le padding de 12 (+ bordure 2).
    expect(card.right - metaRect.right, 14);
  });

  testWidgets('lien : sans padding visible, zone de tap au-delà de son dessin, '
      'dans la carte', (tester) async {
    var taps = 0;
    await _pump(
      tester,
      SheetCard(
        title: 'Sorts prêts',
        trailing: SheetCardLink(label: 'Gérer ›', onTap: () => taps++),
        child: const SizedBox(height: 40),
      ),
    );

    expect(
      tester.widget<Text>(find.text('Gérer ›')).style,
      AppTypography.cardMeta,
    );
    final link = tester.getRect(find.text('Gérer ›'));
    expect(link.height, lessThan(44));
    await tester.tap(find.text('Gérer ›'));
    expect(taps, 1);
    // 10 dp au-dessus et au-dessous du lien : hors de son dessin, dans la
    // carte. L’extérieur de la carte n’est pas garanti (dette D406).
    final card = tester.getRect(find.byType(SheetCard));
    for (final point in [
      link.topCenter - const Offset(0, 10),
      link.bottomCenter + const Offset(0, 10),
    ]) {
      expect(link.contains(point), isFalse);
      expect(card.contains(point), isTrue);
      await tester.tapAt(point);
    }
    expect(taps, 3);
  });

  group('répartition de l’en-tête', () {
    setUpAll(loadAppFonts);

    /// Carte de 320 dp de large moins les marges de page (16 de chaque côté).
    Future<void> pumpHeader(
      WidgetTester tester, {
      required String title,
      Widget? leading,
      Widget? trailing,
      double scale = 1,
    }) => pumpScaled(
      tester,
      SizedBox(
        width: 320 - 32,
        child: SheetCard(
          title: title,
          leading: leading,
          trailing: trailing,
          child: const SizedBox(height: 40),
        ),
      ),
      scale: scale,
      surface: const Size(320, 800),
    );

    RenderParagraph paragraph(WidgetTester tester, String text) =>
        tester.renderObject<RenderParagraph>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        );

    testWidgets('titre court, longue méta : la méta est entière '
        '(V3AptAptitudes.dc.html:36-38)', (tester) async {
      const meta = 'Artificier · Forgeron de guerre';
      await pumpHeader(
        tester,
        title: 'Classe',
        trailing: const SheetCardMeta(meta),
      );

      expect(paragraph(tester, meta).didExceedMaxLines, isFalse);
      final card = tester.getRect(find.byType(SheetCard));
      final rect = tester.getRect(find.text(meta));
      expect(card.right - rect.right, 14);
      // Plus de 2/5 de la largeur utile : l’ancien partage la coupait.
      expect(rect.width, greaterThan((288 - 28) * 2 / 5));
      final title = tester.getRect(find.text('CLASSE'));
      expect(title.left - card.left, 14);
    });

    testWidgets('méta trop longue : ellipse, titre entier sur une ligne', (
      tester,
    ) async {
      const meta = 'Artificier · Forgeron de guerre · Magicien · Évocation';
      await pumpHeader(
        tester,
        title: 'Classe',
        trailing: const SheetCardMeta(meta),
      );

      expect(tester.takeException(), isNull);
      expect(paragraph(tester, meta).didExceedMaxLines, isTrue);
      final title = tester.getRect(find.text('CLASSE'));
      expect(title.height, lessThan(16));
      // La méta prend tout le reste, à 8 du titre.
      expect(tester.getRect(find.text(meta)).left - title.right, closeTo(8, 1));
    });

    testWidgets('wraps : méta trop longue en entier, sur plusieurs lignes', (
      tester,
    ) async {
      const meta = 'Artificier · Forgeron de guerre · Magicien · Évocation';
      await pumpHeader(
        tester,
        title: 'Classe',
        trailing: const SheetCardMeta(meta, wraps: true),
      );

      expect(tester.takeException(), isNull);
      expect(paragraph(tester, meta).didExceedMaxLines, isFalse);
      expect(tester.getSize(find.text(meta)).height, greaterThan(20));
    });

    testWidgets('titre sur plusieurs lignes : la méta reste centrée en hauteur '
        'sur le titre', (tester) async {
      const title = 'Invocations & aptitudes à usage limité par repos long';
      await pumpHeader(
        tester,
        title: title,
        trailing: const SheetCardMeta('4 / 6'),
      );
      final titleRect = tester.getRect(find.text(title.toUpperCase()));
      expect(titleRect.height, greaterThan(20));
      expect(
        tester.getRect(find.text('4 / 6')).center.dy,
        closeTo(titleRect.center.dy, 0.01),
      );
    });

    for (final trailing in [null, const SheetCardMeta('4 / 6')]) {
      testWidgets('icône collée au titre (écart 6), '
          '${trailing == null ? 'sans' : 'avec'} bloc à droite', (
        tester,
      ) async {
        await pumpHeader(
          tester,
          title: 'Sorts préparés',
          leading: const Icon(Icons.bookmark),
          trailing: trailing,
        );

        final icon = tester.getRect(find.byIcon(Icons.bookmark));
        final title = tester.getRect(find.text('SORTS PRÉPARÉS'));
        final card = tester.getRect(find.byType(SheetCard));
        expect(icon.size, const Size(12, 12));
        expect(icon.left - card.left, 14);
        expect(title.left - icon.right, 6);
        expect(
          IconTheme.of(tester.element(find.byIcon(Icons.bookmark))).color,
          AppColors.textSecondary,
        );
        if (trailing != null) {
          expect(card.right - tester.getRect(find.text('4 / 6')).right, 14);
        }
      });
    }

    // Largeur d'une carte de la fiche sur un écran de 360 dp (marges de 22).
    for (final title in ['Armes équipées', 'Équipement porté']) {
      testWidgets('x2.0 sur 360 dp, « $title » : le titre passe à la ligne '
          'entre deux mots et le lien reste entier', (tester) async {
        const link = 'Voir le sac ›';
        await pumpScaled(
          tester,
          SizedBox(
            width: 360 - 44,
            child: SheetCard(
              title: title,
              trailing: SheetCardLink(label: link, onTap: () {}),
              child: const SizedBox(height: 40),
            ),
          ),
          scale: 2,
          surface: const Size(360, 800),
        );

        expect(tester.takeException(), isNull);
        final linkText = paragraph(tester, link);
        expect(linkText.didExceedMaxLines, isFalse);
        expect(
          linkText.size.width,
          closeTo(linkText.getMaxIntrinsicWidth(double.infinity), 0.01),
        );
        final titleText = paragraph(tester, title.toUpperCase());
        expect(
          titleText.size.width,
          greaterThanOrEqualTo(titleText.getMinIntrinsicWidth(double.infinity)),
        );
        expect(
          tester.getRect(find.text(link)).left -
              tester.getRect(find.text(title.toUpperCase())).right,
          greaterThanOrEqualTo(8 - 0.01),
        );
      });
    }

    for (final scale in [2.0, 3.0]) {
      for (final title in [
        'Classe',
        'Armes équipées',
        'Équipement porté',
        'Invocations & aptitudes à usage limité',
      ]) {
        testWidgets('x$scale sur 320 dp, « $title » : sans débordement, titre '
            'et lien entiers, lien cliquable (D414)', (tester) async {
          var taps = 0;
          await pumpHeader(
            tester,
            title: title,
            trailing: SheetCardLink(
              label: 'Voir le sac ›',
              onTap: () => taps++,
            ),
            scale: scale,
          );

          expect(tester.takeException(), isNull);
          final card = tester.getRect(find.byType(SheetCard));
          final link = tester.getRect(find.byType(SheetCardLink));
          expect(link.width, greaterThanOrEqualTo(44));
          expect(link.right, closeTo(card.right - 14, 0.01));
          expect(
            tester.getRect(find.text(title.toUpperCase())).overlaps(link),
            isFalse,
          );
          expect(paragraph(tester, 'Voir le sac ›').didExceedMaxLines, isFalse);
          expectNoSplitWord(paragraph(tester, title.toUpperCase()));
          await tester.tapAt(link.center);
          expect(taps, 1);
        });
      }
    }

    testWidgets(
      'x3.0 : le lien qui ne tient plus à côté passe sous le titre, à '
      '4, calé à droite',
      (tester) async {
        await pumpHeader(
          tester,
          title: 'Équipement porté',
          trailing: SheetCardLink(label: 'Voir le sac ›', onTap: () {}),
          scale: 3,
        );
        expect(
          tester.getRect(find.byType(SheetCardLink)).top -
              tester.getRect(find.text('ÉQUIPEMENT PORTÉ')).bottom,
          closeTo(4, 0.01),
        );
      },
    );
  });

  testWidgets('libellé de groupe : groupLabel en majuscules, marges 3 et 1, '
      'pastille calée à droite (V3Perso.dc.html:163)', (tester) async {
    await _pump(
      tester,
      const Column(
        children: [
          SheetCardGroupLabel(
            'Set principal',
            trailing: SizedBox(key: ValueKey('badge'), width: 40, height: 4),
          ),
        ],
      ),
    );
    final label = tester.widget<Text>(find.text('SET PRINCIPAL'));
    expect(label.style, AppTypography.groupLabel);
    final box = tester.getRect(find.byType(SheetCardGroupLabel));
    final text = tester.getRect(find.text('SET PRINCIPAL'));
    expect(text.top - box.top, 3);
    expect(box.bottom - text.bottom, 1);
    expect(
      tester.getRect(find.byKey(const ValueKey('badge'))).right,
      box.right,
    );
  });

  testWidgets(
    'SheetCardGroupLabel(semanticsLabel:) : lu à la place du libellé, '
    'en en-tête, séparé de l’élément de droite',
    (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        const Column(
          children: [
            SheetCardGroupLabel(
              'Legs fiélon · Charisme',
              semanticsLabel: 'Legs fiélon, Charisme',
              trailing: Text('DD 13'),
            ),
          ],
        ),
      );
      expect(find.text('LEGS FIÉLON · CHARISME'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Legs fiélon, Charisme')),
        isSemantics(label: 'Legs fiélon, Charisme', isHeader: true),
      );
      expect(
        tester.getSemantics(find.text('DD 13')),
        isSemantics(label: 'DD 13', isHeader: false),
      );
      handle.dispose();
    },
  );

  for (final scale in [1.5, 3.0]) {
    testWidgets('SheetCardGroupLabel x$scale à 260 dp : élément de droite sous '
        'le libellé, calé à gauche, à 4', (tester) async {
      await pumpScaled(
        tester,
        const SizedBox(
          width: 260,
          child: Column(
            children: [
              SheetCardGroupLabel(
                'Set secondaire',
                trailing: Text('Prendre en main'),
              ),
            ],
          ),
        ),
        scale: scale,
      );
      expect(tester.takeException(), isNull);
      final label = tester.getRect(find.text('SET SECONDAIRE'));
      final trailing = tester.getRect(find.text('Prendre en main'));
      expect(trailing.top - label.bottom, 4);
      expect(trailing.left, label.left);
    });
  }

  // Dans un `ListView`, comme les onglets de la fiche, et avec un contenu en
  // simple texte (sorts prêts, états vides) : sans nœud propre, titre, lien et
  // contenu se fondent en un seul élément cliquable annoncé comme titre.
  group('lecteur d’écran', () {
    Future<void> pumpCard(WidgetTester tester) => _pump(
      tester,
      ListView(
        children: [
          SheetCard(
            title: 'Sorts prêts',
            trailing: SheetCardLink(label: 'Gérer ›', onTap: () {}),
            child: const Text('Aucun sort prêt'),
          ),
        ],
      ),
    );

    testWidgets('le lien est un bouton à part', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCard(tester);
      expect(
        tester.getSemantics(find.text('Gérer ›')),
        isSemantics(label: 'Gérer ›', isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });

    testWidgets('le titre est un en-tête à part, sans action', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCard(tester);
      expect(
        tester.getSemantics(find.text('SORTS PRÊTS')),
        isSemantics(label: 'SORTS PRÊTS', isHeader: true, hasTapAction: false),
      );
      handle.dispose();
    });
  });

  for (final scale in [2.0, 3.0]) {
    testWidgets('grande police x$scale à 320 dp : aucun débordement', (
      tester,
    ) async {
      await pumpScaled(
        tester,
        SizedBox(
          width: 320 - 32,
          child: SheetCard(
            title: 'Invocations & aptitudes à usage limité',
            trailing: SheetCardLink(label: 'Voir le sac ›', onTap: () {}),
            child: const Text('Contenu de la carte'),
          ),
        ),
        scale: scale,
        surface: const Size(320, 800),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
