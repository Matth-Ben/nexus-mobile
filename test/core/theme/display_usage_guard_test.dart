// Garde du plafond de la police pixel (chantier D192, PR 2) : tout texte en
// police `AppTypography.display` doit passer par `DisplayText` (qui plafonne
// l'agrandissement du système à x1,3 ou x1,5) ; un `Text` brut en display
// repartirait à x3,0 et casserait les mises en page étroites.
//
// Le test parcourt les sources de `lib/` et exige que chaque appel
// `AppTypography.display(` ou style nommé `AppTypography.pixel…` soit
// l'argument direct d'un `DisplayText(` ou d'un `DisplayText.rich(` (le plus
// proche appel englobant), en ignorant les commentaires et les littéraux de
// chaîne. Un écran ajouté plus tard sans le plafond fait échouer ce test.
//
// Depuis la décision Q1 du 28/12/2026 (« la planche fait foi »,
// `docs/audit-maquettes-fiche-v3.md`, ticket Project #7 #415), les planches
// Fiche V3 fixent les tailles : police pixel à partir de 6,5 px (sous 11 px,
// seulement [AppTypography.smallDisplayFontSizes]), corps à partir de 7 px.
// Et T10 : jamais de police pixel dans un titre de carte ni un badge.

import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_typography.dart';

/// Appel display direct ou style pixel nommé de [AppTypography].
final _displayUsePattern = RegExp(r'AppTypography\.(?:display\(|pixel\w+)');

/// Définition des tokens. Seule justification de son traitement à part :
/// ses `display(`/`body(` (appels nus) et ses getters `pixel…` sont des
/// définitions de styles, pas des usages à plafonner, donc ce fichier est
/// sauté par le contrôle « passe par `DisplayText` ». Ses tailles, elles,
/// sont contrôlées comme partout (appels nus `display(`/`body(` :
/// [displayGuardOffenders]).
const _typographyPath = 'lib/core/theme/app_typography.dart';

/// Composants partagés réservés à la police corps (T10 : « jamais pour les
/// titres de carte ni les badges ») : les fichiers de `lib/core/widgets/`
/// dont le nom contient `badge`, `chip`, `pill` ou `card`. Aucun ne doit
/// contenir `display(`, `AppTypography.pixel…` ni `DisplayText`. Une entrée
/// sans fichier fait échouer le test, et un nouveau fichier de ce motif doit
/// être ajouté ici.
const List<String> _bodyOnlyComponents = [
  'lib/core/widgets/accent_icon_badge.dart',
  'lib/core/widgets/app_brand_badge.dart',
  'lib/core/widgets/currency_picker_chips.dart',
  'lib/core/widgets/dice_type_badge.dart',
  'lib/core/widgets/feat_tag_badge.dart',
  'lib/core/widgets/magic_bonus_badge.dart',
  'lib/core/widgets/modified_badge.dart',
  'lib/core/widgets/not_proficient_badge.dart',
  'lib/core/widgets/pill_filter_chips.dart',
  'lib/core/widgets/settings_list_card.dart',
];

/// Motif des noms de fichiers de [_bodyOnlyComponents].
/// Découpé sur `_` : `dice_type_badge.dart` ou `pill_filter_chips.dart`
/// correspondent, `discard_dialog.dart` ou `backcard.dart` non.
final _bodyOnlyFileName = RegExp(r'(^|/|_)(badge|chip|pill|card)s?(_|\.dart$)');

