import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/rules/spell_status.dart';
import '../../character_creation/domain/ability_score_rules.dart';
import 'armor_class_calculator.dart';
import 'armor_class_resolver.dart';
import 'attunement_rules.dart';
import 'carrying_capacity_calculator.dart';
import 'character_adventure.dart';
import 'character_class_choice.dart';
import 'character_class_feature.dart';
import 'character_detail_class_row.dart';
import 'character_feat_summary.dart';
import 'character_gallery_photo.dart';
import 'character_inventory_item.dart';
import 'character_journal_entry.dart';
import 'character_racial_trait.dart';
import 'character_skill_row.dart';
import 'character_spell_entry.dart';
import 'character_spell_slot.dart';
import 'condition_type.dart';
import 'infused_items_cap.dart';
import 'inventory_weight_calculator.dart';
import 'known_infusion.dart';
import 'magical_tinkering_cap.dart';
import 'magical_tinkering_property.dart';
import 'pact_weapon_option.dart';
import 'pact_weapon_rules.dart';
import 'warlock_pact.dart';
import 'prepared_spells_limit.dart';
import 'proficiency_bonus.dart';
import 'racial_spellcasting_ability.dart';
import 'spellcasting_stats.dart';
import 'weapon_slot.dart';

part 'character_detail.freezed.dart';

/// Modèle complet d'un personnage tel qu'affiché par la fiche personnage
/// (`presentation/character_detail_screen.dart`, onglet "Personnage").
///
/// Plus riche que [CharacterSummary] (`character_summary.dart`, réservé à la
/// carte de la liste d'accueil) : porte notamment les scores de
/// caractéristiques, les PV/PV temporaires, et les maîtrises de jets de
/// sauvegarde de la classe principale.
@freezed
abstract class CharacterDetail with _$CharacterDetail {
  const CharacterDetail._();

