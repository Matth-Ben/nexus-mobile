import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';
import 'tile_surface.dart';

/// Thème Material de "Nexus JDR — Personnages", assemblé à partir des tokens
/// de `docs/cahier-des-charges/10-design-system.md`.
///
/// Ce thème couvre le rendu "par défaut" des écrans (fond parchemin, champs
/// de formulaire, bouton Material standard). Les écrans "scène" (connexion,
/// liste des personnages, récapitulatifs ponctuels — voir section 6 du
/// design système) posent leur propre fond dégradé par-dessus via
/// `SceneScaffold` (`core/widgets/scene_scaffold.dart`) plutôt que de passer
/// par `scaffoldBackgroundColor`. De même, le bouton primaire "dégradé or"
/// exact de la maquette est un composant dédié (`core/widgets/primary_button.dart`)
/// plutôt qu'un `ElevatedButton` : `ButtonStyle` ne supporte pas nativement
/// un fond en dégradé, `elevatedButtonTheme` ci-dessous reste le style de
/// secours pour tout `ElevatedButton` Material générique.
abstract final class AppTheme {
  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.goldEnd,
      primary: AppColors.goldEnd,
      onPrimary: AppColors.woodDark,
      secondary: AppColors.woodMedium,
      onSecondary: AppColors.textOnWood,
      surface: AppColors.parchmentCard,
      onSurface: AppColors.textPrimary,
      error: AppColors.accentBrick,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.parchmentBg,
      textTheme: AppTypography.textTheme,
      inputDecorationTheme: _inputDecorationTheme(
        fillColor: AppColors.parchmentCard,
        radius: AppRadius.sm,
        borderWidth: AppBorders.card,
      ),
      // Le `textStyle` display ci-dessous n'est pas plafonné par le thème (un
      // `ThemeData` ne peut pas imposer un `TextScaler`) : tout `ElevatedButton`
      // doit donc recevoir un `DisplayText(tier: DisplayTier.control)` comme
      // enfant. Seul usage à ce jour : le bouton "Réessayer" de `lib/main.dart`
      // (migré). Les `TextButton`, `PopupMenuItem`, `ChoiceChip` et titres
      // d'`AlertDialog` héritent du `textTheme` en police corps (D192, PR 3).
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.goldEnd,
          foregroundColor: AppColors.woodDark,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: const BorderSide(
              color: AppColors.woodLight,
              width: AppBorders.card,
            ),
          ),
          textStyle: AppTypography.display(
            fontSize: 11,
            color: AppColors.woodDark,
          ),
        ),
      ),
      // `MainActionsRapides.dc.html:104-108` (ticket Project #7 #419). Le thème
      // ne règle ni les marges internes (`SnackBarBody`), ni la police de
      // l'action (`showUndoSnackBar`), ni l'ombre : l'élévation en approche
      // `0 6px 16px rgba(0,0,0,.35)`.
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.snackBarBg,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.tile),
        ),
        insetPadding: const EdgeInsets.fromLTRB(
          AppSpacing.sheetSide,
          0,
          AppSpacing.sheetSide,
          AppSpacing.sm,
        ),
        contentTextStyle: AppTypography.body(
          fontSize: 12,
          color: AppColors.textOnWood,
        ),
        actionTextColor: AppColors.goldStart,
      ),
    );
  }

  /// [base] dans une fenêtre basse de la Fiche V3 (ticket Project #7 #418),
  /// posé par `SheetWindow` et par elle seule. La feuille est en
  /// [AppColors.parchmentCard] : champs (`V3SheetHistoire.dc.html:102`) et
  /// tuiles ([TileSurface]) y passent en [AppColors.parchmentBg] pour se
  /// détacher.
  static ThemeData sheetWindow(ThemeData base) => base.copyWith(
    inputDecorationTheme: _inputDecorationTheme(
      fillColor: AppColors.parchmentBg,
      radius: AppRadius.tile,
      borderWidth: 1.5,
      // `V3SheetHistoire.dc.html:126`. Sans lui, Material met un filet gris.
      disabledBorderColor: AppColors.dividerMuted,
    ),
    extensions: const [TileSurface(AppColors.parchmentBg)],
  );

  static InputDecorationTheme _inputDecorationTheme({
    required Color fillColor,
    required double radius,
    required double borderWidth,
    Color? disabledBorderColor,
  }) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(radius),
      borderSide: BorderSide(color: color, width: borderWidth),
    );
    return InputDecorationTheme(
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.sm,
      ),
      constraints: const BoxConstraints(minHeight: 44),
      hintStyle: AppTypography.body(color: AppColors.textMuted),
      errorMaxLines: 2,
      errorStyle: AppTypography.body(
        fontSize: 12,
        color: AppColors.accentBrick,
        fontWeight: FontWeight.w600,
      ),
      border: border(AppColors.woodLight),
      enabledBorder: border(AppColors.woodLight),
      disabledBorder: disabledBorderColor == null
          ? null
          : border(disabledBorderColor),
      focusedBorder: border(AppColors.woodMedium),
      errorBorder: border(AppColors.accentBrick),
      focusedErrorBorder: border(AppColors.accentBrick),
    );
  }
}
