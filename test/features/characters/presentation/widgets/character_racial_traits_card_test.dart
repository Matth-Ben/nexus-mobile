// Tests de widget de `CharacterRacialTraitsCard` — voir sa documentation de
// classe. Même approche que `character_class_features_card_test.dart` : un
// simple `MaterialApp(home: ...)` suffit (pas de Riverpod, pas de réseau).
//
// Ticket Project #7 #373 ("Fiche V3", suivi d'usage limité par repos pour
// les traits raciaux) : cette carte ne résout plus elle-même la décision
// "toujours Passive" — elle affiche un compteur + bouton "Utiliser" pour
// tout trait dont `CharacterRacialTrait.isUsableAtLevel(characterLevel)` est
// vrai (résolution faite en amont, voir `character_detail_row_mapper.dart`),
// et reste "Passive" sinon (trait réellement passif, OU trait à usage
// limité pas encore atteint par niveau). Les cas Aasimar ("Mains
// guérisseuses"/"Révélation céleste") reproduisent le seed réel.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/features/characters/domain/racial_spell_badge_catalog.dart';
import 'package:personnages/features/characters/domain/character_racial_trait.dart';
import 'package:personnages/features/characters/presentation/widgets/character_racial_traits_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../support/sheet_button_finders.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('fr'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      // `CharacterRacialTraitsCard` lit `AppLocalizations.of(context)!`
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
  testWidgets('affiche une ligne par trait, dans l\'ordre reçu (PAS de tri '
      'alphabétique) — chacune porte le libellé "Passive"', (tester) async {
    await _pump(
      tester,
      const CharacterRacialTraitsCard(
        characterLevel: 1,
        traits: [
          CharacterRacialTrait(
            name: 'Vision dans le noir',
            description: '12 mètres.',
          ),
          CharacterRacialTrait(
            name: 'Ancêtre draconique',
            description: 'Choisissez un type de dégâts.',
          ),
        ],
      ),
    );

    expect(find.text('TRAITS RACIAUX'), findsOneWidget);
    expect(find.text('Vision dans le noir'), findsOneWidget);
    expect(find.text('Ancêtre draconique'), findsOneWidget);
    expect(find.text('Passive'), findsNWidgets(2));

    final traitAY = tester.getTopLeft(find.text('Vision dans le noir')).dy;
    final traitBY = tester.getTopLeft(find.text('Ancêtre draconique')).dy;
    expect(traitAY, lessThan(traitBY));
  });

  testWidgets(
    'un trait sans correspondance dans race_trait_limited_uses (immense '
    'majorité, ex. Poussée d\'adrénaline de l\'Orc, pas sur le seed réel) '
    'affiche "Passive", sans compteur ni bouton "Utiliser"',
    (tester) async {
      await _pump(
        tester,
        const CharacterRacialTraitsCard(
          characterLevel: 1,
          traits: [
            CharacterRacialTrait(
              name: 'Poussée d\'adrénaline',
              description:
                  'Une fois par repos long, en tant qu\'action '
                  'bonus...',
            ),
          ],
        ),
      );

      expect(find.text('Passive'), findsOneWidget);
      expect(find.textContaining('/'), findsNothing);
    },
  );

  group('suivi d\'usage limité par repos (ticket Project #7 #373, seed réel '
      'Aasimar)', () {
    testWidgets(
      '"Mains guérisseuses" (minLevel nul, disponible dès le niveau 1) : '
      'compteur de pastilles affiché au lieu de "Passive"',
      (tester) async {
        await _pump(
          tester,
          const CharacterRacialTraitsCard(
            characterLevel: 1,
            traits: [
              CharacterRacialTrait(
                name: 'Mains guérisseuses',
                description: 'Vous pouvez soigner.',
                id: 1,
                usesMax: 1,
                usesRemaining: 1,
                restType: 'repos_long',
              ),
            ],
          ),
        );

        expect(find.text('Passive'), findsNothing);
        expect(find.text('Mains guérisseuses'), findsOneWidget);
      },
    );

    testWidgets('"Révélation céleste" (minLevel 3) à un niveau 1-2 : reste '
        'EXACTEMENT un trait passif — "Passive", AUCUN compteur, AUCUN '
        'bouton "Utiliser" visible au panneau "Infos"', (tester) async {
      await _pump(
        tester,
        const CharacterRacialTraitsCard(
          characterLevel: 2,
          traits: [
            CharacterRacialTrait(
              name: 'Révélation céleste',
              description: 'À partir du niveau 3...',
              id: 2,
              usesMax: 1,
              usesRemaining: 1,
              restType: 'repos_long',
              minLevel: 3,
            ),
          ],
        ),
      );

      expect(find.text('Passive'), findsOneWidget);
      expect(find.textContaining('/'), findsNothing);

      await tester.tap(find.text('Révélation céleste'));
      await tester.pumpAndSettle();

      expect(find.text('UTILISER'), findsNothing);
      expect(find.textContaining('Utilisations'), findsNothing);
    });

    testWidgets(
      '"Révélation céleste" (minLevel 3) à partir du niveau 3 : compteur '
      'affiché, panneau "Infos" porte le bouton "Utiliser"',
      (tester) async {
        await _pump(
          tester,
          const CharacterRacialTraitsCard(
            characterLevel: 3,
            traits: [
              CharacterRacialTrait(
                name: 'Révélation céleste',
                description: 'À partir du niveau 3...',
                id: 2,
                usesMax: 1,
                usesRemaining: 1,
                restType: 'repos_long',
                minLevel: 3,
              ),
            ],
          ),
        );

        expect(find.text('Passive'), findsNothing);

        await tester.tap(find.text('Révélation céleste'));
        await tester.pumpAndSettle();

        expect(find.text('UTILISER'), findsOneWidget);
      },
    );

    testWidgets(
      'trait épuisé (usesRemaining 0) : badge "Épuisée" affiché, bouton '
      '"Utiliser" désactivé au panneau "Infos"',
      (tester) async {
        await _pump(
          tester,
          const CharacterRacialTraitsCard(
            characterLevel: 1,
            traits: [
              CharacterRacialTrait(
                name: 'Mains guérisseuses',
                description: 'Vous pouvez soigner.',
                id: 1,
                usesMax: 1,
                usesRemaining: 0,
                restType: 'repos_long',
              ),
            ],
          ),
        );

        expect(find.text('Épuisée'), findsOneWidget);

        await tester.tap(find.text('Mains guérisseuses'));
        await tester.pumpAndSettle();

        final button = tester.widget<SheetButton>(primarySheetButton());
        expect(button.onPressed, isNull);
      },
    );

    testWidgets(
      'tap "Utiliser" au panneau "Infos" déclenche onUseTrait avec le '
      'trait concerné',
      (tester) async {
        CharacterRacialTrait? used;
        await _pump(
          tester,
          CharacterRacialTraitsCard(
            characterLevel: 1,
            traits: const [
              CharacterRacialTrait(
                name: 'Mains guérisseuses',
                description: 'Vous pouvez soigner.',
                id: 1,
                usesMax: 1,
                usesRemaining: 1,
                restType: 'repos_long',
              ),
            ],
            onUseTrait: (trait) => used = trait,
          ),
        );

        await tester.tap(find.text('Mains guérisseuses'));
        await tester.pumpAndSettle();
        await tester.tap(primarySheetButton('UTILISER'));
        await tester.pumpAndSettle();

        expect(used?.id, 1);
        expect(used?.name, 'Mains guérisseuses');
      },
    );

    testWidgets(
      'actionsDisabled désactive le bouton "Utiliser" au panneau "Infos"',
      (tester) async {
        await _pump(
          tester,
          const CharacterRacialTraitsCard(
            characterLevel: 1,
            traits: [
              CharacterRacialTrait(
                name: 'Mains guérisseuses',
                description: 'Vous pouvez soigner.',
                id: 1,
                usesMax: 1,
                usesRemaining: 1,
                restType: 'repos_long',
              ),
            ],
            actionsDisabled: true,
          ),
        );

        await tester.tap(find.text('Mains guérisseuses'));
        await tester.pumpAndSettle();

        final button = tester.widget<SheetButton>(primarySheetButton());
        expect(button.onPressed, isNull);
      },
    );
  });

  testWidgets('taper un trait ouvre le panneau "Infos" (SheetHeaderBar + '
      'description), SANS ligne "Prérequis" ni "Obtenue au niveau X"', (
    tester,
  ) async {
    await _pump(
      tester,
      const CharacterRacialTraitsCard(
        characterLevel: 1,
        traits: [
          CharacterRacialTrait(
            name: 'Vision dans le noir',
            description: 'Vous voyez dans le noir jusqu\'à 12 mètres.',
          ),
        ],
      ),
    );

    await tester.tap(find.text('Vision dans le noir'));
    await tester.pumpAndSettle();

    expect(find.text('VISION DANS LE NOIR'), findsOneWidget);
    expect(find.text('DESCRIPTION'), findsOneWidget);
    expect(
      find.text('Vous voyez dans le noir jusqu\'à 12 mètres.'),
      findsOneWidget,
    );
    expect(find.textContaining('Prérequis'), findsNothing);
    expect(find.textContaining('Obtenue au niveau'), findsNothing);
    expect(find.text('UTILISER'), findsNothing);
  });

  group('badge violet "Sort(s) : ..." (ticket Project #7 #371, état 3 de la '
      'matrice)', () {
    testWidgets('Tieffelin (raceId 9), trait "Legs infernal" : badge "Sort : '
        'Thaumaturgie"', (tester) async {
      await _pump(
        tester,
        const CharacterRacialTraitsCard(
          raceId: 9,
          characterLevel: 1,
          // Ticket Nexus #384 : le badge 2014 est lu sur la fiche.
          sheetInnateSpells: [
            RacialSpellBadgeSpellRef(name: 'Thaumaturgie', characterLevel: 0),
          ],
          traits: [
            CharacterRacialTrait(
              name: 'Legs infernal',
              description: 'Tu connais le sort Thaumaturgie.',
            ),
          ],
        ),
      );

      expect(find.text('Sort : Thaumaturgie'), findsOneWidget);
    });

    testWidgets(
      'Elfe noir (Drow, raceId 2), trait "Magie féerique drow" : le badge '
      'varie selon le niveau du personnage (correctif ticket #371 — avant '
      'ce correctif, characterLevel ne servait qu\'au tri, jamais à '
      'exclure un sort pas encore acquis, angle mort signalé par '
      'code-reviewer) — niveau 1 : badge singulier "Sort : Lueurs '
      'dansantes" seul, ni "Feu follet" ni "Ténèbres"',
      (tester) async {
        await _pump(
          tester,
          const CharacterRacialTraitsCard(
            raceId: 2,
            characterLevel: 1,
            traits: [
              CharacterRacialTrait(
                name: 'Magie féerique drow',
                description: 'Tu connais des sorts innés drow.',
              ),
            ],
          ),
        );

        expect(find.text('Sort : Lueurs dansantes'), findsOneWidget);
        expect(find.textContaining('Feu follet'), findsNothing);
        expect(find.textContaining('Ténèbres'), findsNothing);
      },
    );

    testWidgets(
      'Elfe noir (Drow) niveau 3 : badge pluriel "Sorts : Lueurs dansantes, '
      'Feu follet" — "Ténèbres" (niveau 5) pas encore acquis',
      (tester) async {
        await _pump(
          tester,
          const CharacterRacialTraitsCard(
            raceId: 2,
            characterLevel: 3,
            traits: [
              CharacterRacialTrait(
                name: 'Magie féerique drow',
                description: 'Tu connais des sorts innés drow.',
              ),
            ],
          ),
        );

        expect(
          find.text('Sorts : Lueurs dansantes, Feu follet'),
          findsOneWidget,
        );
        expect(find.textContaining('Ténèbres'), findsNothing);
      },
    );

    testWidgets('Elfe noir (Drow) niveau 5 : badge pluriel "Sorts : Lueurs '
        'dansantes, Feu follet, Ténèbres" (D331 docs/dette-technique.md)', (
      tester,
    ) async {
      await _pump(
        tester,
        const CharacterRacialTraitsCard(
          raceId: 2,
          characterLevel: 5,
          traits: [
            CharacterRacialTrait(
              name: 'Magie féerique drow',
              description: 'Tu connais des sorts innés drow.',
            ),
          ],
        ),
      );

      expect(
        find.text('Sorts : Lueurs dansantes, Feu follet, Ténèbres'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Génasi du feu (raceId 23), trait "Atteindre le brasier" niveau 1 : '
      'badge singulier "Sort : Création de flamme" SEUL, jamais "Mains '
      'brûlantes" (niveau 3) par anticipation (correctif ticket #371)',
      (tester) async {
        await _pump(
          tester,
          const CharacterRacialTraitsCard(
            raceId: 23,
            characterLevel: 1,
            traits: [
              CharacterRacialTrait(
                name: 'Atteindre le brasier',
                description: 'Tu connais le sort Création de flamme.',
              ),
            ],
          ),
        );

        expect(find.text('Sort : Création de flamme'), findsOneWidget);
        expect(find.textContaining('Mains brûlantes'), findsNothing);
      },
    );

    testWidgets('Génasi du feu niveau 3 (et au-delà) : badge pluriel "Sorts : '
        'Création de flamme, Mains brûlantes"', (tester) async {
      await _pump(
        tester,
        const CharacterRacialTraitsCard(
          raceId: 23,
          characterLevel: 3,
          traits: [
            CharacterRacialTrait(
              name: 'Atteindre le brasier',
              description: 'Tu connais le sort Création de flamme.',
            ),
          ],
        ),
      );

      expect(
        find.text('Sorts : Création de flamme, Mains brûlantes'),
        findsOneWidget,
      );
    });

    testWidgets('repli silencieux : raceId reconnu (Tieffelin) mais nom de '
        'trait qui ne correspond à aucune règle -> aucun badge, "Passive" '
        'reste affiché normalement', (tester) async {
      await _pump(
        tester,
        const CharacterRacialTraitsCard(
          raceId: 9,
          characterLevel: 20,
          traits: [
            CharacterRacialTrait(
              name: 'Vision dans le noir',
              description: '12 mètres.',
            ),
          ],
        ),
      );

      expect(find.textContaining('Sort'), findsNothing);
      expect(find.text('Passive'), findsOneWidget);
    });

    testWidgets('repli silencieux : raceId nul (race personnalisée) -> '
        'aucun badge même si le nom du trait correspond', (tester) async {
      await _pump(
        tester,
        const CharacterRacialTraitsCard(
          characterLevel: 20,
          traits: [
            CharacterRacialTrait(
              name: 'Legs infernal',
              description: 'Tu connais le sort Thaumaturgie.',
            ),
          ],
        ),
      );

      expect(find.textContaining('Sort'), findsNothing);
    });

    testWidgets('repli silencieux : race hors univers fini (ex. Humain) -> '
        'aucun badge même avec un nom de trait qui correspondrait par '
        'ailleurs à une autre race', (tester) async {
      await _pump(
        tester,
        const CharacterRacialTraitsCard(
          raceId: 1,
          characterLevel: 20,
          traits: [
            CharacterRacialTrait(
              name: 'Legs infernal',
              description: 'Tu connais le sort Thaumaturgie.',
            ),
          ],
        ),
      );

      expect(find.textContaining('Sort'), findsNothing);
    });
  });

  testWidgets('n\'affiche aucune ligne quand traits est vide (appelant '
      'responsable de ne pas monter cette carte, voir '
      'character_skills_tab_body.dart)', (tester) async {
    await _pump(
      tester,
      const CharacterRacialTraitsCard(traits: [], characterLevel: 1),
    );

    expect(find.text('TRAITS RACIAUX'), findsOneWidget);
    expect(find.byType(InkWell), findsNothing);
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement.
    testWidgets('titre, libellé "Passive" et panneau "Infos" en anglais', (
      tester,
    ) async {
      await _pump(
        tester,
        const CharacterRacialTraitsCard(
          characterLevel: 1,
          traits: [
            CharacterRacialTrait(
              name: 'Vision dans le noir',
              description: 'Vous voyez dans le noir jusqu\'à 12 mètres.',
            ),
          ],
        ),
        locale: const Locale('en'),
      );

      expect(find.text('RACIAL TRAITS'), findsOneWidget);
      expect(find.text('Passive'), findsOneWidget);

      await tester.tap(find.text('Vision dans le noir'));
      await tester.pumpAndSettle();

      expect(find.text('DESCRIPTION'), findsOneWidget);
    });
  });
}
