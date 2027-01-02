// Bloc central des onglets « Perso » et « Équip. » (`V3Perso.dc.html:51-116`,
// tickets Project #7 #340, #348, #350, #352, #354 et #420) : portrait, anneau de
// PV, médaillon de niveau, pastille de PV et six cercles.
//
// La fiche entière est couverte par `character_detail_screen_test.dart`, les
// cercles d'« Équip. » par `character_equipment_radial_hub_test.dart`.

import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_shadows.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/ability_glyph.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';
import 'package:personnages/core/widgets/zero_hp_indicator.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/presentation/widgets/character_radial_vitals_hub.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';
import '../../../../support/sheet_glyph_finders.dart';
import '../../../../support/tap_zone.dart';

const _baseDetail = CharacterDetail(
  id: '1',
  name: 'Halltesse',
  classes: [
    CharacterDetailClassRow(
      classId: 1,
      hitDie: 8,
      className: 'Magicienne',
      level: 5,
      isPrimary: true,
      savingThrowProficiencies: ['int', 'wis'],
    ),
  ],
  currentHp: 24,
  maxHp: 30,
  temporaryHp: 0,
  abilityScores: {
    'str': 8,
    'dex': 14,
    'con': 12,
    'int': 18,
    'wis': 13,
    'cha': 10,
  },
);

CharacterDetailClassRow _mage(int level) => CharacterDetailClassRow(
  classId: 1,
  hitDie: 8,
  className: 'Magicienne',
  level: level,
  isPrimary: true,
  savingThrowProficiencies: const ['int', 'wis'],
);

const _abilities = ['FOR', 'DEX', 'CON', 'INT', 'SAG', 'CHA'];

final _hub = find.byType(CharacterRadialVitalsHub);
final _portrait = find.byKey(const Key('characterPortraitTap'));
final _bubble = find.byKey(const Key('characterLevelBubble'));
final _bubbleTap = find.byKey(const Key('characterLevelBubbleTapTarget'));
final _hpPill = find.byKey(const Key('characterHpPill'));
final _modifierPill = find.byKey(const Key('characterAbilityModifierPill'));

/// Cible de toucher de la pastille de PV.
final _hpTap = find.ancestor(
  of: _hpPill,
  matching: find.byType(TapTargetExtender),
);

Finder _circle(String ability) =>
    find.ancestor(of: find.text(ability), matching: find.byType(InkWell)).first;

Finder _modifierPillAt(int index) => _modifierPill.at(index);

BoxDecoration _decoration(WidgetTester tester, Finder box) =>
    tester.widget<Container>(box).decoration! as BoxDecoration;

