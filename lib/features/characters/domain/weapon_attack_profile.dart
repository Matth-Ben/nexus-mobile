import '../../../core/rules/character_class.dart';
import 'armor_slot_rules.dart';
import 'character_detail.dart';
import 'pact_weapon_rules.dart';

/// Ce que le personnage apporte au jet d'attaque d'une arme, en plus de ses
/// caractéristiques/maîtrises/bonus de maîtrise (déjà passés à part à
/// `WeaponAttackCalculator.statsFor`) — ticket Project #7 #378 (E2/E3/E4 et
/// préparation de la feuille de jet d'attaque) :
/// - [fightingStyles] : styles de combat choisis (`character_class_options`
///   dont l'aptitude est « Style de combat », voir
///   `CharacterDetail.fightingStyles`) — « Archerie » (+2 à l'attaque d'une
///   arme à distance) et « Combat à deux armes » (modificateur conservé aux
///   dégâts de la main secondaire).
/// - [monkLevel] : niveaux de Moine (Arts martiaux, meilleure de FOR/DEX
///   avec une arme de moine) — 0 si aucun.
/// - [artificerLevel] : niveaux d'Artificier (Arme améliorée : +2 au lieu de
///   +1 à partir du niveau 10) — 0 si aucun.
/// - [infusedItemNames] : `{inventory_id: nom de l'infusion}` des objets
///   infusés (`CharacterDetail.knownInfusions`, ticket #375).
/// - [wearsArmorOrShield] : une armure ou un bouclier est équipé — Arts
///   martiaux ne s'applique alors pas (RAW 2014 et 2024, vérification
///   `regles-dnd` du 23/12/2026, V1).
/// - [edition] : `CharacterDetail.edition` ('2014'/'2024') — liste des armes
///   de moine (décision de Matthias du 23/12/2026).
///
/// Valeur neutre [none] par défaut : un appelant qui ne la fournit pas
/// garde exactement le calcul d'avant (caractéristique + maîtrise + bonus
/// magique d'une arme personnalisée).
class WeaponAttackProfile {
  const WeaponAttackProfile({
    this.fightingStyles = const <String>{},
    this.monkLevel = 0,
    this.artificerLevel = 0,
    this.infusedItemNames = const <String, String>{},
    this.wearsArmorOrShield = false,
    this.edition = '2014',
  });

  /// Construit le profil depuis la fiche complète — seule source à utiliser
  /// par un écran qui dispose d'un [CharacterDetail], pour que toutes les
  /// vues d'une même arme (carte « Armes équipées », cercle d'équipement,
  /// sac, panneau d'infos) affichent exactement le même bonus.
  factory WeaponAttackProfile.fromDetail(CharacterDetail detail) {
    var monkLevel = 0;
    var artificerLevel = 0;
    for (final row in detail.classes) {
      if (row.className == CharacterClass.monk.frenchName) {
        monkLevel += row.level;
      } else if (row.className == CharacterClass.artificer.frenchName) {
        artificerLevel += row.level;
      }
    }
    return WeaponAttackProfile(
      wearsArmorOrShield: detail.inventory.any(
        (item) => item.equipped && ArmorSlotRules.slotOf(item) != null,
      ),
      edition: detail.edition,
      fightingStyles: detail.fightingStyles,
      monkLevel: monkLevel,
      artificerLevel: artificerLevel,
      infusedItemNames: {
        for (final infusion in detail.knownInfusions)
          ?infusion.assignedInventoryItemId: infusion.name,
      },
    );
  }

  /// Profil neutre (aucun style, aucune classe concernée, aucune infusion).
  static const WeaponAttackProfile none = WeaponAttackProfile();

  /// Nom (tel que stocké, `LevelUpChoiceOptions.fightingStyles`) du style
  /// Archerie.
  static const String archeryStyle = 'Archerie';

  /// Nom du style Combat à deux armes.
  static const String twoWeaponFightingStyle = 'Combat à deux armes';

  final Set<String> fightingStyles;
  final int monkLevel;
  final int artificerLevel;
  final Map<String, String> infusedItemNames;
  final bool wearsArmorOrShield;
  final String edition;

  /// Règles 2024 (sinon 2014, valeur par défaut d'une fiche sans édition).
  bool get is2024 => edition == '2024';

  /// `true` si le style Archerie est connu (comparaison sans accents/casse).
  bool get hasArchery => _hasStyle(archeryStyle);

  /// `true` si le style Combat à deux armes est connu.
  bool get hasTwoWeaponFighting => _hasStyle(twoWeaponFightingStyle);

  bool get isMonk => monkLevel > 0;

  /// Arts martiaux applicable : Moine sans armure ni bouclier équipé.
  bool get hasMartialArts => isMonk && !wearsArmorOrShield;

  bool _hasStyle(String style) {
    final expected = PactWeaponRules.normalize(style);
    return fightingStyles.any(
      (value) => PactWeaponRules.normalize(value) == expected,
    );
  }
}
