// Les 4 fenêtres de dé bord à bord (ticket Project #7 #419) : fond jusqu'au bas
// de l'écran, contenu au-dessus de la barre de navigation, icônes lisibles.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/scene_scaffold.dart';
import 'package:personnages/features/characters/domain/dice_roller.dart';
import 'package:personnages/features/characters/domain/weapon_attack_calculator.dart';
import 'package:personnages/features/characters/presentation/widgets/damage_roll_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/dice_sheet_frame.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/dice_sheet_header_bar.dart';
import 'package:personnages/features/characters/presentation/widgets/dice_roll_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/free_dice_roll_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/weapon_attack_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../../../../../core/widgets/display_scale_helpers.dart';
import '../../../../../support/system_bar_checks.dart';

void main() {
  setUpAll(loadAppFonts);

  /// Ouvre [open] sur une scène, aux icônes claires.
  Future<void> pumpSheet(
    WidgetTester tester,
    Future<void> Function(BuildContext context) open,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: SceneScaffold(
          body: Center(
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () => open(context),
                child: const Text('ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await settle(tester);
    expect(sentIcons(), lightIcons);
    await tester.tap(find.text('ouvrir'));
    await tester.pump();
    // Ouverture, puis dé lancé à l'ouverture.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 3));
    await settle(tester);
  }

  final sheets = <String, Future<void> Function(BuildContext)>{
    'dé libre': showFreeDiceRollSheet,
    'jet de d20': (context) =>
        showDiceRollSheet(context, label: 'DISCRÉTION', modifier: 3),
    'attaque': (context) => showWeaponAttackSheet(
      context,
      weaponName: 'Épée longue',
      stats: const WeaponAttackStats(attackBonus: 5, damageModifier: 3),
    ),
    'dégâts': (context) => showDamageRollSheet(
      context,
      label: 'ÉPÉE LONGUE',
      rolls: const [DamageRollSpec(count: 8, sides: 6)],
      floorTotalAtZero: true,
    ),
  };
  for (final MapEntry(key: name, value: open) in sheets.entries) {
    testWidgets(name, (tester) async {
      useSystemBars(tester, bottom: 24);
      await pumpSheet(tester, open);
      await expectSystemBars(tester, icons: woodHeaderIcons);
      expect(
        tester.getRect(find.byType(DiceSheetFrame)).bottom,
        844,
        reason: 'fond jusqu\'au bas de l\'écran',
      );

      Navigator.of(tester.element(find.byType(DiceSheetFrame))).pop();
      await settle(tester);
      expect(sentIcons(), lightIcons);
    });
  }

  testWidgets('dé libre sur un petit écran : sous la barre d\'état', (
    tester,
  ) async {
    useSystemBars(tester, bottom: 48, size: const Size(360, 640));
    await pumpSheet(tester, showFreeDiceRollSheet);
    expect(
      tester.getRect(find.byType(DiceSheetHeaderBar)).top,
      greaterThanOrEqualTo(47),
    );
    await expectSystemBars(
      tester,
      icons: woodHeaderIcons,
      size: const Size(360, 640),
    );
  });
}