/// Exceptions au détecteur T10 [findPixelInCardOrBadge] : fichiers qui placent
/// encore un `DisplayText` dans un titre de carte ou un badge (relevé du
/// ticket Project #7 #415), avec le **nombre exact** d'occurrences tolérées.
/// Une occurrence de plus (nouvelle violation dans un fichier listé) ou de
/// moins (violation corrigée : abaisser le compte ou retirer l'entrée) fait
/// échouer le test ([exceptionCountMismatches]). Une seule entrée est
/// permanente (conforme à sa planche) ; chaque entrée temporaire cite le
/// ticket qui la retirera en passant le texte en
/// `AppTypography.cardTitle`/`badge`.
const Map<String, (int, String)> _pixelInCardOrBadgeExceptions = {
  // PERMANENTE (décision du 28/12/2026, ticket #415) : `Connexion.dc.html`
  // dessine ce titre de carte (« ENTRER DANS LA TAVERNE », `_AuthCard`) en
  // police pixel 11 px, et la planche fait foi. Ne pas la retirer.
  'lib/features/auth/presentation/login_screen.dart': (
    1,
    'permanente : Connexion.dc.html, titre de carte en pixel 11 (planche)',
  ),
  // Onglet Perso.
  'lib/features/characters/presentation/widgets/character_pact_weapon_card.dart':
      (1, '#420 (onglet Perso)'),
  // Onglet Apt., volet Compétences.
  'lib/features/characters/presentation/widgets/character_armor_proficiencies_card.dart':
      (1, '#421 (Apt., Compétences)'),
  'lib/features/characters/presentation/widgets/character_languages_card.dart':
      (1, '#421 (Apt., Compétences)'),
  'lib/features/characters/presentation/widgets/character_skills_card.dart': (
    2,
    '#421 (Apt., Compétences : titre et pastille D20)',
  ),
  'lib/features/characters/presentation/widgets/character_tool_proficiencies_card.dart':
      (1, '#421 (Apt., Compétences)'),
  'lib/features/characters/presentation/widgets/character_weapon_proficiencies_card.dart':
      (1, '#421 (Apt., Compétences)'),
  // Onglet Apt., volet Aptitudes.
  'lib/features/characters/presentation/widgets/character_class_choices_card.dart':
      (1, '#422 (Apt., Aptitudes)'),
  'lib/features/characters/presentation/widgets/character_class_features_card.dart':
      (2, '#422 (Apt., Aptitudes : titre et badge de niveau)'),
  'lib/features/characters/presentation/widgets/character_feats_card.dart': (
    1,
    '#422 (Apt., Aptitudes)',
  ),
  'lib/features/characters/presentation/widgets/character_invocations_card.dart':
      (1, '#422 (Apt., Aptitudes)'),
  'lib/features/characters/presentation/widgets/character_race_choices_card.dart':
      (1, '#422 (Apt., Aptitudes)'),
  'lib/features/characters/presentation/widgets/character_racial_traits_card.dart':
      (1, '#422 (Apt., Aptitudes)'),
  // Onglet Sorts.
  'lib/features/characters/presentation/widgets/character_spells_section.dart':
      (1, '#423 (Sorts : badge de ligne)'),
  'lib/features/characters/presentation/widgets/character_spells_tab_body.dart':
      (1, '#423 (Sorts : carte des emplacements)'),
  'lib/features/characters/presentation/widgets/spell_preparation_card.dart': (
    1,
    '#423 (Sorts)',
  ),
  // Onglet Histoire.
  'lib/features/characters/presentation/widgets/character_appearance_card.dart':
      (1, '#426 (Histoire)'),
  'lib/features/characters/presentation/widgets/character_gallery_card.dart': (
    1,
    '#426 (Histoire)',
  ),
  'lib/features/characters/presentation/widgets/character_journal_card.dart': (
    1,
    '#426 (Histoire)',
  ),
  'lib/features/characters/presentation/widgets/character_story_tab_body.dart':
      (1, '#426 (Histoire : cartes de champ)'),
  // Hors Fiche V3 : les planches `Main.dc.html`, `Groupes.dc.html` et
  // `GroupeTableauDeBord.dc.html` dessinent ces badges en Work Sans.
  'lib/features/characters/presentation/widgets/character_card.dart': (
    1,
    '#432 (liste des personnages : badge MORT/INCONSCIENT)',
  ),
  'lib/features/groups/presentation/group_list_screen.dart': (
    1,
    '#432 (groupes : badge TOI)',
  ),
  'lib/features/groups/presentation/widgets/group_members_tab_body.dart': (
    1,
    '#432 (groupes : badge MORT/INCONSCIENT)',
  ),
  'lib/features/groups/presentation/widgets/group_status_badge.dart': (
    1,
    '#432 (groupes : badge de statut)',
  ),
};

/// Liste blanche : fichiers autorisés à appeler `AppTypography.display(` hors
/// d'un `DisplayText`. Toute entrée doit être justifiée ici, et retirée dès
/// qu'elle n'a plus d'usage (le test le vérifie).
///
/// Ne figurent pas ici `app_typography.dart` (sauté, voir [_typographyPath])
/// ni `display_text.dart` (son implémentation, aucun appel : le détecteur ne
/// le voit pas).
const Map<String, String> _allowlist = {
  // Seul reste `elevatedButtonTheme.textStyle` (display 11) : un `ThemeData`
  // ne peut pas plafonner, donc tout `ElevatedButton` reçoit un `DisplayText`
  // control (seul usage : « Réessayer » de `main.dart`). Le `textTheme` et le
  // dialogue sont en corps depuis la PR 3 (D192) ; `findThemeDisplayLeaks`
  // interdit tout autre display dans ce fichier.
  'lib/core/theme/app_theme.dart': 'textStyle du bouton Material (control)',
  // `_displayWordWidth` : mesure de largeur (TextPainter) pour choisir entre
  // boutons côte à côte et empilés ; aucun texte rendu, donc rien à plafonner.
  'lib/features/xml_import/presentation/xml_import_review_screen.dart':
      'mesure de largeur de mot, aucun rendu',
};

/// Retire commentaires et littéraux de chaîne en conservant la position des
/// caractères (remplacés par des espaces) pour que les index restent valides.
String _blank(String src) {
  final out = StringBuffer();
  var i = 0;
  while (i < src.length) {
    final c = src[i];
    final next = i + 1 < src.length ? src[i + 1] : '';
    if (c == '/' && next == '/') {
      while (i < src.length && src[i] != '\n') {
        out.write(' ');
        i++;
      }
    } else if (c == '/' && next == '*') {
      while (i < src.length &&
          !(src[i] == '*' && src[i + 1 < src.length ? i + 1 : i] == '/')) {
        out.write(src[i] == '\n' ? '\n' : ' ');
        i++;
      }
      out.write('  ');
      i += 2;
    } else if (c == "'" || c == '"') {
      final triple = src.startsWith(c * 3, i);
      final end = triple ? c * 3 : c;
      out.write(' ' * end.length);
      i += end.length;
      while (i < src.length && !src.startsWith(end, i)) {
        if (src[i] == r'\') {
          out.write('  ');
          i += 2;
          continue;
        }
        if (!triple && src[i] == '\n') break;
        out.write(src[i] == '\n' ? '\n' : ' ');
        i++;
      }
      out.write(' ' * end.length);
      i += end.length;
    } else {
      out.write(c);
      i++;
    }
  }
  return out.toString();
}

