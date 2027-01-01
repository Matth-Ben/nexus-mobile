// Les 16 menus et sélecteurs courts au modèle `SheetWindow` (ticket Project #7
// #418, lot 1 de la spec) : titre et sous-titre lus en casse normale, lignes
// dans l'ordre, tout lisible et touchable sur de petits téléphones en grande
// police. Vraies polices.
//
// Le résultat des actions est vérifié ici pour les menus dont le test propre ne
// le fait pas (ajout d'un objet, photo, combat). Ailleurs :
// `character_card_action_sheet_test.dart`, `character_journal_card_test.dart`,
// `class_feature_action_sheet_test.dart`, `item_action_sheet_test.dart`,
// `weapon_slot_picker_sheet_test.dart`,
// `magical_tinkering_item_picker_sheet_test.dart`, `infusion_*_test.dart`,
// `report_bug_sheet_test.dart`, `group_notes_tab_body_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_glyph.dart';
import 'package:personnages/core/widgets/sheet_menu_row.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/features/characters/domain/attunement_rules.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_journal_entry.dart';
import 'package:personnages/features/characters/domain/character_summary.dart';
import 'package:personnages/features/characters/domain/known_infusion.dart';
import 'package:personnages/features/characters/domain/weapon_slot.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/add_item_flow.dart';
import 'package:personnages/features/characters/presentation/widgets/character_card_action_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/character_journal_card.dart';
import 'package:personnages/features/characters/presentation/widgets/class_feature_action_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/gallery_photo_upload_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/infusion_item_picker_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/infusion_management_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/item_action_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/magical_tinkering_item_picker_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/portrait_upload_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/weapon_slot_picker_sheet.dart';
import 'package:personnages/features/combat/presentation/widgets/combat_action_menu.dart';
import 'package:personnages/features/groups/domain/group_note_entry.dart';
import 'package:personnages/features/groups/presentation/widgets/group_notes_tab_body.dart';
import 'package:personnages/features/profile/presentation/widgets/avatar_edit_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/report_bug_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../core/widgets/display_scale_helpers.dart';
import '../support/fake_connectivity_checker.dart';
import '../support/fake_slot_repository.dart';
import '../support/phone_window_checks.dart';

typedef _Open = Future<Object?> Function(BuildContext context, WidgetRef ref);

class _Menu {
  const _Menu(
    this.number,
    this.title,
    this.rows, {
    this.english,
    this.open,
    this.page,
    this.entry,
    this.englishEntry,
    this.subtitle,
  }) : assert((open == null) != (page == null), 'open ou page');

  /// Numéro de la fenêtre dans le tableau de la spec.
  final int number;

  /// En casse normale ; affiché en majuscules.
  final String title;

  /// `null` : le titre est un nom, il ne se traduit pas.
  final String? english;

  /// Tel que lu par un lecteur d'écran.
  final String? subtitle;
  final List<String> rows;

  /// Ouvre la fenêtre depuis une page vide.
  final _Open? open;

  /// Ou page qui porte la fenêtre, ouverte en touchant [entry].
  final Widget? page;

  /// Ce qu'on touche pour ouvrir la fenêtre, après [open] s'il y en a un.
  final String? entry;
  final String? englishEntry;

  @override
  String toString() => 'n° $number, $title';
}

const _character = CharacterSummary(
  id: '42',
  name: 'Halltesse Ambrelune',
  raceName: 'Elfe',
  className: 'Magicienne',
  level: 5,
);

const _sword = CharacterInventoryItem(
  id: 'inv-sword',
  itemId: 1,
  name: 'Épée longue des rois oubliés',
  category: 'arme',
  quantity: 1,
  equipped: true,
  weaponSlot: WeaponSlot.principal,
);
const _shield = CharacterInventoryItem(
  id: 'inv-shield',
  itemId: 2,
  name: 'Bouclier de la garde royale',
  category: 'bouclier',
  quantity: 1,
  equipped: false,
  requiresAttunement: true,
);

/// Plafond d'harmonisation atteint : action indisponible et son explication.
const _blocked = AttunementItemStatus(
  attunable: true,
  attuned: false,
  invalid: false,
  prerequisites: null,
  prerequisiteStatus: AttunementPrerequisiteStatus.met,
  count: 3,
  cap: 3,
  blockReason: AttunementBlockReason.cap,
);

