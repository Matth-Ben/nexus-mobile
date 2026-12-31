// Tests de widget du panneau "Infos" d'un token de maîtrise
// (`presentation/widgets/proficiency_detail_panel.dart`) — même patron que
// `pact_weapon_picker_sheet_test.dart` : `ProviderScope` avec
// `proficiencyCatalogRepositoryProvider` surchargé par un double de test.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/secondary_button.dart';
import 'package:personnages/core/widgets/sheet_round_button.dart';
import 'package:personnages/features/characters/data/proficiency_catalog_repository.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/proficiency_catalog.dart';
import 'package:personnages/features/characters/domain/proficiency_token_resolver.dart';
import 'package:personnages/features/characters/presentation/providers/proficiency_catalog_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/proficiency_detail_panel.dart';
import 'package:personnages/l10n/app_localizations.dart';

class _FakeProficiencyCatalogRepository
    implements ProficiencyCatalogRepository {
  _FakeProficiencyCatalogRepository({
    this.catalog = const ProficiencyCatalog(),
    this.failures = 0,
  });

  final ProficiencyCatalog catalog;
  int failures;
  int fetchCount = 0;
  Completer<void>? gate;

  @override
  Future<ProficiencyCatalog> fetchCatalog() async {
    fetchCount++;
    await gate?.future;
    if (failures > 0) {
      failures--;
      throw const CharacterFailure('boom');
    }
    return catalog;
  }
}

const _dagger = ProficiencyCatalogWeapon(
  id: 1,
  name: 'Dague',
  damageDice: '1d4',
  damageType: 'perforant',
  properties: ['finesse', 'légère', 'lancer'],
  // Donnée (`weapon_category`), plus le nom, depuis le ticket Project #7
  // « Nexus : objets filtrés par édition et armes classées par donnée » —
  // voir `ProficiencyTokenResolver.resolveWeapon`.
  weaponCategory: 'courante',
);
const _longSword = ProficiencyCatalogWeapon(
  id: 2,
  name: 'Épée longue',
  damageDice: '1d8',
  damageType: 'tranchant',
  weaponCategory: 'guerre',
);
const _net = ProficiencyCatalogWeapon(id: 3, name: 'Filet');

/// Homonyme 2024 (ticket Project #7) : même nom qu'une arme 2014
/// hypothétique « Dague 2024 » — édition différente de [_dagger], doit être
/// exclue du catalogue d'un personnage 2014 par `proficiencyCatalogProvider`
/// ([ItemEditionFilter]).
const _dagger2024 = ProficiencyCatalogWeapon(
  id: 4,
  name: 'Dague 2024',
  damageDice: '1d4',
  damageType: 'perforant',
  weaponCategory: 'courante',
  edition: '2024',
);

const _leatherArmor = ProficiencyCatalogArmor(
  id: 10,
  name: 'Armure de cuir',
  category: 'armure',
  acBase: 11,
  acDexBonus: 'illimite',
);
const _plateArmor = ProficiencyCatalogArmor(
  id: 11,
  name: 'Harnois',
  category: 'armure',
  acBase: 18,
  acDexBonus: 'aucun',
  strengthRequirement: 15,
  stealthDisadvantage: true,
);
const _shield = ProficiencyCatalogArmor(
  id: 20,
  name: 'Bouclier',
  category: 'bouclier',
  acBase: 2,
  acDexBonus: 'aucun',
);

