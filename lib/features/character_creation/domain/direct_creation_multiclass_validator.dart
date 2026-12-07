import '../../characters/domain/multiclass_prerequisites.dart';
import 'direct_creation_class_build.dart';

/// Garde-fous RAW de la construction directe multiclasse —
/// `docs/regles-creation-niveau-n.md` sections 8.1, 9.1, 9.2 et 9.5.
///
/// Chaque vérification est indépendante (pas de booléen `isValid` unique)
/// pour que l'écran affiche un message différent par cause, voir
/// `docs/spec-creation-niveau-n.md` section 7 ("garde-fous visuels").
abstract final class DirectCreationMulticlassValidator {
  /// RAW doc §9.1 : la somme des niveaux de classe doit être EXACTEMENT
  /// [totalLevel] — jamais plus, jamais moins.
  static bool sumMatchesTotalLevel({
    required int totalLevel,
    required List<DirectCreationClassBuild> classes,
  }) => classes.fold(0, (sum, entry) => sum + entry.level) == totalLevel;

  /// RAW doc §9.2 : exactement UNE classe de départ parmi [classes] (jamais
  /// 0, jamais 2+).
  static bool hasExactlyOnePrimaryClass(
    List<DirectCreationClassBuild> classes,
  ) => classes.where((entry) => entry.isPrimary).length == 1;

  /// RAW doc §9.5 : aucune classe individuelle hors 1-20 — trivialement vrai
  /// une fois [sumMatchesTotalLevel] respecté avec un `totalLevel` déjà
  /// borné 1-20, mais vérifié explicitement comme demandé par la RAW doc.
  static bool allClassLevelsWithinBounds(
    List<DirectCreationClassBuild> classes,
  ) => classes.every((entry) => entry.level >= 1 && entry.level <= 20);

  /// RAW doc §8.1 : mono-classe ([classes.length] < 2) -> AUCUN prérequis à
  /// vérifier, quels que soient les scores. Deux classes ou plus -> TOUTES
  /// (classe de départ incluse) doivent remplir leur propre clause de
  /// prérequis de multiclassage (`MulticlassPrerequisites.meetsRequirement`).
  ///
  /// Retourne les noms de classe qui échouent (liste vide si tout va bien,
  /// ou si mono-classe). [finalAbilityScores] : scores FINAUX (bonus raciaux
  /// déjà inclus), jamais les scores de base.
  static List<String> classesFailingMulticlassPrerequisite({
    required List<DirectCreationClassBuild> classes,
    required Map<String, int> finalAbilityScores,
  }) {
    if (classes.length < 2) return const [];
    return [
      for (final entry in classes)
        if (!MulticlassPrerequisites.meetsRequirement(
          entry.className,
          finalAbilityScores,
        ))
          entry.className,
    ];
  }

  /// Message du bandeau d'erreur (`AlertBanner`) pour [failingClasses] —
  /// généralement le résultat de [classesFailingMulticlassPrerequisite],
  /// consommé par l'étape Récapitulatif (`presentation/summary_step_screen.dart`)
  /// ET la défense en profondeur de `data/character_creation_repository.dart
  /// ::createCharacter`, pour ne jamais risquer une divergence de message
  /// entre les deux. Une ligne par classe en échec, format "{Classe} :
  /// nécessite {prérequis}" (voir `MulticlassPrerequisites
  /// .requirementDescription`), séparées par un retour à la ligne — chaîne
  /// vide si [failingClasses] est vide.
  static String multiclassPrerequisiteFailureMessage(
    List<String> failingClasses,
  ) {
    if (failingClasses.isEmpty) return '';
    return failingClasses
        .map(
          (className) =>
              '$className : nécessite '
              '${MulticlassPrerequisites.requirementDescription(className)}',
        )
        .join('\n');
  }
}