  const factory CharacterDetail({
    required String id,
    required String name,

    /// `characters.edition` — `'2014'` (Manuel des Joueurs) ou `'2024'`
    /// (Manuel des Joueurs revu), choisie une fois pour toutes à la création
    /// (`EditionStepScreen`, voir `character_creation/domain
    /// /character_creation_draft.dart::edition`), immuable ensuite : aucun
    /// écran ne permet de la changer après coup. `@Default('2014')` : même
    /// défaut que la colonne DB (`not null default '2014'`) et même
    /// rationale défensive que [isDead]/[currencyGp] pour un ancien cache
    /// hors-ligne écrit avant l'introduction de cette colonne (payload JSON
    /// sans `edition`, voir `data/character_detail_row_mapper.dart`) — ce
    /// repli silencieux reproduit exactement le comportement RAW déjà en
    /// vigueur pour tout personnage créé avant ce chantier (toujours
    /// 2014 PHB). Pilote le filtre d'édition sur le contenu Métamagie/
    /// Expertise (voir `data/character_repository.dart`) et le gating de
    /// l'échange de Métamagie/de la substitution outils de voleur du
    /// Roublard (voir `presentation/providers/level_up_provider.dart`).
    @Default('2014') String edition,

    /// URL publique du portrait (`characters.portrait_url`), `null` si le
    /// joueur n'en a pas encore défini un.
    String? portraitUrl,

    /// Nom de race traduit, `null` si non résolu (race personnalisée ou
    /// `race_id` nul).
    String? raceName,

    /// `characters.race_id` brut, `null` si race personnalisée ou non
    /// renseignée — contrairement à [raceName] (toujours une traduction),
    /// nécessaire pour résoudre les sorts innés raciaux (`racial_innate_spells`,
    /// voir `data/racial_innate_spell_repository.dart`), qui se lient à cet
    /// identifiant plutôt qu'à un nom.
    int? raceId,

    /// Nom de sous-race traduit, `null` si le personnage n'a pas de
    /// sous-race.
    String? subraceName,

    /// `characters.subrace_id` brut, `null` si le personnage n'a pas de
    /// sous-race — même rationale que [raceId].
    int? subraceId,

    /// Texte libre de race personnalisée (`characters.race_custom_text`),
    /// `null` si le personnage a une race du catalogue.
    String? raceCustomText,

    /// `characters.lineage_id` brut (`race_lineages.id`), `null` si le
    /// personnage n'a pas de lignée 2024 (Drakéide/Tieffelin/Goliath, ou
    /// Gnome/Génasi dont la lignée s'est déduite de la sous-race choisie à
    /// la création — voir `character_creation/data/character_creation_repository.dart
    /// ::createCharacter`) — nécessaire pour résoudre les sorts innés
    /// raciaux de cette lignée précisément à la montée de niveau (voir
    /// `data/racial_innate_spell_repository.dart`), même rationale que
    /// [raceId]/[subraceId]. Simple passthrough, jamais de nom à résoudre
    /// via `translations` ici (aucun écran n'affiche le nom de la lignée
    /// dans la fiche personnage à ce jour).
    int? lineageId,

    /// `characters.racial_spellcasting_ability` (DeepCore `20261225090000`,
    /// ticket Nexus #384) : caractéristique d'incantation des sorts innés
    /// raciaux choisie ('int'/'wis'/'cha'), `null` si non choisie, colonne
    /// absente ou ancien cache — voir `domain/racial_spellcasting_ability
    /// .dart` pour le repli.
    String? racialSpellcastingAbility,

    /// Caractéristiques proposées par les règles `ability_used_for_dc` des
    /// sorts innés raciaux du personnage (ex. ['int', 'wis', 'cha'] pour un
    /// Tieffelin 2024), liste vide si aucune ne laisse de choix — voir
    /// [needsRacialSpellcastingAbilityChoice].
    @Default(<String>[]) List<String> racialSpellcastingAbilityOptions,

    /// Nom d'historique traduit, `null` si `background_id` est nul.
    String? backgroundName,

    /// Texte libre d'historique personnalisé (`characters
    /// .background_custom_text`), `null` si le personnage a un historique du
    /// catalogue — même principe que [raceCustomText] ci-dessus, mutuellement
    /// exclusif avec [backgroundName] en pratique. Alimenté uniquement par
    /// l'import XML (`<backSpe>` d'aidedd.org, voir
    /// `features/xml_import/data/xml_import_repository.dart`) : l'assistant
    /// de création manuel ne propose pas d'historique personnalisé. Gap de
    /// lecture trouvé en construisant l'export XML (voir le README, section
    /// "Reste à faire") : cette colonne était déjà écrite mais jamais relue
    /// par `fetchCharacterDetail` avant cet ajout.
    String? backgroundCustomText,

    /// Nom d'alignement traduit, `null` si `alignment_id` est nul.
    String? alignmentName,

    /// `characters.alignment_id` brut, `null` si non renseigné — prérequis
    /// d'harmonisation « alignement » (ticket Nexus #379) : absent = non
    /// vérifiable. Même rationale que [raceId].
    int? alignmentId,

    /// Toutes les lignes `character_classes` du personnage (multiclassage
    /// inclus), dans l'ordre renvoyé par PostgREST.
    required List<CharacterDetailClassRow> classes,

    required int currentHp,
    required int maxHp,
    required int temporaryHp,

    /// `characters.is_dead` — statut "mort" manuel (flag simple, sans
    /// simulation des règles de mort complètes, voir
    /// `docs/cahier-des-charges/12-partage-et-groupes.md` section 2.2).
    /// Bascule via le lien "Marquer comme mort"/"Ressusciter" de l'onglet
    /// "Personnage" (`CharacterVitalsCard`) — voir
    /// `CharacterRepository.setDead`. `@Default(false)` comme les autres
    /// champs ajoutés après la première version de ce modèle (voir la
    /// remarque sur [currencyGp] ci-dessous).
    @Default(false) bool isDead,

    /// `characters.is_archived` — voir `CharacterSummary.isArchived` pour le
    /// rationale complet (statut "archivé" manuel, même principe que
    /// [isDead]). Bascule via le lien "Archiver ce personnage"/"Désarchiver"
    /// de l'onglet "Personnage" (`CharacterVitalsCard`) — voir
    /// `CharacterRepository.setArchived`.
    @Default(false) bool isArchived,

    /// `characters.inspiration` — jeton d'Inspiration D&D 5e, accordé
    /// manuellement par le MJ (`docs/cahier-des-charges/`
    /// 11-fonctionnalites-a-ajouter.md, section "Onglet Personnage"). Même
    /// principe que [isDead]/[isArchived] : un flag simple, sans
    /// modélisation d'une transaction MJ↔joueur. Bascule via la pastille
    /// "Inspiration" de l'onglet "Personnage"
    /// (`CharacterStatPillsRow`) — voir `CharacterRepository.setInspiration`.
    @Default(false) bool inspiration,

    /// `characters.conditions` — conditions D&D 5e (2014) actives, **purement
    /// informatives** (P6) : aucune ne modifie un calcul. Lecture tolérante
    /// ([ConditionType.parse]) : clé inconnue ignorée, colonne absente d'un
    /// ancien cache ou d'un ancien payload de fiche partagée = liste vide.
    /// Écrite via `CharacterRepository.setConditions` (remplacement complet).
    @Default(<ConditionType>[]) List<ConditionType> conditions,

    /// Clés brutes de `characters.conditions` non reconnues par cette version
    /// (ajoutées par une version plus récente) : jamais affichées, mais
    /// réinjectées à l'écriture pour ne pas être supprimées.
    @Default(<String>[]) List<String> unknownConditionKeys,

    /// Vitesse de déplacement en PIEDS (`races.speed`, convertie en mètres à
    /// l'affichage par `SpeedConverter`), `null` si la race
    /// n'a pas pu être résolue (race personnalisée/non renseignée) — voir
    /// `docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md`, section
    /// "Onglet Personnage". Valeur brute de la race en pieds, sans ajustement de règles (armure
    /// lourde trop forte pour la Force, traits raciaux conditionnels...) : seule la conversion
    /// en mètres s'applique à l'affichage. Même principe que [isDead] ("reste un simple affichage, sans
    /// simulation des règles complètes").
    int? speed,

    /// `characters.armor_class_bonus` — ajustement manuel de Classe
    /// d'Armure, saisi par le joueur pour un effet temporaire que l'app ne
    /// modélise pas (ex. Bouclier de la foi : "+2" tant que le sort dure),
    /// persistant jusqu'à suppression manuelle (pas de minuterie, pas de
    /// lien avec un sort/une durée). Peut être négatif (certains effets RAW
    /// réduisent la CA, ex. Malédiction). Toujours additionné à [armorClass]
    /// pour l'affichage, jamais fusionné dans son calcul : [armorClass] reste
    /// un calcul RAW pur depuis [abilityScores]/[inventory]. Bascule via la
    /// tuile "CA" de l'onglet "Personnage" (`CharacterStatPillsRow`) — voir
    /// `CharacterRepository.setArmorClassBonus`. `@Default(0)` comme les
    /// autres champs ajoutés après la première version de ce modèle (voir la
    /// remarque sur [currencyGp] ci-dessous).
    @Default(0) int armorClassBonus,

    /// `characters.active_weapon_slot` — lequel des deux sets d'armes
    /// équipées ("set principal"/"set secondaire", voir `domain/weapon_slot
    /// .dart::WeaponSlot`) est actuellement "en main" (ticket Project #7
    /// #369, chantier "Fiche V3", décision de Matthias du 21/12/2026: un
    /// SEUL set compte pour l'attaque/les dégâts à la fois). Changer de set
    /// actif est un pur changement d'affichage/calcul (voir
    /// `CharacterRepository.setActiveWeaponSlot`) : les 2 sets restent
    /// équipés en base indépendamment de cette valeur (`character_inventory
    /// .weapon_slot` n'est jamais réécrit par ce changement) — pas de
    /// déséquipement automatique de l'autre set. `@Default(WeaponSlot
    /// .principal)` : même défaut que la colonne DB (`not null default
    /// 'principal'`), y compris pour un ancien cache hors-ligne écrit avant
    /// l'introduction de cette colonne (payload JSON sans
    /// `active_weapon_slot`) — même rationale défensive que [edition].
    @Default(WeaponSlot.principal) WeaponSlot activeWeaponSlot,

    /// `characters.share_token` — jeton de partage en lecture seule
    /// (`docs/cahier-des-charges/12-partage-et-groupes.md` section 1),
    /// `null` si le partage n'a jamais été activé ou a été désactivé. Ne
    /// jamais écrire directement : régénéré via
    /// `CharacterSharingRepository.regenerateShareToken` (génération
    /// côté serveur, `public.regenerate_character_share_token`), désactivé
    /// via `disableShareToken` (`share_token = null`). Consommé côté lecteur
    /// anonyme par `public.get_shared_character(p_token)`.
    String? shareToken,

    /// Scores finaux par caractéristique (`character_ability_scores`), clé
    /// 'str'/'dex'/'con'/'int'/'wis'/'cha' — déjà le score final en base,
    /// aucun bonus racial à recalculer ici (voir
    /// `character_creation/domain/final_ability_scores_resolver.dart` pour
    /// l'endroit où ce calcul a déjà eu lieu, à la création).
    required Map<String, int> abilityScores,

    /// Les 18 compétences résolues (nom, caractéristique, maîtrise) —
    /// onglet "Compétences", carte "LES 18 COMPÉTENCES". Liste vide tant
    /// qu'aucune compétence de référence n'a pu être résolue (ne devrait
    /// arriver que pour un stack de contenu vide).
    @Default(<CharacterSkillRow>[]) List<CharacterSkillRow> skills,

    /// Aptitudes de classe (et de sous-classe, pour une classe dont la
    /// sous-classe est déjà choisie) déjà atteintes par le niveau actuel du
    /// personnage — onglet "Compétences", carte "APTITUDES DE CLASSE". Voir
    /// la documentation de classe de [CharacterClassFeature] pour la portée
    /// exacte.
    @Default(<CharacterClassFeature>[])
    List<CharacterClassFeature> classFeatures,

    /// Objets actuellement actifs de "Bricolage magique" (Artificier,
    /// `character_magical_tinkering_properties`, ticket Project #7 #374) —
    /// voir [magicalTinkeringState] pour la vue consommée par la carte
    /// "APTITUDES DE CLASSE" (plafond dynamique déjà combiné). Liste vide
    /// pour tout personnage sans cette aptitude, ou pour un ancien cache
    /// hors-ligne écrit avant l'ajout de cette relation.
    @Default(<MagicalTinkeringProperty>[])
    List<MagicalTinkeringProperty> magicalTinkeringActiveProperties,

    /// Infusions connues de l'Artificier (`character_class_options` dont la
    /// ligne `class_features` associée porte `choice_type = 'infusion'`),
    /// avec leur éventuelle assignation à un objet d'inventaire précis
    /// (`character_infused_items`, ticket Project #7 #375 — lève D93). Voir
    /// [infusedItemsState] pour la vue consommée par la sheet "Gérer mes
    /// infusions" (plafond dynamique déjà combiné). Liste vide pour tout
    /// personnage sans cette aptitude, ou pour un ancien cache hors-ligne
    /// écrit avant l'ajout de cette relation.
    @Default(<KnownInfusion>[]) List<KnownInfusion> knownInfusions,

    /// Traits raciaux de la race (puis, si le personnage a une sous-race, de
    /// la sous-race à la suite) — onglet "Aptitudes", carte "TRAITS RACIAUX"
    /// (`presentation/widgets/character_racial_traits_card.dart`). Ordre
    /// authored en base préservé TEL QUEL (`races.traits`/`subraces.traits`,
    /// voir `docs/cahier-des-charges/02-modele-donnees.md`) : PAS de tri
    /// alphabétique, contrairement à [classFeatures] ci-dessus. Liste vide
    /// pour une race personnalisée/non renseignée, ou pour un ancien cache
    /// hors-ligne écrit avant l'introduction de ce champ (jamais de crash,
    /// la carte est simplement masquée — voir
    /// `data/character_repository.dart::_mapCharacterDetailPayload`).
    @Default(<CharacterRacialTrait>[]) List<CharacterRacialTrait> racialTraits,

    /// Choix de classe résolus par niveau ("Style de combat"/"Ennemi juré",
    /// `character_class_options`) — onglet "Compétences", carte "CHOIX DE
    /// CLASSE". Même gap de lecture que [classes]`.subclassName` — voir la
    /// documentation de classe de [CharacterClassChoice].
    @Default(<CharacterClassChoice>[]) List<CharacterClassChoice> classChoices,

    /// Compétence(s) accordée(s) par le trait racial à choix résolues
    /// (`character_race_choices.kind = 'competence'`, noms déjà traduits) —
    /// onglet "Compétences", carte "CHOIX DE RACE"
    /// (`presentation/widgets/character_race_choices_card.dart`). Couvre à
    /// la fois un choix interactif fait à la création (ex. Changelin) et un
    /// octroi automatique (Satyre) : les deux écrivent une ligne dans cette
    /// table, voir `character_creation/data/character_creation_repository
    /// .dart::createCharacter`. Vide pour toute race sans ce genre de trait
    /// (la grande majorité).
    @Default(<String>[]) List<String> raceSkillChoiceNames,

    /// Même principe que [raceSkillChoiceNames], pour les outils
    /// (`character_race_choices.kind = 'outil'`).
    @Default(<String>[]) List<String> raceToolChoiceNames,

    /// Tokens de maîtrise d'armures, fusionnés/dédupliqués sur toutes les
    /// classes du personnage — onglet "Compétences", carte "MAÎTRISES
    /// D'ARMURES". Voir `data/character_detail_row_mapper.dart`
    /// (`mergeArmorProficiencyNames`) pour l'algorithme de fusion (classe
    /// primaire d'abord, puis les classes secondaires via les tables RAW de
    /// multiclassage, jamais retirées une fois acquises).
    @Default(<String>[]) List<String> armorProficiencyNames,

    /// Même principe que [armorProficiencyNames], pour les maîtrises d'armes
    /// — carte "MAÎTRISES D'ARMES".
    @Default(<String>[]) List<String> weaponProficiencyNames,

    /// Noms des outils dont le personnage est compétent (texte libre inclus)
    /// — onglet "Compétences", carte "MAÎTRISES D'OUTILS".
    @Default(<String>[]) List<String> toolProficiencyNames,

    /// Noms des langues connues — onglet "Compétences", carte "LANGUES
    /// CONNUES".
    @Default(<String>[]) List<String> knownLanguageNames,

    /// Sorts connus/préparés du personnage — onglet "Compétences", section
    /// "SORTS". Liste vide pour un personnage qui ne lance pas de sorts (pas
    /// de distinction stockée entre "classe non lanceuse" et "lanceuse sans
    /// sort encore choisi" : les deux cas affichent simplement une section
    /// absente, voir `presentation/widgets/character_skills_tab_body.dart`).
    @Default(<CharacterSpellEntry>[]) List<CharacterSpellEntry> spells,

    /// Emplacements de sorts par niveau (1 à 9) — onglet "Compétences",
    /// section "SORTS".
    @Default(<CharacterSpellSlot>[]) List<CharacterSpellSlot> spellSlots,

    /// Magie de pacte de l'Occultiste (`character_pact_slots`, table séparée
    /// de [spellSlots] — voir `domain/spell_slot_progression.dart`), `null`
    /// si le personnage n'a pas de ligne `character_pact_slots` (pas
    /// d'Occultiste, ou jamais recalculée depuis — même gap assumé que
    /// [spellSlots], voir la doc de
    /// `data/character_repository.dart::_resetSpellSlots`). Toujours
    /// `isPact: true` quand non `null`.
    CharacterSpellSlot? pactSpellSlot,

    /// Invocations occultistes connues (`character_invocations`), noms déjà
    /// traduits — onglet "Compétences", carte "INVOCATIONS CONNUES".
    /// Toujours vide pour un personnage non Occultiste. Même gap de lecture
    /// que [pactSpellSlot] avant cet ajout : écrites par la montée de niveau
    /// (`data/character_repository.dart::applyLevelUp`, choix
    /// "invocation"), jamais relues par `fetchCharacterDetail`.
    @Default(<String>[]) List<String> knownInvocationNames,

    /// Noms (FR) des dons possédés (`character_feats`) — sert notamment au
    /// bonus de PV du don Robuste (`HitPointBonusRules`).
    @Default(<String>[]) List<String> featNames,

    /// Dons possédés (`character_feats`), nom + description + prérequis
    /// déjà résolus — onglet "Aptitudes", carte "DONS"
    /// (`presentation/widgets/character_feats_card.dart`). Triés par niveau
    /// d'acquisition croissant (`character_feats.level_taken`, voir
    /// `data/character_detail_row_mapper.dart::parseFeats`). Distinct de
    /// [featNames] ci-dessus (noms seuls, utilisé par `HitPointBonusRules`) :
    /// gardé séparé plutôt que dérivé de ce champ pour ne rien changer au
    /// comportement déjà en place de [featNames] (chantier dédié à
    /// l'affichage, pas à une refonte de ce câblage existant). Liste vide
    /// pour un personnage sans don, ou pour un ancien cache hors-ligne écrit
    /// avant l'introduction de ce champ.
    @Default(<CharacterFeatSummary>[]) List<CharacterFeatSummary> feats,

    /// Forme courante de l'arme de pacte (`character_pact_weapons`, Pacte de
    /// la lame), `null` si aucune forme n'a été choisie — ou pour un ancien
    /// cache hors-ligne écrit avant l'introduction de cette donnée. Lue
    /// seulement pour un personnage ayant choisi le Pacte de la lame (voir
    /// [hasBladePact]).
    PactWeaponOption? pactWeapon,

    /// Monnaie du personnage (`characters.currency_gp/pp/ep/sp/cp`) — onglet
    /// "Inventaire", rangée de stat boxes (voir
    /// `domain/inventory_stat_boxes_resolver.dart`). `@Default(0)` comme les
    /// autres champs ajoutés après la première version de ce modèle
    /// (`skills`/`classFeatures`/...) : évite de devoir toucher tous les
    /// sites de construction directe de [CharacterDetail] déjà existants
    /// dans les tests (voir la même remarque sur ces champs ci-dessus).
    @Default(0) int currencyGp,
    @Default(0) int currencyPp,
    @Default(0) int currencyEp,
    @Default(0) int currencySp,
    @Default(0) int currencyCp,

    /// Inventaire résolu du personnage — onglet "Inventaire", liste de
    /// cartes. Comme [skills]/[classFeatures]/..., a besoin d'une requête
    /// PostgREST séparée (résolution des noms d'objets du catalogue via
    /// `translations`), voir
    /// `SupabaseCharacterRepository._buildCharacterDetailPayload`/
    /// `_mapCharacterDetailPayload`.
    @Default(<CharacterInventoryItem>[]) List<CharacterInventoryItem> inventory,

    /// Les 7 champs "apparence physique" de l'onglet "Personnage" — voir
    /// `presentation/widgets/character_appearance_card.dart`. Colonnes
    /// `characters.sexe/age/height/weight/eyes/skin/hair`, `text` nullables
    /// **sans** valeur par défaut en base (vérifié contre
    /// `20260825090400_create_character_tables.sql` côté dépôt web) —
    /// contrairement aux 9 champs `*_text` de l'onglet "Histoire" ci-dessous,
    /// qui eux sont `not null default ''`. Le mapper
    /// (`data/character_detail_row_mapper.dart`) replie tout de même une
    /// valeur nulle sur une chaîne vide ici, même convention que
    /// [appearanceText] et consorts : une chaîne vide signifie "jamais
    /// renseigné" pour ce modèle, jamais `null`. `@Default('')` comme les
    /// autres champs ajoutés après la première version de ce modèle (voir la
    /// remarque sur [currencyGp] ci-dessus).
    @Default('') String sexe,
    @Default('') String age,
    @Default('') String height,
    @Default('') String weight,
    @Default('') String eyes,
    @Default('') String skin,
    @Default('') String hair,

    /// Les 9 champs de texte libre de l'onglet "Histoire" — voir
    /// `presentation/widgets/character_story_tab_body.dart`. Colonnes
    /// `characters.*_text`, toutes `not null default ''` en base (vérifié
    /// contre `20260825090400_create_character_tables.sql` côté dépôt web) :
    /// jamais `null` ici, une chaîne vide signifie "jamais renseigné" — même
    /// convention que [name]. `@Default('')` comme les autres champs ajoutés
    /// après la première version de ce modèle (voir la remarque sur
    /// [currencyGp] ci-dessus).
    @Default('') String appearanceText,
    @Default('') String traitsText,
    @Default('') String idealsText,
    @Default('') String bondsText,
    @Default('') String flawsText,
    @Default('') String backstoryText,
    @Default('') String alliesText,
    @Default('') String featuresText,
    @Default('') String treasureText,

    /// Histoires rattachées à ce personnage (`character_campaigns`, onglet
    /// "Personnage", carte "Aventures") — voir
    /// `presentation/widgets/character_adventures_card.dart` et la
    /// documentation de classe de [CharacterAdventure] pour une limite RLS
    /// connue qui peut faire disparaître silencieusement une ligne dont le
    /// titre/couverture n'est pas encore résolvable.
    @Default(<CharacterAdventure>[]) List<CharacterAdventure> adventures,

    /// Galerie de photos complémentaires de l'onglet "Histoire"
    /// (`character_photos`), triée du plus récent au plus ancien (voir
    /// `data/character_detail_row_mapper.dart::parseGalleryPhotos`) — voir
    /// `presentation/widgets/character_gallery_card.dart`.
    @Default(<CharacterGalleryPhoto>[])
    List<CharacterGalleryPhoto> galleryPhotos,

    /// Journal de campagne / notes de séance de l'onglet "Histoire"
    /// (`character_journal_entries`), même ordre que [galleryPhotos] — voir
    /// `presentation/widgets/character_journal_card.dart`.
    @Default(<CharacterJournalEntry>[])
    List<CharacterJournalEntry> journalEntries,
  }) = _CharacterDetail;

