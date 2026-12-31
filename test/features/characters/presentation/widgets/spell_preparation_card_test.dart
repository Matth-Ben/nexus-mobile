// Tests de widget de la carte « SORTS PRÉPARÉS »
// (`presentation/widgets/spell_preparation_card.dart`, ticket #417) de l'onglet
// « Sorts » : décompte et jauge d'une classe ou de plusieurs
// (`PreparedSpellsLimit.limitsByClass`), et note d'aide ouverte par l'icône ⓘ.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/features/characters/domain/prepared_spells_limit.dart';
import 'package:personnages/features/characters/domain/spell_preparation_filter.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_preparation_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

ClassPreparedSpells _classLimit(
  String className, {
  required int limit,
  required int preparedCount,
  Object classId = 1,
}) => ClassPreparedSpells(
  classId: classId,
  className: className,
  limit: limit,
  preparedCount: preparedCount,
);

/// Le titre est insécable : c'est le décompte qui passe dessous.
const _title = 'SORTS\u00A0PRÉPARÉS';

/// Décompte et statut, dans un seul texte enrichi.
Finder _count(String text) => find.text(text, findRichText: true);

/// Remplissage de chaque jauge, de haut en bas.
List<FractionallySizedBox> _gauges(WidgetTester tester) => tester
    .widgetList<FractionallySizedBox>(find.byType(FractionallySizedBox))
    .toList();

