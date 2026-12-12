// Tests de widget isolés de `ZeroHpIndicator` (décision du 09/11/2026,
// proposition P5) : icône + libellé (jamais la couleur seule), jamais de
// débordement même à grande échelle de police. Anciennement couverts via
// `CharacterVitalsCard` dans `character_vitals_card_zero_hp_test.dart`
// (retiré par le ticket Project #7 #340, `CharacterVitalsCard` supprimée —
// son contenu PV vit désormais dans
// `CharacterRadialVitalsHub`/`character_radial_vitals_hub_test.dart`, qui a
// sa propre couverture de l'état "0 PV" intégré au composite). Ce fichier ne
// couvre que le widget partagé lui-même, indépendamment de son appelant.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/widgets/zero_hp_indicator.dart';
import 'package:personnages/l10n/app_localizations.dart';

Future<void> _pump(
  WidgetTester tester, {
  Locale locale = const Locale('fr'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      home: const Scaffold(body: ZeroHpIndicator()),
    ),
  );
}

void main() {
  testWidgets('libellé "À 0 PV" et icône visibles', (tester) async {
    await _pump(tester);

    expect(find.text('À 0 PV'), findsOneWidget);
    expect(find.byIcon(Icons.heart_broken_outlined), findsOneWidget);
  });

  testWidgets('locale anglaise : "At 0 HP"', (tester) async {
    await _pump(tester, locale: const Locale('en'));

    expect(find.text('At 0 HP'), findsOneWidget);
  });

  testWidgets('largeur très étroite et texte x2 : le libellé passe à la ligne '
      'sans débordement (isolé, discrimine le Flexible)', (tester) async {
    final reported = <String>[];
    final previous = FlutterError.onError;
    FlutterError.onError = (details) => reported.add(details.toString());
    addTearDown(() => FlutterError.onError = previous);

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: const Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 90, child: ZeroHpIndicator()),
          ),
        ),
      ),
    );
    FlutterError.onError = previous;

    expect(find.text('À 0 PV'), findsOneWidget);
    expect(reported, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sémantique : libellé annoncé une seule fois, icône exclue', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pump(tester);

    expect(find.bySemanticsLabel(RegExp('À 0 PV')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ExcludeSemantics),
        matching: find.byIcon(Icons.heart_broken_outlined),
      ),
      findsOneWidget,
    );
    handle.dispose();
  });
}