  /// Niveau total, somme de `character_classes.level` sur toutes les lignes
  /// (multiclassage) — même règle que [CharacterClassesSummary.totalLevel]
  /// (`character_class_row.dart`), dupliquée ici pour opérer directement sur
  /// [CharacterDetailClassRow] plutôt que sur [CharacterClassRow].
  int get totalLevel => classes.fold(0, (sum, row) => sum + row.level);

  /// Sorts accordés automatiquement par une sous-classe (domaine de Clerc,
  /// serment de Paladin), dérivés à la lecture — voir
  /// [CharacterSpellEntry.grantSource].
  List<CharacterSpellEntry> get grantedSpells => [
    for (final spell in spells)
      if (spell.isAlwaysPrepared) spell,
  ];

  /// Nombre de sorts (niveau >= 1) que le joueur a lui-même préparés — le
  /// numérateur de tout décompte "sorts préparés X / Y". Exclut les sorts
  /// accordés par une sous-classe ([CharacterSpellEntry.isAlwaysPrepared]) :
  /// toujours préparés, ils ne comptent pas dans la limite RAW 5e. Exclut
  /// aussi les sorts qui ne se préparent pas
  /// ([CharacterSpellEntry.requiresPreparation] faux : sort de Barde d'un
  /// Barde/Clerc, même si sa ligne vaut 'préparé' en base).
  int get preparedSpellCount => spells
      .where(
        (spell) =>
            spell.level > 0 &&
            spell.status == SpellStatus.prepared &&
            !spell.isAlwaysPrepared &&
            spell.requiresPreparation,
      )
      .length;

