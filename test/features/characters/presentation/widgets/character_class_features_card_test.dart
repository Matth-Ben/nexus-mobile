// Tests de widget de `CharacterClassFeaturesCard` — rendu d'une liste de
// [CharacterClassFeature] déjà résolue par l'appelant (`character_repository
// .dart`/`class_feature_row_mapper.dart`), sans distinction classe/
// sous-classe au niveau du widget (voir sa doc de classe) : la carte se
// contente d'afficher [features] telle que fournie, dans l'ordre reçu —
// c'est entièrement la couche données qui décide désormais d'y inclure les
// aptitudes de sous-classe (bug architectural corrigé, voir
// `ClassFeatureRowMapper.filterAttained`). Ce test fixe donc le
// comportement : une aptitude de classe de base et une aptitude de
// sous-classe, toutes deux représentées par le même type [CharacterClassFeature]
// sans marqueur d'origine, s'affichent côte à côte sans traitement
// particulier.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/presentation/widgets/character_class_features_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('fr'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      // `CharacterClassFeaturesCard` lit `AppLocalizations.of(context)!`
      // (chantier "traduction de l'app" Phase B, lot "Characters —
      // classe/race/maîtrises") : sans ces delegates, l'appel renverrait
      // `null` et le `!` planterait. `fr` par défaut, `en` passé
      // explicitement par le groupe "locale anglaise" plus bas.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  testWidgets(
    'affiche une ligne par aptitude, aptitudes de classe de base et de '
    'sous-classe mélangées sans distinction',
    (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [
            CharacterClassFeature(id: 10, name: 'Deuxième souffle', level: 1),
            CharacterClassFeature(
              id: 20,
              name: 'Supériorité martiale',
              level: 3,
              usesMax: 4,
              usesRemaining: 4,
              restType: 'repos_long',
            ),
          ],
          onUseFeature: (_) {},
        ),
      );

      expect(find.text('APTITUDES DE CLASSE'), findsOneWidget);
      expect(find.text('Deuxième souffle'), findsOneWidget);
      // Matrice d'états (ticket Project #7 #371) : passive sans sort inné ->
      // badge "Niv. {N}", plus de texte "Passive" littéral sur cette carte
      // (voir `character_racial_traits_card_test.dart` pour le cas,
      // inchangé, des traits raciaux).
      expect(find.text('Niv. 1'), findsOneWidget);
      expect(find.text('Supériorité martiale'), findsOneWidget);
      // À usage limité disponible : pastilles de charges, plus de compteur
      // textuel sur la carte (déplacé dans le panneau "Infos").
      expect(find.text('4 / 4 · repos long'), findsNothing);
    },
  );

  group('matrice d\'états (ticket Project #7 #371, "Fiche V3")', () {
    testWidgets('état 1/2 : passive sans sort inné -> badge "Niv. {N}", '
        'jamais le mot "Passive"', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [
            CharacterClassFeature(id: 1, name: 'Défense sans armure', level: 4),
          ],
          onUseFeature: _noop,
        ),
      );

      expect(find.text('Niv. 4'), findsOneWidget);
      expect(find.text('Passive'), findsNothing);
    });

    testWidgets('état 3 : passive + sort inné -> badge violet "Sort : {nom}"'
        ' à la place du badge de niveau', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [
            CharacterClassFeature(
              id: 1,
              name: 'Mille formes',
              level: 10,
              innateSpellName: 'Déguisement du basilic',
            ),
          ],
          onUseFeature: _noop,
        ),
      );

      expect(find.text('Sort : Déguisement du basilic'), findsOneWidget);
      expect(find.text('Niv. 10'), findsNothing);
    });

    testWidgets('état 4 : à usage limité disponible -> pastilles de charges, '
        'pas de badge "Épuisée"', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [
            CharacterClassFeature(
              id: 1,
              name: 'Conduit divin',
              level: 2,
              usesMax: 2,
              usesRemaining: 1,
              restType: 'repos_court',
            ),
          ],
          onUseFeature: _noop,
        ),
      );

      expect(find.text('Épuisée'), findsNothing);
      expect(tester.widgetList(find.byType(Container)).length, greaterThan(0));
    });

    testWidgets('état 5 : à usage limité épuisé (usesRemaining == 0) -> '
        'badge "Épuisée" (jamais "Utilisée")', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [
            CharacterClassFeature(
              id: 1,
              name: 'Conduit divin',
              level: 2,
              usesMax: 2,
              usesRemaining: 0,
              restType: 'repos_court',
            ),
          ],
          onUseFeature: _noop,
        ),
      );

      expect(find.text('Épuisée'), findsOneWidget);
      expect(find.text('Utilisée'), findsNothing);
    });

    testWidgets('état 5 : usesRemaining null (jamais encore consommée) '
        'retombe sur usesMax, jamais épuisé par défaut', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [
            CharacterClassFeature(
              id: 1,
              name: 'Conduit divin',
              level: 2,
              usesMax: 2,
              restType: 'repos_court',
            ),
          ],
          onUseFeature: _noop,
        ),
      );

      expect(find.text('Épuisée'), findsNothing);
    });

    testWidgets('locale anglaise : badge de niveau et badge "Épuisée" '
        'traduits', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [
            CharacterClassFeature(id: 1, name: 'Danger sense', level: 2),
            CharacterClassFeature(
              id: 2,
              name: 'Channel divinity',
              level: 2,
              usesMax: 1,
              usesRemaining: 0,
              restType: 'repos_court',
            ),
          ],
          onUseFeature: _noop,
        ),
        locale: const Locale('en'),
      );

      expect(find.text('Lvl. 2'), findsOneWidget);
      expect(find.text('Exhausted'), findsOneWidget);
    });
  });

  testWidgets('n\'affiche rien (aucune ligne) quand features est vide', (
    tester,
  ) async {
    await _pump(
      tester,
      const CharacterClassFeaturesCard(features: [], onUseFeature: _noop),
    );

    expect(find.text('APTITUDES DE CLASSE'), findsOneWidget);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('[title] surchargé reste affiché tel quel, sans repli sur le '
      'titre par défaut', (tester) async {
    await _pump(
      tester,
      const CharacterClassFeaturesCard(
        features: [],
        onUseFeature: _noop,
        title: 'INVOCATIONS & APTITUDES À USAGE LIMITÉ',
      ),
    );

    expect(find.text('INVOCATIONS & APTITUDES À USAGE LIMITÉ'), findsOneWidget);
    expect(find.text('APTITUDES DE CLASSE'), findsNothing);
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement.
    testWidgets('titre par défaut en anglais', (tester) async {
      await _pump(
        tester,
        const CharacterClassFeaturesCard(features: [], onUseFeature: _noop),
        locale: const Locale('en'),
      );

      expect(find.text('CLASS FEATURES'), findsOneWidget);
    });
  });
}

void _noop(CharacterClassFeature feature) {}
