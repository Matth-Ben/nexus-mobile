// Tests de widget de la section « HARMONISATION » de la feuille de repos
// (`presentation/widgets/rest_sheet_attunement.dart`, ticket Nexus #379, spec
// direction-artistique A) : masquage, compteur réel, « Aucun objet » par
// défaut, choix unique conservé au changement de segment, objets non
// disponibles avec leur raison, plafond atteint, avertissements non
// bloquants, présélection (raccourci de la feuille d'objet) et résultat.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/sheet_note.dart';
import 'package:personnages/features/characters/domain/attunement_prerequisites.dart';
import 'package:personnages/features/characters/domain/attunement_rules.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/rest_type.dart';
import 'package:personnages/features/characters/presentation/widgets/rest_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

CharacterDetail _detail(
  List<CharacterInventoryItem> inventory, {
  String className = 'Guerrier',
  int classId = 5,
  int? raceId = 1,
}) => AttunementRules.resolve(
  CharacterDetail(
    id: 'c1',
    name: 'Test',
    classes: [
      CharacterDetailClassRow(
        classId: classId,
        className: className,
        level: 5,
        isPrimary: true,
        savingThrowProficiencies: const [],
        hitDie: 10,
      ),
    ],
    currentHp: 10,
    maxHp: 10,
    temporaryHp: 0,
    abilityScores: const {},
    inventory: inventory,
    raceId: raceId,
  ),
);

CharacterInventoryItem _item(
  String id,
  String name, {
  bool attuned = false,
  AttunementPrerequisites? prerequisites,
  int? itemId,
}) => CharacterInventoryItem(
  id: id,
  itemId: itemId ?? id.hashCode.abs() % 1000 + 1,
  name: name,
  category: 'objet_magique',
  quantity: 1,
  equipped: false,
  requiresAttunement: true,
  isAttuned: attuned,
  attunementPrerequisites: prerequisites,
);

const _wizardOnly = AttunementPrerequisites([
  AttunementPrerequisiteTerm(
    type: AttunementTermType.characterClass,
    referenceId: 11,
    referenceName: 'Magicien',
  ),
]);

const _dwarfOnly = AttunementPrerequisites([
  AttunementPrerequisiteTerm(
    type: AttunementTermType.species,
    referenceId: 7,
    referenceName: 'Nain',
  ),
]);