  /// Décompte et limite PAR CLASSE qui prépare ses sorts — voir
  /// [PreparedSpellsLimit.limitsByClass]. Liste vide si aucune classe ne
  /// prépare ; un seul élément pour l'immense majorité des personnages (une
  /// seule classe qui prépare) ; plusieurs pour un multiclassé avec deux
  /// classes ou plus qui préparent (ex. Clerc/Paladin).
  List<ClassPreparedSpells> get preparedSpellsByClass =>
      PreparedSpellsLimit.limitsByClass(
        classes: classes,
        abilityScores: abilityScores,
        spells: spells,
      );

  /// Limite de sorts préparés (le "Y" de "Préparés X / Y") pour l'affichage
  /// MONO-classe historique, `null` si aucun compteur de ce type ne doit
  /// s'afficher (aucune classe qui prépare, ou PLUSIEURS — voir
  /// [preparedSpellsByClass] pour l'affichage par classe dans ce second
  /// cas, voir `presentation/widgets/spell_preparation_card.dart`/
  /// `prepare_spells_sheet.dart`).
  int? get preparedSpellLimit => preparedSpellsByClass.length == 1
      ? preparedSpellsByClass.single.limit
      : null;

  /// DD de sauvegarde/bonus d'attaque de sorts PAR CLASSE lanceuse — voir
  /// [SpellcastingStatsCalculator.statsByClass] (ticket Project #7 #369,
  /// règle validée par `regles-dnd` le 21/12/2026). Liste vide si aucune
  /// classe du personnage ne lance de sorts ; un seul élément pour l'immense
  /// majorité des personnages (une seule classe lanceuse) ; plusieurs pour
  /// un multiclassé avec deux classes lanceuses ou plus (ex. Magicien/
  /// Occultiste), chacune avec son propre DD/bonus d'attaque — jamais une
  /// valeur unique agrégée. Calcule [ProficiencyBonusRules.forTotalLevel]
  /// lui-même depuis [totalLevel] (même convention que
  /// [preparedSpellsByClass], qui s'appuie déjà sur [classes]/
  /// [abilityScores] sans paramètre supplémentaire à fournir par l'appelant).
  List<SpellcastingStats> get spellcastingStatsByClass =>
      SpellcastingStatsCalculator.statsByClass(
        classes: classes,
        abilityScores: abilityScores,
        proficiencyBonus: ProficiencyBonusRules.forTotalLevel(totalLevel),
      );

