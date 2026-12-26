import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/character_creation/domain/lineage_step_selection.dart';

void main() {
  group('LineageStepSelection.canProceed', () {
    test('aucune lignée sélectionnée -> false', () {
      expect(LineageStepSelection.canProceed(selectedLineageId: null), isFalse);
    });

    test('une lignée sélectionnée -> true', () {
      expect(LineageStepSelection.canProceed(selectedLineageId: 31), isTrue);
    });

    test('legs 2024 à sorts innés (ticket Nexus #384) : caractéristique '
        'requise', () {
      expect(
        LineageStepSelection.canProceed(
          selectedLineageId: 31,
          needsSpellcastingAbility: true,
        ),
        isFalse,
      );
      expect(
        LineageStepSelection.canProceed(
          selectedLineageId: 31,
          needsSpellcastingAbility: true,
          selectedSpellcastingAbility: 'int',
        ),
        isTrue,
      );
    });
  });
}
