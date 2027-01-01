import 'pact_weapon_rules.dart';

/// Titre du panneau "Infos" ouvert depuis une chip de
/// `CharacterProficienciesCard` (`proficiency_detail_panel.dart`), en casse
/// normale : table de correspondance pour le vocabulaire RAW connu, sinon le
/// token lui-même (jamais le nom d'un objet trouvé), première lettre en
/// majuscule (ex. « Dagues »).
///
/// Même esprit que `InventoryArmorDexBonusFormatter`/`SignedModifierFormatter` :
/// un petit formateur pur dédié, pas de dépendance au résultat de
/// `ProficiencyTokenResolver`.
abstract final class ProficiencyTokenTitleFormatter {
  /// Titre de [token] — comparaison sans accents ni casse (le token de
  /// recherche peut porter des accents, ex. « intermédiaire »), mais le repli
  /// garde les accents de [token].
  static String titleFor(String token) {
    final normalized = PactWeaponRules.normalize(token);
    return switch (normalized) {
      'courantes' => 'Armes courantes',
      'martiales' => 'Armes de guerre',
      'legere' => 'Armures légères',
      'intermediaire' => 'Armures intermédiaires',
      'lourde' => 'Armures lourdes',
      'boucliers' => 'Boucliers',
      'intermediaire (non metallique)' =>
        'Armures intermédiaires (non métalliques)',
      'boucliers (non metalliques)' => 'Boucliers (non métalliques)',
      _ when token.isEmpty => token,
      _ => '${token[0].toUpperCase()}${token.substring(1)}',
    };
  }
}
