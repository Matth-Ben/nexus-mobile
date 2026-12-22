/// Mode d'activation d'une aptitude de classe (`class_features.activation`)
/// ou d'un don (`feats.activation`) — ticket Project #7 #371 ("Fiche V3"),
/// colonne `text not null default 'passive'` côté DeepCore, valeurs
/// possibles `'action'`/`'action_bonus'`/`'reaction'`/`'passive'`.
///
/// Consommé par le panneau "Infos" d'une aptitude de classe
/// (`presentation/widgets/class_feature_info_panel.dart`) et d'un don
/// (`presentation/widgets/feat_info_panel.dart`) pour la ligne "Activation"
/// — jamais sur la carte elle-même (qui porte déjà les badges de la matrice
/// d'états, voir `character_class_features_card.dart`).
///
/// Volontairement un enum pur (pas de libellé FR/EN porté ici) : la
/// traduction vit dans `presentation/widgets/feature_activation_label.dart`,
/// seule couche autorisée à lire `AppLocalizations` (voir la convention de ce
/// dépôt — aucun fichier de `domain/` n'importe `app_localizations.dart`).
enum FeatureActivation {
  action,
  actionBonus,
  reaction,
  passive;

  /// Parse la valeur brute de la colonne, `null`/toute valeur inconnue
  /// (ancien cache hors ligne écrit avant cette colonne, ou donnée
  /// inattendue côté serveur) retombant sur [passive] plutôt que de
  /// crasher — même discipline défensive que
  /// `ClassFeatureUsageFormatter.formatCounts` pour `restType`.
  static FeatureActivation fromRaw(String? raw) => switch (raw) {
    'action' => FeatureActivation.action,
    'action_bonus' => FeatureActivation.actionBonus,
    'reaction' => FeatureActivation.reaction,
    _ => FeatureActivation.passive,
  };
}