final _detail = CharacterDetail(
  id: 'char-1',
  name: 'Testeur',
  classes: const [
    CharacterDetailClassRow(
      classId: 13,
      hitDie: 8,
      className: 'Artificier',
      level: 6,
      isPrimary: true,
      savingThrowProficiencies: [],
    ),
  ],
  currentHp: 18,
  maxHp: 18,
  temporaryHp: 0,
  abilityScores: const {},
  inventory: const [_sword, _shield],
  knownInfusions: const [
    KnownInfusion(
      characterClassOptionId: 'cco-1',
      name: 'Arme améliorée',
      assignedInventoryItemId: 'inv-sword',
    ),
    KnownInfusion(characterClassOptionId: 'cco-2', name: "Œil de l'aigle"),
  ],
  journalEntries: [
    CharacterJournalEntry(
      id: 'entry-1',
      body: 'Nous avons quitté Phandalin.',
      createdAt: DateTime(2026, 9, 10),
    ),
  ],
);

final _menus = <_Menu>[
  _Menu(
    1,
    'Ajouter un objet',
    const ['Depuis le catalogue', 'Objet personnalisé', 'Récompense'],
    english: 'Add an item',
    open: (context, _) => showAddItemEntrySheet(context, offerReward: true),
  ),
  _Menu(
    2,
    'Halltesse Ambrelune',
    const [
      'Modifier',
      'Partager',
      'Archiver ce personnage',
      'Marquer comme mort',
      'Supprimer le personnage',
    ],
    subtitle: 'Elfe · Magicienne · Niv. 5',
    open: (context, ref) =>
        showCharacterCardActionSheet(context, ref, character: _character),
  ),
  _Menu(
    3,
    'Note du journal',
    const ['Modifier', 'Supprimer'],
    english: 'Journal note',
    page: SingleChildScrollView(child: CharacterJournalCard(detail: _detail)),
    entry: 'Nous avons quitté Phandalin.',
  ),
  _Menu(
    4,
    'Conduit divin',
    const ['Infos', 'Utiliser'],
    subtitle: '0 / 2 · repos court',
    open: (context, _) => showClassFeatureActionSheet(
      context,
      feature: const CharacterClassFeature(
        id: 5,
        name: 'Conduit divin',
        level: 2,
        usesMax: 2,
        usesRemaining: 0,
        restType: 'repos_court',
      ),
      onUseFeature: (_) {},
    ),
  ),
  _Menu(
    5,
    'Ajouter une photo',
    const ['Prendre une photo', 'Choisir dans la galerie', 'Utiliser une URL'],
    english: 'Add a photo',
    open: (context, ref) =>
        showAddGalleryPhotoSheet(context, ref: ref, characterId: 'char-1'),
  ),
  _Menu(
    6,
    'Bouclier de la garde royale',
    const [
      'Infos',
      'Équiper',
      "S'harmoniser pendant un repos",
      'Modifier',
      'Retirer',
    ],
    subtitle:
        'Bouclier · x1, non maîtrisé : désavantage aux tests, sauvegardes et '
        'attaques de Force ou Dextérité, sorts impossibles',
    open: (context, _) => showItemActionSheet(
      context,
      item: _shield,
      attunement: _blocked,
      notProficient: true,
      onUseItem: (_) {},
      onToggleEquipped: (_) {},
      onAttuneDuringRest: (_) {},
      onEndAttunement: (_) {},
      onRemoveItem: (_) {},
      equippedWeapons: const [],
      onEquipWeaponToSlot: (_, _) {},
      onEditItemPrice: () {},
    ),
  ),
  _Menu(
    7,
    'Portrait',
    const [
      'Prendre une photo',
      'Choisir dans la galerie',
      'Utiliser une URL',
      'Retirer le portrait',
    ],
    english: 'Portrait',
    open: (context, ref) => showPortraitUploadSheet(
      context,
      ref: ref,
      characterId: 'char-1',
      portraitUrl: 'https://exemple.test/portrait.png',
    ),
  ),
  _Menu(8, 'Portrait', const [
    'Prendre une photo',
    'Choisir dans la galerie',
    'Utiliser une URL',
  ], open: (context, _) => pickLocalPortrait(context, hasPortrait: false)),
  _Menu(
    9,
    'Avatar',
    const ['Prendre une photo', 'Choisir dans la galerie', 'Retirer la photo'],
    english: 'Avatar',
    open: (context, ref) => showAvatarEditSheet(
      context,
      ref: ref,
      avatarUrl: 'https://exemple.test/avatar.png',
    ),
  ),
  _Menu(
    10,
    "Capture d'écran",
    const ['Choisir dans la galerie', 'Prendre une photo'],
    english: 'Screenshot',
    open: (context, _) => showReportBugSheet(context),
    entry: 'Ajouter une capture',
    englishEntry: 'Add a screenshot',
  ),
  _Menu(
    11,
    'Note',
    const ['Modifier', 'Supprimer'],
    english: 'Note',
    page: GroupNotesTabBody(
      groupId: 'group-1',
      entries: [
        GroupNoteEntry(
          id: 'entry-1',
          title: 'Chapitre 2',
          body: 'La mine.',
          createdAt: DateTime(2026, 9, 8),
          sortOrder: 1,
        ),
      ],
    ),
    entry: 'Chapitre 2',
  ),
  _Menu(
    12,
    'Gobelin archer',
    const ['Éditer', 'Mettre en attente', 'Retirer du combat'],
    open: (context, _) => showCombatActionMenu(
      context,
      title: 'Gobelin archer',
      entries: _combatEntries((_) {}),
    ),
  ),
  _Menu(
    13,
    'Choisir un set',
    const ['Set principal', 'Set secondaire'],
    english: 'Choose a set',
    open: (context, _) => showWeaponSlotPickerSheet(
      context,
      equippedWeapons: const [_sword],
      currentItemId: 'inv-2',
    ),
  ),
  _Menu(
    14,
    'Choisir un objet',
    const ['Épée longue des rois oubliés', 'Bouclier de la garde royale'],
    english: 'Choose an item',
    open: (context, _) => showMagicalTinkeringItemPickerSheet(
      context,
      eligibleItems: const [_sword, _shield],
    ),
  ),
  _Menu(
    15,
    'Choisir un objet',
    const ['Épée longue des rois oubliés', 'Bouclier de la garde royale'],
    english: 'Choose an item',
    open: (context, _) => showInfusionItemPickerSheet(
      context,
      eligibleItems: const [_sword, _shield],
      attuneNow: const InfusionAttuneNowOption(
        blockedExplanation: 'Trois objets sont déjà harmonisés.',
      ),
      replicaInitialValue: true,
    ),
  ),
  _Menu(
    16,
    'Gérer mes infusions',
    const ['Arme améliorée', "Œil de l'aigle"],
    english: 'Manage my infusions',
    subtitle: '1 objets infusés sur 3',
    open: (context, _) =>
        showInfusionManagementSheet(context, character: _detail),
  ),
];

