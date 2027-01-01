// Garde-fou du ticket Project #7 #419 : un nouvel écran traite les barres du
// système. Son contrôle complet se fait dans `system_bars_screens_test.dart`.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Ce qui place le dernier élément au-dessus de la barre de navigation.
final _margin = RegExp(
  r'SafeArea\(|\.aboveNavigationBar\(|bottomNavigationBar:|CreationStepBody\(',
);

/// Ce qui rend les icônes de la barre d'état lisibles.
final _style = RegExp(r'WoodHeaderColumn\(|SceneScaffold\(|SystemBars\.');

/// Écrans dont la marge est ailleurs.
const _marginElsewhere = {
  // Définition de la scène : la marge revient à ses écrans.
  'lib/core/widgets/scene_scaffold.dart',
  // Cadre transparent : la marge est celle de `SheetWindow`.
  'lib/core/widgets/sync_alerts_sheet.dart',
  // Marge dans `character_story_tab_body.dart`.
  'lib/features/characters/presentation/widgets/character_story_screen.dart',
  // Logo centré, rien en bas.
  'lib/features/splash/presentation/splash_screen.dart',
};

/// Écrans sans bandeau ni scène.
const _styleElsewhere = {
  // Fenêtre basse : les barres restent celles de la page et de `SheetWindow`.
  'lib/core/widgets/sync_alerts_sheet.dart',
};

/// Code des fichiers de `lib/` qui posent un `Scaffold`, sans commentaires.
Map<String, String> _screens() {
  final scaffold = RegExp(r'\b(Scene)?Scaffold\(');
  return {
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        if (_code(file) case final code when scaffold.hasMatch(code))
          file.path.replaceAll(r'\', '/'): code,
  };
}

String _code(File file) => file
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

void main() {
  final screens = _screens();

  Set<String> missing(RegExp wanted) => {
    for (final MapEntry(key: path, value: code) in screens.entries)
      if (!wanted.hasMatch(code)) path,
  };

  test('le dernier élément de chaque écran tient compte de la barre de '
      'navigation', () {
    expect(
      missing(_margin),
      _marginElsewhere,
      reason: '`aboveNavigationBar`, `SafeArea` ou une barre d\'onglets',
    );
  });

  test('chaque écran pose la couleur des icônes de la barre d\'état', () {
    expect(
      missing(_style),
      _styleElsewhere,
      reason: '`WoodHeaderColumn`, `SceneScaffold` ou `SystemBars`',
    );
  });

  test('aucun style de barre posé hors de `SystemBars`', () {
    final direct = RegExp(
      r'SystemUiOverlayStyle|setSystemUIOverlayStyle|systemOverlayStyle',
    );
    expect(
      {
        for (final file in Directory('lib').listSync(recursive: true))
          if (file is File && file.path.endsWith('.dart'))
            if (direct.hasMatch(_code(file))) file.path.replaceAll(r'\', '/'),
      },
      {'lib/core/widgets/system_bars.dart'},
    );
  });
}
