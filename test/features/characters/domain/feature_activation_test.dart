import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/feature_activation.dart';

void main() {
  group('FeatureActivation.fromRaw', () {
    test("'action' -> action", () {
      expect(FeatureActivation.fromRaw('action'), FeatureActivation.action);
    });

    test("'action_bonus' -> actionBonus", () {
      expect(
        FeatureActivation.fromRaw('action_bonus'),
        FeatureActivation.actionBonus,
      );
    });

    test("'reaction' -> reaction", () {
      expect(FeatureActivation.fromRaw('reaction'), FeatureActivation.reaction);
    });

    test("'passive' -> passive", () {
      expect(FeatureActivation.fromRaw('passive'), FeatureActivation.passive);
    });

    test('null -> passive (repli, ancien cache hors ligne)', () {
      expect(FeatureActivation.fromRaw(null), FeatureActivation.passive);
    });

    test('valeur inattendue -> passive (repli défensif)', () {
      expect(
        FeatureActivation.fromRaw('quelque_chose_dinconnu'),
        FeatureActivation.passive,
      );
    });
  });
}
