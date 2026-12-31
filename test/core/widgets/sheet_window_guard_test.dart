// Garde-fou du ticket Project #7 #418 (§ 1.9 de la spec) : toute fenêtre basse
// passe par `showSheetWindow` et `SheetWindow`.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _characters = 'lib/features/characters/presentation/widgets';

/// Les 4 fenêtres de dé, refaites par #429 et #430.
const _dice = [
  '$_characters/damage_roll_sheet.dart',
  '$_characters/dice_roll_sheet.dart',
  '$_characters/free_dice_roll_sheet.dart',
  '$_characters/weapon_attack_sheet.dart',
];

const _diceHeader = '$_characters/dice/dice_sheet_header_bar.dart';

/// Usages de [name] par fichier de `lib/`, commentaires exclus.
Map<String, int> _usages(String name) {
  final word = RegExp('\\b$name\\b');
  return {
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        if (_countIn(file, word) case final count when count > 0)
          file.path.replaceAll(r'\', '/'): count,
  };
}

int _countIn(File file, RegExp word) => file
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .expand(word.allMatches)
    .length;

void main() {
  test('`showModalBottomSheet` : le cadre et les 4 fenêtres de dé', () {
    expect(_usages('showModalBottomSheet'), {
      'lib/core/widgets/sheet_window.dart': 1,
      for (final path in _dice) path: 1,
    }, reason: 'fenêtre basse : `showSheetWindow` et `SheetWindow`');
  });

  test('`DiceSheetHeaderBar` : réservée aux 4 fenêtres de dé', () {
    expect(
      _usages('DiceSheetHeaderBar').keys.toSet()..remove(_diceHeader),
      _dice.toSet(),
      reason: 'ailleurs, le titre est celui de `SheetWindow`',
    );
  });
}