  /// `true` si le personnage doit encore choisir la caractéristique
  /// d'incantation de ses sorts innés raciaux (2024, aucune valeur stockée,
  /// au moins une règle à choix) — ticket Nexus #384, voir
  /// [RacialSpellcastingAbility.needsChoice].
  bool get needsRacialSpellcastingAbilityChoice =>
      RacialSpellcastingAbility.needsChoice(
        stored: racialSpellcastingAbility,
        options: racialSpellcastingAbilityOptions,
        edition: edition,
      );

  /// Classe "principale" : celle marquée `is_primary`, ou la première de la
  /// liste à défaut (donnée incohérente, ne devrait normalement pas
  /// arriver). `null` si le personnage n'a aucune classe enregistrée.
  CharacterDetailClassRow? get primaryClass {
    if (classes.isEmpty) return null;
    for (final row in classes) {
      if (row.isPrimary) return row;
    }
    return classes.first;
  }

  /// Maîtrises de jets de sauvegarde de la classe principale uniquement —
  /// voir [CharacterDetailClassRow.savingThrowProficiencies].
  Set<String> get primarySavingThrowProficiencies =>
      primaryClass?.savingThrowProficiencies.toSet() ?? const {};

  /// Ratio de remplissage de la jauge PV, entre 0 et 1. Les PV temporaires
  /// sont volontairement exclus de ce ratio (spec de la fiche personnage) :
  /// seul `current_hp / max_hp` compte pour la couleur/le remplissage de la
  /// jauge.
  double get hpRatio {
    if (maxHp <= 0) return 0;
    return (currentHp / maxHp).clamp(0, 1).toDouble();
  }

