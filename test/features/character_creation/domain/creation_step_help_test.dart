import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/creation_step_help.dart';

void main() {
  group('CreationStepHelp', () {
    // Une entrée par étape (1 à 11 depuis le ticket Project #7 "Créer des
    // personnages de niveau supérieur à 1" — nouvelle étape "Niveau" insérée
    // après "Classe", 10 étapes auparavant depuis le chantier "choix
    // d'édition 2014/2024 par personnage", voir `EditionStepScreen`),
    // title/body jamais vides — filet de sécurité contre une entrée
    // oubliée/mal renseignée en ajoutant une étape, plutôt que de dépendre
    // uniquement d'un rendu visuel pour le détecter.
    const entries = [
      CreationStepHelp.edition,
      CreationStepHelp.race,
      CreationStepHelp.classStep,
      CreationStepHelp.level,
      CreationStepHelp.background,
      CreationStepHelp.abilityScore,
      CreationStepHelp.skillsAndTools,
      CreationStepHelp.spells,
      CreationStepHelp.equipment,
      CreationStepHelp.appearanceAndBackstory,
      CreationStepHelp.summary,
    ];

    test('11 entrées, chacune avec un titre et un corps non vides', () {
      expect(entries, hasLength(11));
      for (final entry in entries) {
        expect(entry.title, isNotEmpty);
        expect(entry.body, isNotEmpty);
      }
    });

    test('chaque titre correspond au format "{numéro}. {libellé}" affiché '
        'dans le bandeau bois de l\'étape correspondante', () {
      expect(CreationStepHelp.edition.title, '1. Édition');
      expect(CreationStepHelp.race.title, '2. Race');
      expect(CreationStepHelp.classStep.title, '3. Classe');
      expect(CreationStepHelp.level.title, '4. Niveau');
      expect(CreationStepHelp.background.title, '5. Historique');
      expect(CreationStepHelp.abilityScore.title, '6. Caractéristiques');
      expect(CreationStepHelp.skillsAndTools.title, '7. Compétences');
      expect(CreationStepHelp.spells.title, '8. Sorts');
      expect(CreationStepHelp.equipment.title, '9. Équipement');
      expect(
        CreationStepHelp.appearanceAndBackstory.title,
        '10. Apparence, histoire et portrait',
      );
      expect(CreationStepHelp.summary.title, '11. Récapitulatif');
    });
  });
}
