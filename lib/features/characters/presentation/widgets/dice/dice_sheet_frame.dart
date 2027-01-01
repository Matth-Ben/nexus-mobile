import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/widgets/system_bars.dart';

/// Fond parchemin d'une fenêtre de dé, jusqu'au bas de l'écran : [child]
/// s'arrête au-dessus de la barre de navigation du système.
class DiceSheetFrame extends StatelessWidget {
  const DiceSheetFrame({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => SystemBars.onLight(
    child: ColoredBox(
      color: AppColors.parchmentBg,
      child: SafeArea(top: false, child: child),
    ),
  );
}
