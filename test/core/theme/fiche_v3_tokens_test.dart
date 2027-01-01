// Jetons de la Fiche V3 (ticket Project #7 #415, T9, T10 et T14 de
// `docs/audit-maquettes-fiche-v3.md`) : valeurs lues dans les planches Claude
// Design, qui font foi au pixel (décision du 28/12/2026).

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/theme/app_typography.dart';

/// (nom, style, taille, graisse, interlettrage, interligne, couleur).
///
/// Interlettrage et interligne jamais omis (`null`) : un style sans
/// `letterSpacing` ou sans `height` hériterait du 0,25 et du 1,43 du thème
/// Material (ticket #416).
typedef _Spec = (String, TextStyle, double, FontWeight, double, double, Color);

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
      // Bouton de dé flottant : 50 (V3Perso:292), à 16 du bas, et 16 au-dessus
      // de lui.
      expect(AppSpacing.diceButton, 50);
      expect(AppSpacing.pageBottom, 82);
    });

    test('écarts entre tuiles de stat et entre puces', () {
      expect(AppSpacing.statTileGap, 8); // V3Perso:32
      expect(AppSpacing.chipGap, 5); // V3AptSuite:181
    });

    test('marges d\'une fenêtre (V3SheetPV:295)', () {
      expect(AppSpacing.sheetTop, 8);
      expect(AppSpacing.sheetSide, 18);
      expect(AppSpacing.sheetBottom, 24);
    });
  });

  group('couleurs (T14)', () {
    test('valeurs des planches', () {
      const expected = <String, (Color, int)>{
        'rowDivider': (AppColors.rowDivider, 0xFFE6D9B6),
        'placeholder': (AppColors.placeholder, 0xFFA08862),
        'accentBlueDark': (AppColors.accentBlueDark, 0xFF33526E),
        'sheetBarrier': (AppColors.sheetBarrier, 0x8C140C06), // V3SheetPV:294
        'sheetShadow': (AppColors.sheetShadow, 0x59000000), // V3SheetPV:295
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
    final pixel = <(String, TextStyle, double, double)>[
      ('pixelHeaderTitle', AppTypography.pixelHeaderTitle, 11, 1),
      ('pixelSheetTitle', AppTypography.pixelSheetTitle, 10, 1.5),
      ('pixelButton', AppTypography.pixelButton, 8.5, 1),
      ('pixelSegment', AppTypography.pixelSegment, 7.5, 1),
      ('pixelSegmentCompact', AppTypography.pixelSegmentCompact, 6.5, 1),
      ('pixelTab', AppTypography.pixelTab, 6.5, 1),
      ('pixelDiceTitle', AppTypography.pixelDiceTitle, 13, 1),
      ('pixelDiceValue', AppTypography.pixelDiceValue, 34, 1),
      ('pixelDiceHint', AppTypography.pixelDiceHint, 8, 1.9),
      ('pixelDiceOutcome', AppTypography.pixelDiceOutcome, 10, 1),
      ('pixelDiceTag', AppTypography.pixelDiceTag, 6.5, 1),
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
    const c4a3120 = Color(0xFF4A3120);
    // `line-height:normal` des planches : métriques `hhea` de Work Sans.
    const normal = 1.173;
    final specs = <_Spec>[
      ('cardTitle', AppTypography.cardTitle, 10, w8, 0.3, normal, c6b4226),
      ('cardMeta', AppTypography.cardMeta, 10, w7, 0, normal, c8a5a34),
      (
        'groupLabel',
        AppTypography.groupLabel,
        9,
        w8,
        0.4,
        normal,
        const Color(0xFF8A5A34),
      ),
      ('badge', AppTypography.badge, 10, w8, 0, normal, c2b1a10),
      ('badgeMini', AppTypography.badgeMini, 8, w8, 0, 1.2, c2b1a10),
      // V3Sorts:85
      ('badgeOrigin', AppTypography.badgeOrigin, 8.5, w7, 0, 1.2, c2b1a10),
      // V3AptSuite:181
      ('nameTag', AppTypography.nameTag, 10.5, w7, 0, normal, c2b1a10),
      // V3AptAptitudes:57
      (
        'rowTitleCompact',
        AppTypography.rowTitleCompact,
        12.5,
        FontWeight.w500,
        0,
        normal,
        c2b1a10,
      ),
      ('rowTitle', AppTypography.rowTitle, 12.5, w7, 0, 1.2, c2b1a10),
      ('rowSubtitle', AppTypography.rowSubtitle, 10, w4, 0, 1.3, c8a5a34),
      ('rowNote', AppTypography.rowNote, 10, w7, 0, 1.3, c2b1a10),
      // V3Sac:120
      (
        'rowTrailingText',
        AppTypography.rowTrailingText,
        10.5,
        w4,
        0,
        normal,
        c8a5a34,
      ),
      // V3Apt:46, :47, :176
      ('skillAbility', AppTypography.skillAbility, 9, w7, 0, 10 / 9, c8a5a34),
      ('skillBonus', AppTypography.skillBonus, 13, w8, 0, normal, c2b1a10),
      ('tagRowLabel', AppTypography.tagRowLabel, 10.5, w7, 0, normal, c6b4226),
      // V3Perso:197
      (
        'spellSlotLevelCompact',
        AppTypography.spellSlotLevelCompact,
        9,
        w8,
        0,
        10 / 9,
        c6b4226,
      ),
      // V3Apt:36
      (
        'spellSlotLevel',
        AppTypography.spellSlotLevel,
        11,
        w7,
        0,
        normal,
        c2b1a10,
      ),
      (
        'preparedCount',
        AppTypography.preparedCount,
        12,
        w8,
        0,
        normal,
        c2b1a10,
      ),
      (
        'preparedStatus',
        AppTypography.preparedStatus,
        10.5,
        w6,
        0,
        normal,
        c8a5a34,
      ),
      ('searchInput', AppTypography.searchInput, 12, w4, 0, normal, c2b1a10),
      // V3Equip:119-120
      (
        'weaponBarLabel',
        AppTypography.weaponBarLabel,
        7.5,
        w8,
        0.3,
        normal,
        c6b4226,
      ),
      ('weaponBarName', AppTypography.weaponBarName, 12, w7, 0, 1.2, c2b1a10),
      (
        'weaponBarDamage',
        AppTypography.weaponBarDamage,
        10.5,
        FontWeight.w600,
        0,
        1.2,
        c8a5a34,
      ),
      ('statLabel', AppTypography.statLabel, 8, w7, 0.3, normal, c6b4226),
      ('statValue', AppTypography.statValue, 15, w8, 0, 1.1, c2b1a10),
      (
        'statValueText',
        AppTypography.statValueText,
        13,
        w8,
        0,
        1.1, // V3Equip:36
        c2b1a10,
      ),
      (
        'statSuffix', // sans équivalent sur les planches
        AppTypography.statSuffix,
        11,
        w7,
        0,
        normal,
        const Color(0xFF3F7364),
      ),
      // V3Perso:201
      (
        'markerMinorSpell',
        AppTypography.markerMinorSpell,
        9,
        w8,
        0,
        normal,
        const Color(0xFF4A3120),
      ),
      // V3Perso:225
      (
        'markerLevel',
        AppTypography.markerLevel,
        10,
        w8,
        0,
        normal,
        const Color(0xFFF3E6C8),
      ),
      // V3Perso:133
      ('saveLabel', AppTypography.saveLabel, 8, w7, 0, 9 / 8, c6b4226),
      ('saveValue', AppTypography.saveValue, 13, w8, 0, 1.2, c2b1a10),
      ('abilityLabel', AppTypography.abilityLabel, 8.5, w7, 0, normal, c6b4226),
      ('abilityValue', AppTypography.abilityValue, 21, w8, 0, 1, c2b1a10),
      (
        'modifierPill',
        AppTypography.modifierPill,
        10,
        w8,
        0,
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
      ('levelValue', AppTypography.levelValue, 17, w8, 0, 1, c2b1a10),
      ('hpPill', AppTypography.hpPill, 13.5, w8, 0, normal, c2b1a10),
      ('tempHpBadge', AppTypography.tempHpBadge, 9.5, w7, 0, normal, c2b1a10),
      ('actionChip', AppTypography.actionChip, 11, w7, 0, normal, c6b4226),
      // FicheV2Multi:41-46
      (
        'classPillName',
        AppTypography.classPillName,
        11,
        w7,
        0,
        normal,
        const Color(0xFF3E2415),
      ),
      (
        'classPillNameSecondary',
        AppTypography.classPillNameSecondary,
        11,
        w6,
        0,
        normal,
        c4a3120,
      ),
      (
        'classPillLevel',
        AppTypography.classPillLevel,
        9.5,
        w8,
        0,
        normal,
        c2b1a10,
      ),
      ('filterChip', AppTypography.filterChip, 10.5, w7, 0, normal, c6b4226),
      (
        'headerName',
        AppTypography.headerName,
        16,
        w8,
        0,
        1.15,
        const Color(0xFFF3E6C8),
      ),
      (
        'headerSub',
        AppTypography.headerSub,
        11,
        w4,
        0,
        normal,
        const Color(0xFFD9C39A),
      ),
      (
        'sheetSubtitle',
        AppTypography.sheetSubtitle,
        11.5,
        w4,
        0,
        normal,
        c8a5a34,
      ),
      // V3SheetRepos:307, :308, :314 ; V3SheetPV:310
      ('sheetBody', AppTypography.sheetBody, 12, w4, 0, 1.5, c4a3120),
      ('sheetHint', AppTypography.sheetHint, 11, w4, 0, normal, c8a5a34),
      (
        'infoTileLabel',
        AppTypography.infoTileLabel,
        8.5,
        w7,
        0.3,
        normal,
        c6b4226,
      ),
      (
        'infoTileValue',
        AppTypography.infoTileValue,
        12.5,
        w7,
        0,
        normal,
        c2b1a10,
      ),
      ('amountValue', AppTypography.amountValue, 30, w8, 0, normal, c2b1a10),
      // V3SheetEtats:305, V3DeLibre:339
      (
        'sheetRowDetail',
        AppTypography.sheetRowDetail,
        10.5,
        w4,
        0,
        1.35,
        c8a5a34,
      ),
      (
        'compactStepperValue',
        AppTypography.compactStepperValue,
        18,
        w8,
        0,
        1,
        c2b1a10,
      ),
      // Sans équivalent sur les planches.
      (
        'sheetGroupTitle',
        AppTypography.sheetGroupTitle,
        11,
        w7,
        0,
        normal,
        c8a5a34,
      ),
      ('sheetNote', AppTypography.sheetNote, 11, w4, 0, 1.35, c2b1a10),
      ('dieResult', AppTypography.dieResult, 13, w7, 0, normal, c2b1a10),
      ('quickAmount', AppTypography.quickAmount, 11.5, w8, 0, normal, c2b1a10),
      ('previewLine', AppTypography.previewLine, 12.5, w4, 0, normal, c2b1a10),
      ('menuItem', AppTypography.menuItem, 13, w7, 0, normal, c2b1a10),
      ('identityName', AppTypography.identityName, 15, w8, 0, normal, c2b1a10),
      ('classLevelValue', AppTypography.classLevelValue, 19, w8, 0, 1, c2b1a10),
      (
        'diceOverline',
        AppTypography.diceOverline,
        10,
        w7,
        2.2,
        normal,
        const Color(0xFFC9A25A),
      ),
      (
        'diceBonusLabel',
        AppTypography.diceBonusLabel,
        9.5,
        w7,
        2,
        normal,
        c2b1a10,
      ),
      ('diceTileValue', AppTypography.diceTileValue, 17, w8, 0, 1, c2b1a10),
      (
        'diceTileLabel',
        AppTypography.diceTileLabel,
        10,
        w6,
        0,
        normal,
        c2b1a10,
      ),
      ('diceSum', AppTypography.diceSum, 14, w7, 0, normal, c2b1a10),
      (
        'diceDetail',
        AppTypography.diceDetail,
        10.5,
        w4,
        0,
        normal,
        const Color(0xFFB08C5E),
      ),
    ];

    test('interlignes naturels : métriques des polices embarquées', () {
      expect(AppTypography.workSansNormalLineHeight, normal);
      expect(AppTypography.pixelNormalLineHeight, 1);
      for (final (file, expected) in [
        ('WorkSans-VariableFont_wght.ttf', normal),
        ('PressStart2P-Regular.ttf', 1.0),
      ]) {
        final font = ByteData.sublistView(
          File('assets/fonts/$file').readAsBytesSync(),
        );
        int table(String tag) {
          for (var i = 0; i < font.getUint16(4); i++) {
            final record = 12 + 16 * i;
            final name = String.fromCharCodes([
              for (var j = 0; j < 4; j++) font.getUint8(record + j),
            ]);
            if (name == tag) return font.getUint32(record + 8);
          }
          throw StateError('Table $tag absente de $file');
        }

        final unitsPerEm = font.getUint16(table('head') + 18);
        final hhea = table('hhea');
        final ascender = font.getInt16(hhea + 4);
        final descender = font.getInt16(hhea + 6);
        final lineGap = font.getInt16(hhea + 8);
        expect(
          (ascender - descender + lineGap) / unitsPerEm,
          closeTo(expected, 1e-9),
          reason: file,
        );
      }
    });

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
