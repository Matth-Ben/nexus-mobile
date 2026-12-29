// Jetons de la Fiche V3 (ticket Project #7 #415, T9, T10 et T14 de
// `docs/audit-maquettes-fiche-v3.md`) : valeurs lues dans les planches Claude
// Design, qui font foi au pixel (décision du 28/12/2026).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/theme/app_typography.dart';

/// (nom, style, taille, graisse, interlettrage, interligne, couleur).
typedef _Spec = (
  String,
  TextStyle,
  double,
  FontWeight,
  double?,
  double?,
  Color,
);

void main() {
  group('rayons (T14)', () {
    test('valeurs des planches', () {
      expect(AppRadius.card, 8); // V3Perso:33
      expect(AppRadius.tile, 6); // V3Perso:120
      expect(AppRadius.sheet, 18); // V3SheetPV:295
      expect(AppRadius.subCard, 7); // V3AptAptitudes:40
      expect(AppRadius.badge, 4);
      expect(AppRadius.segment, 5);
    });

    test('alias sans doublon de valeur', () {
      expect(AppRadius.conditionsAddButton, AppRadius.badge);
      expect(AppRadius.segment, AppRadius.md);
    });
  });

  group('gabarit de page (T9, V3Perso:31)', () {
    test('marges et écart entre blocs', () {
      expect(AppSpacing.pageTop, 12);
      expect(AppSpacing.pageSide, AppSpacing.md);
      expect(AppSpacing.pageSide, 16);
      expect(AppSpacing.blockGap, AppSpacing.sm);
      expect(AppSpacing.blockGap, 10);
      expect(AppSpacing.pagePadding, const EdgeInsets.fromLTRB(16, 12, 16, 0));
    });
  });

  group('couleurs (T14)', () {
    test('valeurs des planches', () {
      const expected = <String, (Color, int)>{
        'rowDivider': (AppColors.rowDivider, 0xFFE6D9B6),
        'placeholder': (AppColors.placeholder, 0xFFA08862),
        'accentBlueDark': (AppColors.accentBlueDark, 0xFF33526E),
        'diceTileBg': (AppColors.diceTileBg, 0xFF24150A),
        'diceFrameDeep': (AppColors.diceFrameDeep, 0xFF170C05),
        'diceFrameCenter': (AppColors.diceFrameCenter, 0xFF3A2212),
        'diceOverline': (AppColors.diceOverline, 0xFFC9A25A),
        'diceFaceText': (AppColors.diceFaceText, 0xFFF6D77A),
        'diceCritSpark': (AppColors.diceCritSpark, 0xFFFFF1B8),
        'diceBonusIcon': (AppColors.diceBonusIcon, 0xFFB98725),
        'diceMuted': (AppColors.diceMuted, 0xFF8A6A45),
        'diceDetail': (AppColors.diceDetail, 0xFFB08C5E),
        'diceFailure': (AppColors.diceFailure, 0xFFE0705A),
      };
      for (final MapEntry(:key, :value) in expected.entries) {
        expect(value.$1, Color(value.$2), reason: key);
      }
    });

    test('placeholder est un alias de gaugeTrackBorder', () {
      expect(AppColors.placeholder, AppColors.gaugeTrackBorder);
    });
  });

  group('AppTypography.body : interlettrage', () {
    test('null par défaut (inchangé), transmis sinon', () {
      expect(AppTypography.body().letterSpacing, isNull);
      expect(AppTypography.body(letterSpacing: 0.3).letterSpacing, 0.3);
    });

    test('display() garde son interlettrage par défaut de 0,5', () {
      expect(AppTypography.display(fontSize: 11).letterSpacing, 0.5);
    });
  });

  group('styles pixel (T10)', () {
    final pixel = <(String, TextStyle, double, double?)>[
      ('pixelHeaderTitle', AppTypography.pixelHeaderTitle, 11, null),
      ('pixelSheetTitle', AppTypography.pixelSheetTitle, 10, 1.5),
      ('pixelButton', AppTypography.pixelButton, 8.5, null),
      ('pixelSegment', AppTypography.pixelSegment, 7.5, null),
      ('pixelSegmentCompact', AppTypography.pixelSegmentCompact, 6.5, null),
      ('pixelTab', AppTypography.pixelTab, 6.5, null),
      ('pixelDiceTitle', AppTypography.pixelDiceTitle, 13, null),
      ('pixelDiceValue', AppTypography.pixelDiceValue, 34, 1),
      ('pixelDiceHint', AppTypography.pixelDiceHint, 8, 1.9),
      ('pixelDiceOutcome', AppTypography.pixelDiceOutcome, 10, null),
      ('pixelDiceTag', AppTypography.pixelDiceTag, 6.5, null),
    ];

    test(
      'police pixel, taille et interligne des planches, interlettrage nul',
      () {
        for (final (name, style, size, height) in pixel) {
          expect(style.fontFamily, 'PressStart2P', reason: name);
          expect(style.fontSize, size, reason: name);
          expect(style.height, height, reason: name);
          expect(style.letterSpacing, 0, reason: name);
          expect(style.color, const Color(0xFF2B1A10), reason: name);
        }
      },
    );

    test('tailles admises par le plancher Q1', () {
      for (final (name, style, _, _) in pixel) {
        final size = style.fontSize!;
        expect(size, greaterThanOrEqualTo(AppTypography.minDisplayFontSize));
        expect(
          size >= 11 || AppTypography.smallDisplayFontSizes.contains(size),
          isTrue,
          reason: '$name : $size px hors des tailles de planche',
        );
      }
    });
  });

  group('styles Work Sans de la Fiche V3', () {
    const w4 = FontWeight.w400;
    const w6 = FontWeight.w600;
    const w7 = FontWeight.w700;
    const w8 = FontWeight.w800;
    // Couleurs attendues en hexadécimal, telles que lues dans les planches
    // (et non par le nom du jeton), pour vérifier la valeur.
    const c2b1a10 = Color(0xFF2B1A10);
    const c8a5a34 = Color(0xFF8A5A34);
    const c6b4226 = Color(0xFF6B4226);
    final specs = <_Spec>[
      ('cardTitle', AppTypography.cardTitle, 10, w8, 0.3, null, c6b4226),
      ('cardMeta', AppTypography.cardMeta, 10, w7, null, null, c8a5a34),
      (
        'groupLabel',
        AppTypography.groupLabel,
        9,
        w8,
        0.4,
        null,
        const Color(0xFF8A5A34),
      ),
      ('badge', AppTypography.badge, 10, w8, null, null, c2b1a10),
      ('badgeMini', AppTypography.badgeMini, 8, w8, null, null, c2b1a10),
      ('rowTitle', AppTypography.rowTitle, 12.5, w7, null, 1.2, c2b1a10),
      ('rowSubtitle', AppTypography.rowSubtitle, 10, w4, null, 1.3, c8a5a34),
      ('statLabel', AppTypography.statLabel, 8, w7, 0.3, null, c6b4226),
      ('statValue', AppTypography.statValue, 15, w8, null, 1.1, c2b1a10),
      (
        'statValueText',
        AppTypography.statValueText,
        13,
        w8,
        null,
        null,
        c2b1a10,
      ),
      ('saveValue', AppTypography.saveValue, 13, w8, null, 1.2, c2b1a10),
      (
        'abilityLabel',
        AppTypography.abilityLabel,
        8.5,
        w7,
        null,
        null,
        c6b4226,
      ),
      ('abilityValue', AppTypography.abilityValue, 21, w8, null, 1, c2b1a10),
      (
        'modifierPill',
        AppTypography.modifierPill,
        10,
        w8,
        null,
        1.5,
        const Color(0xFF4A3120),
      ),
      (
        'levelLabel',
        AppTypography.levelLabel,
        7,
        w7,
        0.5,
        1,
        const Color(0xFF3E2415),
      ),
      ('levelValue', AppTypography.levelValue, 17, w8, null, 1, c2b1a10),
      ('hpPill', AppTypography.hpPill, 13.5, w8, null, null, c2b1a10),
      ('tempHpBadge', AppTypography.tempHpBadge, 9.5, w7, null, null, c2b1a10),
      ('actionChip', AppTypography.actionChip, 11, w7, null, null, c6b4226),
      ('filterChip', AppTypography.filterChip, 10.5, w7, null, null, c6b4226),
      (
        'headerName',
        AppTypography.headerName,
        16,
        w8,
        null,
        1.15,
        const Color(0xFFF3E6C8),
      ),
      (
        'headerSub',
        AppTypography.headerSub,
        11,
        w4,
        null,
        null,
        const Color(0xFFD9C39A),
      ),
      (
        'sheetSubtitle',
        AppTypography.sheetSubtitle,
        11.5,
        w4,
        null,
        null,
        c8a5a34,
      ),
      ('quickAmount', AppTypography.quickAmount, 11.5, w8, null, null, c2b1a10),
      ('previewLine', AppTypography.previewLine, 12.5, w4, null, null, c2b1a10),
      ('menuItem', AppTypography.menuItem, 13, w7, null, null, c2b1a10),
      ('identityName', AppTypography.identityName, 15, w8, null, null, c2b1a10),
      (
        'classLevelValue',
        AppTypography.classLevelValue,
        19,
        w8,
        null,
        1,
        c2b1a10,
      ),
      (
        'diceOverline',
        AppTypography.diceOverline,
        10,
        w7,
        2.2,
        null,
        const Color(0xFFC9A25A),
      ),
      (
        'diceBonusLabel',
        AppTypography.diceBonusLabel,
        9.5,
        w7,
        2,
        null,
        c2b1a10,
      ),
      ('diceTileValue', AppTypography.diceTileValue, 17, w8, null, 1, c2b1a10),
      (
        'diceTileLabel',
        AppTypography.diceTileLabel,
        10,
        w6,
        null,
        null,
        c2b1a10,
      ),
      ('diceSum', AppTypography.diceSum, 14, w7, null, null, c2b1a10),
      (
        'diceDetail',
        AppTypography.diceDetail,
        10.5,
        w4,
        null,
        null,
        const Color(0xFFB08C5E),
      ),
    ];

    test('police corps et valeurs des planches', () {
      for (final (name, style, size, weight, spacing, height, color) in specs) {
        expect(style.fontFamily, 'WorkSans', reason: name);
        expect(style.fontSize, size, reason: name);
        expect(style.fontWeight, weight, reason: name);
        expect(style.letterSpacing, spacing, reason: name);
        expect(style.height, height, reason: name);
        expect(style.color, color, reason: name);
      }
    });

    test('aucun style sous le plancher corps de 7 px (Q1)', () {
      for (final (name, style, _, _, _, _, _) in specs) {
        expect(
          style.fontSize,
          greaterThanOrEqualTo(AppTypography.minBodyFontSize),
          reason: name,
        );
      }
    });
  });
}
