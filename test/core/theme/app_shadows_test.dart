// Tests unitaires d'`AppShadows` (ticket Project #7 #348, point 6) : ombre
// "à décalage net" (zéro flou), qui remplace l'ancienne `elementPop`
// (ombre diffuse floutée, ticket #346) sans équivalent réel dans la
// maquette source.

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_shadows.dart';

void main() {
  group('hardPop', () {
    test('zéro flou (blurRadius 0), décalage vertical par défaut 2', () {
      final shadow = AppShadows.hardPop(AppColors.woodDark);

      expect(shadow, hasLength(1));
      expect(shadow.single.blurRadius, 0);
      expect(shadow.single.offset, const Offset(0, 2));
      expect(shadow.single.color, AppColors.woodDark);
    });

    test('offsetY personnalisable', () {
      final shadow = AppShadows.hardPop(AppColors.woodDark, offsetY: 3);

      expect(shadow.single.offset, const Offset(0, 3));
    });
  });

  test('abilityCircle : couleur #D8C6A0 exacte de la maquette '
      '(FicheV2Multi5.dc.html.html:159)', () {
    expect(
      AppShadows.abilityCircle.single.color,
      AppColors.abilityCircleShadow,
    );
    expect(AppShadows.abilityCircle.single.blurRadius, 0);
  });

  test('levelAndHpPill : couleur wood.dark (#3E2415) exacte de la maquette '
      '(FicheV2.dc.html.html:78 et :84)', () {
    expect(AppShadows.levelAndHpPill.single.color, AppColors.woodDark);
    expect(AppShadows.levelAndHpPill.single.blurRadius, 0);
  });

  test('sheet (V3SheetPV:295) : filet net de 1 au-dessus de la fenêtre, peint '
      'par-dessus l\'ombre diffuse', () {
    final [diffuse, line] = AppShadows.sheet;

    expect(diffuse.color, const Color(0x59000000));
    expect(diffuse.offset, const Offset(0, -12));
    // Écart-type d'un flou CSS de 30.
    expect(diffuse.blurSigma, closeTo(15, 0.1));
    expect(line.color, const Color(0xFF3E2415));
    expect(line.offset, const Offset(0, -1));
    expect(line.blurRadius, 0);
  });
}