  /// Classe d'Armure, calculée à la volée depuis [abilityScores]/[inventory]
  /// — jamais stockée en base. Voir `ArmorClassCalculator` pour le détail
  /// des règles couvertes.
  int get armorClass => armorClassBreakdown.total;

  /// [armorClass] et la part qu'y prend le bouclier équipé (« +2 CA » de la
  /// carte « ARMES ÉQUIPÉES », ticket Project #7 #416).
  ArmorClassBreakdown get armorClassBreakdown => ArmorClassCalculator.breakdown(
    abilityScores: abilityScores,
    inventory: inventory,
    classNames: {for (final row in classes) row.className},
    subclassNames: {for (final row in classes) ?row.subclassName},
    fightingStyles: fightingStyles,
    // Défense améliorée / Bouclier de répulsion (ticket Nexus #400) : mêmes
    // données que `WeaponAttackProfile.fromDetail`.
    infusions: ArmorClassResolver.recognizeInfusions({
      for (final infusion in knownInfusions)
        ?infusion.assignedInventoryItemId: infusion.name,
    }),
    artificerLevel: AttunementRules.artificerLevelOf(classes),
  );

  /// Styles de combat choisis (`character_class_options` dont l'aptitude est
  /// « Style de combat », `chosen_value` = un nom de
  /// `LevelUpChoiceOptions.fightingStyles`) — lus par [armorClass]
  /// (Défense) et par `WeaponAttackProfile.fromDetail` (Archerie, Combat à
  /// deux armes ; ticket Project #7 #378).
  Set<String> get fightingStyles => {
    for (final choice in classChoices)
      if (choice.featureName == 'Style de combat') choice.chosenValue,
  };

