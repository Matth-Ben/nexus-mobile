import 'character_spell_entry.dart';
import 'innate_spell_usage.dart';

/// Filtre d'affichage de l'onglet "Sorts" selon l'état de préparation —
/// bascule "Tous"/"Préparés"/"Non préparés" de la carte "PRÉPARATION DES
/// SORTS" (`presentation/widgets/spell_preparation_card.dart`), demande
/// utilisateur du 06/10/2026. Mémorisé comme préférence globale à
/// l'appareil (pas par personnage) depuis le 29/10/2026 — voir
/// `presentation/providers/spell_preparation_filter_preference_provider.dart`.
enum SpellPreparationFilter {
  all('Tous'),
  prepared('Préparés'),
  unprepared('Non préparés');

  const SpellPreparationFilter(this.label);

  final String label;

  /// [prepared] garde tout ce qui n'attend pas d'être préparé (sorts
  /// préparés, mais aussi sorts mineurs, innés — même « connus, non
  /// préparés » par la classe si leur route innée les tient toujours
  /// préparés — et accordés par une sous-classe, qui n'ont jamais à être
  /// préparés) — y compris un sort momentanément non lançable (plus
  /// d'emplacement, sort inné épuisé jusqu'au prochain repos long) ;
  /// [unprepared] ne garde que les sorts restant à préparer (voir
  /// [InnateSpellUsage.awaitsPreparation]).
  List<CharacterSpellEntry> apply(List<CharacterSpellEntry> spells) =>
      switch (this) {
        all => spells,
        prepared => [
          for (final spell in spells)
            if (!InnateSpellUsage.awaitsPreparation(spell)) spell,
        ],
        unprepared => [
          for (final spell in spells)
            if (InnateSpellUsage.awaitsPreparation(spell)) spell,
        ],
      };
}
