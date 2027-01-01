import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../domain/creation_step_help.dart';

/// Ouvre l'aide contextuelle d'une étape de l'assistant de création (icône
/// "?" du bandeau bois de chaque écran d'étape) — voir
/// `docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md`, section
/// "Création de personnage (assistant pas-à-pas)".
///
/// Volontairement minimale : un paragraphe d'explication, sans pied.
Future<void> showStepHelpSheet(BuildContext context, StepHelpContent content) {
  return showSheetWindow<void>(
    context,
    builder: (sheetContext) => SheetWindow(
      title: content.title,
      content: Text(
        content.body,
        style: AppTypography.body(fontSize: 14, height: 1.4),
      ),
    ),
  );
}
