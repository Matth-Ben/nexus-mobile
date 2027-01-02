// Tests de widget du panneau "Infos" d'une aptitude de classe
// (`presentation/widgets/class_feature_info_panel.dart`) — même patron que
// `class_feature_action_sheet_test.dart`, qui couvre déjà l'ouverture de ce
// panneau depuis la sheet d'actions ; ce fichier couvre son ouverture
// directe ([showClassFeatureInfoPanel]), notamment [canUse].

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/presentation/widgets/class_feature_info_panel.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../support/sheet_button_finders.dart';

const _passiveFeature = CharacterClassFeature(
  id: 1,
  name: 'Ascendance draconique',
  level: 1,
  description: 'Choisissez un type de dégâts.',
);

const _limitedFeature = CharacterClassFeature(
  id: 2,
  name: 'Rage',
  level: 1,
  usesMax: 2,
  usesRemaining: 1,
  restType: 'repos_long',
  description: 'Entrez dans une rage destructrice.',
);

void main() {
  List<CharacterClassFeature> useCalls = [];

  Future<void> pumpPanel(
    WidgetTester tester, {
    required CharacterClassFeature feature,
    bool canUse = true,
    Locale locale = const Locale('fr'),
  }) async {
    useCalls = [];
    await tester.pumpWidget(
      MaterialApp(
        // `showClassFeatureInfoPanel` lit `AppLocalizations.of(context)!`
        // (chantier "traduction de l'app" Phase B, lot "Characters —
        // classe/race/maîtrises") : sans ces delegates, l'appel renverrait
        // `null` et le `!` planterait. `fr` par défaut, `en` passé
        // explicitement par le groupe "locale anglaise" plus bas.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showClassFeatureInfoPanel(
                  context,
                  feature: feature,
                  onUseFeature: useCalls.add,
                  canUse: canUse,
                ),
                child: const Text('Ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'aptitude passive : niveau, "Passive", description, pas de bouton',
    (tester) async {
      await pumpPanel(tester, feature: _passiveFeature);

      expect(find.text('ASCENDANCE DRACONIQUE'), findsOneWidget);
      expect(find.text('Obtenue au niveau 1.'), findsOneWidget);
      expect(find.text('Utilisations'), findsOneWidget);
      expect(find.text('Passive'), findsOneWidget);
      expect(find.text('DESCRIPTION'), findsOneWidget);
      expect(find.text('Choisissez un type de dégâts.'), findsOneWidget);
      expect(primarySheetButton(), findsNothing);
    },
  );

  testWidgets(
    'aptitude à usage limité : compteur formaté littéralement, bouton '
    '"Utiliser" délègue à onUseFeature',
    (tester) async {
      await pumpPanel(tester, feature: _limitedFeature);

      expect(find.text('1 / 2 · repos long'), findsOneWidget);

      await tester.tap(primarySheetButton('UTILISER'));
      await tester.pumpAndSettle();

      expect(useCalls, [_limitedFeature]);
    },
  );

  testWidgets('description vide : repli "Description indisponible."', (
    tester,
  ) async {
    await pumpPanel(
      tester,
      feature: const CharacterClassFeature(
        id: 3,
        name: 'Sans description',
        level: 1,
      ),
    );

    expect(find.text('Description indisponible.'), findsOneWidget);
  });

  group('"Activation"/"Déclencheur"/"Portée" (ticket Project #7 #371, '
      '"Fiche V3")', () {
    testWidgets('activation par défaut ("passive") -> "Activation : Passif"'
        ', pas de ligne "Déclencheur" ni "Portée"', (tester) async {
      await pumpPanel(tester, feature: _passiveFeature);

      expect(find.text('Activation'), findsOneWidget);
      expect(find.text('Passif'), findsOneWidget);
      expect(find.text('Déclencheur'), findsNothing);
      expect(find.text('Portée'), findsNothing);
    });

    testWidgets('activation "reaction" + reactionTrigger renseigné -> '
        'ligne "Déclencheur" affichée', (tester) async {
      await pumpPanel(
        tester,
        feature: const CharacterClassFeature(
          id: 4,
          name: 'Parade',
          level: 1,
          activation: 'reaction',
          reactionTrigger: 'Tu es touché par une attaque au corps à corps.',
        ),
      );

      expect(find.text('Réaction'), findsOneWidget);
      expect(find.text('Déclencheur'), findsOneWidget);
      expect(
        find.text('Tu es touché par une attaque au corps à corps.'),
        findsOneWidget,
      );
    });

    testWidgets('activation "reaction" SANS reactionTrigger renseigné : pas '
        'de ligne "Déclencheur" (jamais de "Non renseigné")', (tester) async {
      await pumpPanel(
        tester,
        feature: const CharacterClassFeature(
          id: 4,
          name: 'Parade',
          level: 1,
          activation: 'reaction',
        ),
      );

      expect(find.text('Réaction'), findsOneWidget);
      expect(find.text('Déclencheur'), findsNothing);
    });

    testWidgets('range renseigné -> ligne "Portée" affichée', (tester) async {
      await pumpPanel(
        tester,
        feature: const CharacterClassFeature(
          id: 5,
          name: 'Souffle',
          level: 1,
          range: '9 mètres (cône)',
        ),
      );

      expect(find.text('Portée'), findsOneWidget);
      expect(find.text('9 mètres (cône)'), findsOneWidget);
    });

    testWidgets('range nul : pas de ligne "Portée" (jamais de "Non '
        'renseigné"/"Personnelle" forcé)', (tester) async {
      await pumpPanel(tester, feature: _passiveFeature);

      expect(find.text('Portée'), findsNothing);
    });

    testWidgets('activation "action" traduite correctement', (tester) async {
      await pumpPanel(
        tester,
        feature: const CharacterClassFeature(
          id: 6,
          name: 'Attaque supplémentaire',
          level: 5,
          activation: 'action',
        ),
      );
      expect(find.text('Action'), findsOneWidget);
    });

    testWidgets('activation "action_bonus" traduite correctement', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        feature: const CharacterClassFeature(
          id: 7,
          name: 'Frappe sournoise',
          level: 1,
          activation: 'action_bonus',
        ),
      );
      expect(find.text('Action bonus'), findsOneWidget);
    });

    testWidgets('locale anglaise : "Activation"/"Trigger"/"Range" traduits', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        feature: const CharacterClassFeature(
          id: 4,
          name: 'Parry',
          level: 1,
          activation: 'reaction',
          reactionTrigger: 'You are hit by a melee attack.',
          range: '30 feet',
        ),
        locale: const Locale('en'),
      );

      expect(find.text('Activation'), findsOneWidget);
      expect(find.text('Reaction'), findsOneWidget);
      expect(find.text('Trigger'), findsOneWidget);
      expect(find.text('You are hit by a melee attack.'), findsOneWidget);
      expect(find.text('Range'), findsOneWidget);
      expect(find.text('30 feet'), findsOneWidget);
    });
  });

  testWidgets('canUse à faux : bouton "Utiliser" désactivé', (tester) async {
    await pumpPanel(tester, feature: _limitedFeature, canUse: false);

    final button = tester.widget<SheetButton>(primarySheetButton('UTILISER'));
    expect(button.onPressed, isNull);
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement.
    testWidgets('niveau, "Uses", "DESCRIPTION" et bouton en anglais', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        feature: _limitedFeature,
        locale: const Locale('en'),
      );

      expect(find.text('Obtained at level 1.'), findsOneWidget);
      expect(find.text('Uses'), findsOneWidget);
      expect(find.text('DESCRIPTION'), findsOneWidget);
      expect(primarySheetButton('USE'), findsOneWidget);
    });

    testWidgets('"Passive" et description indisponible en anglais', (
      tester,
    ) async {
      await pumpPanel(
        tester,
        feature: const CharacterClassFeature(
          id: 3,
          name: 'No description',
          level: 1,
        ),
        locale: const Locale('en'),
      );

      // "Passive" apparaît 2 fois depuis l'ajout de la ligne "Activation"
      // (ticket Project #7 #371) : la ligne "Uses" (toujours "Passive" pour
      // une aptitude sans usage limité) ET la nouvelle ligne "Activation"
      // (`activation` par défaut `'passive'`).
      expect(find.text('Passive'), findsNWidgets(2));
      expect(find.text('Description unavailable.'), findsOneWidget);
    });
  });

  for (final (locale, label) in [('fr', 'Illimité'), ('en', 'Unlimited')]) {
    testWidgets('aptitude illimitée ($locale) : « $label », sans bouton '
        '"Utiliser"', (tester) async {
      await pumpPanel(
        tester,
        feature: const CharacterClassFeature(
          id: 3,
          name: 'Rage',
          level: 1,
          activation: 'action_bonus',
          isUnlimited: true,
        ),
        locale: Locale(locale),
      );
      expect(find.text(label), findsOneWidget);
      expect(find.text('Passive'), findsNothing);
      expect(find.byType(SheetButton), findsNothing);
    });
  }
}
