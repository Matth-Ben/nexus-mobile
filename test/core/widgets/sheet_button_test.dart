// Bouton des fenêtres de la Fiche V3 (ticket Project #7 #417, critères 11, 12,
// 15, 21 et 22 de la spec) : `V3SheetPV.dc.html:316`,
// `V3SheetObjet.dc.html:205`, `V3SheetSort.dc.html:218`,
// `V3DeResultat.dc.html:345` (variante sombre).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_control_surface.dart';

import 'display_scale_helpers.dart';

/// Monte [button] sur la largeur utile d'une fenêtre (marges de 22).
Future<void> _pump(
  WidgetTester tester,
  SheetButton button, {
  double width = 390,
  double scale = 1,
}) async {
  await useScaledView(tester, scale: scale, width: width);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: Padding(padding: const EdgeInsets.all(22), child: button),
        ),
      ),
    ),
  );
}

final _button = find.byType(SheetButton);

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(of: _button, matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration
        as BoxDecoration;

double _opacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.descendant(of: _button, matching: find.byType(Opacity)).first,
    )
    .opacity;

TextStyle _styleOf(WidgetTester tester, String label) =>
    tester.widget<Text>(find.text(label)).style!;

void main() {
  setUpAll(loadAppFonts);

  final radius = BorderRadius.circular(6);
  const goldShadow = [
    BoxShadow(color: AppColors.primaryButtonShadow, offset: Offset(0, 3)),
  ];

  group('critères 11 et 12 : cotes et couleurs', () {
    for (final (role, surface, decoration, textColor) in [
      (
        SheetButtonRole.secondary,
        SheetControlSurface.parchment,
        BoxDecoration(
          color: AppColors.parchmentCardAlt,
          borderRadius: radius,
          border: Border.all(color: AppColors.woodLight, width: 2),
        ),
        AppColors.textSecondary,
      ),
      (
        SheetButtonRole.primary,
        SheetControlSurface.parchment,
        BoxDecoration(
          gradient: AppColors.primaryButtonGradient,
          borderRadius: radius,
          border: Border.all(color: AppColors.woodLight, width: 2),
          boxShadow: goldShadow,
        ),
        AppColors.woodDark,
      ),
      (
        SheetButtonRole.destructive,
        SheetControlSurface.parchment,
        BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: AppColors.accentBrick, width: 2),
        ),
        AppColors.accentBrick,
      ),
      (
        SheetButtonRole.secondary,
        SheetControlSurface.dark,
        BoxDecoration(
          color: AppColors.darkSecondaryButton,
          borderRadius: radius,
          border: Border.all(color: AppColors.woodLight, width: 2),
        ),
        AppColors.textOnWood,
      ),
      (
        SheetButtonRole.primary,
        SheetControlSurface.dark,
        BoxDecoration(
          gradient: AppColors.primaryButtonGradient,
          borderRadius: radius,
          border: Border.all(color: AppColors.woodLight, width: 2),
          boxShadow: goldShadow,
        ),
        AppColors.woodDark,
      ),
    ]) {
      testWidgets('${role.name}, fond ${surface.name}', (tester) async {
        await _pump(
          tester,
          SheetButton(
            label: 'Retirer du sac',
            role: role,
            surface: surface,
            onPressed: () {},
          ),
        );

        // Critère 15 : toute la largeur offerte.
        expect(tester.getSize(_button), const Size(390 - 44, 46));
        expect(_decoration(tester), decoration);
        expect(_opacity(tester), 1);

        final style = _styleOf(tester, 'RETIRER DU SAC');
        expect(style.color, textColor);
        expect(style.fontFamily, 'PressStart2P');
        expect(style.fontSize, 8.5);
        final text = tester.getRect(find.text('RETIRER DU SAC'));
        // 14 caractères à chasse fixe, aucun interlettrage hérité du thème.
        expect(text.width, moreOrLessEquals(14 * 8.5, epsilon: 0.5));
        expect(
          (text.center - tester.getCenter(_button)).distance,
          lessThan(0.5),
        );
      });
    }
  });

  testWidgets('garde sa hauteur dans une zone plus haute que lui', (
    tester,
  ) async {
    await useScaledView(tester, scale: 1, width: 390);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Center(
            child: SheetButton(
              label: 'Fermer',
              role: SheetButtonRole.secondary,
              onPressed: () {},
            ),
          ),
        ),
      ),
    );
    expect(tester.getSize(_button).height, 46);
  });

  testWidgets('icône : 14, couleur du texte, 8 avant le libellé, le tout '
      'centré', (tester) async {
    await _pump(
      tester,
      SheetButton(
        label: 'Relancer',
        role: SheetButtonRole.primary,
        icon: const Icon(Icons.casino),
        onPressed: () {},
      ),
    );

    final icon = tester.getRect(find.byIcon(Icons.casino));
    final text = tester.getRect(find.text('RELANCER'));
    expect(icon.size, const Size(14, 14));
    expect(text.left - icon.right, 8);
    expect(
      (icon.left + text.right) / 2,
      moreOrLessEquals(tester.getCenter(_button).dx, epsilon: 0.5),
    );
    final glyph = tester.widget<RichText>(
      find.descendant(
        of: find.byIcon(Icons.casino),
        matching: find.byType(RichText),
      ),
    );
    expect(glyph.text.style!.color, AppColors.woodDark);
  });

  group('critère 21 : chargement', () {
    for (final (label, scale) in [
      ('Enregistrer', 1.0),
      // Trois lignes à ×1,5 sur 320 : le bouton est plus haut que 46.
      ('Tout garder comme éléments personnalisés', 1.5),
    ]) {
      testWidgets('« $label » : hauteur inchangée, indicateur de 20 à la place '
          'du contenu, libellé toujours lu, aucun appui', (tester) async {
        final handle = tester.ensureSemantics();
        var taps = 0;
        SheetButton button({required bool isLoading}) => SheetButton(
          label: label,
          role: SheetButtonRole.primary,
          icon: const Icon(Icons.casino),
          isLoading: isLoading,
          onPressed: () => taps++,
        );
        await _pump(tester, button(isLoading: false), width: 320, scale: scale);
        final height = tester.getSize(_button).height;

        await _pump(tester, button(isLoading: true), width: 320, scale: scale);
        expect(tester.getSize(_button).height, height);
        expect(_opacity(tester), 0.6);

        final loader = find.byType(CircularProgressIndicator);
        expect(tester.getSize(loader), const Size(20, 20));
        final indicator = tester.widget<CircularProgressIndicator>(loader);
        expect(indicator.strokeWidth, 2);
        expect(indicator.color, AppColors.woodDark);
        final hidden = tester.widget<Opacity>(
          find
              .ancestor(
                of: find.text(label.toUpperCase()),
                matching: find.byType(Opacity),
              )
              .first,
        );
        expect(hidden.opacity, 0);

        expect(
          tester.getSemantics(_button),
          isSemantics(
            label: label.toUpperCase(),
            isButton: true,
            hasEnabledState: true,
            isEnabled: false,
            hasTapAction: false,
          ),
        );
        await tester.tap(_button);
        expect(taps, 0);
        handle.dispose();
      });
    }
  });

  testWidgets('loadingLabel : lu à la place du libellé pendant le chargement '
      'seulement, jamais affiché, même hauteur', (tester) async {
    final handle = tester.ensureSemantics();
    SheetButton button({required bool isLoading}) => SheetButton(
      label: 'Dissoudre définitivement',
      role: SheetButtonRole.destructive,
      isLoading: isLoading,
      loadingLabel: 'Dissolution en cours…',
      onPressed: () {},
    );
    await _pump(tester, button(isLoading: false));
    final size = tester.getSize(_button);
    expect(
      tester.getSemantics(_button),
      isSemantics(label: 'DISSOUDRE DÉFINITIVEMENT', isEnabled: true),
    );

    await _pump(tester, button(isLoading: true));
    expect(tester.getSize(_button), size);
    expect(find.text('Dissolution en cours…'), findsNothing);
    expect(
      tester.getSemantics(_button),
      isSemantics(
        label: 'Dissolution en cours…',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
    handle.dispose();
  });

  testWidgets('critère 22 : désactivé, opacité 0,6 et aucun appui ; actif, '
      'un appui', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const SheetButton(
        label: 'Infliger',
        role: SheetButtonRole.primary,
        onPressed: null,
      ),
    );
    expect(_opacity(tester), 0.6);
    expect(
      tester.getSemantics(_button),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
    await tester.tap(_button);

    var taps = 0;
    await _pump(
      tester,
      SheetButton(
        label: 'Infliger',
        role: SheetButtonRole.primary,
        onPressed: () => taps++,
      ),
    );
    expect(
      tester.getSemantics(_button),
      isSemantics(isButton: true, isEnabled: true, hasTapAction: true),
    );
    await tester.tap(_button);
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('bouton seul, libellé très long : 2 lignes sur 390, 3 sur 320 '
      'à ×1,5, jamais coupé', (tester) async {
    final button = SheetButton(
      label: 'Tout garder comme éléments personnalisés',
      role: SheetButtonRole.secondary,
      onPressed: () {},
    );
    const line = 8.5 * 1.4;

    await _pump(tester, button);
    expect(tester.getSize(_button).height, 46);
    expect(
      tester.getSize(find.byType(RichText)).height,
      moreOrLessEquals(2 * line, epsilon: 1),
    );

    await _pump(tester, button, width: 320, scale: 1.5);
    expect(
      tester.getSize(_button).height,
      moreOrLessEquals(3 * line * 1.5 + 12, epsilon: 1),
    );
    expect(expectDisplayTextSane(tester, minSize: 8.5), 1);
  });
}
