// Tests de widget du panneau d'information d'un sort a l'etape 6/9 "Sorts"
// de l'assistant de creation (presentation/widgets/spell_option_info_sheet
// .dart), ouvert depuis le bouton (i) de chaque sort -- jusqu'ici sans
// couverture de test, voir le ticket Project #7 "Sorts de reaction :
// afficher le declencheur" (docs/spec-declencheur-reaction.md), dont la
// ligne conditionnelle "Declencheur" est le principal objet de ce fichier.
//
// Meme patron que spell_info_panel_test.dart : le panneau est ouvert depuis
// un Builder minimal, lecture seule (aucun callback a enregistrer).
//
// Sous-titre : contrairement au panneau "Infos" de la fiche personnage
// (SpellSubtitleFormatter, "Ecole . Niveau N"), ce panneau construit son
// propre libelle localement ("Sort de niveau N . Ecole" / "Sort mineur .
// Ecole"), ordre et formulation differents -- verifie tel quel, pas par
// hypothese de reutilisation du meme formatteur.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/spell_option.dart';
import 'package:personnages/features/character_creation/presentation/widgets/spell_option_info_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

const _fireball = SpellOption(
  id: 1,
  name: 'Boule de feu',
  level: 3,
  school: 'Évocation',
  castingTime: '1 action',
  range: '45 mètres',
  components: {
    'verbal': true,
    'somatic': true,
    'material': true,
    'material_desc': 'du guano',
  },
  duration: 'Instantanée',
  concentration: false,
  description: 'Une sphère de feu explose.',
);

const _cantrip = SpellOption(
  id: 2,
  name: 'Lumière',
  level: 0,
  school: '',
  castingTime: '1 action',
);

void main() {
  Future<void> pumpSheet(
    WidgetTester tester, {
    required SpellOption spell,
    Locale locale = const Locale('fr'),
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () =>
                    showSpellOptionInfoSheet(context, spell: spell),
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
    'affiche le nom en majuscules, la meta (ecole, niveau) et le detail '
    'technique complet',
    (tester) async {
      await pumpSheet(tester, spell: _fireball);

      expect(find.text('BOULE DE FEU'), findsOneWidget);
      expect(find.text('Sort de niveau 3 · Évocation'), findsOneWidget);
      expect(find.text("Temps d'incantation"), findsOneWidget);
      expect(find.text('1 action'), findsOneWidget);
      expect(find.text('Portée'), findsOneWidget);
      expect(find.text('45 mètres'), findsOneWidget);
      expect(find.text('Composantes'), findsOneWidget);
      expect(find.text('V, S, M — du guano'), findsOneWidget);
      expect(find.text('Durée'), findsOneWidget);
      expect(find.text('Instantanée'), findsOneWidget);
      expect(find.text('Concentration'), findsOneWidget);
      expect(find.text('Non'), findsOneWidget);
      expect(find.text('DESCRIPTION'), findsOneWidget);
      expect(find.text('Une sphère de feu explose.'), findsOneWidget);
    },
  );

  testWidgets('sort mineur (niveau 0) sans ecole : "Sort mineur" seul, sans '
      'separateur, et "Concentration" affiche "Oui" si concentration=true', (
    tester,
  ) async {
    const concentrationCantrip = SpellOption(
      id: 3,
      name: 'Lumières dansantes',
      level: 0,
      school: '',
      castingTime: '1 action',
      concentration: true,
    );
    await pumpSheet(tester, spell: concentrationCantrip);

    expect(find.text('Sort mineur'), findsOneWidget);
    expect(find.textContaining('·'), findsNothing);
    expect(find.text('Oui'), findsOneWidget);
  });

  testWidgets('description vide : message de repli "Description '
      'indisponible."', (tester) async {
    await pumpSheet(tester, spell: _cantrip);

    expect(find.text('Description indisponible.'), findsOneWidget);
  });

  group('déclencheur d\'un sort de réaction (reactionTrigger)', () {
    const shieldTrigger =
        'que vous prenez quand vous êtes touché par une attaque ou visé '
        'par le sort Trait de feu';

    const reactionSpell = SpellOption(
      id: 10,
      name: 'Bouclier',
      level: 1,
      school: 'Abjuration',
      castingTime: '1 réaction',
      range: 'Personnelle',
      reactionTrigger: shieldTrigger,
    );

    const noTriggerSpell = SpellOption(
      id: 11,
      name: 'Projectile magique',
      level: 1,
      school: 'Évocation',
      castingTime: '1 action',
      range: '36 mètres',
    );

    const emptyTriggerSpell = SpellOption(
      id: 12,
      name: 'Projectile magique',
      level: 1,
      school: 'Évocation',
      castingTime: '1 action',
      range: '36 mètres',
      reactionTrigger: '',
    );

    testWidgets(
      'reactionTrigger renseigné : ligne "Déclencheur" affichée avec sa '
      'valeur, entre "Temps d\'incantation" et "Portée"',
      (tester) async {
        await pumpSheet(tester, spell: reactionSpell);

        expect(find.text('Déclencheur'), findsOneWidget);
        expect(find.text(shieldTrigger), findsOneWidget);

        final castingTimeTop = tester
            .getRect(find.text("Temps d'incantation"))
            .top;
        final triggerTop = tester.getRect(find.text('Déclencheur')).top;
        final rangeTop = tester.getRect(find.text('Portée')).top;
        expect(
          triggerTop,
          greaterThan(castingTimeTop),
          reason: '"Déclencheur" doit suivre "Temps d\'incantation"',
        );
        expect(
          triggerTop,
          lessThan(rangeTop),
          reason: '"Déclencheur" doit précéder "Portée"',
        );
      },
    );

    testWidgets(
      'reactionTrigger null : aucune ligne "Déclencheur", jamais de texte '
      '"Non renseigné" ni le tiret cadratin de repli d\'une valeur vide',
      (tester) async {
        await pumpSheet(tester, spell: noTriggerSpell);

        expect(find.text('Déclencheur'), findsNothing);
        expect(find.textContaining('Non renseigné'), findsNothing);
        expect(find.text("Temps d'incantation"), findsOneWidget);
        expect(find.text('Portée'), findsOneWidget);
      },
    );

    testWidgets(
      'reactionTrigger vide (chaîne vide) : traité comme absent, aucune '
      'ligne "Déclencheur"',
      (tester) async {
        await pumpSheet(tester, spell: emptyTriggerSpell);

        expect(find.text('Déclencheur'), findsNothing);
      },
    );

    testWidgets('locale anglaise : libellé "Trigger"', (tester) async {
      await pumpSheet(
        tester,
        spell: reactionSpell,
        locale: const Locale('en'),
      );

      expect(find.text('Trigger'), findsOneWidget);
      expect(find.text(shieldTrigger), findsOneWidget);
    });
  });
}
