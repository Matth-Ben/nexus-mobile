// Tests de widget du panneau "Infos" d'un trait racial
// (`presentation/widgets/racial_trait_info_panel.dart`) — voir sa
// documentation de classe. Même patron que `feat_info_panel_test.dart` :
// ouverture directe via [showRacialTraitInfoPanel].
//
// Ticket Project #7 #373 ("Fiche V3") : [isUsable]/[canUse]/[onUseTrait]
// ajoutent le compteur d'usage + le bouton "Utiliser" — mêmes cas que
// `class_feature_info_panel_test.dart`/`feat_info_panel_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/features/characters/domain/character_racial_trait.dart';
import 'package:personnages/features/characters/presentation/widgets/racial_trait_info_panel.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../support/sheet_button_finders.dart';

Future<void> _pumpPanel(
  WidgetTester tester, {
  required CharacterRacialTrait trait,
  bool isUsable = false,
  bool canUse = true,
  UseRacialTraitInfoCallback? onUseTrait,
  Locale locale = const Locale('fr'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      // `showRacialTraitInfoPanel` lit `AppLocalizations.of(context)!`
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
              onPressed: () => showRacialTraitInfoPanel(
                context,
                trait: trait,
                isUsable: isUsable,
                canUse: canUse,
                onUseTrait: onUseTrait,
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

const _limitedTrait = CharacterRacialTrait(
  name: 'Mains guérisseuses',
  description: 'Vous pouvez soigner.',
  id: 1,
  usesMax: 1,
  usesRemaining: 1,
  restType: 'repos_long',
);

void main() {
  testWidgets(
    'affiche le nom, "DESCRIPTION" et la description, sans "Prérequis" ni '
    '"Obtenue au niveau X"',
    (tester) async {
      await _pumpPanel(
        tester,
        trait: const CharacterRacialTrait(
          name: 'Vision dans le noir',
          description: 'Vous voyez dans le noir jusqu\'à 12 mètres.',
        ),
      );

      expect(find.text('VISION DANS LE NOIR'), findsOneWidget);
      expect(find.text('DESCRIPTION'), findsOneWidget);
      expect(
        find.text('Vous voyez dans le noir jusqu\'à 12 mètres.'),
        findsOneWidget,
      );
      expect(find.textContaining('Prérequis'), findsNothing);
      expect(find.textContaining('Obtenue au niveau'), findsNothing);
    },
  );

  testWidgets('description vide : repli "Description indisponible."', (
    tester,
  ) async {
    await _pumpPanel(
      tester,
      trait: const CharacterRacialTrait(
        name: 'Sans description',
        description: '',
      ),
    );

    expect(find.text('Description indisponible.'), findsOneWidget);
  });

  testWidgets(
    'isUsable faux (trait passif, OU minLevel pas encore atteint) : aucune '
    'ligne "Utilisations", aucun bouton "Utiliser" — même si le trait porte '
    'usesMax/usesRemaining (ne doit JAMAIS fuiter)',
    (tester) async {
      await _pumpPanel(tester, trait: _limitedTrait);

      expect(find.textContaining('Utilisations'), findsNothing);
      expect(primarySheetButton(), findsNothing);
    },
  );

  testWidgets(
    'isUsable vrai : compteur formaté littéralement, bouton "Utiliser" '
    'délègue à onUseTrait',
    (tester) async {
      var used = false;
      await _pumpPanel(
        tester,
        trait: _limitedTrait,
        isUsable: true,
        onUseTrait: () => used = true,
      );

      expect(find.text('Utilisations'), findsOneWidget);
      expect(find.text('1 / 1 · repos long'), findsOneWidget);

      await tester.tap(primarySheetButton('UTILISER'));
      await tester.pumpAndSettle();

      expect(used, isTrue);
    },
  );

  testWidgets(
    'isUsable vrai, trait épuisé (usesRemaining 0) : bouton "Utiliser" '
    'désactivé',
    (tester) async {
      await _pumpPanel(
        tester,
        trait: _limitedTrait.copyWithUsesRemaining(0),
        isUsable: true,
      );

      final button = tester.widget<SheetButton>(primarySheetButton());
      expect(button.onPressed, isNull);
    },
  );

  testWidgets(
    'isUsable vrai, canUse faux (écriture en cours côté fiche) : bouton '
    '"Utiliser" désactivé même si des usages restent',
    (tester) async {
      await _pumpPanel(
        tester,
        trait: _limitedTrait,
        isUsable: true,
        canUse: false,
      );

      final button = tester.widget<SheetButton>(primarySheetButton());
      expect(button.onPressed, isNull);
    },
  );

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement.
    testWidgets('"DESCRIPTION" et repli en anglais', (tester) async {
      await _pumpPanel(
        tester,
        trait: const CharacterRacialTrait(
          name: 'Sans description',
          description: '',
        ),
        locale: const Locale('en'),
      );

      expect(find.text('DESCRIPTION'), findsOneWidget);
      expect(find.text('Description unavailable.'), findsOneWidget);
    });
  });
}