void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    required List<ClassPreparedSpells> classLimits,
    Locale locale = const Locale('fr'),
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Scaffold(
          body: SpellPreparationCard(
            filter: SpellPreparationFilter.all,
            onFilterChanged: (_) {},
            classLimits: classLimits,
          ),
        ),
      ),
    );
  }

  group('SpellPreparationCard', () {
    testWidgets('une seule classe : titre, décompte calé à droite et jauge '
        'sur une rangée', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCard(
        tester,
        classLimits: [_classLimit('Clerc', limit: 5, preparedCount: 3)],
      );

      expect(find.text(_title), findsOneWidget);
      expect(find.text('Clerc'), findsNothing);
      expect(_count('3 / 5 · encore 2 à choisir'), findsOneWidget);
      expect(_gauges(tester).single.widthFactor, 0.6);
      expect(
        find.bySemanticsLabel(RegExp('SORTS PRÉPARÉS.*3.*5')),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('plusieurs classes : un titre, puis nom, décompte et jauge de '
        'chacune, sans additionner les limites', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpCard(
        tester,
        classLimits: [
          _classLimit('Clerc', limit: 5, preparedCount: 5, classId: 10),
          _classLimit('Druide', limit: 4, preparedCount: 1, classId: 20),
          _classLimit('Paladin', limit: 2, preparedCount: 3, classId: 30),
        ],
      );

      expect(find.byType(PreparedSpellsCounter), findsOneWidget);
      expect(find.text(_title), findsOneWidget);
      for (final (name, count) in [
        ('Clerc', '5 / 5 · limite atteinte'),
        ('Druide', '1 / 4 · encore 3 à choisir'),
        // Dépassement : un signal, jamais un blocage (voir la doc de
        // `SpellPreparationCard.classLimits`).
        ('Paladin', '3 / 2 · limite dépassée de 1'),
      ]) {
        expect(find.text(name), findsOneWidget);
        expect(_count(count), findsOneWidget);
        expect(
          find.bySemanticsLabel(RegExp('PRÉPARÉS — ${name.toUpperCase()}')),
          findsOneWidget,
          reason: name,
        );
      }
      expect(
        [for (final gauge in _gauges(tester)) gauge.widthFactor],
        [1, 0.25, 1],
      );
      handle.dispose();
    });

    testWidgets('limite dépassée : décompte, statut et jauge en brique', (
      tester,
    ) async {
      Color? gaugeColor() =>
          ((_gauges(tester).single.child! as DecoratedBox).decoration
                  as BoxDecoration)
              .color;
      TextSpan count(String text) =>
          (tester.widget<RichText>(_count(text)).text as TextSpan)
                  .children!
                  .single
              as TextSpan;

      await pumpCard(
        tester,
        classLimits: [_classLimit('Clerc', limit: 5, preparedCount: 5)],
      );
      expect(gaugeColor(), isNull);
      expect(
        count('5 / 5 · limite atteinte').style?.color,
        AppColors.textPrimary,
      );

      await pumpCard(
        tester,
        classLimits: [_classLimit('Clerc', limit: 5, preparedCount: 6)],
      );
      expect(gaugeColor(), AppColors.accentBrick);
      final over = count('6 / 5 · limite dépassée de 1');
      expect(over.style?.color, AppColors.accentBrick);
      expect(over.children!.single.style?.color, AppColors.accentBrick);
    });

    testWidgets(
      'icône ⓘ de 12 : garde sa bulle d\'aide et son rôle de bouton, tap '
      'autour d\'elle',
      (tester) async {
        final handle = tester.ensureSemantics();
        await pumpCard(
          tester,
          classLimits: [_classLimit('Clerc', limit: 5, preparedCount: 3)],
        );

        final icon = find.byIcon(Icons.info_outline_rounded);
        expect(tester.getSize(icon), const Size(12, 12));

        const tooltip = 'Comment fonctionne la préparation des sorts ?';
        expect(find.byTooltip(tooltip), findsOneWidget);
        expect(
          tester.getSemantics(icon),
          isSemantics(tooltip: tooltip, isButton: true, hasTapAction: true),
        );

        await tester.tapAt(tester.getRect(icon).topCenter - const Offset(0, 8));
        await tester.pumpAndSettle();
        expect(find.byType(BottomSheet), findsOneWidget);
        handle.dispose();
      },
    );

    testWidgets(
      'icône ⓘ : ouvre la note d\'aide avec la bascule tous/préparés/non '
      'préparés toujours présente',
      (tester) async {
        await pumpCard(
          tester,
          classLimits: [_classLimit('Clerc', limit: 5, preparedCount: 3)],
        );

        await tester.tap(find.byIcon(Icons.info_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('PRÉPARATION DES SORTS'), findsWidgets);
        expect(
          find.textContaining('Votre limite actuelle : 5.'),
          findsOneWidget,
        );
        // Aucun sort n'est grisé dans la liste (ticket Project #7 #417).
        expect(find.textContaining('grisé'), findsNothing);
        expect(
          find.textContaining(
            'Touchez ce rond pour préparer le sort ou annuler sa préparation.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Préparer ce sort'), findsNothing);
        // Bug trouvé par qa-testeur (13/10/2026) : l'Artificier était cité
        // dans les deux phrases, à la fois comme lanceur complet ET comme
        // demi-lanceur — faux et contredit `PreparedSpellsLimit.limitFor`
        // (`CasterType.half`, D41). Seule la phrase des demi-lanceurs doit
        // le citer.
        expect(
          find.textContaining('Clerc, Druide et Magicien : modificateur'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Paladin et Artificier (demi-lanceurs)'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'icône ⓘ, multiclassé : la note cite la limite de chaque classe',
      (tester) async {
        await pumpCard(
          tester,
          classLimits: [
            _classLimit('Clerc', limit: 5, preparedCount: 5, classId: 10),
            _classLimit('Paladin', limit: 3, preparedCount: 1, classId: 20),
          ],
        );

        await tester.tap(find.byIcon(Icons.info_outline_rounded));
        await tester.pumpAndSettle();

        expect(
          find.textContaining('Vos limites actuelles : Clerc 5, Paladin 3.'),
          findsOneWidget,
        );
      },
    );

    group('locale anglaise', () {
      // Même rationale que les autres lots du chantier "traduction de
      // l'app" Phase B : vérifie qu'un texte anglais s'affiche réellement.
      testWidgets('titre, compteur et note en anglais', (tester) async {
        await pumpCard(
          tester,
          classLimits: [_classLimit('Clerc', limit: 5, preparedCount: 3)],
          locale: const Locale('en'),
        );

        expect(find.text('PREPARED\u00A0SPELLS'), findsOneWidget);
        expect(_count('3 / 5 · 2 left to choose'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.info_outline_rounded));
        await tester.pumpAndSettle();

        expect(find.text('SPELL PREPARATION'), findsWidgets);
        expect(find.textContaining('Your current limit: 5.'), findsOneWidget);
      });

      testWidgets(
        'plusieurs classes : décompte par classe et dépassement en anglais',
        (tester) async {
          await pumpCard(
            tester,
            classLimits: [
              _classLimit('Clerc', limit: 5, preparedCount: 2, classId: 10),
              _classLimit('Druide', limit: 4, preparedCount: 1, classId: 20),
              _classLimit('Paladin', limit: 2, preparedCount: 3, classId: 30),
            ],
            locale: const Locale('en'),
          );

          expect(_count('2 / 5 · 3 left to choose'), findsOneWidget);
          expect(_count('1 / 4 · 3 left to choose'), findsOneWidget);
          expect(_count('3 / 2 · over the limit by 1'), findsOneWidget);
        },
      );
    });
  });
}
