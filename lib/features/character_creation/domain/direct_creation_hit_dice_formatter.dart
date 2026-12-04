import 'direct_creation_class_build.dart';

/// Formatte les dés de vie d'un personnage multiclasse construit
/// directement — `docs/regles-creation-niveau-n.md` section 7 : un terme PAR
/// classe, jamais fusionné ni moyenné (ex. "3d10 + 2d8", jamais "5d9").
///
/// La classe de départ est toujours placée en premier terme — même ordre que
/// la ligne "Classes" du récapitulatif (`docs/spec-creation-niveau-n.md`
/// section 9).
abstract final class DirectCreationHitDiceFormatter {
  static String format(List<DirectCreationClassBuild> classes) {
    final ordered = [
      ...classes.where((entry) => entry.isPrimary),
      ...classes.where((entry) => !entry.isPrimary),
    ];
    return ordered.map((entry) => '${entry.level}d${entry.hitDie}').join(' + ');
  }
}
