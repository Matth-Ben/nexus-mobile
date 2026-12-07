import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../characters/domain/arcane_shots_known_progression.dart';
import '../../characters/domain/elemental_disciplines_known_progression.dart';
import '../../characters/domain/infusions_known_progression.dart';
import '../../characters/domain/maneuvers_known_progression.dart';
import '../../characters/domain/metamagic_known_progression.dart';
import '../../characters/domain/runes_known_progression.dart';

/// Les 6 mécaniques du Groupe A (RAW doc section 1, risque bas, même patron
/// exact) couvertes par [ClassFeatureChoiceLoopScreen] — ticket Project #7
/// PR 5/6, `docs/spec-choix-classe-avances.md` section 1.
enum ClassFeatureMechanicKind {
  maneuver,
  arcaneShot,
  rune,
  elementalDiscipline,
  metamagic,
  infusion,
}

/// Métadonnées fixes d'une mécanique du Groupe A — table de reprise exacte
/// de `docs/spec-choix-classe-avances.md` section 0 (icône/couleur d'accent/
/// titre). [subclassName] (Manœuvres/Tirs arcaniques/Runes/Disciplines
/// élémentaires, aptitudes de SOUS-classe) XOR [className] (Métamagie/
/// Infusions, aptitudes de CLASSE) — jamais les deux à la fois, voir
/// `domain/*_known_progression.dart` pour la source de chaque nom.
class ClassFeatureMechanicDefinition {
  const ClassFeatureMechanicDefinition({
    required this.kind,
    required this.optionType,
    required this.title,
    required this.sectionTitle,
    required this.icon,
    required this.color,
    this.subclassName,
    this.className,
  }) : assert(
         (subclassName == null) != (className == null),
         'Une mécanique du Groupe A est gatée par une sous-classe OU par '
         'une classe, jamais les deux ni aucune des deux.',
       );

  final ClassFeatureMechanicKind kind;

  /// `class_options.option_type` — voir
  /// `data/character_creation_repository.dart::fetchClassFeatureOptionCatalog`.
  final String optionType;

  /// Titre du bandeau de [ClassFeatureChoiceLoopScreen] pour cette itération
  /// (ex. "Manœuvres") — `docs/spec-choix-classe-avances.md` section 1.
  final String title;

  /// Titre de section de la liste (ex. "MANŒUVRES CONNUES"), majuscules —
  /// même convention que `_SectionHeader` du reste du module.
  final String sectionTitle;

  final IconData icon;
  final Color color;

  /// Nom de la SOUS-CLASSE qui déclenche cette mécanique (Guerrier/Moine),
  /// `null` pour une aptitude de CLASSE (voir [className]).
  final String? subclassName;

  /// Nom de la CLASSE qui déclenche cette mécanique (Ensorceleur/
  /// Artificier), `null` pour une aptitude de SOUS-classe (voir
  /// [subclassName]).
  final String? className;

  /// `true` pour une aptitude de CLASSE (Métamagie/Infusions) : le catalogue
  /// se filtre par `class_options.class_id`, jamais `subclass_id` — voir
  /// `data/character_creation_repository.dart::fetchClassFeatureOptionCatalog`.
  bool get isClassAptitude => className != null;
}

/// Table des 6 mécaniques du Groupe A et calcul du quota total à un niveau
/// de classe donné — ticket Project #7 PR 5/6.
///
/// **Rappel RAW critique (D280, confirmé par `regles-dnd`)** : [totalAtLevel]
/// pour [ClassFeatureMechanicKind.metamagic] n'utilise JAMAIS la branche
/// `edition = '2024'` de `MetamagicKnownProgression` — toujours la table 2014
/// (`metamagicKnownByLevel2014`), le projet verrouillant cette édition pour
/// cette mécanique quelle que soit `CharacterCreationDraft.edition`.
abstract final class ClassFeatureMechanics {
  static const maneuver = ClassFeatureMechanicDefinition(
    kind: ClassFeatureMechanicKind.maneuver,
    optionType: 'manoeuvre',
    title: 'Manœuvres',
    sectionTitle: 'MANŒUVRES CONNUES',
    icon: Icons.shield_moon,
    color: AppColors.accentBlue,
    subclassName: ManeuversKnownProgression.subclassName,
  );

