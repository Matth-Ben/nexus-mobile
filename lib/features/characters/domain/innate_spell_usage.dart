import '../../../core/rules/spell_status.dart';
import 'character_spell_entry.dart';
import 'character_spell_slot.dart';
import 'class_feature_usage_formatter.dart';
import 'spell_status_formatter.dart';

/// Règles d'usage d'un sort inné « à charge » : tout sort au statut 'inné'
/// de niveau >= 1 (racial, ou venu d'un import XML) se lance sans
/// emplacement de sort, [usesPerLongRest] fois par repos long. Le compteur
/// stocké ([CharacterSpellEntry.innateUsesSpent]) est le nombre d'usages
/// DÉPENSÉS depuis le dernier repos long ; la fréquence, elle, n'est pas en
/// base : c'est la constante ci-dessous.
///
/// Un sort mineur inné (niveau 0) reste à volonté : aucune de ces règles ne
/// s'y applique.
abstract final class InnateSpellUsage {
  /// Nombre de lancers sans emplacement par repos long.
  static const int usesPerLongRest = 1;

  /// `true` pour un sort inné à charge : [CharacterSpellEntry.hasInnateRoute]
  /// ET niveau >= 1.
  ///
  /// Testé sur [CharacterSpellEntry.hasInnateRoute], PAS sur
  /// [CharacterSpellEntry.status] (D43 du registre de dette technique,
  /// `docs/dette-technique.md`) : un sort à la fois inné (trait racial) et
  /// connu/préparé (classe) a `status` égal au statut ordinaire (voir
  /// `data/character_spell_row_mapper.dart::parseStatuses`, qui fait
  /// toujours gagner la ligne ordinaire pour cette facette-là), mais garde
  /// malgré tout sa route innée gratuite, indépendante — `hasInnateRoute`
  /// reste vrai dans ce cas, contrairement à `status == SpellStatus.innate`
  /// avant ce correctif, qui aurait fait disparaître cette route dès qu'une
  /// ligne ordinaire du même sort existait.
  ///
  /// Un sort accordé par une sous-classe est toujours présenté 'préparé'
  /// (voir [CharacterSpellEntry.grantSource]) : même s'il a aussi une ligne
  /// 'inné' en base, il suit le circuit ordinaire (emplacement), jamais
  /// celui-ci — exclu explicitement ici (D44, hors périmètre de D43, pas
  /// implémenté : seule cette exclusion est nécessaire pour ne pas le
  /// casser).
  static bool isLimited(CharacterSpellEntry spell) =>
      spell.grantSource == null && spell.hasInnateRoute && spell.level >= 1;

  /// `true` si la route innée de [spell] le tient TOUJOURS préparé — Legs
  /// fiélon 2024 (`racial_innate_spells.castable_with_slot`), que le sort
  /// soit ou non aussi dans la liste d'une classe (D43).
  ///
  /// Indépendant des emplacements, à la différence de [hasSlotRoute] : sans
  /// emplacement suffisant, le lancer gratuit 1/repos long reste possible.
  /// Ne dit rien de la préparation PAR LA CLASSE : le sort ne compte pas dans
  /// sa limite de sorts préparés. À ne pas confondre avec
  /// [CharacterSpellEntry.isAlwaysPrepared] (sort accordé par une
  /// sous-classe).
  static bool isKeptPreparedByInnateRoute(CharacterSpellEntry spell) =>
      spell.hasInnateRoute && (spell.racialInnate?.castableWithSlot ?? false);

  /// `true` si [spell] attend vraiment d'être préparé : « connu, non préparé »
  /// par la classe ([SpellStatusFormatter.isUnprepared]) et pas déjà tenu
  /// préparé par sa route innée ([isKeptPreparedByInnateRoute]). Règle
  /// commune à l'onglet "Sorts" : filtre "Préparés"/"Non préparés"
  /// (`SpellPreparationFilter`) et tri « préparés d'abord »
  /// (`SpellsByLevelGrouper`).
  static bool awaitsPreparation(CharacterSpellEntry spell) =>
      SpellStatusFormatter.isUnprepared(spell) &&
      !isKeptPreparedByInnateRoute(spell);

  /// `true` si la route innée de [spell] permet AUSSI de le lancer avec un
  /// emplacement — Legs fiélon 2024
  /// (`racial_innate_spells.castable_with_slot`, ticket Nexus #384 :
  /// « toujours préparé », 1/repos long sans emplacement ET avec tout
  /// emplacement du niveau approprié) — et si [spellSlots] (pacte compris,
  /// fusionnés par l'appelant) contient au moins un emplacement de niveau
  /// `>=` celui du sort, épuisé ou non. Sans aucun emplacement de ce
  /// niveau, seule la route 1/repos long reste (`false`).
  ///
  /// Concerne un sort sans route de classe LANÇABLE : soit SEULEMENT inné
  /// (`status == SpellStatus.innate`), soit à double route (D43) mais
  /// « connu, non préparé » par sa classe ([SpellStatusFormatter.canCast]
  /// faux, ticket Nexus #403) — le legs le tient toujours préparé, au DD
  /// racial. Faux dès que la route de classe est lançable : elle lance déjà
  /// le sort avec un emplacement, aucune seconde route « emplacement » n'est
  /// ajoutée (pas de doublon).
  static bool hasSlotRoute(
    CharacterSpellEntry spell,
    List<CharacterSpellSlot> spellSlots,
  ) =>
      (spell.status == SpellStatus.innate ||
          !SpellStatusFormatter.canCast(spell)) &&
      (spell.racialInnate?.castableWithSlot ?? false) &&
      isLimited(spell) &&
      spellSlots.any((slot) => slot.level >= spell.level && slot.total > 0);

  /// `true` si [spell] garde une route innée gratuite SÉPARÉE de sa route
  /// « emplacement », donc deux façons de le lancer : sort à double route (D43)
  /// ou Legs fiélon 2024 ([hasSlotRoute]). Ne dit pas laquelle est disponible.
  ///
  /// Règle commune au second bouton du panneau « Infos » et au bouton doré de la
  /// carte « Sorts prêts ».
  static bool hasDualRoute(
    CharacterSpellEntry spell,
    List<CharacterSpellSlot> spellSlots,
  ) =>
      isLimited(spell) &&
      (spell.status != SpellStatus.innate || hasSlotRoute(spell, spellSlots));

  /// Usages restants avant le prochain repos long, jamais négatif (ni
  /// supérieur à [usesPerLongRest] : une valeur stockée aberrante est
  /// bornée).
  static int usesRemaining(CharacterSpellEntry spell) =>
      (usesPerLongRest - spell.innateUsesSpent).clamp(0, usesPerLongRest);

  /// `true` s'il reste au moins un usage — à n'interroger que pour un sort
  /// [isLimited].
  static bool hasUseAvailable(CharacterSpellEntry spell) =>
      usesRemaining(spell) > 0;

  /// Compteur « 1 / 1 · repos long » (ligne « Utilisations » du panneau
  /// « Infos ») — même format que les aptitudes de classe.
  static String usageLabel(CharacterSpellEntry spell) =>
      ClassFeatureUsageFormatter.formatCounts(
        remaining: usesRemaining(spell),
        usesMax: usesPerLongRest,
        restType: 'repos_long',
      );
}
