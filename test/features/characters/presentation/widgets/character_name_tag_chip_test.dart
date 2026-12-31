// Tests de widget du chip `CharacterNameTagChip` — voir sa doc de classe
// pour le paramètre `onTap` optionnel (maîtrises d'armes et d'armures), qui ne
// change pas le rendu des usages sans `onTap`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/features/characters/presentation/widgets/character_name_tag_chip.dart';
import 'package:personnages/features/characters/presentation/widgets/character_proficiencies_card.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../core/widgets/display_scale_helpers.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget chip, {
  Locale locale = const Locale('fr'),
}) {
  return tester.pumpWidget(
    MaterialApp(
      // `CharacterNameTagChip` lit `AppLocalizations.of(context)!` quand
      // `onTap` est fourni (chantier "traduction de l'app" Phase B, lot
      // "Characters — liste") : sans ces delegates, l'appel renverrait
      // `null` et le `!` planterait. `fr` par défaut, `en` passé
      // explicitement par le groupe "locale anglaise" plus bas.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Thème réel : son interligne par défaut change la hauteur des textes.
      theme: AppTheme.light,
      locale: locale,
      home: Scaffold(body: chip),
    ),
  );
}

void main() {
  testWidgets('sans onTap : aucune zone de tap/sémantique bouton ajoutée '
      '(comportement existant inchangé)', (tester) async {
    await _pump(tester, const CharacterNameTagChip(name: 'légère'));

    expect(find.text('légère'), findsOneWidget);
    // Pas de zone de tap ajoutée (le `Material` ambiant du `Scaffold` ne
    // compte pas) : aucun `InkWell` ne doit entourer le chip.
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('avec onTap : enveloppé dans Material/InkWell, ripple au tap', (
    tester,
  ) async {
    var tapped = 0;
    await _pump(
      tester,
      CharacterNameTagChip(name: 'courantes', onTap: () => tapped++),
    );

    expect(find.byType(InkWell), findsOneWidget);
    await tester.tap(find.text('courantes'));
    expect(tapped, 1);
  });

  group('T13 (ticket #416) : zone de tap de 44 sans agrandir la puce', () {
    setUpAll(loadAppFonts);

    testWidgets('dessin d\'environ 20 de haut, avec ou sans onTap', (
      tester,
    ) async {
      for (final onTap in [null, () {}]) {
        await _pump(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: CharacterNameTagChip(name: 'légère', onTap: onTap),
          ),
        );
        final size = tester.getSize(find.byType(CharacterNameTagChip));
        expect(size.height, closeTo(20, 1));
        // Texte + 8 de padding et 1 de bordure de chaque côté.
        final text = tester.getSize(find.text('légère'));
        expect(size.width, closeTo(text.width + 18, 0.01));
      }
    });

    testWidgets('dans la carte des maîtrises, un tap à 10 dp au-dessus et '
        'au-dessous d\'une puce ouvre son détail', (tester) async {
      final opened = <String>[];
      await _pump(
        tester,
        CharacterProficienciesCard(
          armorNames: const ['légère', 'intermédiaire', 'boucliers'],
          weaponNames: const [],
          toolNames: const [],
          onTapArmor: opened.add,
          onTapWeapon: opened.add,
        ),
      );

      for (final (name, label) in [
        ('légère', 'Légère'),
        ('intermédiaire', 'Intermédiaire'),
        ('boucliers', 'Boucliers'),
      ]) {
        final chip = tester.getRect(
          find.widgetWithText(CharacterNameTagChip, label),
        );
        await tester.tapAt(chip.topCenter - const Offset(0, 10));
        await tester.tapAt(chip.bottomCenter + const Offset(0, 10));
        expect(opened, [name, name]);
        opened.clear();
      }
    });

    testWidgets('entre deux lignes de la carte des maîtrises (13 dp), la puce '
        'la plus proche s\'ouvre, sans zone morte', (tester) async {
      final opened = <String>[];
      await _pump(
        tester,
        CharacterProficienciesCard(
          armorNames: const ['légère'],
          weaponNames: const ['courantes'],
          toolNames: const [],
          onTapArmor: opened.add,
          onTapWeapon: opened.add,
        ),
      );
      final above = tester.getRect(
        find.widgetWithText(CharacterNameTagChip, 'Légère'),
      );
      final below = tester.getRect(
        find.widgetWithText(CharacterNameTagChip, 'Courantes'),
      );
      expect(below.top - above.bottom, closeTo(13, 0.01));
      // À égale distance des deux centres, en largeur.
      final x = (above.center.dx + below.center.dx) / 2;

      for (final (dy, name) in [
        (1.0, 'légère'),
        (6.0, 'légère'),
        (7.0, 'courantes'),
        (12.0, 'courantes'),
      ]) {
        await tester.tapAt(Offset(x, above.bottom + dy));
        expect(opened, [name], reason: '$dy');
        opened.clear();
      }
    });
  });

  testWidgets('avec onTap : sémantique bouton avec le libellé attendu', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, CharacterNameTagChip(name: 'boucliers', onTap: () {}));

    expect(
      tester.getSemantics(find.bySemanticsLabel('boucliers, voir le détail')),
      matchesSemantics(
        isButton: true,
        hasTapAction: true,
        label: 'boucliers, voir le détail',
      ),
    );
    handle.dispose();
  });

  group('locale anglaise', () {
    // Même rationale que `login_screen_test.dart`/`profile_screen_test.dart`
    // (chantier "traduction de l'app" Phase B) : vérifie qu'un texte anglais
    // s'affiche réellement, pas seulement que le widget ne plante pas.
    testWidgets('sémantique bouton avec le libellé attendu en anglais', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pump(
        tester,
        CharacterNameTagChip(name: 'boucliers', onTap: () {}),
        locale: const Locale('en'),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('boucliers, view details')),
        matchesSemantics(
          isButton: true,
          hasTapAction: true,
          label: 'boucliers, view details',
        ),
      );
      handle.dispose();
    });
  });
}