  /// Bonus d'initiative (D&D 5e : modificateur de Dextérité), calculé à la
  /// volée — même repli à 10 que [armorClass] si la Dextérité est absente.
  int get initiative =>
      AbilityScoreRules.abilityModifier(abilityScores['dex'] ?? 10);

  /// `true` pour un Occultiste ayant choisi le Pacte de la lame
  /// (`character_class_options.chosen_value = 'lame'`) : seul cas où la carte
  /// « Arme de pacte » de l'onglet « Inventaire » est affichée.
  bool get hasBladePact =>
      classes.any((row) => row.className == 'Occultiste') &&
      classChoices.any((choice) => choice.pact == WarlockPact.blade);

  /// `true` si la sous-classe de la ligne Occultiste est la Lame maudite.
  bool get hasCursedBladeSubclass => classes.any(
    (row) =>
        row.className == 'Occultiste' &&
        PactWeaponRules.isCursedBlade(row.subclassName),
  );

  /// Type de dégâts choisi pour l'aptitude "Ancêtre draconique"
  /// (Ensorceleur, Lignage draconique, niveau 1 de sous-classe UNIQUEMENT,
  /// voir `domain/level_up_draconic_ancestry_option.dart`) — `null` si le
  /// personnage n'a pas fait ce choix (pas Lignage draconique, ou contenu
  /// pas encore peuplé en base). Pilote Résilience draconique (résistance)
  /// et Affinité élémentaire : lu depuis [classChoices] (même mécanisme
  /// générique que [fightingStyles]/[hasBladePact] ci-dessus) — la ligne
  /// `character_class_options` est écrite par `applyLevelUp` avec
  /// `chosen_value` = le type de dégâts lui-même (texte libre), pas un
  /// identifiant. **Câblage de code uniquement à ce jour** : l'affichage
  /// dynamique de ce type dans le texte des aptitudes "Résilience
  /// draconique"/"Affinité élémentaire" reste à faire une fois leur contenu
  /// peuplé (hors périmètre de ce chantier).
  String? get draconicAncestryDamageType => classChoices
      .where((choice) => choice.featureName == 'Ancêtre draconique')
      .map((choice) => choice.chosenValue)
      .firstOrNull;

