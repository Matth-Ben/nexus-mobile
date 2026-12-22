import '../../../../l10n/app_localizations.dart';
import '../../domain/feature_activation.dart';

/// Libellé FR/EN de [FeatureActivation] — seul point de traduction de cet
/// enum (voir sa documentation de classe), partagé par
/// `class_feature_info_panel.dart` et `feat_info_panel.dart` (ligne
/// "Activation" du panneau "Infos").
String featureActivationLabel(
  AppLocalizations l10n,
  FeatureActivation activation,
) => switch (activation) {
  FeatureActivation.action => l10n.featureActivationActionLabel,
  FeatureActivation.actionBonus => l10n.featureActivationActionBonusLabel,
  FeatureActivation.reaction => l10n.featureActivationReactionLabel,
  FeatureActivation.passive => l10n.featureActivationPassiveLabel,
};
