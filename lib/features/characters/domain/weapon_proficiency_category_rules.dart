import 'pact_weapon_rules.dart';

/// Classification RAW 5e des armes "courantes" (simples) vs "de guerre"
/// (martiales), par nom FRANÇAIS EXACT du catalogue `items` (catégorie
/// `'arme'`) — donnée fournie par le chef de projet, autoritaire, non
/// re-dérivée ici. Même convention que `MulticlassProficiencies` : encodée
/// telle quelle, non re-vérifiée.
///
/// Depuis le ticket Project #7 « Nexus : objets filtrés par édition et
/// armes classées par donnée » (DeepCore PR #77,
/// `weapon_properties.weapon_category`), `items`/`weapon_properties` PORTE
/// désormais cette donnée structurée. `ProficiencyTokenResolver.resolveWeapon`
/// (panneau "Infos" ouvert depuis une chip de
/// `CharacterWeaponProficienciesCard`) l'utilise directement
/// (`ProficiencyCatalogWeapon.weaponCategory`) et n'appelle plus cette
/// classe.
///
/// Cette classe reste utilisée par
/// `weapon_attack_calculator.dart::isProficient`/`attackBonus` (calcul réel
/// de la maîtrise à l'attaque) — PAS migrée vers la donnée par ce ticket :
/// `isProficient`/`attackBonus` sont des fonctions pures très largement
/// testées par nom (armes du catalogue ET noms libres d'armes
/// personnalisées, voir `weapon_attack_calculator_characterization_test
/// .dart::'arme personnalisée au nom libre'`, qui documente explicitement
/// le classement par nom comme comportement voulu pour un nom sans ligne
/// catalogue). Migrer ce second usage vers la donnée suppose de fournir
/// `weapon_category` à `isProficient` pour toute arme RÉELLE du catalogue
/// (mapper `character_inventory_row_mapper.dart`, sélection SQL de
/// `fetchCharacterDetail`) tout en décidant quoi faire d'un nom SANS ligne
/// catalogue (jamais de `weapon_category` possible) — décision produit hors
/// du périmètre de ce ticket, signalée au chef de projet plutôt que
/// tranchée seul.
///
/// Mousquet/Pistolet (armes à poudre, hors règles standard de maîtrise 5e)
/// sont volontairement absents des deux ensembles ci-dessous — ni
/// [isCommon] ni [isMartial] ne les reconnaît, exclusion "par omission"
/// plutôt qu'une liste de blocage dédiée.
abstract final class WeaponProficiencyCategoryRules {
  static const Set<String> _commonWeaponNames = {
    'Gourdin',
    'Dague',
    'Gourdin à deux mains',
    'Hachette',
    'Javeline',
    'Marteau léger',
    "Masse d'armes",
    'Bâton de combat',
    'Faucille',
    'Épieu',
    'Arbalète légère',
    'Dard',
    'Arc court',
    'Fronde',
  };

  static const Set<String> _martialWeaponNames = {
    "Hache d'armes",
    "Fléau d'armes",
    'Glaive',
    'Grande hache',
    'Épée à deux mains',
    'Hallebarde',
    'Lance de cavalerie',
    'Épée longue',
    'Maillet',
    'Morgenstern',
    'Pique',
    'Rapière',
    'Cimeterre',
    'Épée courte',
    'Trident',
    'Pic de guerre',
    'Marteau de guerre',
    'Fouet',
    'Sarbacane',
    'Arbalète de poing',
    'Arbalète lourde',
    'Arc long',
    'Filet',
  };

  static final Set<String> _normalizedCommonWeaponNames = _commonWeaponNames
      .map(PactWeaponRules.normalize)
      .toSet();

  static final Set<String> _normalizedMartialWeaponNames = _martialWeaponNames
      .map(PactWeaponRules.normalize)
      .toSet();

  /// `true` si [name] (nom de catalogue, ex. « Dague ») est une arme
  /// courante — comparaison sans accents ni casse.
  static bool isCommon(String name) =>
      _normalizedCommonWeaponNames.contains(PactWeaponRules.normalize(name));

  /// Même principe que [isCommon], pour les armes de guerre.
  static bool isMartial(String name) =>
      _normalizedMartialWeaponNames.contains(PactWeaponRules.normalize(name));
}