  /// Poids total de [inventory], en kilogrammes — voir
  /// `InventoryWeightCalculator`.
  double get inventoryWeight => InventoryWeightCalculator.totalOf(inventory);

  /// Capacité de transport, en kilogrammes, dérivée du score de Force —
  /// voir `CarryingCapacityCalculator`. Score de Force par défaut à 10
  /// (modificateur nul) si absent de [abilityScores], même repli que
  /// [armorClass]/`ArmorClassCalculator` pour le score de Dextérité.
  double get carryingCapacity =>
      CarryingCapacityCalculator.capacityOf(abilityScores['str'] ?? 10);

  /// `true` si [inventoryWeight] dépasse [carryingCapacity] — jauge/alerte
  /// "SURCHARGÉ" de l'onglet "Inventaire"
  /// (`presentation/widgets/character_inventory_tab_body.dart`).
  bool get isOverloaded => inventoryWeight > carryingCapacity;

  /// Nombre d'objets actuellement harmonisés (`CharacterInventoryItem
  /// .isAttuned`, harmonisations invalides comprises) — voir [attunementCap].
  int get attunedItemCount => inventory.where((item) => item.isAttuned).length;

  /// Niveaux d'Artificier (somme des lignes de cette classe).
  int get artificerLevel => AttunementRules.artificerLevelOf(classes);

  /// Plafond réel d'objets harmonisés simultanément : 3 (Manuel des Joueurs),
  /// porté à 4/5/6 aux niveaux 10/14/18 d'Artificier — voir
  /// [AttunementRules.capFor] (ticket Nexus #379, remplace l'ancienne
  /// constante 3). Rompre une harmonisation reste toujours possible.
  int get attunementCap => AttunementRules.capFor(artificerLevel);

  /// Objets harmonisés dont le prérequis n'est plus rempli (« harmonisation
  /// invalide », bonus suspendus) — voir
  /// `CharacterInventoryItem.attunementInvalid`.
  List<CharacterInventoryItem> get invalidAttunedItems => [
    for (final item in inventory)
      if (item.isAttuned && item.attunementInvalid) item,
  ];

  /// [magicalTinkeringActiveProperties] + le plafond dynamique
  /// (`MagicalTinkeringCap.capFor`, modificateur d'Intelligence courant,
  /// minimum 1) déjà combinés — vue consommée par la carte "APTITUDES DE
  /// CLASSE" pour "Bricolage magique" (ticket Project #7 #374). Jamais une
  /// valeur stockée : recalculée à chaque lecture depuis [abilityScores],
  /// pour ne jamais désynchroniser si l'Intelligence change (amélioration de
  /// caractéristiques, objet magique...).
  MagicalTinkeringState get magicalTinkeringState => MagicalTinkeringState(
    activeProperties: magicalTinkeringActiveProperties,
    cap: MagicalTinkeringCap.capFor(abilityScores['int'] ?? 10),
  );

  /// [knownInfusions] + le plafond RAW d'objets infusés simultanément
  /// (`InfusedItemsCap.capFor`, niveau d'Artificier courant) déjà combinés —
  /// vue consommée par la sheet "Gérer mes infusions" (ticket Project #7
  /// #375, lève D93). Jamais une valeur stockée : recalculée à chaque
  /// lecture depuis [classes], pour ne jamais désynchroniser si le niveau
  /// d'Artificier change (montée de niveau). `0` si le personnage n'a pas
  /// (encore) de niveau d'Artificier — même repli que
  /// `InfusedItemsCap.capFor` pour un niveau nul/négatif.
  InfusedItemsState get infusedItemsState => InfusedItemsState(
    knownInfusions: knownInfusions,
    cap: InfusedItemsCap.capFor(
      classes
          .where((classRow) => classRow.className == InfusedItemsCap.className)
          .fold(0, (level, classRow) => level + classRow.level),
    ),
  );

  /// `true` si au moins un objet actuellement équipé porte un désavantage
  /// aux tests de Discrétion (`CharacterInventoryItem.armorProperties
  /// .stealthDisadvantage`, déjà présent par objet, jamais agrégé avant ce
  /// chantier) — tuile "DISCRÉTION" de l'onglet "Équip."
  /// (`CharacterEquipmentSummaryRow`, ticket Project #7 #370). Simple OR
  /// logique : un seul objet désavantageux suffit (armure lourde ET
  /// bouclier désavantageux cumulés ne donnent jamais "double désavantage"
  /// en 5e RAW, l'agrégation booléenne est donc la bonne forme, pas une
  /// somme). Un objet sans `armorProperties` (arme, accessoire, objet
  /// personnalisé sans armure) ne compte jamais.
  bool get hasStealthDisadvantage => inventory.any(
    (item) =>
        item.equipped && item.armorProperties?.stealthDisadvantage == true,
  );
}
