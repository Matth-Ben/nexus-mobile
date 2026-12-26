/// Un sort inné accordé par la race/sous-race d'un personnage
/// (`racial_innate_spells`), à partir du niveau TOTAL de personnage
/// [characterLevel] — lignes sans choix de lignée (`lineage_id IS NULL`)
/// et lignes de la lignée du personnage, voir
/// `data/racial_innate_spell_repository.dart`.
class RacialInnateSpellGrant {
  const RacialInnateSpellGrant({
    required this.spellId,
    required this.spellName,
    required this.characterLevel,
    this.castAtSpellLevel,
    this.castableWithSlot = false,
    this.abilityRule,
  });

  final int spellId;
  final String spellName;

  /// Niveau TOTAL de personnage (somme des niveaux de toutes les classes, PAS
  /// le niveau d'une seule classe) à partir duquel ce sort est accordé.
  final int characterLevel;

  /// `racial_innate_spells.cast_at_spell_level` (DeepCore `20261225090000`,
  /// ticket Nexus #384) : niveau auquel le sort est lancé quand il dépasse
  /// son niveau de base (Représailles infernales du legs 2014 : 2). `null` =
  /// niveau de base, ou base antérieure à la colonne.
  final int? castAtSpellLevel;

  /// `racial_innate_spells.castable_with_slot` (même migration) : le sort se
  /// lance aussi avec un emplacement du niveau approprié (Legs fiélon 2024,
  /// sorts des niveaux 3 et 5). `false` si la colonne est absente.
  final bool castableWithSlot;

  /// `racial_innate_spells.ability_used_for_dc` brut : une clé ('cha'), ou
  /// un choix ('int|wis|cha') — voir
  /// `domain/racial_spellcasting_ability.dart`.
  final String? abilityRule;
}
