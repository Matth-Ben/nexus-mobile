import 'character_spell_entry.dart';

/// Sous-titre d'une ligne de l'onglet « Sorts » (`V3Sorts.dc.html`, ticket
/// Project #7 #417) : « Invocation · action · 18 m », « Divination · action ·
/// rituel », « Abjuration · réaction · sous-classe ».
///
/// Distinct de `SpellSubtitleFormatter`, qui donne l'école et le niveau dans
/// le panneau « Infos ».
///
/// Les temps et portées viennent de la base en texte libre français : seules
/// les formes reconnues sont abrégées, sans recalculer aucun nombre. Tout
/// autre texte passe tel quel.
abstract final class SpellRowSubtitleFormatter {
  /// `école · temps · [rituel] · [origine de sous-classe] · [portée]`, sans
  /// les parties inconnues.
  ///
  /// [schoolLabel] : école localisée, `null` si elle n'est pas reconnue. La
  /// portée ne s'affiche que si le sort n'est ni rituel ni accordé par une
  /// sous-classe. Le rituel passe avant la sous-classe : si la ligne est
  /// coupée, le cadenas de la ligne dit encore la seconde.
  static String format(
    CharacterSpellEntry spell, {
    required String? schoolLabel,
    required String ritualLabel,
  }) {
    final grantSource = spell.grantSource;
    return [
      ?schoolLabel,
      castingTime(spell.castingTime),
      if (spell.ritual) ritualLabel,
      if (grantSource != null) grantSource.label.toLowerCase(),
      if (!spell.ritual && grantSource == null) range(spell.range),
    ].where((part) => part.isNotEmpty).join(' · ');
  }

  /// Carte « Sorts prêts » (`V3Perso.dc.html:204`, ticket Project #7 #420) :
  /// « Action · 18 m », « Réaction », sans école ni origine.
  static String formatReady(
    CharacterSpellEntry spell, {
    String separator = ' · ',
  }) {
    final text = [
      castingTime(spell.castingTime),
      range(spell.range),
    ].where((part) => part.isNotEmpty).join(separator);
    return text.isEmpty ? text : '${text[0].toUpperCase()}${text.substring(1)}';
  }

  /// « 1 action » donne « action » ; de même pour « 1 action bonus » et
  /// « 1 réaction ». « 1 minute » reste entier.
  static String castingTime(String value) {
    final text = value.trim();
    final match = _singleAction.firstMatch(text);
    return match == null ? text : match[1]!.toLowerCase();
  }

  /// « 18 mètres » donne « 18 m », « 1,5 kilomètre » « 1,5 km », « Contact »
  /// « contact ». Portée personnelle, zone comprise : rien.
  static String range(String value) {
    final text = value.trim();
    final lower = text.toLowerCase();
    if (lower.startsWith('personnelle')) return '';
    if (lower == 'contact') return lower;
    final match = _distance.firstMatch(text);
    if (match == null) return text;
    final unit = match[2]!.toLowerCase().startsWith('k') ? 'km' : 'm';
    return '${match[1]} $unit';
  }

  static final RegExp _singleAction = RegExp(
    r'^1\s+(action bonus|action|réaction)$',
    caseSensitive: false,
  );

  static final RegExp _distance = RegExp(
    r'^(\d+(?:[.,]\d+)?)\s*(kilomètres?|mètres?|km|m)$',
    caseSensitive: false,
  );
}