/// Nom de l'appel qui englobe directement la position [index] (le plus proche
/// `(` non refermé), ou `null` hors de tout appel.
String? _enclosingCall(String code, int index) {
  var depth = 0;
  for (var i = index - 1; i >= 0; i--) {
    final c = code[i];
    if (c == ')' || c == ']' || c == '}') {
      depth++;
    } else if (c == '(' || c == '[' || c == '{') {
      if (depth == 0) {
        if (c != '(') return null;
        final match = RegExp(r'([A-Za-z_][\w.]*)\s*$')
            .firstMatch(code.substring(0, i));
        return match?.group(1);
      }
      depth--;
    }
  }
  return null;
}

/// Occurrences fautives de [source] (`ligne: contexte`).
List<String> findUncappedDisplayUses(String source) {
  final code = _blank(source);
  final problems = <String>[];
  for (final m in _displayUsePattern.allMatches(code)) {
    final call = _enclosingCall(code, m.start);
    if (call != 'DisplayText' && call != 'DisplayText.rich') {
      final line = '\n'.allMatches(code.substring(0, m.start)).length + 1;
      problems.add('ligne $line (englobé par ${call ?? 'aucun appel'})');
    }
  }
  return problems;
}

int _lineOf(String code, int index) =>
    code.substring(0, index).split('\n').length;

/// Appel `AppTypography.<name>(` (usage), ou appel nu `<name>(` quand
/// [definitions] (dans [_typographyPath], où les styles sont définis).
RegExp _typographyCall(String name, {required bool definitions}) => definitions
    ? RegExp('(?<![\\w.])$name\\(')
    : RegExp('AppTypography\\.$name\\(');

/// Tailles littérales (`fontSize:`) des appels [call] de [code] (déjà passé
/// par [_blank]), avec leur index. Une taille passée par un identifiant est
/// résolue vers `const double id = N;` du même fichier ; sinon ignorée (cas
/// des définitions `display({…})`/`body({…})`, `fontSize: fontSize`).
Iterable<(int, double)> _literalFontSizes(String code, RegExp call) sync* {
  for (final m in call.allMatches(code)) {
    final args = code.substring(m.end, math.min(code.length, m.end + 400));
    final size = RegExp(r'fontSize:\s*([A-Za-z_][\w.]*|\d+(?:\.\d+)?)')
        .firstMatch(args)
        ?.group(1);
    if (size == null) continue;
    var value = double.tryParse(size);
    if (value == null) {
      final decl = RegExp(
        r'(?:const|final) double '
        '${RegExp.escape(size)}'
        r'\s*=\s*(\d+(?:\.\d+)?)',
      ).firstMatch(code);
      value = decl == null ? null : double.parse(decl.group(1)!);
    }
    if (value != null) yield (m.start, value);
  }
}

/// `true` si [size] est une taille de police pixel admise (décision Q1 du
/// 28/12/2026) : au moins [AppTypography.minDisplayFontSize], et sous 11 px
/// uniquement une valeur de [AppTypography.smallDisplayFontSizes].
bool isAllowedDisplayFontSize(double size) =>
    size >= 11 ||
    (size >= AppTypography.minDisplayFontSize &&
        AppTypography.smallDisplayFontSizes.contains(size));

/// Appels display dont la taille littérale n'est pas une taille de planche
/// ([isAllowedDisplayFontSize]). [definitions] : appels nus `display(` des
/// getters de [_typographyPath].
List<String> findTooSmallDisplayUses(
  String source, {
  bool definitions = false,
}) {
  final code = _blank(source);
  return [
    for (final (index, value) in _literalFontSizes(
      code,
      _typographyCall('display', definitions: definitions),
    ))
      if (!isAllowedDisplayFontSize(value))
        'ligne ${_lineOf(code, index)} (fontSize $value px)',
  ];
}

/// Appels corps dont la taille littérale est sous
/// [AppTypography.minBodyFontSize] (7 px, décision Q1 du 28/12/2026).
/// [definitions] : appels nus `body(` des getters de [_typographyPath].
List<String> findTooSmallBodyUses(String source, {bool definitions = false}) {
  final code = _blank(source);
  return [
    for (final (index, value) in _literalFontSizes(
      code,
      _typographyCall('body', definitions: definitions),
    ))
      if (value < AppTypography.minBodyFontSize)
        'ligne ${_lineOf(code, index)} (corps $value px)',
  ];
}

/// Appel englobant [index] : nom et position de sa `(`. Traverse les
/// littéraux de liste (`children: [...]`) mais s'arrête à un bloc `{`
/// (corps de fonction, de `builder`, map) : `null` au-delà.
(String, int)? _enclosingCallThroughLists(String code, int index) {
  var depth = 0;
  for (var i = index - 1; i >= 0; i--) {
    final c = code[i];
    if (c == ')' || c == ']' || c == '}') {
      depth++;
    } else if (c == '(' || c == '[' || c == '{') {
      if (depth == 0) {
        if (c == '{') return null;
        if (c == '[') continue;
        final match = RegExp(r'([A-Za-z_][\w.]*)\s*$')
            .firstMatch(code.substring(0, i));
        if (match == null) return null;
        return (match.group(1)!, match.start);
      }
      depth--;
    }
  }
  return null;
}

/// Nom d'un composant de carte ou de badge (T10).
final _bodyOnlyCallName = RegExp(r'(Badge|Pill|Chip|Card)\w*$');

