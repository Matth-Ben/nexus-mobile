/// Caractéristique d'incantation des sorts innés raciaux (ticket Nexus #384,
/// décisions de Matthias du 25/12/2026) — `characters
/// .racial_spellcasting_ability` (DeepCore `20261225090000`) et
/// `racial_innate_spells.ability_used_for_dc`.
///
/// - `ability_used_for_dc` vaut une clé fixe ('cha', 'int'…) ou un choix
///   séparé par `|` ('int|wis|cha' : au choix du personnage, ex. Legs fiélon
///   du Tieffelin 2024, lignées du Gnome 2024).
/// - La valeur choisie s'applique à TOUS les sorts innés raciaux du
///   personnage (RAW 2024 : « Présence d'outre-monde » utilise la même
///   caractéristique que le Legs fiélon).
/// - Non choisie (`NULL`, personnage créé avant la migration ou par une
///   version qui l'ignore) : la règle fixe de la ligne s'applique ; une
///   règle à choix reste « à choisir » en 2024, et vaut le Charisme en 2014
///   (RAW 2014 du Tieffelin, seul cas de choix atteignable en 2014 : un
///   personnage créé avant #384 avec le legs 2024 « Infernal »).
abstract final class RacialSpellcastingAbility {
  /// Les trois clés autorisées par la contrainte CHECK de DeepCore, dans
  /// l'ordre d'affichage.
  static const List<String> choosableKeys = ['int', 'wis', 'cha'];

  /// Valeur 2014 quand la règle laisse un choix (voir la doc de classe).
  static const String edition2014Key = 'cha';

  /// [raw] s'il fait partie de [choosableKeys], sinon `null`.
  static String? parseStored(Object? raw) =>
      raw is String && choosableKeys.contains(raw) ? raw : null;

  /// `true` si [rule] laisse un choix au personnage.
  static bool isChoice(String? rule) => rule != null && rule.contains('|');

  /// Options proposées par les règles [rules] (union, dans l'ordre de
  /// [choosableKeys]) ; liste vide si aucune règle ne laisse de choix.
  static List<String> choiceOptions(Iterable<String?> rules) {
    final offered = <String>{
      for (final rule in rules)
        if (isChoice(rule)) ...rule!.split('|').map((key) => key.trim()),
    };
    return [
      for (final key in choosableKeys)
        if (offered.contains(key)) key,
    ];
  }

  /// Caractéristique effective d'un sort inné racial de règle [rule], pour
  /// un personnage dont la valeur stockée est [stored] et dont les règles
  /// laissent un choix ([characterOffersChoice], voir [choiceOptions]) ;
  /// `null` = à choisir (2024 uniquement) ou inconnue.
  static String? effective({
    required String? stored,
    required String? rule,
    required bool characterOffersChoice,
    required String edition,
  }) {
    if (stored != null) return stored;
    if (characterOffersChoice || isChoice(rule)) {
      return edition == '2014' ? edition2014Key : null;
    }
    return rule;
  }

  /// `true` si le personnage doit encore choisir : au moins une règle à
  /// choix, aucune valeur stockée, édition autre que 2014.
  static bool needsChoice({
    required String? stored,
    required List<String> options,
    required String edition,
  }) => stored == null && options.isNotEmpty && edition != '2014';
}