/// Bloc à sa place dans une page de [width] : 16 de marge de chaque côté, 10
/// avant et après.
Future<void> _pump(
  WidgetTester tester, {
  CharacterDetail detail = _baseDetail,
  VoidCallback? onTapPortrait,
  VoidCallback? onTapAdjustHp,
  VoidCallback? onTapClasses,
  bool hpActionsDisabled = false,
  double width = 390,
  double scale = 1,
}) async {
  await useScaledView(tester, scale: scale, width: width);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: const Locale('fr'),
      home: Scaffold(
        body: ListView(
          children: [
            TapTargetHost(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: CharacterRadialVitalsHub(
                  detail: detail,
                  onTapPortrait: onTapPortrait ?? () {},
                  onTapAdjustHp: onTapAdjustHp ?? () {},
                  onTapClasses: onTapClasses ?? () {},
                  hpActionsDisabled: hpActionsDisabled,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void _expectInside(Rect inner, Rect outer, {String? reason}) {
  expect(inner.left, greaterThanOrEqualTo(outer.left - 0.01), reason: reason);
  expect(inner.top, greaterThanOrEqualTo(outer.top - 0.01), reason: reason);
  expect(inner.right, lessThanOrEqualTo(outer.right + 0.01), reason: reason);
  expect(inner.bottom, lessThanOrEqualTo(outer.bottom + 0.01), reason: reason);
}

/// Les quatre coins de [inner] sont dans le disque inscrit dans [circle].
void _expectInDisc(Rect inner, Rect circle, {String? reason}) {
  for (final corner in [
    inner.topLeft,
    inner.topRight,
    inner.bottomLeft,
    inner.bottomRight,
  ]) {
    expect(
      (corner - circle.center).distance,
      lessThanOrEqualTo(circle.width / 2),
      reason: reason,
    );
  }
}

/// Aucun des six cercles ni de leurs pastilles ne touche [rect].
void _expectClearOfCircles(WidgetTester tester, Rect rect) {
  for (final (index, ability) in _abilities.indexed) {
    final circle = tester.getRect(_circle(ability));
    final nearest = Offset(
      circle.center.dx.clamp(rect.left, rect.right),
      circle.center.dy.clamp(rect.top, rect.bottom),
    );
    expect(
      (nearest - circle.center).distance,
      greaterThan(circle.width / 2),
      reason: ability,
    );
    expect(
      tester.getRect(_modifierPillAt(index)).overlaps(rect),
      isFalse,
      reason: 'modificateur de $ability',
    );
  }
}

void main() {
  setUpAll(loadAppFonts);

  group('contenu et gestes', () {
    testWidgets('PV, niveau et six caractéristiques, sans PV temporaires ni '
        'état à 0 PV', (tester) async {
      await _pump(tester);

      expect(find.text('24 / 30 PV'), findsOneWidget);
      expect(find.text('NIV.'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      for (final ability in _abilities) {
        expect(find.text(ability), findsOneWidget);
      }
      // INT 18 : +4. FOR 8 : −1.
      expect(find.text('18'), findsOneWidget);
      expect(find.text('+4'), findsOneWidget);
      expect(find.text('8'), findsOneWidget);
      expect(find.text('−1'), findsOneWidget);
      expect(find.byType(ZeroHpIndicator), findsNothing);
      expect(find.textContaining('PV temp.'), findsNothing);
    });

    testWidgets('un cercle ouvre le lancer de dé de sa caractéristique', (
      tester,
    ) async {
      await _pump(tester);

      await tester.tap(find.text('INT'));
      await tester.pumpAndSettle();

      expect(find.text('INTELLIGENCE'), findsOneWidget);
      expect(find.textContaining('+4 ='), findsOneWidget);
    });

    for (final width in [390.0, 320.0]) {
      testWidgets('à ${width.toInt()}, toute la pastille de modificateur ouvre '
          'le jet de son cercle, une seule fois', (tester) async {
        for (final (index, title) in [
          'FORCE',
          'DEXTÉRITÉ',
          'CONSTITUTION',
          'INTELLIGENCE',
          'SAGESSE',
          'CHARISME',
        ].indexed) {
          for (final part in ['haut', 'milieu', 'bas']) {
            await _pump(tester, width: width);
            final pill = tester.getRect(_modifierPillAt(index));
            await tester.tapAt(switch (part) {
              'haut' => pill.topCenter + const Offset(0, 1),
              'milieu' => pill.center,
              // Sous le cercle.
              _ => pill.bottomCenter - const Offset(0, 1),
            });
            await tester.pumpAndSettle();
            expect(find.text(title), findsOneWidget, reason: '$title, $part');
            await tester.pumpWidget(const SizedBox());
          }
        }
      });
    }

    testWidgets('lecteur d’écran : un seul bouton par caractéristique, le '
        'modificateur est lu sans en être un', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester);
      for (final (index, ability) in _abilities.indexed) {
        expect(
          find.semantics.byPredicate(
            (node) =>
                node.label.startsWith(ability) &&
                node.getSemanticsData().hasAction(SemanticsAction.tap),
          ),
          findsOne,
          reason: ability,
        );
        final pill = tester.getSemantics(
          find.descendant(
            of: _modifierPillAt(index),
            matching: find.byType(Text),
          ),
        );
        expect(pill.label, isNotEmpty, reason: ability);
        expect(
          pill.getSemanticsData().hasAction(SemanticsAction.tap),
          isFalse,
          reason: ability,
        );
      }
      semantics.dispose();
    });

    testWidgets('pastille de PV, médaillon et portrait appellent leur action', (
      tester,
    ) async {
      final taps = <String>[];
      await _pump(
        tester,
        onTapAdjustHp: () => taps.add('pv'),
        onTapClasses: () => taps.add('classes'),
        onTapPortrait: () => taps.add('portrait'),
      );

      await tester.tap(_hpPill);
      await tester.tap(_bubbleTap);
      await tester.tap(_portrait);

      expect(taps, ['pv', 'classes', 'portrait']);
    });

    testWidgets('hpActionsDisabled : pastille inerte, même dessin', (
      tester,
    ) async {
      var taps = 0;
      await _pump(tester, onTapAdjustHp: () => taps++);
      final enabled = tester.getRect(_hpPill);

      await _pump(tester, onTapAdjustHp: () => taps++, hpActionsDisabled: true);
      await tester.tap(_hpPill);

      expect(taps, 0);
      expect(tester.getRect(_hpPill), enabled);
    });
  });

  group('cotes de la planche à 390', () {
    testWidgets('bloc de 246 de haut, centré dans la page', (tester) async {
      await _pump(tester);

      final hub = tester.getRect(_hub);
      expect(hub.height, 246);
      final portrait = tester.getRect(_portrait);
      expect(portrait.size, const Size(154, 154));
      expect(portrait.center.dx, closeTo(195, 0.01));
      expect(portrait.center.dy - hub.top, closeTo(120, 0.01));
    });

    testWidgets('six cercles de 66 autour de l\'anneau', (tester) async {
      await _pump(tester);

      final center = tester.getRect(_portrait).center;
      for (final (ability, offset) in [
        ('FOR', const Offset(-112.5, -81.7)),
        ('DEX', const Offset(-139, 0)),
        ('CON', const Offset(-112.5, 81.7)),
        ('INT', const Offset(112.5, -81.7)),
        ('SAG', const Offset(139, 0)),
        ('CHA', const Offset(112.5, 81.7)),
      ]) {
        final circle = tester.getRect(_circle(ability));
        expect(circle.size, const Size(66, 66), reason: ability);
        expect(
          (circle.center - center - offset).distance,
          lessThan(0.01),
          reason: ability,
        );
      }
    });

    testWidgets('médaillon de 44 à 4 du haut, pastille de PV de 28 à 200', (
      tester,
    ) async {
      await _pump(tester);

      final hub = tester.getRect(_hub);
      final bubble = tester.getRect(_bubble);
      expect(bubble.size, const Size(44, 44));
      expect(bubble.top - hub.top, closeTo(4, 0.01));
      expect(bubble.center.dx, closeTo(195, 0.01));

      final pill = tester.getRect(_hpPill);
      expect(pill.top - hub.top, closeTo(200, 0.01));
      expect(pill.height, 28);
      expect(pill.center.dx, closeTo(195, 0.01));
    });

    testWidgets('pastille de modificateur : 18 de haut, à 8 sous le cercle', (
      tester,
    ) async {
      await _pump(tester);

      expect(_modifierPill, findsNWidgets(6));
      for (final (index, ability) in _abilities.indexed) {
        final circle = tester.getRect(_circle(ability));
        final pill = tester.getRect(_modifierPillAt(index));
        expect(pill.height, 18, reason: ability);
        expect(pill.bottom - circle.bottom, closeTo(8, 0.01), reason: ability);
        expect(pill.center.dx, closeTo(circle.center.dx, 0.01));
        // Large comme son texte (ticket Project #7 #356), pas comme le cercle.
        final text = tester.getRect(
          find.descendant(
            of: _modifierPillAt(index),
            matching: find.byType(Text),
          ),
        );
        expect(pill.width, closeTo(text.width + 2 * (8 + 1.5), 0.01));
      }
    });
  });

  group('dessin', () {
    testWidgets('cercle de caractéristique', (tester) async {
      await _pump(tester);

      final circle = _decoration(
        tester,
        find.descendant(of: _circle('FOR'), matching: find.byType(Container)),
      );
      expect(circle.shape, BoxShape.circle);
      expect(circle.color, AppColors.parchmentCard);
      expect(circle.border, Border.all(color: AppColors.woodLight, width: 2));
      expect(circle.boxShadow, AppShadows.abilityCircle);
      expect(circle.boxShadow!.single.blurRadius, 0);

      for (final (index, id) in [
        'str',
        'dex',
        'con',
        'int',
        'wis',
        'cha',
      ].indexed) {
        final glyph = find.descendant(
          of: _circle(_abilities[index]),
          matching: find.byWidgetPredicate(
            (w) => w is AbilityGlyph && w.abilityId == id,
          ),
        );
        expect(tester.getSize(glyph), const Size(10, 10), reason: id);
        expect(
          tester.getRect(find.text(_abilities[index])).left -
              tester.getRect(glyph).right,
          closeTo(3, 0.01),
          reason: id,
        );
      }
      expect(
        tester.widget<Text>(find.text('FOR')).style,
        AppTypography.abilityLabel,
      );
      expect(
        tester.widget<Text>(find.text('18')).style,
        AppTypography.abilityValue,
      );
    });

    testWidgets('pastille de modificateur, négatif en rouge', (tester) async {
      await _pump(tester);

      final pill = _decoration(tester, _modifierPillAt(0));
      expect(pill.color, AppColors.parchmentCardAlt);
      expect(pill.border, Border.all(color: AppColors.woodLight, width: 1.5));
      expect(
        tester.widget<Text>(find.text('+2')).style,
        AppTypography.modifierPill,
      );
      expect(
        tester.widget<Text>(find.text('−1')).style!.color,
        AppColors.accentBrick,
      );
    });

    testWidgets('médaillon de niveau : 17, puis 15 à deux chiffres', (
      tester,
    ) async {
      await _pump(tester);

      final bubble = _decoration(tester, _bubble);
      expect(bubble.gradient, AppColors.primaryButtonGradient);
      expect(bubble.border, Border.all(color: AppColors.woodDark, width: 2.5));
      expect(bubble.boxShadow, AppShadows.levelAndHpPill);
      expect(bubble.boxShadow!.single.blurRadius, 0);
      expect(
        tester.widget<Text>(find.text('NIV.')).style,
        AppTypography.levelLabel,
      );
      expect(
        tester.widget<Text>(find.text('5')).style,
        AppTypography.levelValue,
      );

      await _pump(tester, detail: _baseDetail.copyWith(classes: [_mage(12)]));
      // « 12 » est aussi la valeur de CON.
      final level = find.descendant(of: _bubble, matching: find.text('12'));
      expect(
        tester.widget<Text>(level).style,
        AppTypography.levelValue.copyWith(fontSize: 15),
      );
    });

    testWidgets('pastille de PV : maximum plus léger, cœur vert', (
      tester,
    ) async {
      await _pump(tester);

      final pill = _decoration(tester, _hpPill);
      expect(pill.color, AppColors.parchmentCard);
      expect(pill.border, Border.all(color: AppColors.woodDark, width: 2.5));
      expect(pill.boxShadow, AppShadows.levelAndHpPill);

      final value = tester.widget<Text>(find.text('24 / 30 PV'));
      expect(value.style, AppTypography.hpPill);
      final [current, rest] = (value.textSpan! as TextSpan).children!;
      expect((current as TextSpan).text, '24');
      expect(current.style, isNull);
      expect((rest as TextSpan).text, ' / 30 PV');
      expect(rest.style!.color, AppColors.textMuted);
      expect(rest.style!.fontWeight, FontWeight.w600);

      final heart = tester.widget<SheetGlyphIcon>(
        findSheetGlyph(SheetGlyph.heart),
      );
      expect(heart.size, 12);
      expect(heart.color, AppColors.hpHealthyEnd);
    });

    testWidgets('sous 25 % : cœur et PV courants en rouge, pas le maximum', (
      tester,
    ) async {
      await _pump(tester, detail: _baseDetail.copyWith(currentHp: 6));

      final value = tester.widget<Text>(find.text('6 / 30 PV'));
      final [current, rest] = (value.textSpan! as TextSpan).children!;
      expect(current.style!.color, AppColors.accentBrick);
      expect(rest.style!.color, AppColors.textMuted);
      expect(
        tester.widget<SheetGlyphIcon>(findSheetGlyph(SheetGlyph.heart)).color,
        AppColors.hpCriticalEnd,
      );
    });

    // « +2 » dans la pastille, pas une puce à part (ticket Project #7 #348).
    testWidgets('PV temporaires : badge court, phrase entière pour un lecteur '
        'd\'écran', (tester) async {
      final handle = tester.ensureSemantics();
      await _pump(tester, detail: _baseDetail.copyWith(temporaryHp: 2));

      final badge = find.descendant(of: _hpPill, matching: find.text('+2'));
      expect(badge, findsOneWidget);
      expect(
        tester.widget<Text>(badge).style,
        AppTypography.tempHpBadge.copyWith(color: AppColors.textOnWood),
      );
      expect(find.textContaining('PV temp.'), findsNothing);
      expect(find.bySemanticsLabel(RegExp(r'\+2 PV temp\.$')), findsOneWidget);
      handle.dispose();
    });
  });

  group('portrait', () {
    final silhouette = find.descendant(
      of: _portrait,
      matching: find.byType(CustomPaint),
    );

    testWidgets('sans image : silhouette de la planche', (tester) async {
      await _pump(tester);
      expect(silhouette, findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('image : silhouette le temps du chargement, puis l\'image '
        'dans un cercle', (tester) async {
      await _pump(
        tester,
        detail: _baseDetail.copyWith(portraitUrl: 'https://example.com/a.png'),
      );
      final image = tester.widget<Image>(
        find.descendant(of: _portrait, matching: find.byType(Image)),
      );
      expect((image.image as NetworkImage).url, 'https://example.com/a.png');
      expect(image.fit, BoxFit.cover);
      expect(silhouette, findsOneWidget);

      const loaded = SizedBox();
      final context = tester.element(find.byType(Image));
      expect(image.frameBuilder!(context, loaded, 0, false), loaded);
      expect(image.frameBuilder!(context, loaded, null, false), isNot(loaded));
      expect(
        find.ancestor(of: find.byType(Image), matching: find.byType(ClipOval)),
        findsOneWidget,
      );
    });

    // Le réseau de test répond toujours en erreur.
    testWidgets('image en échec : la silhouette la remplace', (tester) async {
      await _pump(
        tester,
        detail: _baseDetail.copyWith(portraitUrl: 'https://example.com/a.png'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsOneWidget);
      expect(silhouette, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('pastille de PV entre CON et CHA', () {
    for (final width in [390.0, 320.0]) {
      testWidgets('PV à trois chiffres et PV temporaires, à ${width.toInt()} : '
          'elle se réduit sans toucher les cercles', (tester) async {
        await _pump(
          tester,
          width: width,
          detail: _baseDetail.copyWith(
            currentHp: 131,
            maxHp: 138,
            temporaryHp: 12,
          ),
        );
        expect(tester.takeException(), isNull);
        final scale = math.min(1, (width - 32) / 344);
        final pill = tester.getRect(_hpPill);
        expect(pill.width, lessThanOrEqualTo(151 * scale + 0.01));
        expect(pill.center.dx, closeTo(width / 2, 0.01));
        _expectClearOfCircles(tester, pill);
      });
    }

    testWidgets('PV de la planche : à sa taille, sans réduction', (
      tester,
    ) async {
      await _pump(
        tester,
        detail: _baseDetail.copyWith(currentHp: 31, maxHp: 38, temporaryHp: 2),
      );
      final pill = tester.getRect(_hpPill);
      expect(pill.size, tester.getSize(_hpPill));
      expect(pill.width, closeTo(140.5, 1));
      _expectClearOfCircles(tester, pill);
    });
  });

  group('à 0 PV', () {
    for (final width in [390.0, 320.0]) {
      testWidgets('« À 0 PV » entier sous la pastille, à ${width.toInt()} : le '
          'bloc s\'allonge', (tester) async {
        await _pump(
          tester,
          width: width,
          detail: _baseDetail.copyWith(currentHp: 0),
        );
        expect(tester.takeException(), isNull);
        final scale = math.min(1, (width - 32) / 344);
        final hub = tester.getRect(_hub);
        final pill = tester.getRect(_hpPill);
        final indicator = tester.getRect(find.byType(ZeroHpIndicator));
        expect(indicator.top - pill.bottom, closeTo(4 * scale, 0.01));
        expect(indicator.center.dx, closeTo(width / 2, 0.01));
        expect(hub.height, greaterThan(246 * scale));
        _expectInside(indicator, hub);
        _expectClearOfCircles(tester, indicator);
        // Le reste ne bouge pas.
        expect(pill.top - hub.top, closeTo(200 * scale, 0.01));
      });
    }
  });

  group('à 320', () {
    testWidgets('tout le dessin est réduit d\'un bloc, rien n\'est rogné', (
      tester,
    ) async {
      await _pump(tester, width: 320);

      expect(tester.takeException(), isNull);
      const scale = 288 / 344;
      final hub = tester.getRect(_hub);
      expect(hub.height, closeTo(246 * scale, 0.01));
      expect(tester.getRect(_circle('FOR')).width, closeTo(66 * scale, 0.01));
      for (final (index, ability) in _abilities.indexed) {
        _expectInside(tester.getRect(_circle(ability)), hub, reason: ability);
        _expectInside(tester.getRect(_modifierPillAt(index)), hub);
      }
      final pill = tester.getRect(_hpPill);
      expect(pill.top - hub.top, closeTo(200 * scale, 0.01));
      expect(pill.center.dx, closeTo(160, 0.01));
    });
  });

  group('zones de toucher', () {
    for (final width in [390.0, 320.0]) {
      testWidgets('44 au moins à ${width.toInt()}', (tester) async {
        final taps = <String>[];
        await _pump(
          tester,
          width: width,
          onTapAdjustHp: () => taps.add('pv'),
          onTapClasses: () => taps.add('classes'),
        );

        for (final ability in _abilities) {
          expect(
            tester.getRect(_circle(ability)).shortestSide,
            greaterThanOrEqualTo(44),
            reason: ability,
          );
        }

        // Médaillon : 44 même quand son dessin est réduit, centré dessus.
        final bubble = tester.getRect(_bubble);
        final bubbleTap = tester.getRect(_bubbleTap);
        expect(bubbleTap.size, const Size(44, 44));
        expect(bubbleTap.center.dx, closeTo(bubble.center.dx, 0.01));
        expect(bubbleTap.center.dy, closeTo(bubble.center.dy, 0.3));

        // Pastille de PV : la zone descend, le portrait est juste au-dessus.
        final pill = tester.getRect(_hpPill);
        final zone = tapZone(tester, _hpTap);
        expect(zone.height, closeTo(44, 0.25));
        expect(zone.top, closeTo(pill.top, 0.25));
        await tester.tapAt(pill.topCenter + const Offset(0, 43));
        await tester.tapAt(bubbleTap.topLeft + const Offset(1, 22));
        expect(taps, ['pv', 'classes']);
      });
    }
  });

  group('grande police à 320', () {
    final full = _baseDetail.copyWith(
      currentHp: 131,
      maxHp: 138,
      temporaryHp: 12,
      classes: [_mage(20)],
      abilityScores: const {
        'str': 20,
        'dex': 24,
        'con': 20,
        'int': 30,
        'wis': 20,
        'cha': 20,
      },
    );

    for (final scale in [1.5, 2.0, 3.0]) {
      testWidgets('x$scale : pastille de PV à 6 sous les cercles, rien ne se '
          'recouvre', (tester) async {
        await _pump(tester, width: 320, scale: scale, detail: full);
        expect(tester.takeException(), isNull);

        final hub = tester.getRect(_hub);
        final pill = tester.getRect(_hpPill);
        expect(pill.top - hub.top, closeTo(246 * 288 / 344 + 6, 0.01));
        _expectInside(pill, hub);
        _expectClearOfCircles(tester, pill);

        final bubble = tester.getRect(_bubble);
        for (final text in ['NIV.', '20']) {
          _expectInDisc(
            tester.getRect(
              find.descendant(of: _bubble, matching: find.text(text)),
            ),
            bubble,
            reason: text,
          );
        }
        for (final (index, ability) in _abilities.indexed) {
          final circle = _circle(ability);
          _expectInDisc(
            tester.getRect(find.text(ability)),
            tester.getRect(circle),
            reason: ability,
          );
          final modifier = tester.getRect(_modifierPillAt(index));
          final score = find.descendant(
            of: circle,
            matching: find.byType(Text),
          );
          // Chiffres de 0,73 du corps, centrés dans leur ligne.
          final line = tester.getRect(score.last);
          expect(
            line.center.dy + line.height * 0.73 / 2,
            lessThan(modifier.top),
            reason: 'valeur de $ability',
          );
          _expectInside(modifier, hub, reason: ability);
        }
      });

      testWidgets('x$scale à 0 PV : « À 0 PV » sous la pastille, entier', (
        tester,
      ) async {
        await _pump(
          tester,
          width: 320,
          scale: scale,
          detail: full.copyWith(currentHp: 0),
        );
        expect(tester.takeException(), isNull);
        final indicator = tester.getRect(find.byType(ZeroHpIndicator));
        expect(
          indicator.top - tester.getRect(_hpPill).bottom,
          closeTo(4, 0.01),
        );
        _expectInside(indicator, tester.getRect(_hub));
      });
    }

    testWidgets('x1,3 : sous le seuil, la pastille reste entre les cercles', (
      tester,
    ) async {
      await _pump(tester, width: 320, scale: 1.3, detail: full);
      expect(tester.takeException(), isNull);
      final pill = tester.getRect(_hpPill);
      expect(
        pill.top - tester.getRect(_hub).top,
        closeTo(200 * 288 / 344, 0.01),
      );
      _expectClearOfCircles(tester, pill);
    });
  });

  group('multiclasse', () {
    testWidgets('niveau affiché = somme des niveaux de toutes les classes', (
      tester,
    ) async {
      await _pump(
        tester,
        detail: _baseDetail.copyWith(
          classes: const [
            CharacterDetailClassRow(
              classId: 1,
              hitDie: 10,
              className: 'Guerrier',
              level: 3,
              isPrimary: true,
              savingThrowProficiencies: ['str', 'con'],
            ),
            CharacterDetailClassRow(
              classId: 2,
              hitDie: 8,
              className: 'Paladin',
              level: 2,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
            CharacterDetailClassRow(
              classId: 3,
              hitDie: 6,
              className: 'Magicien',
              level: 2,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
            CharacterDetailClassRow(
              classId: 4,
              hitDie: 8,
              className: 'Clerc',
              level: 1,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
            CharacterDetailClassRow(
              classId: 5,
              hitDie: 8,
              className: 'Roublard',
              level: 1,
              isPrimary: false,
              savingThrowProficiencies: [],
            ),
          ],
        ),
      );

      // 3 + 2 + 2 + 1 + 1 = 9.
      expect(find.text('9'), findsOneWidget);
    });
  });

  group('anneau PV proportionnel (ticket Project #7 #350, point 2) — vérifié '
      'par échantillonnage de pixels réels sur l\'image rendue, pas '
      'seulement une lecture du code', () {
    // Capture [detail] dans une image RGBA et renvoie une fonction qui
    // teste si le pixel à l'angle [theta] (radians, horaire depuis midi)
    // sur le rayon de l'anneau PV (87, voir `_kHpRingRadius`) est "vert"
    // (dégradé `hpHealthyStart`/`hpHealthyEnd`, choisi pour les 2 ratios
    // testés ci-dessous afin d'isoler la GÉOMÉTRIE de l'arc du seuil de
    // couleur, inchangé par ce ticket).
    Future<bool Function(double theta)> sampleRing(
      WidgetTester tester,
      CharacterDetail detail,
    ) async {
      final key = GlobalKey();
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: Center(
              child: RepaintBoundary(
                key: key,
                child: ColoredBox(
                  color: Colors.white,
                  child: CharacterRadialVitalsHub(
                    detail: detail,
                    onTapPortrait: () {},
                    onTapAdjustHp: () {},
                    onTapClasses: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final boundaryTopLeft = tester.getTopLeft(find.byKey(key));
      final portraitRect = tester.getRect(
        find.byKey(const Key('characterPortraitTap')),
      );
      final center = portraitRect.center - boundaryTopLeft;
      const ringRadius = 87.0; // `_kHpRingRadius`, scale 1 (400dp dispo).

      late ByteData bytes;
      late int width;
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage();
        width = image.width;
        bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      });

      bool isGreenFilled(double theta) {
        final dx = center.dx + ringRadius * math.sin(theta);
        final dy = center.dy - ringRadius * math.cos(theta);
        final x = dx.round();
        final y = dy.round();
        final offset = (y * width + x) * 4;
        final r = bytes.getUint8(offset);
        final g = bytes.getUint8(offset + 1);
        final b = bytes.getUint8(offset + 2);
        return (g - r) > 10 && (g - b) > 10;
      }

      return isGreenFilled;
    }

    testWidgets(
      'à 60 % (ratio > 50 % : seuil "healthy", vert) : rempli près du '
      'début, VIDE à 70 % (pas encore atteint)',
      (tester) async {
        final isFilled = await sampleRing(
          tester,
          _baseDetail.copyWith(currentHp: 60, maxHp: 100),
        );

        expect(isFilled(0.05 * 2 * math.pi), isTrue, reason: 'début rempli');
        expect(
          isFilled(0.7 * 2 * math.pi),
          isFalse,
          reason: '70 % pas encore atteint à ratio 60 %',
        );
      },
    );

    testWidgets('à 90 % (même seuil "healthy", même couleur) : rempli à 70 %, '
        'contrairement au ratio 60 % — la longueur de l\'arc a bien changé '
        'avec le ratio, pas seulement sa couleur', (tester) async {
      final isFilled = await sampleRing(
        tester,
        _baseDetail.copyWith(currentHp: 90, maxHp: 100),
      );

      expect(isFilled(0.05 * 2 * math.pi), isTrue, reason: 'début rempli');
      expect(
        isFilled(0.7 * 2 * math.pi),
        isTrue,
        reason: '70 % déjà atteint à ratio 90 %',
      );
    });
  });
}