/// `DisplayText` placés dans un titre de carte ou un badge (T10 : « jamais
/// pour les titres de carte ni les badges ») :
/// - appel englobant (sur deux niveaux) nommé `…Badge`, `…Pill`, `…Chip` ou
///   `…Card` ;
/// - valeur (même imbriquée) d'un argument `title:` d'un appel `…Card` ;
/// - code d'une classe nommée `…Badge`, `…Pill`, `…Chip` ou `…Card` (état
///   `…CardState` compris) : les cartes de la fiche dessinent leur cadre par
///   un `Container` et posent leur titre dans une `Column`, ce que les deux
///   règles précédentes ne voient pas.
List<String> findPixelInCardOrBadge(String source) {
  final code = _blank(source);
  final problems = <String>{};
  final classes = [
    for (final c in RegExp(r'\bclass\s+(\w+)').allMatches(code))
      (c.start, c.group(1)!),
  ];
  for (final m in RegExp(r'\bDisplayText\b').allMatches(code)) {
    final line = _lineOf(code, m.start);
    var position = m.start;
    var found = false;
    for (var level = 0; level < 2; level++) {
      final call = _enclosingCallThroughLists(code, position);
      if (call == null) break;
      if (_bodyOnlyCallName.hasMatch(call.$1)) {
        problems.add('ligne $line (DisplayText dans ${call.$1})');
        found = true;
        break;
      }
      position = call.$2;
    }
    if (found) continue;
    final owner = classes.lastWhere(
      (c) => c.$1 < m.start,
      orElse: () => (-1, ''),
    );
    if (_bodyOnlyCallName.hasMatch(owner.$2)) {
      problems.add('ligne $line (DisplayText dans la classe ${owner.$2})');
    }
  }
  for (final m in RegExp(r'\btitle\s*:').allMatches(code)) {
    final call = _enclosingCall(code, m.start);
    if (call == null || !RegExp(r'Card\w*$').hasMatch(call)) continue;
    var depth = 0;
    var end = m.end;
    for (; end < code.length; end++) {
      final c = code[end];
      if (c == '(' || c == '[' || c == '{') depth++;
      if (c == ')' || c == ']' || c == '}') {
        if (depth == 0) break;
        depth--;
      }
      if (c == ',' && depth == 0) break;
    }
    if (RegExp(r'\bDisplayText\b').hasMatch(code.substring(m.end, end))) {
      problems.add(
        'ligne ${_lineOf(code, m.start)} (DisplayText en title: de $call)',
      );
    }
  }
  return problems.toList();
}

/// Écarts entre les comptes [expected] d'exceptions T10 (chemin → nombre
/// d'occurrences tolérées) et les occurrences [actual] relevées par
/// [findPixelInCardOrBadge] (chemin → messages) : plus d'occurrences que
/// prévu (nouvelle violation, y compris dans un fichier non listé), ou moins
/// (violation corrigée : abaisser le compte ou retirer l'entrée). Chaque
/// message reprend la raison de l'exception ([reasons], ticket compris).
List<String> exceptionCountMismatches(
  Map<String, int> expected,
  Map<String, List<String>> actual, {
  Map<String, String> reasons = const {},
}) {
  final problems = <String>[];
  for (final path in {...expected.keys, ...actual.keys}.toList()..sort()) {
    final want = expected[path] ?? 0;
    final found = actual[path] ?? const <String>[];
    final reason = reasons[path] == null
        ? 'aucune exception'
        : 'exception : ${reasons[path]}';
    if (found.length > want) {
      problems.add(
        '$path : ${found.length} occurrence(s) pour $want tolérée(s) '
        '[$reason], nouvelle violation (${found.join(', ')})',
      );
    } else if (found.length < want) {
      problems.add(
        '$path : ${found.length} occurrence(s) pour $want tolérée(s) '
        "[$reason], abaisser le compte de l'exception ou la retirer",
      );
    }
  }
  return problems;
}

/// Police pixel dans un composant réservé au corps ([_bodyOnlyComponents]).
List<String> findPixelInBodyOnlyComponent(String source) {
  final code = _blank(source);
  return [
    for (final m in RegExp(
      r'\bdisplay\(|AppTypography\.pixel\w+|\bDisplayText\b',
    ).allMatches(code))
      'ligne ${_lineOf(code, m.start)} (${m.group(0)})',
  ];
}

/// Usages du `textTheme` display (titres/boutons du thème Material) hors du
/// thème : ils hériteraient de la police pixel sans `DisplayText`.
List<String> findDisplayTextThemeUses(String source) {
  final code = _blank(source);
  return [
    for (final m in RegExp(
      r'textTheme\s*\.\s*(headlineSmall|titleLarge|titleMedium|labelLarge)',
    ).allMatches(code))
      'ligne ${_lineOf(code, m.start)} (${m.group(0)})',
  ];
}

/// Index de la parenthèse fermante qui correspond à la `(` à [open].
int _matchingParen(String code, int open) {
  var depth = 0;
  for (var i = open; i < code.length; i++) {
    if (code[i] == '(') depth++;
    if (code[i] == ')' && --depth == 0) return i;
  }
  return code.length;
}

/// Styles display tolérés dans le `textTheme` de `app_typography.dart` : le
/// titre d'AppBar, aujourd'hui sans usage.
const allowedDisplayTextThemeStyles = {'titleLarge'};