List<CombatMenuEntry> _combatEntries(ValueChanged<String> onTap) => [
  CombatMenuEntry(
    glyph: SheetGlyph.pencil,
    label: 'Éditer',
    onTap: () => onTap('éditer'),
  ),
  CombatMenuEntry(
    icon: Icons.pause,
    label: 'Mettre en attente',
    subtitle: 'Outil de table, pas une règle du Manuel des Joueurs.',
    onTap: () => onTap('attente'),
  ),
  CombatMenuEntry(
    glyph: SheetGlyph.trash,
    label: 'Retirer du combat',
    destructive: true,
    onTap: () => onTap('retirer'),
  ),
];

Future<void> _pump(
  WidgetTester tester,
  _Menu menu, {
  double width = 390,
  double height = 844,
  double scale = 1,
  Locale locale = const Locale('fr'),
  ValueChanged<Object?>? onClosed,
}) async {
  // Une fenêtre restée ouverte garderait les anciens réglages.
  await tester.pumpWidget(const SizedBox.shrink());
  await useScaledView(tester, scale: scale, width: width, height: height);
  usePhoneMargins(tester);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        characterRepositoryProvider.overrideWithValue(
          FakeSlotRepository(_detail),
        ),
        connectivityCheckerProvider.overrideWithValue(
          FakeConnectivityChecker(connected: true),
        ),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Scaffold(
          body:
              menu.page ??
              Consumer(
                builder: (context, ref, _) => TextButton(
                  onPressed: () async {
                    final result = await menu.open!(context, ref);
                    onClosed?.call(result);
                  },
                  child: const Text('go'),
                ),
              ),
        ),
      ),
    ),
  );
  if (menu.page == null) await _tap(tester, find.text('go'));
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _open(
  WidgetTester tester,
  _Menu menu, {
  double width = 390,
  double height = 844,
  double scale = 1,
}) async {
  await _pump(tester, menu, width: width, height: height, scale: scale);
  if (menu.entry case final entry?) await _tap(tester, find.text(entry));
}

