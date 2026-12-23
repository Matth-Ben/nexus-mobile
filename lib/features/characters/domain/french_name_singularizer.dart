/// Singularisation légère, mot par mot, d'un nom d'arme/armure **déjà
/// normalisé** (`PactWeaponRules.normalize`/`FrenchTextNormalizer.normalize`)
/// — logique partagée par `ProficiencyTokenResolver` (détail d'un jeton de
/// maîtrise) et `WeaponAttackCalculator.isProficient` (bonus de maîtrise
/// d'une arme), qui la dupliquaient avec un écart : le second ne retirait
/// que le « s » final, si bien que le jeton « épieux » du Druide ne
/// correspondait pas à l'« Épieu » du catalogue (E1, ticket Project #7 #378).
///
/// Gère le pluriel régulier (« s » terminal, ex. « dagues » -> « dague »,
/// « épées courtes » -> « épée courte ») ET le pluriel en « x » des noms en
/// « -eu »/« -eau »/« -ou » (ex. « épieux » -> « épieu »). Ne prétend pas
/// gérer la pluralisation française générale (« cheval »/« chevaux » n'a pas
/// de sens pour un nom d'arme/armure du catalogue). No-op sur un mot d'une
/// seule lettre.
abstract final class FrenchNameSingularizer {
  /// [normalized] singularisé mot par mot (séparateur : espace simple).
  static String singularize(String normalized) =>
      normalized.split(' ').map(singularizeWord).join(' ');

  /// Un seul mot, voir [singularize].
  static String singularizeWord(String word) {
    if (word.length <= 1) return word;
    if (word.endsWith('x')) return word.substring(0, word.length - 1);
    if (word.endsWith('s')) return word.substring(0, word.length - 1);
    return word;
  }
}