/// Fuites de police pixel dans le thème Material :
/// - dans le getter `textTheme` de [typographySource] (`app_typography.dart`),
///   tout style autre que [allowedDisplayTextThemeStyles] appelant `display(` ;
/// - dans [themeSource] (`app_theme.dart`), tout `display(` hors de
///   `elevatedButtonTheme` (bouton, plafonné par `DisplayText` control).
List<String> findThemeDisplayLeaks(
  String typographySource,
  String themeSource,
) {
  final problems = <String>[];
  final typo = _blank(typographySource);
  final start = typo.indexOf('TextTheme get textTheme');
  if (start < 0) {
    problems.add('getter textTheme introuvable dans app_typography.dart');
  } else {
    final open = typo.indexOf('TextTheme(', start) + 'TextTheme'.length;
    final body = typo.substring(open, _matchingParen(typo, open));
    for (final m in RegExp(r'(\w+)\s*:\s*display\(').allMatches(body)) {
      if (!allowedDisplayTextThemeStyles.contains(m.group(1))) {
        problems.add('textTheme.${m.group(1)} en police display');
      }
    }
  }
  final theme = _blank(themeSource);
  final button = theme.indexOf('elevatedButtonTheme');
  final buttonEnd = button < 0
      ? -1
      : _matchingParen(theme, theme.indexOf('(', button));
  for (final m in RegExp(r'\bdisplay\(').allMatches(theme)) {
    final inButton = button >= 0 && m.start > button && m.start < buttonEnd;
    if (!inButton) {
      problems.add(
        'app_theme.dart ligne ${_lineOf(theme, m.start)} : display(',
      );
    }
  }
  return problems;
}