final _windows = find.byType(SheetWindow);

/// Celle du dessus : la n° 10 s'ouvre par-dessus « Signaler un bug ».
final _window = _windows.last;
final _rows = find.descendant(of: _window, matching: find.byType(SheetMenuRow));

/// Ligne au libellé [label] dans la fenêtre.
Finder _row(String label) => find.widgetWithText(SheetMenuRow, label);

void main() {
  setUpAll(loadAppFonts);

  test('les 16 fenêtres du lot 1 y sont', () {
    expect(
      [for (final menu in _menus) menu.number],
      [for (var number = 1; number <= 16; number++) number],
    );
  });

  for (final menu in _menus) {
    testWidgets('$menu : titre et sous-titre lus en casse normale, lignes dans '
        'l\'ordre, sans pied, fermée par la croix', (tester) async {
      final handle = tester.ensureSemantics();
      await _open(tester, menu);

      expect(
        find.descendant(
          of: _window,
          matching: find.text(menu.title.toUpperCase()),
        ),
        findsOneWidget,
      );
      expect(
        // La page derrière peut porter le même libellé (n° 10).
        tester.getSemantics(
          find.descendant(
            of: _window,
            matching: find.bySemanticsLabel(menu.title),
          ),
        ),
        isSemantics(label: menu.title, isHeader: true),
      );
      if (menu.subtitle case final subtitle?) {
        expect(find.bySemanticsLabel(subtitle), findsOneWidget);
      }
      expect([
        for (final row in tester.widgetList<SheetMenuRow>(_rows)) row.label,
      ], menu.rows);
      expect(tester.widget<SheetWindow>(_window).footer, isNull);

      // Marges de la planche : 18 sur les côtés, 24 en bas.
      final last = tester.getRect(_rows.last);
      expect(last.left, 18);
      expect(last.right, 390 - 18);
      expect(844 - last.bottom, greaterThanOrEqualTo(24));

      final below = _windows.evaluate().length - 1;
      await tester.tap(
        find.descendant(of: _window, matching: find.byType(SheetRoundButton)),
      );
      await tester.pumpAndSettle();
      expect(_windows, findsNWidgets(below));
      handle.dispose();
    });

    testWidgets(
      '$menu : lisible et touchable sur de petits téléphones, de ×1 à '
      '×3',
      (tester) async {
        for (final size in phoneSizes) {
          for (final scale in [1.0, 1.5, 3.0]) {
            final reason = '${size.width}x${size.height}, ×$scale';
            await _open(
              tester,
              menu,
              width: size.width,
              height: size.height,
              scale: scale,
            );
            expect(tester.takeException(), isNull, reason: reason);
            expect(
              tester.getRect(_window).top,
              greaterThanOrEqualTo(24 + SheetWindow.defaultTopGap - 0.01),
              reason: reason,
            );
            for (final row in _rows.evaluate().map((e) => e.widget).toList()) {
              final finder = find.byWidget(row);
              await tester.ensureVisible(finder);
              await tester.pumpAndSettle();
              expect(finder.hitTestable(), findsOneWidget, reason: reason);
            }
            for (final element
                in find
                    .descendant(of: _rows, matching: find.byType(RichText))
                    .evaluate()) {
              final paragraph = element.renderObject! as RenderParagraph;
              expect(paragraph.didExceedMaxLines, isFalse, reason: reason);
            }
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );

    testWidgets('$menu : iPad, centré et borné en largeur', (tester) async {
      await _open(tester, menu, width: 1024, height: 1366);
      expect(tester.takeException(), isNull);
      final frame = tester.getRect(_window);
      expect(frame.width, 640);
      expect(frame.center.dx, 512);
      expect(frame.bottom, 1366);
      expect(_rows.hitTestable(), findsNWidgets(menu.rows.length));
    });

    testWidgets('$menu : anglais, 320×568 à ×3', (tester) async {
      await _pump(
        tester,
        menu,
        width: 320,
        height: 568,
        scale: 3,
        locale: const Locale('en'),
      );
      if (menu.entry case final entry?) {
        await _tap(tester, find.text(menu.englishEntry ?? entry));
      }
      expect(tester.takeException(), isNull);
      expect(
        tester.widget<SheetWindow>(_window).title,
        menu.english ?? menu.title,
      );
      expect(_rows, findsNWidgets(menu.rows.length));
    });
  }

  group('une action destructive est en dernier', () {
    for (final menu in _menus) {
      testWidgets('$menu', (tester) async {
        await _open(tester, menu);
        final destructive = [
          for (final row in tester.widgetList<SheetMenuRow>(_rows))
            row.destructive,
        ];
        expect(
          destructive.sublist(0, destructive.length - 1),
          everyElement(isFalse),
        );
        const withDestructive = {2, 3, 6, 7, 9, 11, 12};
        expect(destructive.last, withDestructive.contains(menu.number));
      });
    }
  });

  group('n° 1 : choix renvoyé', () {
    for (final (label, choice) in [
      ('Depuis le catalogue', AddItemEntryChoice.catalog),
      ('Objet personnalisé', AddItemEntryChoice.custom),
      ('Récompense', AddItemEntryChoice.reward),
    ]) {
      testWidgets(label, (tester) async {
        final results = <Object?>[];
        await _pump(tester, _menus.first, onClosed: results.add);
        await _tap(tester, _row(label));

        expect(results, [choice]);
        expect(_windows, findsNothing);
      });
    }

    testWidgets('« Récompense » absente hors du Sac', (tester) async {
      await _pump(
        tester,
        _Menu(
          1,
          '',
          const [],
          open: (context, _) => showAddItemEntrySheet(context),
        ),
      );
      expect(_rows, findsNWidgets(2));
      expect(find.text('Récompense'), findsNothing);
    });
  });

  group('photo : la source choisie est demandée après la fermeture', () {
    const channel = MethodChannel('plugins.flutter.io/image_picker');
    const camera = 0;
    const gallery = 1;

    for (final number in [5, 7, 8, 9]) {
      final menu = _menus.singleWhere((menu) => menu.number == number);
      for (final (label, source) in [
        ('Prendre une photo', camera),
        ('Choisir dans la galerie', gallery),
      ]) {
        testWidgets('$menu, $label', (tester) async {
          final sources = <Object?>[];
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            channel,
            (call) async {
              expect(call.method, 'pickImage');
              sources.add((call.arguments as Map)['source']);
              return null;
            },
          );
          addTearDown(
            () => tester.binding.defaultBinaryMessenger
                .setMockMethodCallHandler(channel, null),
          );
          await _pump(tester, menu);
          await _tap(tester, _row(label));

          expect(sources, [source]);
          expect(_windows, findsNothing);
        });
      }
    }

    for (final number in [5, 7, 8]) {
      final menu = _menus.singleWhere((menu) => menu.number == number);
      testWidgets('$menu, Utiliser une URL : ouvre le dialogue', (
        tester,
      ) async {
        await _pump(tester, menu);
        await _tap(tester, _row('Utiliser une URL'));

        expect(_windows, findsNothing);
        expect(find.byType(TextField), findsOneWidget);
      });
    }

    testWidgets(
      'n° 8, « Retirer le portrait » : renvoie un portrait vide, sans '
      'confirmation',
      (tester) async {
        final results = <Object?>[];
        await _pump(
          tester,
          _Menu(
            8,
            '',
            const [],
            open: (context, _) => pickLocalPortrait(context, hasPortrait: true),
          ),
          onClosed: results.add,
        );
        await _tap(tester, _row('Retirer le portrait'));

        expect(results, [(bytes: null)]);
      },
    );
  });

  group('n° 12 : l\'action part une fois la fenêtre fermée', () {
    for (final (label, action) in [
      ('Éditer', 'éditer'),
      ('Mettre en attente', 'attente'),
      ('Retirer du combat', 'retirer'),
    ]) {
      testWidgets(label, (tester) async {
        final actions = <String>[];
        await _pump(
          tester,
          _Menu(
            12,
            '',
            const [],
            open: (context, _) => showCombatActionMenu(
              context,
              title: 'Gobelin',
              entries: _combatEntries((action) {
                // La route du menu n'est déjà plus en haut de la pile.
                expect(ModalRoute.of(context)!.isCurrent, isTrue);
                actions.add(action);
              }),
            ),
          ),
        );
        expect(
          find.text('Outil de table, pas une règle du Manuel des Joueurs.'),
          findsOneWidget,
        );
        await _tap(tester, _row(label));

        expect(actions, [action]);
        expect(_windows, findsNothing);
      });
    }
  });
}