void main() {
  RestSheetResult? applied;

  Future<void> pumpSheet(
    WidgetTester tester,
    CharacterDetail detail, {
    RestType initialType = RestType.long,
    String? initialAttunementItemId,
    Locale locale = const Locale('fr'),
  }) async {
    applied = null;
    tester.view.physicalSize = const Size(400, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => showRestSheet(
                  context,
                  currentHp: 10,
                  maxHp: 10,
                  initialType: initialType,
                  attunement: AttunementRules.restOptionsOf(detail),
                  initialAttunementItemId: initialAttunementItemId,
                  onApply: (result) => applied = result,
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

  Future<void> apply(WidgetTester tester) async {
    await tester.tap(find.text('APPLIQUER'));
    await tester.pumpAndSettle();
  }

  testWidgets('aucun objet harmonisable non harmonisé : section masquée', (
    tester,
  ) async {
    await pumpSheet(tester, _detail([_item('i1', 'Anneau', attuned: true)]));

    expect(find.text('HARMONISATION'), findsNothing);
    await apply(tester);
    expect(applied?.attuneInventoryId, isNull);
  });

  testWidgets('section affichée : compteur réel, aide, « Aucun objet » par '
      'défaut, le choix est rendu au repos', (tester) async {
    await pumpSheet(
      tester,
      _detail([
        _item('i1', 'Anneau de protection', attuned: true),
        _item('i2', 'Cape de protection'),
      ]),
    );

    expect(find.text('HARMONISATION'), findsOneWidget);
    expect(find.text('Objets harmonisés : 1 / 3'), findsOneWidget);
    expect(
      find.text(
        "Passez ce repos au contact d'un objet pour vous y harmoniser. Un "
        'seul objet par repos.',
      ),
      findsOneWidget,
    );
    expect(find.text('Aucun objet'), findsOneWidget);
    // Sans prérequis : libellé de catégorie en sous-titre.
    expect(find.text('Objet magique'), findsOneWidget);

    await apply(tester);
    expect(applied?.attuneInventoryId, isNull);

    await pumpSheet(tester, _detail([_item('i2', 'Cape de protection')]));
    await tester.tap(find.text('Cape de protection'));
    await tester.pumpAndSettle();
    await apply(tester);
    expect(applied?.type, RestType.long);
    expect(applied?.attuneInventoryId, 'i2');
  });

  testWidgets('choix conservé au changement de segment ; même contenu au '
      'repos court', (tester) async {
    await pumpSheet(tester, _detail([_item('i2', 'Cape de protection')]));
    await tester.tap(find.text('Cape de protection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('REPOS COURT'));
    await tester.pumpAndSettle();

    expect(find.text('HARMONISATION'), findsOneWidget);
    await apply(tester);
    expect(applied?.type, RestType.short);
    expect(applied?.attuneInventoryId, 'i2');
  });

  testWidgets('présélection (raccourci B2) : repos court, objet choisi', (
    tester,
  ) async {
    await pumpSheet(
      tester,
      _detail([_item('i2', 'Cape de protection'), _item('i3', 'Bottes')]),
      initialType: RestType.short,
      initialAttunementItemId: 'i3',
    );
    await apply(tester);
    expect(applied?.type, RestType.short);
    expect(applied?.attuneInventoryId, 'i3');
  });

  testWidgets('objet non éligible : liste « Non disponibles » avec la '
      'raison, jamais sélectionnable, présélection ignorée', (tester) async {
    await pumpSheet(
      tester,
      _detail([
        _item('i1', 'Bâton du magicien', prerequisites: _wizardOnly),
        _item('i2', 'Cape de protection'),
      ]),
      initialAttunementItemId: 'i1',
    );

    expect(find.text('Non disponibles à ce repos :'), findsOneWidget);
    expect(find.text('Bâton du magicien'), findsOneWidget);
    expect(find.text('Prérequis non rempli : Magicien.'), findsOneWidget);
    await tester.tap(find.text('Bâton du magicien'));
    await tester.pumpAndSettle();
    await apply(tester);
    expect(applied?.attuneInventoryId, isNull);
  });

  testWidgets('doublon : raison « déjà harmonisé à un autre exemplaire »', (
    tester,
  ) async {
    await pumpSheet(
      tester,
      _detail([
        _item('i1', 'Anneau de protection', attuned: true, itemId: 9),
        _item('i2', 'Anneau de protection', itemId: 9),
      ]),
    );

    expect(
      find.text('Vous êtes déjà harmonisé à un autre exemplaire de cet objet.'),
      findsOneWidget,
    );
  });

  testWidgets('plafond atteint : ni tuiles ni liste, une phrase', (
    tester,
  ) async {
    await pumpSheet(
      tester,
      _detail([
        _item('i1', 'A', attuned: true),
        _item('i2', 'B', attuned: true),
        _item('i3', 'C', attuned: true),
        _item('i4', 'Cape de protection'),
      ]),
    );

    expect(
      find.text(
        "Limite atteinte (3 / 3). Rompez une harmonisation depuis la fiche "
        "de l'objet pour en libérer une.",
      ),
      findsOneWidget,
    );
    expect(find.text('Aucun objet'), findsNothing);
    expect(find.text('Cape de protection'), findsNothing);
  });

  testWidgets('prérequis non vérifiable : avertissement pour la tuile '
      'choisie seulement', (tester) async {
    await pumpSheet(
      tester,
      _detail([
        _item('i1', 'Lance-marteau nain', prerequisites: _dwarfOnly),
      ], raceId: null),
    );

    expect(find.text('Harmonisation : Nain'), findsOneWidget);
    expect(find.byType(SheetNote), findsNothing);

    await tester.tap(find.text('Lance-marteau nain'));
    await tester.pumpAndSettle();

    expect(
      find.widgetWithText(
        SheetNote,
        'Prérequis à vérifier avec votre MJ : Nain.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('objet personnalisé de même nom qu\'un objet harmonisé : '
      'avertissement non bloquant', (tester) async {
    await pumpSheet(
      tester,
      _detail([
        _item('i1', 'Anneau de protection', attuned: true),
        const CharacterInventoryItem(
          id: 'c1',
          name: 'Anneau de protection',
          quantity: 1,
          equipped: false,
          requiresAttunement: true,
          customRequiresAttunement: true,
        ),
      ]),
    );

    final tile = find.byKey(const ValueKey('restSheetAttunementTile-c1'));
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Vous êtes déjà harmonisé à un objet nommé « Anneau de protection ». '
        "Vérifiez avec votre MJ qu'il s'agit d'un objet différent.",
      ),
      findsOneWidget,
    );
    await apply(tester);
    expect(applied?.attuneInventoryId, 'c1');
  });

  testWidgets('tuiles lues comme un groupe exclusif', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpSheet(tester, _detail([_item('i2', 'Cape de protection')]));

    expect(
      tester.getSemantics(find.text('Aucun objet')),
      matchesSemantics(
        isInMutuallyExclusiveGroup: true,
        hasCheckedState: true,
        isChecked: true,
        label: 'Aucun objet',
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('locale anglaise', (tester) async {
    await pumpSheet(
      tester,
      _detail([
        _item('i1', 'Anneau', attuned: true),
        _item('i2', 'Cape', prerequisites: _wizardOnly),
      ]),
      locale: const Locale('en'),
    );

    expect(find.text('ATTUNEMENT'), findsOneWidget);
    expect(find.text('Attuned items: 1 / 3'), findsOneWidget);
    expect(find.text('No item'), findsOneWidget);
    expect(find.text('Unavailable during this rest:'), findsOneWidget);
    expect(find.text('Requirement not met: Magicien.'), findsOneWidget);
  });
}