/// Normalise un chemin (séparateurs Windows compris) en chemin POSIX.
String normalizeGuardPath(String path) => path.replaceAll(r'\', '/');

/// Écarts d'un fichier : display hors des tailles de planche, corps sous
/// 7 px, et usages du `textTheme` display hors de `lib/core/theme/`
/// (exempté). Dans [_typographyPath], les tailles des définitions de styles
/// (appels nus `display(`/`body(`) sont contrôlées de la même façon.
List<String> displayGuardOffenders(String rawPath, String source) {
  final path = normalizeGuardPath(rawPath);
  final definitions = path == _typographyPath;
  return [
    for (final p in findTooSmallDisplayUses(source, definitions: definitions))
      '$path : $p',
    for (final p in findTooSmallBodyUses(source, definitions: definitions))
      '$path : $p',
    if (!path.startsWith('lib/core/theme/'))
      for (final p in findDisplayTextThemeUses(source)) '$path : $p',
  ];
}

/// Sources Dart de `lib/` hors fichiers générés, chemins POSIX.
Iterable<(String, String)> _libSources() sync* {
  for (final entity in Directory('lib').listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final path = normalizeGuardPath(entity.path);
    if (path.endsWith('.g.dart') || path.endsWith('.freezed.dart')) continue;
    yield (path, entity.readAsStringSync());
  }
}

void main() {
  group('détecteurs de taille et de textTheme', () {
    test('exempte lib/core/theme/ (POSIX et Windows), pas le reste', () {
      const src = 'final s = Theme.of(c).textTheme.titleLarge;';
      expect(
        displayGuardOffenders('lib/core/theme/app_theme.dart', src),
        isEmpty,
      );
      expect(
        displayGuardOffenders(r'lib\core\theme\app_theme.dart', src),
        isEmpty,
      );
      expect(
        displayGuardOffenders('lib/features/x/presentation/y.dart', src),
        hasLength(1),
      );
      expect(
        displayGuardOffenders(r'lib\features\x\y.dart', src),
        hasLength(1),
      );
    });

    test('plancher et tailles de planche de la police pixel (Q1)', () {
      expect(AppTypography.minDisplayFontSize, 6.5);
      for (final size in [6.0, 9.0, 9.5]) {
        expect(isAllowedDisplayFontSize(size), isFalse, reason: '$size px');
      }
      for (final size in [6.5, 7.5, 8.5, 10.0, 11.0]) {
        expect(isAllowedDisplayFontSize(size), isTrue, reason: '$size px');
      }
    });

    test(
      'admet chaque taille de planche sous 11 px, refuse les voisines (Q1)',
      () => expect(
        [
          for (final size in [6.5, 7.0, 7.5, 8.0, 8.5, 9.0, 10.0, 10.5, 13, 34])
            isAllowedDisplayFontSize(size.toDouble()),
        ],
        [true, false, true, true, true, false, true, false, true, true],
      ),
    );

    test(
      'smallDisplayFontSizes reste entre le plancher et 11 px (Q1)',
      () => expect(
        AppTypography.smallDisplayFontSizes.where(
          (s) => s < AppTypography.minDisplayFontSize || s >= 11,
        ),
        isEmpty,
      ),
    );

    test('refuse un display hors des tailles de planche (littéral ou '
        'constante)', () {
      const src = '''
const double _odd = 9.5;
const double _ok = 7.5;
DisplayText('A', style: AppTypography.display(fontSize: 6)),
DisplayText('B', style: AppTypography.display(fontSize: 9)),
DisplayText('C', style: AppTypography.display(fontSize: _odd)),
DisplayText('D', style: AppTypography.display(fontSize: 6.5)),
DisplayText('E', style: AppTypography.display(fontSize: _ok)),
DisplayText('F', style: AppTypography.display(fontSize: 8.5)),
DisplayText('G', style: AppTypography.display(fontSize: 10)),
DisplayText('H', style: AppTypography.display(fontSize: 11)),
''';
      expect(findTooSmallDisplayUses(src), [
        'ligne 3 (fontSize 6.0 px)',
        'ligne 4 (fontSize 9.0 px)',
        'ligne 5 (fontSize 9.5 px)',
      ]);
    });

    test(
      'contrôle aussi les tailles des définitions de app_typography.dart',
      () {
        const src = '''
static TextStyle display({required double fontSize, Color color = c}) {
  return TextStyle(fontFamily: 'PressStart2P', fontSize: fontSize);
}
static TextStyle body({double fontSize = 14}) {
  return TextStyle(fontFamily: 'WorkSans', fontSize: fontSize);
}
static TextStyle get pixelOk => display(fontSize: 6.5, letterSpacing: 0);
static TextStyle get pixelOdd => display(fontSize: 9, letterSpacing: 0);
static TextStyle get bodyOk => body(fontSize: 7);
static TextStyle get bodyTiny => body(fontSize: 6.5);
final s = AppTypography.display(fontSize: 9);
''';
        expect(findTooSmallDisplayUses(src, definitions: true), [
          'ligne 8 (fontSize 9.0 px)',
        ]);
        expect(findTooSmallBodyUses(src, definitions: true), [
          'ligne 10 (corps 6.5 px)',
        ]);
        // Hors définitions, seuls les appels préfixés comptent.
        expect(findTooSmallDisplayUses(src), ['ligne 11 (fontSize 9.0 px)']);
        expect(
          displayGuardOffenders(_typographyPath, src),
          hasLength(2),
          reason: 'app_typography.dart est contrôlé en mode définitions',
        );
      },
    );

    test('refuse un corps sous 7 px (Q1)', () {
      expect(AppTypography.minBodyFontSize, 7);
      const src = '''
const double _tiny = 6.5;
Text('A', style: AppTypography.body(fontSize: 6)),
Text('B', style: AppTypography.body(fontSize: _tiny)),
Text('C', style: AppTypography.body(fontSize: 7)),
Text('D', style: AppTypography.body(fontSize: 8.5)),
Text('E', style: AppTypography.body()),
''';
      expect(findTooSmallBodyUses(src), [
        'ligne 2 (corps 6.0 px)',
        'ligne 3 (corps 6.5 px)',
      ]);
    });

    test('refuse le textTheme display hors thème', () {
      const src = 'final s = Theme.of(context).textTheme.titleLarge;';
      expect(findDisplayTextThemeUses(src), hasLength(1));
      expect(findDisplayTextThemeUses('textTheme.bodyMedium'), isEmpty);
    });
  });

  group('findThemeDisplayLeaks (thème Material)', () {
    String typo(String extra) =>
        '''
static TextTheme get textTheme {
  return TextTheme(
    headlineSmall: body(fontSize: 17),
    titleLarge: display(fontSize: 13),
    labelLarge: body(fontSize: 14),
    $extra
  );
}
''';
    const okTheme = '''
ThemeData(
  textTheme: AppTypography.textTheme,
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(textStyle: AppTypography.display(fontSize: 11)),
  ),
);
''';

    test('accepte titleLarge en display et le bouton', () {
      expect(findThemeDisplayLeaks(typo(''), okTheme), isEmpty);
    });

    test('refuse labelLarge, headlineSmall ou titleMedium en display', () {
      for (final style in ['labelLarge', 'headlineSmall', 'titleMedium']) {
        final src = style == 'titleMedium'
            ? typo('titleMedium: display(fontSize: 11),')
            : typo('').replaceFirst('$style: body(', '$style: display(');
        expect(findThemeDisplayLeaks(src, okTheme), [
          'textTheme.$style en police display',
        ], reason: style);
      }
    });

    test('refuse un display hors du bouton dans app_theme.dart', () {
      const theme = '''
ThemeData(
  textTheme: AppTypography.textTheme.copyWith(
    labelLarge: AppTypography.display(fontSize: 11),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(),
);
''';
      expect(findThemeDisplayLeaks(typo(''), theme), hasLength(1));
    });
  });

  test('le thème Material de lib/core/theme/ ne fuit pas de police pixel', () {
    expect(
      findThemeDisplayLeaks(
        File('lib/core/theme/app_typography.dart').readAsStringSync(),
        File('lib/core/theme/app_theme.dart').readAsStringSync(),
      ),
      isEmpty,
      reason:
          'Le textTheme (hors titleLarge) et app_theme.dart (hors bouton) '
          'doivent rester en police corps : un ThemeData ne peut pas '
          "plafonner l'agrandissement du texte display.",
    );
  });

  group('findUncappedDisplayUses (le détecteur)', () {
    test('accepte le style passé à DisplayText et DisplayText.rich', () {
      const src = '''
DisplayText('A', style: AppTypography.display(fontSize: 11)),
DisplayText.rich(TextSpan(), style: AppTypography.display(fontSize: 11).copyWith(height: 1)),
''';
      expect(findUncappedDisplayUses(src), isEmpty);
    });

    test('refuse un Text brut, une variable et un TextSpan', () {
      const src = '''
Text('A', style: AppTypography.display(fontSize: 11)),
final s = AppTypography.display(fontSize: 11);
DisplayText.rich(TextSpan(style: AppTypography.display(fontSize: 11))),
''';
      expect(findUncappedDisplayUses(src), hasLength(3));
    });

    test('ignore commentaires et chaînes', () {
      const src = '''
// Text(style: AppTypography.display(fontSize: 11))
/// AppTypography.display(
final s = 'AppTypography.display(';
/// [AppTypography.pixelButton]
''';
      expect(findUncappedDisplayUses(src), isEmpty);
    });

    test('traite AppTypography.pixel… comme AppTypography.display(', () {
      const ok = '''
DisplayText('A', style: AppTypography.pixelButton),
DisplayText('B', tier: DisplayTier.control, style: AppTypography.pixelSegment.copyWith(color: c)),
''';
      expect(findUncappedDisplayUses(ok), isEmpty);
      const bad = '''
Text('A', style: AppTypography.pixelHeaderTitle),
final s = AppTypography.pixelTab;
DisplayText.rich(TextSpan(style: AppTypography.pixelDiceValue)),
''';
      expect(findUncappedDisplayUses(bad), hasLength(3));
    });
  });

  group('T10 : jamais de police pixel dans un titre de carte ou un badge', () {
    test('refuse un DisplayText dans un …Badge, …Pill, …Chip ou …Card', () {
      const src = '''
_StatusBadge(child: DisplayText('A', style: s)),
HpPill(child: Padding(padding: p, child: DisplayText('B', style: s))),
Row(children: [ActionChip(label: Center(child: DisplayText('C')))]),
_SpellCard(children: [Row(children: [DisplayText('D')])]),
''';
      expect(findPixelInCardOrBadge(src), hasLength(4));
    });

    test('refuse un DisplayText en title: d\'un …Card, même imbriqué', () {
      const src = '''
SettingsListCard(
  title: Padding(
    padding: p,
    child: Row(children: [Icon(i), Expanded(child: Center(child: DisplayText('T')))]),
  ),
  child: Text('x'),
),
''';
      expect(findPixelInCardOrBadge(src), [
        'ligne 2 (DisplayText en title: de SettingsListCard)',
      ]);
    });

    // Limite connue (D403) : hors d'une classe …Card/…Badge, un DisplayText
    // placé à plus de deux niveaux d'appel d'un `_InfoCard(…)` (hors
    // `title:`) ou dans un bloc `{ … }` (builder) n'est pas vu. Ce test fige
    // ce comportement ; il ne dit pas que ces cas sont conformes à T10.
    test('accepte un DisplayText hors carte/badge ; limite connue (D403) : '
        'plus profond que deux niveaux hors title:, ou dans un builder', () {
      const src = '''
SheetHeaderBar(title: DisplayText('TITRE')),
SegmentedToggle(child: DisplayText('SEG')),
_InfoCard(child: Column(children: [Padding(padding: p, child: Center(child: DisplayText('X')))])),
_FooCard(builder: (c) { return DisplayText('Y'); }),
Text('BadgeCard', style: s),
''';
      expect(findPixelInCardOrBadge(src), isEmpty);
    });

    test('refuse un DisplayText dans le code d\'une classe …Card/…Badge', () {
      const src = '''
class CharacterLanguagesCard extends StatelessWidget {
  Widget build(BuildContext context) {
    return Container(
      child: Column(children: [DisplayText('LANGUES')]),
    );
  }
}
class _LevelBadgeState extends State<_LevelBadge> {
  Widget build(BuildContext context) => Container(child: DisplayText('N1'));
}
class SheetHeader extends StatelessWidget {
  Widget build(BuildContext context) => Container(child: DisplayText('OK'));
}
''';
      expect(findPixelInCardOrBadge(src), [
        'ligne 4 (DisplayText dans la classe CharacterLanguagesCard)',
        'ligne 9 (DisplayText dans la classe _LevelBadgeState)',
      ]);
    });

    test(
      'refuse un DisplayText dans une classe FooBadge, _HpPill ou _D20Chip',
      () => expect(
        findPixelInCardOrBadge('''
class FooBadge extends StatelessWidget {
  Widget build(BuildContext c) => DisplayText('X');
}
class _HpPill extends StatelessWidget {
  Widget build(BuildContext c) => Center(child: DisplayText('31'));
}
class _D20Chip extends StatelessWidget {
  Widget build(BuildContext c) => Row(children: [DisplayText('D20')]);
}
'''),
        [
          'ligne 2 (DisplayText dans la classe FooBadge)',
          'ligne 5 (DisplayText dans la classe _HpPill)',
          'ligne 8 (DisplayText dans la classe _D20Chip)',
        ],
      ),
    );

    test('repère la police pixel dans un composant réservé au corps', () {
      const src = '''
Text('A', style: AppTypography.body(fontSize: 10)),
Text('B', style: AppTypography.display(fontSize: 11)),
DisplayText('C', style: AppTypography.pixelButton),
// DisplayText en commentaire
''';
      expect(findPixelInBodyOnlyComponent(src), [
        'ligne 2 (display()',
        'ligne 3 (DisplayText)',
        'ligne 3 (AppTypography.pixelButton)',
      ]);
    });
  });

  test('motif des composants badge/puce/carte : découpé sur _', () {
    for (final path in [
      'lib/core/widgets/dice_type_badge.dart',
      'lib/core/widgets/pill_filter_chips.dart',
      'lib/core/widgets/settings_list_card.dart',
      'lib/core/widgets/card.dart',
      'lib/core/widgets/chip_row.dart',
    ]) {
      expect(_bodyOnlyFileName.hasMatch(path), isTrue, reason: path);
    }
    for (final path in [
      'lib/core/widgets/discard_dialog.dart',
      'lib/core/widgets/backcard.dart',
      'lib/core/widgets/pillow_icon.dart',
      'lib/core/widgets/microchip.dart',
    ]) {
      expect(_bodyOnlyFileName.hasMatch(path), isFalse, reason: path);
    }
  });

  test('les composants badge/puce/carte partagés restent en corps (T10)', () {
    final listed = _bodyOnlyComponents.toSet();
    final onDisk = {
      for (final entity in Directory('lib/core/widgets').listSync())
        if (entity is File &&
            _bodyOnlyFileName.hasMatch(normalizeGuardPath(entity.path)))
          normalizeGuardPath(entity.path),
    };
    expect(
      listed.difference(onDisk),
      isEmpty,
      reason: 'Entrée de _bodyOnlyComponents sans fichier : la retirer.',
    );
    expect(
      onDisk.difference(listed),
      isEmpty,
      reason:
          'Nouveau composant badge/puce/carte dans lib/core/widgets/ : '
          "l'ajouter à _bodyOnlyComponents (T10, police corps).",
    );
    final offenders = [
      for (final path in _bodyOnlyComponents)
        for (final p in findPixelInBodyOnlyComponent(
          File(path).readAsStringSync(),
        ))
          '$path : $p',
    ];
    expect(
      offenders,
      isEmpty,
      reason:
          "T10 (docs/audit-maquettes-fiche-v3.md) : police pixel réservée au "
          "titre d'en-tête, aux titres de fenêtre, segments, boutons, onglets "
          'et au lancer de dé ; jamais pour un titre de carte ni un badge. '
          'Utiliser AppTypography.cardTitle / AppTypography.badge.',
    );
  });

  group('exceptionCountMismatches (comptes des exceptions T10)', () {
    test('accepte des comptes identiques', () {
      expect(
        exceptionCountMismatches(
          {'a.dart': 2},
          {
            'a.dart': ['l1', 'l2'],
          },
        ),
        isEmpty,
      );
    });

    test('refuse une occurrence de plus dans un fichier listé', () {
      expect(
        exceptionCountMismatches(
          {'a.dart': 1},
          {
            'a.dart': ['l1', 'l9'],
          },
        ),
        hasLength(1),
      );
    });

    test('refuse une occurrence de moins, et une entrée sans usage', () {
      expect(
        exceptionCountMismatches(
          {'a.dart': 2, 'b.dart': 1},
          {
            'a.dart': ['l1'],
          },
        ),
        hasLength(2),
      );
    });

    test('refuse un fichier non listé', () {
      expect(
        exceptionCountMismatches({}, {
          'c.dart': ['l3'],
        }),
        hasLength(1),
      );
    });

    test("cite la raison de l'exception (ticket) dans le message", () {
      final problems = exceptionCountMismatches(
        {'a.dart': 1, 'b.dart': 1},
        {
          'a.dart': ['l1', 'l9'],
          'c.dart': ['l3'],
        },
        reasons: {'a.dart': '#421 (Apt.)', 'b.dart': '#426 (Histoire)'},
      );
      expect(problems, hasLength(3));
      expect(problems[0], contains('[exception : #421 (Apt.)]'));
      expect(problems[1], contains('[exception : #426 (Histoire)]'));
      expect(problems[2], contains('[aucune exception]'));
    });
  });

  test('aucun DisplayText dans un titre de carte ou un badge de lib/ (T10)', () {
    final actual = <String, List<String>>{
      for (final (path, source) in _libSources())
        if (findPixelInCardOrBadge(source) case final p when p.isNotEmpty)
          path: p,
    };
    expect(
      exceptionCountMismatches(
        {
          for (final MapEntry(:key, :value)
              in _pixelInCardOrBadgeExceptions.entries)
            key: value.$1,
        },
        actual,
        reasons: {
          for (final MapEntry(:key, :value)
              in _pixelInCardOrBadgeExceptions.entries)
            key: value.$2,
        },
      ),
      isEmpty,
      reason:
          "T10 (docs/audit-maquettes-fiche-v3.md) : police pixel réservée au "
          "titre d'en-tête, aux titres de fenêtre, segments, boutons, onglets "
          'et au lancer de dé ; jamais pour un titre de carte ni un badge. '
          'Utiliser AppTypography.cardTitle / AppTypography.badge (Work Sans). '
          "Une violation corrigée : abaisser le compte de l'exception ou la "
          'retirer.',
    );
  });

  test('tout AppTypography.display( / pixel… de lib/ passe par DisplayText', () {
    final offenders = <String>[];
    final seenAllowed = <String>{};
    for (final (path, source) in _libSources()) {
      // Définitions de styles, pas des usages : voir [_typographyPath].
      if (path == _typographyPath) continue;
      final problems = findUncappedDisplayUses(source);
      if (problems.isEmpty) continue;
      if (_allowlist.containsKey(path)) {
        seenAllowed.add(path);
        continue;
      }
      offenders.add('$path : ${problems.join(', ')}');
    }
    expect(
      offenders,
      isEmpty,
      reason:
          'Texte en police pixel sans plafond : utiliser `DisplayText` '
          '(lib/core/widgets/display_text.dart, palier title ou control) '
          'plutôt que `Text` + `AppTypography.display`. Exception justifiée : '
          'l\'ajouter à _allowlist avec sa raison.',
    );
    // Une entrée de liste blanche devenue inutile doit être retirée.
    expect(
      _allowlist.keys.toSet().difference(seenAllowed),
      isEmpty,
      reason: 'Entrée de liste blanche sans usage non plafonné : la retirer.',
    );
  });

  test('tailles de planche (pixel, corps) et aucun textTheme display hors '
      'thème', () {
    final offenders = <String>[
      for (final (path, source) in _libSources())
        ...displayGuardOffenders(path, source),
    ];
    expect(
      offenders,
      isEmpty,
      reason:
          'Police pixel hors des tailles de planche (6,5, 7,5, 8, 8,5, 10 ou '
          'au moins 11 px, décision Q1 du 28/12/2026), corps sous 7 px, ou '
          'textTheme display utilisé hors du thème : reprendre la taille de '
          'la planche ou utiliser DisplayText.',
    );
  });
}