Future<void> _open(
  WidgetTester tester,
  _FakeProficiencyCatalogRepository repository, {
  required String token,
  required ProficiencyTokenKind kind,
  Locale locale = const Locale('fr'),
  String edition = '2014',
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        proficiencyCatalogRepositoryProvider.overrideWithValue(repository),
      ],
      child: MaterialApp(
        // `proficiency_detail_panel.dart` lit `AppLocalizations.of(context)!`
        // (chantier "traduction de l'app" Phase B, lot "Characters —
        // classe/race/maîtrises") : sans ces delegates, l'appel renverrait
        // `null` et le `!` planterait. `fr` par défaut, `en` passé
        // explicitement par le groupe "locale anglaise" plus bas.
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: locale,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showProficiencyDetailPanel(
                context,
                token: token,
                kind: kind,
                edition: edition,
              ),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('ouvrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets("'martiales' : titre, dé/type/propriétés d'une arme", (
    tester,
  ) async {
    await _open(
      tester,
      _FakeProficiencyCatalogRepository(
        catalog: const ProficiencyCatalog(weapons: [_longSword]),
      ),
      token: 'martiales',
      kind: ProficiencyTokenKind.weapon,
    );

    expect(find.text('ARMES DE GUERRE'), findsOneWidget);
    expect(find.text('Épée longue'), findsOneWidget);
    expect(find.text('1d8'), findsOneWidget);
    expect(find.text('tranchant'), findsOneWidget);
  });

  testWidgets("'courantes' : une arme avec propriétés affiche la ligne "
      '« Propriétés : »', (tester) async {
    await _open(
      tester,
      _FakeProficiencyCatalogRepository(
        catalog: const ProficiencyCatalog(weapons: [_dagger]),
      ),
      token: 'courantes',
      kind: ProficiencyTokenKind.weapon,
    );

    expect(find.text('ARMES COURANTES'), findsOneWidget);
    expect(find.text('Dague'), findsOneWidget);
    expect(find.textContaining('finesse, légère, lancer'), findsOneWidget);
  });

  testWidgets(
    "filtre par édition (ticket Project #7) : un personnage '2014' ne voit "
    "que l'arme 2014 du catalogue, jamais son homonyme 2024",
    (tester) async {
      await _open(
        tester,
        _FakeProficiencyCatalogRepository(
          catalog: const ProficiencyCatalog(weapons: [_dagger, _dagger2024]),
        ),
        token: 'courantes',
        kind: ProficiencyTokenKind.weapon,
        edition: '2014',
      );

      expect(find.text('Dague'), findsOneWidget);
      expect(find.text('Dague 2024'), findsNothing);
    },
  );

  testWidgets(
    "filtre par édition (ticket Project #7) : un personnage '2024' ne voit "
    "que l'arme 2024 du catalogue, jamais l'arme 2014 du même token",
    (tester) async {
      await _open(
        tester,
        _FakeProficiencyCatalogRepository(
          catalog: const ProficiencyCatalog(weapons: [_dagger, _dagger2024]),
        ),
        token: 'courantes',
        kind: ProficiencyTokenKind.weapon,
        edition: '2024',
      );

      expect(find.text('Dague 2024'), findsOneWidget);
      expect(find.text('Dague'), findsNothing);
    },
  );

  testWidgets(
    "régression D… (relevée par regles-dnd) : un personnage '2024' voit "
    'le catalogue 2014 (repli) quand AUCUNE arme 2024 n\'existe encore — '
    'jamais un panneau vide',
    (tester) async {
      await _open(
        tester,
        _FakeProficiencyCatalogRepository(
          catalog: const ProficiencyCatalog(weapons: [_dagger]),
        ),
        token: 'courantes',
        kind: ProficiencyTokenKind.weapon,
        edition: '2024',
      );

      expect(find.text('Dague'), findsOneWidget);
    },
  );

  testWidgets('une arme sans dé de dégâts (Filet) : aucun badge de dé, pas '
      'de crash', (tester) async {
    await _open(
      tester,
      _FakeProficiencyCatalogRepository(
        catalog: const ProficiencyCatalog(weapons: [_net]),
      ),
      token: 'Filet',
      kind: ProficiencyTokenKind.weapon,
    );

    expect(find.text('Filet'), findsOneWidget);
  });

  testWidgets("'légère' : gabarit armure complet (CA de base/Bonus Dex)", (
    tester,
  ) async {
    await _open(
      tester,
      _FakeProficiencyCatalogRepository(
        catalog: const ProficiencyCatalog(armors: [_leatherArmor]),
      ),
      token: 'légère',
      kind: ProficiencyTokenKind.armor,
    );

    expect(find.text('ARMURES LÉGÈRES'), findsOneWidget);
    expect(find.text('Armure de cuir'), findsOneWidget);
    expect(find.text('CA de base'), findsOneWidget);
    expect(find.text('11'), findsOneWidget);
    expect(find.text('Bonus Dex'), findsOneWidget);
    expect(find.text('Illimité'), findsOneWidget);
    // Pas de force requise ni désavantage pour cette armure.
    expect(find.text('Force requise'), findsNothing);
    expect(find.text('Désavantage discrétion'), findsNothing);
  });

  testWidgets("'lourde' : force requise et désavantage discrétion affichés "
      'quand renseignés', (tester) async {
    await _open(
      tester,
      _FakeProficiencyCatalogRepository(
        catalog: const ProficiencyCatalog(armors: [_plateArmor]),
      ),
      token: 'lourde',
      kind: ProficiencyTokenKind.armor,
    );

    expect(find.text('ARMURES LOURDES'), findsOneWidget);
    expect(find.text('Force requise'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);
    expect(find.text('Désavantage discrétion'), findsOneWidget);
    expect(find.text('Oui'), findsOneWidget);
  });

  testWidgets("'boucliers' : gabarit réduit, une ligne « CA » -> « +2 »", (
    tester,
  ) async {
    await _open(
      tester,
      _FakeProficiencyCatalogRepository(
        catalog: const ProficiencyCatalog(shields: [_shield]),
      ),
      token: 'boucliers',
      kind: ProficiencyTokenKind.armor,
    );

    expect(find.text('BOUCLIERS'), findsOneWidget);
    expect(find.text('Bouclier'), findsOneWidget);
    expect(find.text('CA'), findsOneWidget);
    expect(find.text('+2'), findsOneWidget);
    // Jamais le gabarit complet d'armure pour un bouclier.
    expect(find.text('CA de base'), findsNothing);
  });

  testWidgets("'boucliers (non métalliques)' : état liste vide dédié", (
    tester,
  ) async {
    await _open(
      tester,
      _FakeProficiencyCatalogRepository(
        catalog: const ProficiencyCatalog(shields: [_shield]),
      ),
      token: 'boucliers (non métalliques)',
      kind: ProficiencyTokenKind.armor,
    );

    expect(
      find.text(
        'Aucun bouclier non métallique disponible dans le catalogue '
        'actuel.',
      ),
      findsOneWidget,
    );
    expect(find.text('BOUCLIERS (NON MÉTALLIQUES)'), findsOneWidget);
  });

  testWidgets("'dagues' : titre en repli token.toUpperCase()", (tester) async {
    await _open(
      tester,
      _FakeProficiencyCatalogRepository(
        catalog: const ProficiencyCatalog(weapons: [_dagger]),
      ),
      token: 'dagues',
      kind: ProficiencyTokenKind.weapon,
    );

    expect(find.text('DAGUES'), findsOneWidget);
    expect(find.text('Dague'), findsOneWidget);
  });

  testWidgets('chargement : indicateur de progression', (tester) async {
    final repository = _FakeProficiencyCatalogRepository(
      catalog: const ProficiencyCatalog(weapons: [_dagger]),
    )..gate = Completer<void>();
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          proficiencyCatalogRepositoryProvider.overrideWithValue(repository),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showProficiencyDetailPanel(
                context,
                token: 'courantes',
                kind: ProficiencyTokenKind.weapon,
              ),
              child: const Text('ouvrir'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repository.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Dague'), findsOneWidget);
  });

  testWidgets('erreur : message et « Réessayer » relance le chargement', (
    tester,
  ) async {
    final repository = _FakeProficiencyCatalogRepository(
      catalog: const ProficiencyCatalog(weapons: [_dagger]),
      failures: 1,
    );
    await _open(
      tester,
      repository,
      token: 'courantes',
      kind: ProficiencyTokenKind.weapon,
    );

    expect(
      find.text('Impossible de charger le catalogue. Réessayez.'),
      findsOneWidget,
    );
    expect(repository.fetchCount, 1);

    await tester.tap(find.widgetWithText(SecondaryButton, 'RÉESSAYER'));
    await tester.pumpAndSettle();

    expect(repository.fetchCount, 2);
    expect(find.text('Dague'), findsOneWidget);
  });

  testWidgets('fermer via la croix referme le panneau', (tester) async {
    await _open(
      tester,
      _FakeProficiencyCatalogRepository(
        catalog: const ProficiencyCatalog(weapons: [_dagger]),
      ),
      token: 'courantes',
      kind: ProficiencyTokenKind.weapon,
    );

    expect(find.text('ARMES COURANTES'), findsOneWidget);
    await tester.tap(find.byType(SheetRoundButton));
    await tester.pumpAndSettle();

    expect(find.text('ARMES COURANTES'), findsNothing);
  });

  group('locale anglaise', () {
    // Même rationale que les autres lots du chantier "traduction de l'app"
    // Phase B : vérifie qu'un texte anglais s'affiche réellement.
    testWidgets('gabarit complet d\'armure en anglais', (tester) async {
      await _open(
        tester,
        _FakeProficiencyCatalogRepository(
          catalog: const ProficiencyCatalog(armors: [_plateArmor]),
        ),
        token: 'lourde',
        kind: ProficiencyTokenKind.armor,
        locale: const Locale('en'),
      );

      expect(find.text('Base AC'), findsOneWidget);
      expect(find.text('Dex bonus'), findsOneWidget);
      expect(find.text('Strength requirement'), findsOneWidget);
      expect(find.text('Stealth disadvantage'), findsOneWidget);
      expect(find.text('Yes'), findsOneWidget);
    });

    testWidgets('gabarit réduit de bouclier en anglais', (tester) async {
      await _open(
        tester,
        _FakeProficiencyCatalogRepository(
          catalog: const ProficiencyCatalog(shields: [_shield]),
        ),
        token: 'boucliers',
        kind: ProficiencyTokenKind.armor,
        locale: const Locale('en'),
      );

      expect(find.text('AC'), findsOneWidget);
    });

    testWidgets('ligne "Properties" en anglais', (tester) async {
      await _open(
        tester,
        _FakeProficiencyCatalogRepository(
          catalog: const ProficiencyCatalog(weapons: [_dagger]),
        ),
        token: 'courantes',
        kind: ProficiencyTokenKind.weapon,
        locale: const Locale('en'),
      );

      expect(find.textContaining('Properties: '), findsOneWidget);
    });

    testWidgets('message d\'erreur en anglais', (tester) async {
      await _open(
        tester,
        _FakeProficiencyCatalogRepository(
          catalog: const ProficiencyCatalog(weapons: [_dagger]),
          failures: 1,
        ),
        token: 'courantes',
        kind: ProficiencyTokenKind.weapon,
        locale: const Locale('en'),
      );

      expect(
        find.text('Unable to load the catalog. Please try again.'),
        findsOneWidget,
      );
    });

    testWidgets('état vide "boucliers (non métalliques)" en anglais', (
      tester,
    ) async {
      await _open(
        tester,
        _FakeProficiencyCatalogRepository(
          catalog: const ProficiencyCatalog(shields: [_shield]),
        ),
        token: 'boucliers (non métalliques)',
        kind: ProficiencyTokenKind.armor,
        locale: const Locale('en'),
      );

      expect(
        find.text('No non-metal shield available in the current catalog.'),
        findsOneWidget,
      );
    });
  });
}
