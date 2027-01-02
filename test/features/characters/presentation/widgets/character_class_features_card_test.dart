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
import 'package:personnages/features/characters/domain/magical_tinkering_property.dart';
import 'package:personnages/features/characters/presentation/widgets/character_class_features_card.dart';
import 'package:personnages/features/characters/presentation/widgets/limited_use_pips_row.dart';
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

  group('"Bricolage magique" (plafond de concurrence, ticket Project #7 '
      '#374)', () {
    const concurrencyCapFeature = CharacterClassFeature(
      id: 1294,
      name: 'Bricolage magique',
      level: 1,
      counterKind: 'plafond_concurrence',
    );

    testWidgets('compteur "X/Y" affiché (pas "Niv. 1", pas "Passive"), le '
        'plafond suit le modificateur d\'Intelligence fourni — pas une '
        'valeur figée à +4', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [concurrencyCapFeature],
          onUseFeature: _noop,
          magicalTinkeringState: const MagicalTinkeringState(
            activeProperties: [],
            cap: 2,
          ),
        ),
      );

      expect(find.text('0/2'), findsOneWidget);
      expect(find.text('Niv. 1'), findsNothing);
    });

    testWidgets('libellé "Utiliser" affiché à droite du compteur (retour '
        'direction-artistique du 22/12/2026), jamais le chevron générique '
        'sur cette ligne', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [concurrencyCapFeature],
          onUseFeature: _noop,
          magicalTinkeringState: const MagicalTinkeringState(
            activeProperties: [],
            cap: 2,
          ),
        ),
      );

      expect(find.text('Utiliser'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });

    testWidgets('locale anglaise : libellé "Use"', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [concurrencyCapFeature],
          onUseFeature: _noop,
          magicalTinkeringState: const MagicalTinkeringState(
            activeProperties: [],
            cap: 2,
          ),
        ),
        locale: const Locale('en'),
      );

      expect(find.text('Use'), findsOneWidget);
    });

    testWidgets('plafond différent (+4 d\'Intelligence) affiche bien "X/4", '
        'jamais une capture figée', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [concurrencyCapFeature],
          onUseFeature: _noop,
          magicalTinkeringState: const MagicalTinkeringState(
            activeProperties: [],
            cap: 4,
          ),
        ),
      );

      expect(find.text('0/4'), findsOneWidget);
    });

    testWidgets('au plafond : toujours "X/Y", JAMAIS le badge "Épuisée"', (
      tester,
    ) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [concurrencyCapFeature],
          onUseFeature: _noop,
          magicalTinkeringState: MagicalTinkeringState(
            activeProperties: [
              MagicalTinkeringProperty(
                inventoryItemId: 'item-1',
                createdAt: DateTime(2026, 12, 1),
              ),
            ],
            cap: 1,
          ),
        ),
      );

      expect(find.text('1/1'), findsOneWidget);
      expect(find.text('Épuisée'), findsNothing);
    });

    testWidgets('tap sur la ligne appelle onOpenMagicalTinkering, jamais '
        'onUseFeature ni le panneau "Infos" générique', (tester) async {
      CharacterClassFeature? openedFeature;
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [concurrencyCapFeature],
          onUseFeature: (_) => fail(
            'onUseFeature ne doit jamais être appelé pour cette '
            'aptitude',
          ),
          magicalTinkeringState: const MagicalTinkeringState(
            activeProperties: [],
            cap: 1,
          ),
          onOpenMagicalTinkering: (feature) => openedFeature = feature,
        ),
      );

      await tester.tap(find.text('Bricolage magique'));
      await tester.pumpAndSettle();

      expect(openedFeature, concurrencyCapFeature);
      // Jamais le panneau "Infos" générique (sa ligne "Obtenue au niveau
      // {N}." n'apparaît jamais pour cette aptitude).
      expect(find.text('Obtenue au niveau 1.'), findsNothing);
    });

    testWidgets('tap désactivé (actionsDisabled) : n\'ouvre rien', (
      tester,
    ) async {
      var opened = false;
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [concurrencyCapFeature],
          onUseFeature: _noop,
          actionsDisabled: true,
          magicalTinkeringState: const MagicalTinkeringState(
            activeProperties: [],
            cap: 1,
          ),
          onOpenMagicalTinkering: (_) => opened = true,
        ),
      );

      await tester.tap(find.text('Bricolage magique'));
      await tester.pumpAndSettle();

      expect(opened, isFalse);
    });

    testWidgets('magicalTinkeringState null (appelant qui ne le fournit pas '
        'encore) : repli défensif "0/1", jamais de crash', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [concurrencyCapFeature],
          onUseFeature: _noop,
        ),
      );

      expect(find.text('0/1'), findsOneWidget);
    });
  });

  group('"Infusion d\'objets" (Artificier, ticket Project #7 #375 — lève '
      'D93)', () {
    const infusionFeature = CharacterClassFeature(
      id: 1296,
      name: "Infusion d'objets",
      level: 2,
      choiceType: 'infusion',
    );

    testWidgets('libellé "Gérer" affiché, jamais le chevron générique sur '
        'cette ligne', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [infusionFeature],
          onUseFeature: _noop,
        ),
      );

      expect(find.text('Gérer'), findsOneWidget);
      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });

    testWidgets('locale anglaise : libellé "Manage"', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [infusionFeature],
          onUseFeature: _noop,
        ),
        locale: const Locale('en'),
      );

      expect(find.text('Manage'), findsOneWidget);
    });

    testWidgets('tap sur la ligne appelle onOpenInfusionManagement, jamais '
        'onUseFeature ni le panneau "Infos" générique', (tester) async {
      CharacterClassFeature? openedFeature;
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [infusionFeature],
          onUseFeature: (_) => fail(
            'onUseFeature ne doit jamais être appelé pour cette aptitude',
          ),
          onOpenInfusionManagement: (feature) => openedFeature = feature,
        ),
      );

      await tester.tap(find.text("Infusion d'objets"));
      await tester.pumpAndSettle();

      expect(openedFeature, infusionFeature);
      // Jamais le panneau "Infos" générique (sa ligne "Obtenue au niveau
      // {N}." n'apparaît jamais pour cette aptitude).
      expect(find.text('Obtenue au niveau 2.'), findsNothing);
    });

    testWidgets('tap désactivé (actionsDisabled) : n\'ouvre rien', (
      tester,
    ) async {
      var opened = false;
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [infusionFeature],
          onUseFeature: _noop,
          actionsDisabled: true,
          onOpenInfusionManagement: (_) => opened = true,
        ),
      );

      await tester.tap(find.text("Infusion d'objets"));
      await tester.pumpAndSettle();

      expect(opened, isFalse);
    });

    testWidgets('onOpenInfusionManagement null (appelant qui ne le fournit '
        'pas) : la ligne reste tappable mais n\'ouvre rien, jamais de '
        'crash', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [infusionFeature],
          onUseFeature: _noop,
        ),
      );

      await tester.tap(find.text("Infusion d'objets"));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });

  for (final (locale, label, level) in [
    ('fr', 'Illimité', 'Niv. 1'),
    ('en', 'Unlimited', 'Lvl. 1'),
  ]) {
    testWidgets('aptitude illimitée ($locale) : badge « $label », ni pastilles '
        'ni niveau', (tester) async {
      await _pump(
        tester,
        CharacterClassFeaturesCard(
          features: const [
            CharacterClassFeature(
              id: 1,
              name: 'Rage',
              level: 1,
              restType: 'repos_long',
              isUnlimited: true,
            ),
          ],
          onUseFeature: (_) {},
        ),
        locale: Locale(locale),
      );
      expect(find.text(label), findsOneWidget);
      expect(find.text(level), findsNothing);
      expect(find.byType(LimitedUsePipsRow), findsNothing);
    });
  }
}

void _noop(CharacterClassFeature feature) {}