  static const arcaneShot = ClassFeatureMechanicDefinition(
    kind: ClassFeatureMechanicKind.arcaneShot,
    optionType: 'tir_arcanique',
    title: 'Tirs arcaniques',
    sectionTitle: 'TIRS ARCANIQUES CONNUS',
    icon: Icons.gps_fixed,
    color: AppColors.accentBrick,
    subclassName: ArcaneShotsKnownProgression.subclassName,
  );

  static const rune = ClassFeatureMechanicDefinition(
    kind: ClassFeatureMechanicKind.rune,
    optionType: 'rune',
    title: 'Runes',
    sectionTitle: 'RUNES CONNUES',
    icon: Icons.font_download,
    color: AppColors.accentTeal,
    subclassName: RunesKnownProgression.subclassName,
  );

  static const elementalDiscipline = ClassFeatureMechanicDefinition(
    kind: ClassFeatureMechanicKind.elementalDiscipline,
    optionType: 'discipline_elementaire',
    title: 'Disciplines élémentaires',
    sectionTitle: 'DISCIPLINES ÉLÉMENTAIRES CONNUES',
    icon: Icons.whatshot,
    color: AppColors.accentBrick,
    subclassName: ElementalDisciplinesKnownProgression.subclassName,
  );

  static const metamagic = ClassFeatureMechanicDefinition(
    kind: ClassFeatureMechanicKind.metamagic,
    optionType: 'metamagie',
    title: 'Métamagie',
    sectionTitle: 'OPTIONS DE MÉTAMAGIE CONNUES',
    icon: Icons.auto_fix_high,
    color: AppColors.accentViolet,
    className: MetamagicKnownProgression.className,
  );

  static const infusion = ClassFeatureMechanicDefinition(
    kind: ClassFeatureMechanicKind.infusion,
    optionType: 'infusion',
    title: 'Infusions',
    sectionTitle: 'INFUSIONS CONNUES',
    icon: Icons.science,
    color: AppColors.accentViolet,
    className: InfusionsKnownProgression.className,
  );

  static const List<ClassFeatureMechanicDefinition> all = [
    maneuver,
    arcaneShot,
    rune,
    elementalDiscipline,
    metamagic,
    infusion,
  ];

  static ClassFeatureMechanicDefinition definitionFor(
    ClassFeatureMechanicKind kind,
  ) => all.firstWhere((definition) => definition.kind == kind);

  /// Quota total (`table[level]` en une fois, jamais un delta de montée de
  /// niveau — RAW doc section 1) connu à [level] pour [kind]. 0 si [level]
  /// est en dehors de 1-20 ou si le palier n'est pas encore atteint.
  static int totalAtLevel(ClassFeatureMechanicKind kind, int level) {
    switch (kind) {
      case ClassFeatureMechanicKind.maneuver:
        return ManeuversKnownProgression.maneuversKnownByLevel[level] ?? 0;
      case ClassFeatureMechanicKind.arcaneShot:
        return ArcaneShotsKnownProgression.arcaneShotsKnownByLevel[level] ?? 0;
      case ClassFeatureMechanicKind.rune:
        return RunesKnownProgression.runesKnownByLevel[level] ?? 0;
      case ClassFeatureMechanicKind.elementalDiscipline:
        return ElementalDisciplinesKnownProgression
                .disciplinesKnownByLevel[level] ??
            0;
      case ClassFeatureMechanicKind.metamagic:
        // Toujours la table 2014 — voir la doc de classe.
        return MetamagicKnownProgression.metamagicKnownByLevel2014[level] ?? 0;
      case ClassFeatureMechanicKind.infusion:
        return InfusionsKnownProgression.infusionsKnownByLevel[level] ?? 0;
    }
  }

  /// La mécanique déclenchée par une classe nommée [className] dont la
  /// sous-classe choisie se nomme [subclassName] (`null` si aucune/pas
  /// encore choisie) — `null` si aucune des 6 mécaniques n'est concernée.
  /// Une classe ne déclenche jamais plus d'une mécanique du Groupe A (RAW
  /// doc section 1 : chaque sous-classe/classe n'a qu'UNE de ces aptitudes).
  static ClassFeatureMechanicDefinition? matchFor({
    required String className,
    required String? subclassName,
  }) {
    for (final definition in all) {
      if (definition.subclassName != null &&
          definition.subclassName == subclassName) {
        return definition;
      }
      if (definition.className != null && definition.className == className) {
        return definition;
      }
    }
    return null;
  }
}
