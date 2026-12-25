// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'character_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CharacterDetail {

 String get id; String get name;/// `characters.edition` — `'2014'` (Manuel des Joueurs) ou `'2024'`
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
 String get edition;/// URL publique du portrait (`characters.portrait_url`), `null` si le
/// joueur n'en a pas encore défini un.
 String? get portraitUrl;/// Nom de race traduit, `null` si non résolu (race personnalisée ou
/// `race_id` nul).
 String? get raceName;/// `characters.race_id` brut, `null` si race personnalisée ou non
/// renseignée — contrairement à [raceName] (toujours une traduction),
/// nécessaire pour résoudre les sorts innés raciaux (`racial_innate_spells`,
/// voir `data/racial_innate_spell_repository.dart`), qui se lient à cet
/// identifiant plutôt qu'à un nom.
 int? get raceId;/// Nom de sous-race traduit, `null` si le personnage n'a pas de
/// sous-race.
 String? get subraceName;/// `characters.subrace_id` brut, `null` si le personnage n'a pas de
/// sous-race — même rationale que [raceId].
 int? get subraceId;/// Texte libre de race personnalisée (`characters.race_custom_text`),
/// `null` si le personnage a une race du catalogue.
 String? get raceCustomText;/// `characters.lineage_id` brut (`race_lineages.id`), `null` si le
/// personnage n'a pas de lignée 2024 (Drakéide/Tieffelin/Goliath, ou
/// Gnome/Génasi dont la lignée s'est déduite de la sous-race choisie à
/// la création — voir `character_creation/data/character_creation_repository.dart
/// ::createCharacter`) — nécessaire pour résoudre les sorts innés
/// raciaux de cette lignée précisément à la montée de niveau (voir
/// `data/racial_innate_spell_repository.dart`), même rationale que
/// [raceId]/[subraceId]. Simple passthrough, jamais de nom à résoudre
/// via `translations` ici (aucun écran n'affiche le nom de la lignée
/// dans la fiche personnage à ce jour).
 int? get lineageId;/// `characters.racial_spellcasting_ability` (DeepCore `20261225090000`,
/// ticket Nexus #384) : caractéristique d'incantation des sorts innés
/// raciaux choisie ('int'/'wis'/'cha'), `null` si non choisie, colonne
/// absente ou ancien cache — voir `domain/racial_spellcasting_ability
/// .dart` pour le repli.
 String? get racialSpellcastingAbility;/// Caractéristiques proposées par les règles `ability_used_for_dc` des
/// sorts innés raciaux du personnage (ex. ['int', 'wis', 'cha'] pour un
/// Tieffelin 2024), liste vide si aucune ne laisse de choix — voir
/// [needsRacialSpellcastingAbilityChoice].
 List<String> get racialSpellcastingAbilityOptions;/// Nom d'historique traduit, `null` si `background_id` est nul.
 String? get backgroundName;/// Texte libre d'historique personnalisé (`characters
/// .background_custom_text`), `null` si le personnage a un historique du
/// catalogue — même principe que [raceCustomText] ci-dessus, mutuellement
/// exclusif avec [backgroundName] en pratique. Alimenté uniquement par
/// l'import XML (`<backSpe>` d'aidedd.org, voir
/// `features/xml_import/data/xml_import_repository.dart`) : l'assistant
/// de création manuel ne propose pas d'historique personnalisé. Gap de
/// lecture trouvé en construisant l'export XML (voir le README, section
/// "Reste à faire") : cette colonne était déjà écrite mais jamais relue
/// par `fetchCharacterDetail` avant cet ajout.
 String? get backgroundCustomText;/// Nom d'alignement traduit, `null` si `alignment_id` est nul.
 String? get alignmentName;/// `characters.alignment_id` brut, `null` si non renseigné — prérequis
/// d'harmonisation « alignement » (ticket Nexus #379) : absent = non
/// vérifiable. Même rationale que [raceId].
 int? get alignmentId;/// Toutes les lignes `character_classes` du personnage (multiclassage
/// inclus), dans l'ordre renvoyé par PostgREST.
 List<CharacterDetailClassRow> get classes; int get currentHp; int get maxHp; int get temporaryHp;/// `characters.is_dead` — statut "mort" manuel (flag simple, sans
/// simulation des règles de mort complètes, voir
/// `docs/cahier-des-charges/12-partage-et-groupes.md` section 2.2).
/// Bascule via le lien "Marquer comme mort"/"Ressusciter" de l'onglet
/// "Personnage" (`CharacterVitalsCard`) — voir
/// `CharacterRepository.setDead`. `@Default(false)` comme les autres
/// champs ajoutés après la première version de ce modèle (voir la
/// remarque sur [currencyGp] ci-dessous).
 bool get isDead;/// `characters.is_archived` — voir `CharacterSummary.isArchived` pour le
/// rationale complet (statut "archivé" manuel, même principe que
/// [isDead]). Bascule via le lien "Archiver ce personnage"/"Désarchiver"
/// de l'onglet "Personnage" (`CharacterVitalsCard`) — voir
/// `CharacterRepository.setArchived`.
 bool get isArchived;/// `characters.inspiration` — jeton d'Inspiration D&D 5e, accordé
/// manuellement par le MJ (`docs/cahier-des-charges/`
/// 11-fonctionnalites-a-ajouter.md, section "Onglet Personnage"). Même
/// principe que [isDead]/[isArchived] : un flag simple, sans
/// modélisation d'une transaction MJ↔joueur. Bascule via la pastille
/// "Inspiration" de l'onglet "Personnage"
/// (`CharacterStatPillsRow`) — voir `CharacterRepository.setInspiration`.
 bool get inspiration;/// `characters.conditions` — conditions D&D 5e (2014) actives, **purement
/// informatives** (P6) : aucune ne modifie un calcul. Lecture tolérante
/// ([ConditionType.parse]) : clé inconnue ignorée, colonne absente d'un
/// ancien cache ou d'un ancien payload de fiche partagée = liste vide.
/// Écrite via `CharacterRepository.setConditions` (remplacement complet).
 List<ConditionType> get conditions;/// Clés brutes de `characters.conditions` non reconnues par cette version
/// (ajoutées par une version plus récente) : jamais affichées, mais
/// réinjectées à l'écriture pour ne pas être supprimées.
 List<String> get unknownConditionKeys;/// Vitesse de déplacement en PIEDS (`races.speed`, convertie en mètres à
/// l'affichage par `SpeedConverter`), `null` si la race
/// n'a pas pu être résolue (race personnalisée/non renseignée) — voir
/// `docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md`, section
/// "Onglet Personnage". Valeur brute de la race en pieds, sans ajustement de règles (armure
/// lourde trop forte pour la Force, traits raciaux conditionnels...) : seule la conversion
/// en mètres s'applique à l'affichage. Même principe que [isDead] ("reste un simple affichage, sans
/// simulation des règles complètes").
 int? get speed;/// `characters.armor_class_bonus` — ajustement manuel de Classe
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
 int get armorClassBonus;/// `characters.active_weapon_slot` — lequel des deux sets d'armes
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
 WeaponSlot get activeWeaponSlot;/// `characters.share_token` — jeton de partage en lecture seule
/// (`docs/cahier-des-charges/12-partage-et-groupes.md` section 1),
/// `null` si le partage n'a jamais été activé ou a été désactivé. Ne
/// jamais écrire directement : régénéré via
/// `CharacterSharingRepository.regenerateShareToken` (génération
/// côté serveur, `public.regenerate_character_share_token`), désactivé
/// via `disableShareToken` (`share_token = null`). Consommé côté lecteur
/// anonyme par `public.get_shared_character(p_token)`.
 String? get shareToken;/// Scores finaux par caractéristique (`character_ability_scores`), clé
/// 'str'/'dex'/'con'/'int'/'wis'/'cha' — déjà le score final en base,
/// aucun bonus racial à recalculer ici (voir
/// `character_creation/domain/final_ability_scores_resolver.dart` pour
/// l'endroit où ce calcul a déjà eu lieu, à la création).
 Map<String, int> get abilityScores;/// Les 18 compétences résolues (nom, caractéristique, maîtrise) —
/// onglet "Compétences", carte "LES 18 COMPÉTENCES". Liste vide tant
/// qu'aucune compétence de référence n'a pu être résolue (ne devrait
/// arriver que pour un stack de contenu vide).
 List<CharacterSkillRow> get skills;/// Aptitudes de classe (et de sous-classe, pour une classe dont la
/// sous-classe est déjà choisie) déjà atteintes par le niveau actuel du
/// personnage — onglet "Compétences", carte "APTITUDES DE CLASSE". Voir
/// la documentation de classe de [CharacterClassFeature] pour la portée
/// exacte.
 List<CharacterClassFeature> get classFeatures;/// Objets actuellement actifs de "Bricolage magique" (Artificier,
/// `character_magical_tinkering_properties`, ticket Project #7 #374) —
/// voir [magicalTinkeringState] pour la vue consommée par la carte
/// "APTITUDES DE CLASSE" (plafond dynamique déjà combiné). Liste vide
/// pour tout personnage sans cette aptitude, ou pour un ancien cache
/// hors-ligne écrit avant l'ajout de cette relation.
 List<MagicalTinkeringProperty> get magicalTinkeringActiveProperties;/// Infusions connues de l'Artificier (`character_class_options` dont la
/// ligne `class_features` associée porte `choice_type = 'infusion'`),
/// avec leur éventuelle assignation à un objet d'inventaire précis
/// (`character_infused_items`, ticket Project #7 #375 — lève D93). Voir
/// [infusedItemsState] pour la vue consommée par la sheet "Gérer mes
/// infusions" (plafond dynamique déjà combiné). Liste vide pour tout
/// personnage sans cette aptitude, ou pour un ancien cache hors-ligne
/// écrit avant l'ajout de cette relation.
 List<KnownInfusion> get knownInfusions;/// Traits raciaux de la race (puis, si le personnage a une sous-race, de
/// la sous-race à la suite) — onglet "Aptitudes", carte "TRAITS RACIAUX"
/// (`presentation/widgets/character_racial_traits_card.dart`). Ordre
/// authored en base préservé TEL QUEL (`races.traits`/`subraces.traits`,
/// voir `docs/cahier-des-charges/02-modele-donnees.md`) : PAS de tri
/// alphabétique, contrairement à [classFeatures] ci-dessus. Liste vide
/// pour une race personnalisée/non renseignée, ou pour un ancien cache
/// hors-ligne écrit avant l'introduction de ce champ (jamais de crash,
/// la carte est simplement masquée — voir
/// `data/character_repository.dart::_mapCharacterDetailPayload`).
 List<CharacterRacialTrait> get racialTraits;/// Choix de classe résolus par niveau ("Style de combat"/"Ennemi juré",
/// `character_class_options`) — onglet "Compétences", carte "CHOIX DE
/// CLASSE". Même gap de lecture que [classes]`.subclassName` — voir la
/// documentation de classe de [CharacterClassChoice].
 List<CharacterClassChoice> get classChoices;/// Compétence(s) accordée(s) par le trait racial à choix résolues
/// (`character_race_choices.kind = 'competence'`, noms déjà traduits) —
/// onglet "Compétences", carte "CHOIX DE RACE"
/// (`presentation/widgets/character_race_choices_card.dart`). Couvre à
/// la fois un choix interactif fait à la création (ex. Changelin) et un
/// octroi automatique (Satyre) : les deux écrivent une ligne dans cette
/// table, voir `character_creation/data/character_creation_repository
/// .dart::createCharacter`. Vide pour toute race sans ce genre de trait
/// (la grande majorité).
 List<String> get raceSkillChoiceNames;/// Même principe que [raceSkillChoiceNames], pour les outils
/// (`character_race_choices.kind = 'outil'`).
 List<String> get raceToolChoiceNames;/// Tokens de maîtrise d'armures, fusionnés/dédupliqués sur toutes les
/// classes du personnage — onglet "Compétences", carte "MAÎTRISES
/// D'ARMURES". Voir `data/character_detail_row_mapper.dart`
/// (`mergeArmorProficiencyNames`) pour l'algorithme de fusion (classe
/// primaire d'abord, puis les classes secondaires via les tables RAW de
/// multiclassage, jamais retirées une fois acquises).
 List<String> get armorProficiencyNames;/// Même principe que [armorProficiencyNames], pour les maîtrises d'armes
/// — carte "MAÎTRISES D'ARMES".
 List<String> get weaponProficiencyNames;/// Noms des outils dont le personnage est compétent (texte libre inclus)
/// — onglet "Compétences", carte "MAÎTRISES D'OUTILS".
 List<String> get toolProficiencyNames;/// Noms des langues connues — onglet "Compétences", carte "LANGUES
/// CONNUES".
 List<String> get knownLanguageNames;/// Sorts connus/préparés du personnage — onglet "Compétences", section
/// "SORTS". Liste vide pour un personnage qui ne lance pas de sorts (pas
/// de distinction stockée entre "classe non lanceuse" et "lanceuse sans
/// sort encore choisi" : les deux cas affichent simplement une section
/// absente, voir `presentation/widgets/character_skills_tab_body.dart`).
 List<CharacterSpellEntry> get spells;/// Emplacements de sorts par niveau (1 à 9) — onglet "Compétences",
/// section "SORTS".
 List<CharacterSpellSlot> get spellSlots;/// Magie de pacte de l'Occultiste (`character_pact_slots`, table séparée
/// de [spellSlots] — voir `domain/spell_slot_progression.dart`), `null`
/// si le personnage n'a pas de ligne `character_pact_slots` (pas
/// d'Occultiste, ou jamais recalculée depuis — même gap assumé que
/// [spellSlots], voir la doc de
/// `data/character_repository.dart::_resetSpellSlots`). Toujours
/// `isPact: true` quand non `null`.
 CharacterSpellSlot? get pactSpellSlot;/// Invocations occultistes connues (`character_invocations`), noms déjà
/// traduits — onglet "Compétences", carte "INVOCATIONS CONNUES".
/// Toujours vide pour un personnage non Occultiste. Même gap de lecture
/// que [pactSpellSlot] avant cet ajout : écrites par la montée de niveau
/// (`data/character_repository.dart::applyLevelUp`, choix
/// "invocation"), jamais relues par `fetchCharacterDetail`.
 List<String> get knownInvocationNames;/// Noms (FR) des dons possédés (`character_feats`) — sert notamment au
/// bonus de PV du don Robuste (`HitPointBonusRules`).
 List<String> get featNames;/// Dons possédés (`character_feats`), nom + description + prérequis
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
 List<CharacterFeatSummary> get feats;/// Forme courante de l'arme de pacte (`character_pact_weapons`, Pacte de
/// la lame), `null` si aucune forme n'a été choisie — ou pour un ancien
/// cache hors-ligne écrit avant l'introduction de cette donnée. Lue
/// seulement pour un personnage ayant choisi le Pacte de la lame (voir
/// [hasBladePact]).
 PactWeaponOption? get pactWeapon;/// Monnaie du personnage (`characters.currency_gp/pp/ep/sp/cp`) — onglet
/// "Inventaire", rangée de stat boxes (voir
/// `domain/inventory_stat_boxes_resolver.dart`). `@Default(0)` comme les
/// autres champs ajoutés après la première version de ce modèle
/// (`skills`/`classFeatures`/...) : évite de devoir toucher tous les
/// sites de construction directe de [CharacterDetail] déjà existants
/// dans les tests (voir la même remarque sur ces champs ci-dessus).
 int get currencyGp; int get currencyPp; int get currencyEp; int get currencySp; int get currencyCp;/// Inventaire résolu du personnage — onglet "Inventaire", liste de
/// cartes. Comme [skills]/[classFeatures]/..., a besoin d'une requête
/// PostgREST séparée (résolution des noms d'objets du catalogue via
/// `translations`), voir
/// `SupabaseCharacterRepository._buildCharacterDetailPayload`/
/// `_mapCharacterDetailPayload`.
 List<CharacterInventoryItem> get inventory;/// Les 7 champs "apparence physique" de l'onglet "Personnage" — voir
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
 String get sexe; String get age; String get height; String get weight; String get eyes; String get skin; String get hair;/// Les 9 champs de texte libre de l'onglet "Histoire" — voir
/// `presentation/widgets/character_story_tab_body.dart`. Colonnes
/// `characters.*_text`, toutes `not null default ''` en base (vérifié
/// contre `20260825090400_create_character_tables.sql` côté dépôt web) :
/// jamais `null` ici, une chaîne vide signifie "jamais renseigné" — même
/// convention que [name]. `@Default('')` comme les autres champs ajoutés
/// après la première version de ce modèle (voir la remarque sur
/// [currencyGp] ci-dessus).
 String get appearanceText; String get traitsText; String get idealsText; String get bondsText; String get flawsText; String get backstoryText; String get alliesText; String get featuresText; String get treasureText;/// Histoires rattachées à ce personnage (`character_campaigns`, onglet
/// "Personnage", carte "Aventures") — voir
/// `presentation/widgets/character_adventures_card.dart` et la
/// documentation de classe de [CharacterAdventure] pour une limite RLS
/// connue qui peut faire disparaître silencieusement une ligne dont le
/// titre/couverture n'est pas encore résolvable.
 List<CharacterAdventure> get adventures;/// Galerie de photos complémentaires de l'onglet "Histoire"
/// (`character_photos`), triée du plus récent au plus ancien (voir
/// `data/character_detail_row_mapper.dart::parseGalleryPhotos`) — voir
/// `presentation/widgets/character_gallery_card.dart`.
 List<CharacterGalleryPhoto> get galleryPhotos;/// Journal de campagne / notes de séance de l'onglet "Histoire"
/// (`character_journal_entries`), même ordre que [galleryPhotos] — voir
/// `presentation/widgets/character_journal_card.dart`.
 List<CharacterJournalEntry> get journalEntries;
/// Create a copy of CharacterDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CharacterDetailCopyWith<CharacterDetail> get copyWith => _$CharacterDetailCopyWithImpl<CharacterDetail>(this as CharacterDetail, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CharacterDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.edition, edition) || other.edition == edition)&&(identical(other.portraitUrl, portraitUrl) || other.portraitUrl == portraitUrl)&&(identical(other.raceName, raceName) || other.raceName == raceName)&&(identical(other.raceId, raceId) || other.raceId == raceId)&&(identical(other.subraceName, subraceName) || other.subraceName == subraceName)&&(identical(other.subraceId, subraceId) || other.subraceId == subraceId)&&(identical(other.raceCustomText, raceCustomText) || other.raceCustomText == raceCustomText)&&(identical(other.lineageId, lineageId) || other.lineageId == lineageId)&&(identical(other.racialSpellcastingAbility, racialSpellcastingAbility) || other.racialSpellcastingAbility == racialSpellcastingAbility)&&const DeepCollectionEquality().equals(other.racialSpellcastingAbilityOptions, racialSpellcastingAbilityOptions)&&(identical(other.backgroundName, backgroundName) || other.backgroundName == backgroundName)&&(identical(other.backgroundCustomText, backgroundCustomText) || other.backgroundCustomText == backgroundCustomText)&&(identical(other.alignmentName, alignmentName) || other.alignmentName == alignmentName)&&(identical(other.alignmentId, alignmentId) || other.alignmentId == alignmentId)&&const DeepCollectionEquality().equals(other.classes, classes)&&(identical(other.currentHp, currentHp) || other.currentHp == currentHp)&&(identical(other.maxHp, maxHp) || other.maxHp == maxHp)&&(identical(other.temporaryHp, temporaryHp) || other.temporaryHp == temporaryHp)&&(identical(other.isDead, isDead) || other.isDead == isDead)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.inspiration, inspiration) || other.inspiration == inspiration)&&const DeepCollectionEquality().equals(other.conditions, conditions)&&const DeepCollectionEquality().equals(other.unknownConditionKeys, unknownConditionKeys)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.armorClassBonus, armorClassBonus) || other.armorClassBonus == armorClassBonus)&&(identical(other.activeWeaponSlot, activeWeaponSlot) || other.activeWeaponSlot == activeWeaponSlot)&&(identical(other.shareToken, shareToken) || other.shareToken == shareToken)&&const DeepCollectionEquality().equals(other.abilityScores, abilityScores)&&const DeepCollectionEquality().equals(other.skills, skills)&&const DeepCollectionEquality().equals(other.classFeatures, classFeatures)&&const DeepCollectionEquality().equals(other.magicalTinkeringActiveProperties, magicalTinkeringActiveProperties)&&const DeepCollectionEquality().equals(other.knownInfusions, knownInfusions)&&const DeepCollectionEquality().equals(other.racialTraits, racialTraits)&&const DeepCollectionEquality().equals(other.classChoices, classChoices)&&const DeepCollectionEquality().equals(other.raceSkillChoiceNames, raceSkillChoiceNames)&&const DeepCollectionEquality().equals(other.raceToolChoiceNames, raceToolChoiceNames)&&const DeepCollectionEquality().equals(other.armorProficiencyNames, armorProficiencyNames)&&const DeepCollectionEquality().equals(other.weaponProficiencyNames, weaponProficiencyNames)&&const DeepCollectionEquality().equals(other.toolProficiencyNames, toolProficiencyNames)&&const DeepCollectionEquality().equals(other.knownLanguageNames, knownLanguageNames)&&const DeepCollectionEquality().equals(other.spells, spells)&&const DeepCollectionEquality().equals(other.spellSlots, spellSlots)&&(identical(other.pactSpellSlot, pactSpellSlot) || other.pactSpellSlot == pactSpellSlot)&&const DeepCollectionEquality().equals(other.knownInvocationNames, knownInvocationNames)&&const DeepCollectionEquality().equals(other.featNames, featNames)&&const DeepCollectionEquality().equals(other.feats, feats)&&(identical(other.pactWeapon, pactWeapon) || other.pactWeapon == pactWeapon)&&(identical(other.currencyGp, currencyGp) || other.currencyGp == currencyGp)&&(identical(other.currencyPp, currencyPp) || other.currencyPp == currencyPp)&&(identical(other.currencyEp, currencyEp) || other.currencyEp == currencyEp)&&(identical(other.currencySp, currencySp) || other.currencySp == currencySp)&&(identical(other.currencyCp, currencyCp) || other.currencyCp == currencyCp)&&const DeepCollectionEquality().equals(other.inventory, inventory)&&(identical(other.sexe, sexe) || other.sexe == sexe)&&(identical(other.age, age) || other.age == age)&&(identical(other.height, height) || other.height == height)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.eyes, eyes) || other.eyes == eyes)&&(identical(other.skin, skin) || other.skin == skin)&&(identical(other.hair, hair) || other.hair == hair)&&(identical(other.appearanceText, appearanceText) || other.appearanceText == appearanceText)&&(identical(other.traitsText, traitsText) || other.traitsText == traitsText)&&(identical(other.idealsText, idealsText) || other.idealsText == idealsText)&&(identical(other.bondsText, bondsText) || other.bondsText == bondsText)&&(identical(other.flawsText, flawsText) || other.flawsText == flawsText)&&(identical(other.backstoryText, backstoryText) || other.backstoryText == backstoryText)&&(identical(other.alliesText, alliesText) || other.alliesText == alliesText)&&(identical(other.featuresText, featuresText) || other.featuresText == featuresText)&&(identical(other.treasureText, treasureText) || other.treasureText == treasureText)&&const DeepCollectionEquality().equals(other.adventures, adventures)&&const DeepCollectionEquality().equals(other.galleryPhotos, galleryPhotos)&&const DeepCollectionEquality().equals(other.journalEntries, journalEntries));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,name,edition,portraitUrl,raceName,raceId,subraceName,subraceId,raceCustomText,lineageId,racialSpellcastingAbility,const DeepCollectionEquality().hash(racialSpellcastingAbilityOptions),backgroundName,backgroundCustomText,alignmentName,alignmentId,const DeepCollectionEquality().hash(classes),currentHp,maxHp,temporaryHp,isDead,isArchived,inspiration,const DeepCollectionEquality().hash(conditions),const DeepCollectionEquality().hash(unknownConditionKeys),speed,armorClassBonus,activeWeaponSlot,shareToken,const DeepCollectionEquality().hash(abilityScores),const DeepCollectionEquality().hash(skills),const DeepCollectionEquality().hash(classFeatures),const DeepCollectionEquality().hash(magicalTinkeringActiveProperties),const DeepCollectionEquality().hash(knownInfusions),const DeepCollectionEquality().hash(racialTraits),const DeepCollectionEquality().hash(classChoices),const DeepCollectionEquality().hash(raceSkillChoiceNames),const DeepCollectionEquality().hash(raceToolChoiceNames),const DeepCollectionEquality().hash(armorProficiencyNames),const DeepCollectionEquality().hash(weaponProficiencyNames),const DeepCollectionEquality().hash(toolProficiencyNames),const DeepCollectionEquality().hash(knownLanguageNames),const DeepCollectionEquality().hash(spells),const DeepCollectionEquality().hash(spellSlots),pactSpellSlot,const DeepCollectionEquality().hash(knownInvocationNames),const DeepCollectionEquality().hash(featNames),const DeepCollectionEquality().hash(feats),pactWeapon,currencyGp,currencyPp,currencyEp,currencySp,currencyCp,const DeepCollectionEquality().hash(inventory),sexe,age,height,weight,eyes,skin,hair,appearanceText,traitsText,idealsText,bondsText,flawsText,backstoryText,alliesText,featuresText,treasureText,const DeepCollectionEquality().hash(adventures),const DeepCollectionEquality().hash(galleryPhotos),const DeepCollectionEquality().hash(journalEntries)]);

@override
String toString() {
  return 'CharacterDetail(id: $id, name: $name, edition: $edition, portraitUrl: $portraitUrl, raceName: $raceName, raceId: $raceId, subraceName: $subraceName, subraceId: $subraceId, raceCustomText: $raceCustomText, lineageId: $lineageId, racialSpellcastingAbility: $racialSpellcastingAbility, racialSpellcastingAbilityOptions: $racialSpellcastingAbilityOptions, backgroundName: $backgroundName, backgroundCustomText: $backgroundCustomText, alignmentName: $alignmentName, alignmentId: $alignmentId, classes: $classes, currentHp: $currentHp, maxHp: $maxHp, temporaryHp: $temporaryHp, isDead: $isDead, isArchived: $isArchived, inspiration: $inspiration, conditions: $conditions, unknownConditionKeys: $unknownConditionKeys, speed: $speed, armorClassBonus: $armorClassBonus, activeWeaponSlot: $activeWeaponSlot, shareToken: $shareToken, abilityScores: $abilityScores, skills: $skills, classFeatures: $classFeatures, magicalTinkeringActiveProperties: $magicalTinkeringActiveProperties, knownInfusions: $knownInfusions, racialTraits: $racialTraits, classChoices: $classChoices, raceSkillChoiceNames: $raceSkillChoiceNames, raceToolChoiceNames: $raceToolChoiceNames, armorProficiencyNames: $armorProficiencyNames, weaponProficiencyNames: $weaponProficiencyNames, toolProficiencyNames: $toolProficiencyNames, knownLanguageNames: $knownLanguageNames, spells: $spells, spellSlots: $spellSlots, pactSpellSlot: $pactSpellSlot, knownInvocationNames: $knownInvocationNames, featNames: $featNames, feats: $feats, pactWeapon: $pactWeapon, currencyGp: $currencyGp, currencyPp: $currencyPp, currencyEp: $currencyEp, currencySp: $currencySp, currencyCp: $currencyCp, inventory: $inventory, sexe: $sexe, age: $age, height: $height, weight: $weight, eyes: $eyes, skin: $skin, hair: $hair, appearanceText: $appearanceText, traitsText: $traitsText, idealsText: $idealsText, bondsText: $bondsText, flawsText: $flawsText, backstoryText: $backstoryText, alliesText: $alliesText, featuresText: $featuresText, treasureText: $treasureText, adventures: $adventures, galleryPhotos: $galleryPhotos, journalEntries: $journalEntries)';
}


}

/// @nodoc
abstract mixin class $CharacterDetailCopyWith<$Res>  {
  factory $CharacterDetailCopyWith(CharacterDetail value, $Res Function(CharacterDetail) _then) = _$CharacterDetailCopyWithImpl;
@useResult
$Res call({
 String id, String name, String edition, String? portraitUrl, String? raceName, int? raceId, String? subraceName, int? subraceId, String? raceCustomText, int? lineageId, String? racialSpellcastingAbility, List<String> racialSpellcastingAbilityOptions, String? backgroundName, String? backgroundCustomText, String? alignmentName, int? alignmentId, List<CharacterDetailClassRow> classes, int currentHp, int maxHp, int temporaryHp, bool isDead, bool isArchived, bool inspiration, List<ConditionType> conditions, List<String> unknownConditionKeys, int? speed, int armorClassBonus, WeaponSlot activeWeaponSlot, String? shareToken, Map<String, int> abilityScores, List<CharacterSkillRow> skills, List<CharacterClassFeature> classFeatures, List<MagicalTinkeringProperty> magicalTinkeringActiveProperties, List<KnownInfusion> knownInfusions, List<CharacterRacialTrait> racialTraits, List<CharacterClassChoice> classChoices, List<String> raceSkillChoiceNames, List<String> raceToolChoiceNames, List<String> armorProficiencyNames, List<String> weaponProficiencyNames, List<String> toolProficiencyNames, List<String> knownLanguageNames, List<CharacterSpellEntry> spells, List<CharacterSpellSlot> spellSlots, CharacterSpellSlot? pactSpellSlot, List<String> knownInvocationNames, List<String> featNames, List<CharacterFeatSummary> feats, PactWeaponOption? pactWeapon, int currencyGp, int currencyPp, int currencyEp, int currencySp, int currencyCp, List<CharacterInventoryItem> inventory, String sexe, String age, String height, String weight, String eyes, String skin, String hair, String appearanceText, String traitsText, String idealsText, String bondsText, String flawsText, String backstoryText, String alliesText, String featuresText, String treasureText, List<CharacterAdventure> adventures, List<CharacterGalleryPhoto> galleryPhotos, List<CharacterJournalEntry> journalEntries
});


$PactWeaponOptionCopyWith<$Res>? get pactWeapon;

}
/// @nodoc
class _$CharacterDetailCopyWithImpl<$Res>
    implements $CharacterDetailCopyWith<$Res> {
  _$CharacterDetailCopyWithImpl(this._self, this._then);

  final CharacterDetail _self;
  final $Res Function(CharacterDetail) _then;

/// Create a copy of CharacterDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? edition = null,Object? portraitUrl = freezed,Object? raceName = freezed,Object? raceId = freezed,Object? subraceName = freezed,Object? subraceId = freezed,Object? raceCustomText = freezed,Object? lineageId = freezed,Object? racialSpellcastingAbility = freezed,Object? racialSpellcastingAbilityOptions = null,Object? backgroundName = freezed,Object? backgroundCustomText = freezed,Object? alignmentName = freezed,Object? alignmentId = freezed,Object? classes = null,Object? currentHp = null,Object? maxHp = null,Object? temporaryHp = null,Object? isDead = null,Object? isArchived = null,Object? inspiration = null,Object? conditions = null,Object? unknownConditionKeys = null,Object? speed = freezed,Object? armorClassBonus = null,Object? activeWeaponSlot = null,Object? shareToken = freezed,Object? abilityScores = null,Object? skills = null,Object? classFeatures = null,Object? magicalTinkeringActiveProperties = null,Object? knownInfusions = null,Object? racialTraits = null,Object? classChoices = null,Object? raceSkillChoiceNames = null,Object? raceToolChoiceNames = null,Object? armorProficiencyNames = null,Object? weaponProficiencyNames = null,Object? toolProficiencyNames = null,Object? knownLanguageNames = null,Object? spells = null,Object? spellSlots = null,Object? pactSpellSlot = freezed,Object? knownInvocationNames = null,Object? featNames = null,Object? feats = null,Object? pactWeapon = freezed,Object? currencyGp = null,Object? currencyPp = null,Object? currencyEp = null,Object? currencySp = null,Object? currencyCp = null,Object? inventory = null,Object? sexe = null,Object? age = null,Object? height = null,Object? weight = null,Object? eyes = null,Object? skin = null,Object? hair = null,Object? appearanceText = null,Object? traitsText = null,Object? idealsText = null,Object? bondsText = null,Object? flawsText = null,Object? backstoryText = null,Object? alliesText = null,Object? featuresText = null,Object? treasureText = null,Object? adventures = null,Object? galleryPhotos = null,Object? journalEntries = null,}) {
  return _then(CharacterDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,edition: null == edition ? _self.edition : edition // ignore: cast_nullable_to_non_nullable
as String,portraitUrl: freezed == portraitUrl ? _self.portraitUrl : portraitUrl // ignore: cast_nullable_to_non_nullable
as String?,raceName: freezed == raceName ? _self.raceName : raceName // ignore: cast_nullable_to_non_nullable
as String?,raceId: freezed == raceId ? _self.raceId : raceId // ignore: cast_nullable_to_non_nullable
as int?,subraceName: freezed == subraceName ? _self.subraceName : subraceName // ignore: cast_nullable_to_non_nullable
as String?,subraceId: freezed == subraceId ? _self.subraceId : subraceId // ignore: cast_nullable_to_non_nullable
as int?,raceCustomText: freezed == raceCustomText ? _self.raceCustomText : raceCustomText // ignore: cast_nullable_to_non_nullable
as String?,lineageId: freezed == lineageId ? _self.lineageId : lineageId // ignore: cast_nullable_to_non_nullable
as int?,racialSpellcastingAbility: freezed == racialSpellcastingAbility ? _self.racialSpellcastingAbility : racialSpellcastingAbility // ignore: cast_nullable_to_non_nullable
as String?,racialSpellcastingAbilityOptions: null == racialSpellcastingAbilityOptions ? _self.racialSpellcastingAbilityOptions : racialSpellcastingAbilityOptions // ignore: cast_nullable_to_non_nullable
as List<String>,backgroundName: freezed == backgroundName ? _self.backgroundName : backgroundName // ignore: cast_nullable_to_non_nullable
as String?,backgroundCustomText: freezed == backgroundCustomText ? _self.backgroundCustomText : backgroundCustomText // ignore: cast_nullable_to_non_nullable
as String?,alignmentName: freezed == alignmentName ? _self.alignmentName : alignmentName // ignore: cast_nullable_to_non_nullable
as String?,alignmentId: freezed == alignmentId ? _self.alignmentId : alignmentId // ignore: cast_nullable_to_non_nullable
as int?,classes: null == classes ? _self.classes : classes // ignore: cast_nullable_to_non_nullable
as List<CharacterDetailClassRow>,currentHp: null == currentHp ? _self.currentHp : currentHp // ignore: cast_nullable_to_non_nullable
as int,maxHp: null == maxHp ? _self.maxHp : maxHp // ignore: cast_nullable_to_non_nullable
as int,temporaryHp: null == temporaryHp ? _self.temporaryHp : temporaryHp // ignore: cast_nullable_to_non_nullable
as int,isDead: null == isDead ? _self.isDead : isDead // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,inspiration: null == inspiration ? _self.inspiration : inspiration // ignore: cast_nullable_to_non_nullable
as bool,conditions: null == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as List<ConditionType>,unknownConditionKeys: null == unknownConditionKeys ? _self.unknownConditionKeys : unknownConditionKeys // ignore: cast_nullable_to_non_nullable
as List<String>,speed: freezed == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as int?,armorClassBonus: null == armorClassBonus ? _self.armorClassBonus : armorClassBonus // ignore: cast_nullable_to_non_nullable
as int,activeWeaponSlot: null == activeWeaponSlot ? _self.activeWeaponSlot : activeWeaponSlot // ignore: cast_nullable_to_non_nullable
as WeaponSlot,shareToken: freezed == shareToken ? _self.shareToken : shareToken // ignore: cast_nullable_to_non_nullable
as String?,abilityScores: null == abilityScores ? _self.abilityScores : abilityScores // ignore: cast_nullable_to_non_nullable
as Map<String, int>,skills: null == skills ? _self.skills : skills // ignore: cast_nullable_to_non_nullable
as List<CharacterSkillRow>,classFeatures: null == classFeatures ? _self.classFeatures : classFeatures // ignore: cast_nullable_to_non_nullable
as List<CharacterClassFeature>,magicalTinkeringActiveProperties: null == magicalTinkeringActiveProperties ? _self.magicalTinkeringActiveProperties : magicalTinkeringActiveProperties // ignore: cast_nullable_to_non_nullable
as List<MagicalTinkeringProperty>,knownInfusions: null == knownInfusions ? _self.knownInfusions : knownInfusions // ignore: cast_nullable_to_non_nullable
as List<KnownInfusion>,racialTraits: null == racialTraits ? _self.racialTraits : racialTraits // ignore: cast_nullable_to_non_nullable
as List<CharacterRacialTrait>,classChoices: null == classChoices ? _self.classChoices : classChoices // ignore: cast_nullable_to_non_nullable
as List<CharacterClassChoice>,raceSkillChoiceNames: null == raceSkillChoiceNames ? _self.raceSkillChoiceNames : raceSkillChoiceNames // ignore: cast_nullable_to_non_nullable
as List<String>,raceToolChoiceNames: null == raceToolChoiceNames ? _self.raceToolChoiceNames : raceToolChoiceNames // ignore: cast_nullable_to_non_nullable
as List<String>,armorProficiencyNames: null == armorProficiencyNames ? _self.armorProficiencyNames : armorProficiencyNames // ignore: cast_nullable_to_non_nullable
as List<String>,weaponProficiencyNames: null == weaponProficiencyNames ? _self.weaponProficiencyNames : weaponProficiencyNames // ignore: cast_nullable_to_non_nullable
as List<String>,toolProficiencyNames: null == toolProficiencyNames ? _self.toolProficiencyNames : toolProficiencyNames // ignore: cast_nullable_to_non_nullable
as List<String>,knownLanguageNames: null == knownLanguageNames ? _self.knownLanguageNames : knownLanguageNames // ignore: cast_nullable_to_non_nullable
as List<String>,spells: null == spells ? _self.spells : spells // ignore: cast_nullable_to_non_nullable
as List<CharacterSpellEntry>,spellSlots: null == spellSlots ? _self.spellSlots : spellSlots // ignore: cast_nullable_to_non_nullable
as List<CharacterSpellSlot>,pactSpellSlot: freezed == pactSpellSlot ? _self.pactSpellSlot : pactSpellSlot // ignore: cast_nullable_to_non_nullable
as CharacterSpellSlot?,knownInvocationNames: null == knownInvocationNames ? _self.knownInvocationNames : knownInvocationNames // ignore: cast_nullable_to_non_nullable
as List<String>,featNames: null == featNames ? _self.featNames : featNames // ignore: cast_nullable_to_non_nullable
as List<String>,feats: null == feats ? _self.feats : feats // ignore: cast_nullable_to_non_nullable
as List<CharacterFeatSummary>,pactWeapon: freezed == pactWeapon ? _self.pactWeapon : pactWeapon // ignore: cast_nullable_to_non_nullable
as PactWeaponOption?,currencyGp: null == currencyGp ? _self.currencyGp : currencyGp // ignore: cast_nullable_to_non_nullable
as int,currencyPp: null == currencyPp ? _self.currencyPp : currencyPp // ignore: cast_nullable_to_non_nullable
as int,currencyEp: null == currencyEp ? _self.currencyEp : currencyEp // ignore: cast_nullable_to_non_nullable
as int,currencySp: null == currencySp ? _self.currencySp : currencySp // ignore: cast_nullable_to_non_nullable
as int,currencyCp: null == currencyCp ? _self.currencyCp : currencyCp // ignore: cast_nullable_to_non_nullable
as int,inventory: null == inventory ? _self.inventory : inventory // ignore: cast_nullable_to_non_nullable
as List<CharacterInventoryItem>,sexe: null == sexe ? _self.sexe : sexe // ignore: cast_nullable_to_non_nullable
as String,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String,eyes: null == eyes ? _self.eyes : eyes // ignore: cast_nullable_to_non_nullable
as String,skin: null == skin ? _self.skin : skin // ignore: cast_nullable_to_non_nullable
as String,hair: null == hair ? _self.hair : hair // ignore: cast_nullable_to_non_nullable
as String,appearanceText: null == appearanceText ? _self.appearanceText : appearanceText // ignore: cast_nullable_to_non_nullable
as String,traitsText: null == traitsText ? _self.traitsText : traitsText // ignore: cast_nullable_to_non_nullable
as String,idealsText: null == idealsText ? _self.idealsText : idealsText // ignore: cast_nullable_to_non_nullable
as String,bondsText: null == bondsText ? _self.bondsText : bondsText // ignore: cast_nullable_to_non_nullable
as String,flawsText: null == flawsText ? _self.flawsText : flawsText // ignore: cast_nullable_to_non_nullable
as String,backstoryText: null == backstoryText ? _self.backstoryText : backstoryText // ignore: cast_nullable_to_non_nullable
as String,alliesText: null == alliesText ? _self.alliesText : alliesText // ignore: cast_nullable_to_non_nullable
as String,featuresText: null == featuresText ? _self.featuresText : featuresText // ignore: cast_nullable_to_non_nullable
as String,treasureText: null == treasureText ? _self.treasureText : treasureText // ignore: cast_nullable_to_non_nullable
as String,adventures: null == adventures ? _self.adventures : adventures // ignore: cast_nullable_to_non_nullable
as List<CharacterAdventure>,galleryPhotos: null == galleryPhotos ? _self.galleryPhotos : galleryPhotos // ignore: cast_nullable_to_non_nullable
as List<CharacterGalleryPhoto>,journalEntries: null == journalEntries ? _self.journalEntries : journalEntries // ignore: cast_nullable_to_non_nullable
as List<CharacterJournalEntry>,
  ));
}
/// Create a copy of CharacterDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PactWeaponOptionCopyWith<$Res>? get pactWeapon {
    if (_self.pactWeapon == null) {
    return null;
  }

  return $PactWeaponOptionCopyWith<$Res>(_self.pactWeapon!, (value) {
    return _then(_self.copyWith(pactWeapon: value));
  });
}
}


/// Adds pattern-matching-related methods to [CharacterDetail].
extension CharacterDetailPatterns on CharacterDetail {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CharacterDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CharacterDetail() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CharacterDetail value)  $default,){
final _that = this;
switch (_that) {
case _CharacterDetail():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CharacterDetail value)?  $default,){
final _that = this;
switch (_that) {
case _CharacterDetail() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  String edition,  String? portraitUrl,  String? raceName,  int? raceId,  String? subraceName,  int? subraceId,  String? raceCustomText,  int? lineageId,  String? racialSpellcastingAbility,  List<String> racialSpellcastingAbilityOptions,  String? backgroundName,  String? backgroundCustomText,  String? alignmentName,  int? alignmentId,  List<CharacterDetailClassRow> classes,  int currentHp,  int maxHp,  int temporaryHp,  bool isDead,  bool isArchived,  bool inspiration,  List<ConditionType> conditions,  List<String> unknownConditionKeys,  int? speed,  int armorClassBonus,  WeaponSlot activeWeaponSlot,  String? shareToken,  Map<String, int> abilityScores,  List<CharacterSkillRow> skills,  List<CharacterClassFeature> classFeatures,  List<MagicalTinkeringProperty> magicalTinkeringActiveProperties,  List<KnownInfusion> knownInfusions,  List<CharacterRacialTrait> racialTraits,  List<CharacterClassChoice> classChoices,  List<String> raceSkillChoiceNames,  List<String> raceToolChoiceNames,  List<String> armorProficiencyNames,  List<String> weaponProficiencyNames,  List<String> toolProficiencyNames,  List<String> knownLanguageNames,  List<CharacterSpellEntry> spells,  List<CharacterSpellSlot> spellSlots,  CharacterSpellSlot? pactSpellSlot,  List<String> knownInvocationNames,  List<String> featNames,  List<CharacterFeatSummary> feats,  PactWeaponOption? pactWeapon,  int currencyGp,  int currencyPp,  int currencyEp,  int currencySp,  int currencyCp,  List<CharacterInventoryItem> inventory,  String sexe,  String age,  String height,  String weight,  String eyes,  String skin,  String hair,  String appearanceText,  String traitsText,  String idealsText,  String bondsText,  String flawsText,  String backstoryText,  String alliesText,  String featuresText,  String treasureText,  List<CharacterAdventure> adventures,  List<CharacterGalleryPhoto> galleryPhotos,  List<CharacterJournalEntry> journalEntries)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CharacterDetail() when $default != null:
return $default(_that.id,_that.name,_that.edition,_that.portraitUrl,_that.raceName,_that.raceId,_that.subraceName,_that.subraceId,_that.raceCustomText,_that.lineageId,_that.racialSpellcastingAbility,_that.racialSpellcastingAbilityOptions,_that.backgroundName,_that.backgroundCustomText,_that.alignmentName,_that.alignmentId,_that.classes,_that.currentHp,_that.maxHp,_that.temporaryHp,_that.isDead,_that.isArchived,_that.inspiration,_that.conditions,_that.unknownConditionKeys,_that.speed,_that.armorClassBonus,_that.activeWeaponSlot,_that.shareToken,_that.abilityScores,_that.skills,_that.classFeatures,_that.magicalTinkeringActiveProperties,_that.knownInfusions,_that.racialTraits,_that.classChoices,_that.raceSkillChoiceNames,_that.raceToolChoiceNames,_that.armorProficiencyNames,_that.weaponProficiencyNames,_that.toolProficiencyNames,_that.knownLanguageNames,_that.spells,_that.spellSlots,_that.pactSpellSlot,_that.knownInvocationNames,_that.featNames,_that.feats,_that.pactWeapon,_that.currencyGp,_that.currencyPp,_that.currencyEp,_that.currencySp,_that.currencyCp,_that.inventory,_that.sexe,_that.age,_that.height,_that.weight,_that.eyes,_that.skin,_that.hair,_that.appearanceText,_that.traitsText,_that.idealsText,_that.bondsText,_that.flawsText,_that.backstoryText,_that.alliesText,_that.featuresText,_that.treasureText,_that.adventures,_that.galleryPhotos,_that.journalEntries);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  String edition,  String? portraitUrl,  String? raceName,  int? raceId,  String? subraceName,  int? subraceId,  String? raceCustomText,  int? lineageId,  String? racialSpellcastingAbility,  List<String> racialSpellcastingAbilityOptions,  String? backgroundName,  String? backgroundCustomText,  String? alignmentName,  int? alignmentId,  List<CharacterDetailClassRow> classes,  int currentHp,  int maxHp,  int temporaryHp,  bool isDead,  bool isArchived,  bool inspiration,  List<ConditionType> conditions,  List<String> unknownConditionKeys,  int? speed,  int armorClassBonus,  WeaponSlot activeWeaponSlot,  String? shareToken,  Map<String, int> abilityScores,  List<CharacterSkillRow> skills,  List<CharacterClassFeature> classFeatures,  List<MagicalTinkeringProperty> magicalTinkeringActiveProperties,  List<KnownInfusion> knownInfusions,  List<CharacterRacialTrait> racialTraits,  List<CharacterClassChoice> classChoices,  List<String> raceSkillChoiceNames,  List<String> raceToolChoiceNames,  List<String> armorProficiencyNames,  List<String> weaponProficiencyNames,  List<String> toolProficiencyNames,  List<String> knownLanguageNames,  List<CharacterSpellEntry> spells,  List<CharacterSpellSlot> spellSlots,  CharacterSpellSlot? pactSpellSlot,  List<String> knownInvocationNames,  List<String> featNames,  List<CharacterFeatSummary> feats,  PactWeaponOption? pactWeapon,  int currencyGp,  int currencyPp,  int currencyEp,  int currencySp,  int currencyCp,  List<CharacterInventoryItem> inventory,  String sexe,  String age,  String height,  String weight,  String eyes,  String skin,  String hair,  String appearanceText,  String traitsText,  String idealsText,  String bondsText,  String flawsText,  String backstoryText,  String alliesText,  String featuresText,  String treasureText,  List<CharacterAdventure> adventures,  List<CharacterGalleryPhoto> galleryPhotos,  List<CharacterJournalEntry> journalEntries)  $default,) {final _that = this;
switch (_that) {
case _CharacterDetail():
return $default(_that.id,_that.name,_that.edition,_that.portraitUrl,_that.raceName,_that.raceId,_that.subraceName,_that.subraceId,_that.raceCustomText,_that.lineageId,_that.racialSpellcastingAbility,_that.racialSpellcastingAbilityOptions,_that.backgroundName,_that.backgroundCustomText,_that.alignmentName,_that.alignmentId,_that.classes,_that.currentHp,_that.maxHp,_that.temporaryHp,_that.isDead,_that.isArchived,_that.inspiration,_that.conditions,_that.unknownConditionKeys,_that.speed,_that.armorClassBonus,_that.activeWeaponSlot,_that.shareToken,_that.abilityScores,_that.skills,_that.classFeatures,_that.magicalTinkeringActiveProperties,_that.knownInfusions,_that.racialTraits,_that.classChoices,_that.raceSkillChoiceNames,_that.raceToolChoiceNames,_that.armorProficiencyNames,_that.weaponProficiencyNames,_that.toolProficiencyNames,_that.knownLanguageNames,_that.spells,_that.spellSlots,_that.pactSpellSlot,_that.knownInvocationNames,_that.featNames,_that.feats,_that.pactWeapon,_that.currencyGp,_that.currencyPp,_that.currencyEp,_that.currencySp,_that.currencyCp,_that.inventory,_that.sexe,_that.age,_that.height,_that.weight,_that.eyes,_that.skin,_that.hair,_that.appearanceText,_that.traitsText,_that.idealsText,_that.bondsText,_that.flawsText,_that.backstoryText,_that.alliesText,_that.featuresText,_that.treasureText,_that.adventures,_that.galleryPhotos,_that.journalEntries);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  String edition,  String? portraitUrl,  String? raceName,  int? raceId,  String? subraceName,  int? subraceId,  String? raceCustomText,  int? lineageId,  String? racialSpellcastingAbility,  List<String> racialSpellcastingAbilityOptions,  String? backgroundName,  String? backgroundCustomText,  String? alignmentName,  int? alignmentId,  List<CharacterDetailClassRow> classes,  int currentHp,  int maxHp,  int temporaryHp,  bool isDead,  bool isArchived,  bool inspiration,  List<ConditionType> conditions,  List<String> unknownConditionKeys,  int? speed,  int armorClassBonus,  WeaponSlot activeWeaponSlot,  String? shareToken,  Map<String, int> abilityScores,  List<CharacterSkillRow> skills,  List<CharacterClassFeature> classFeatures,  List<MagicalTinkeringProperty> magicalTinkeringActiveProperties,  List<KnownInfusion> knownInfusions,  List<CharacterRacialTrait> racialTraits,  List<CharacterClassChoice> classChoices,  List<String> raceSkillChoiceNames,  List<String> raceToolChoiceNames,  List<String> armorProficiencyNames,  List<String> weaponProficiencyNames,  List<String> toolProficiencyNames,  List<String> knownLanguageNames,  List<CharacterSpellEntry> spells,  List<CharacterSpellSlot> spellSlots,  CharacterSpellSlot? pactSpellSlot,  List<String> knownInvocationNames,  List<String> featNames,  List<CharacterFeatSummary> feats,  PactWeaponOption? pactWeapon,  int currencyGp,  int currencyPp,  int currencyEp,  int currencySp,  int currencyCp,  List<CharacterInventoryItem> inventory,  String sexe,  String age,  String height,  String weight,  String eyes,  String skin,  String hair,  String appearanceText,  String traitsText,  String idealsText,  String bondsText,  String flawsText,  String backstoryText,  String alliesText,  String featuresText,  String treasureText,  List<CharacterAdventure> adventures,  List<CharacterGalleryPhoto> galleryPhotos,  List<CharacterJournalEntry> journalEntries)?  $default,) {final _that = this;
switch (_that) {
case _CharacterDetail() when $default != null:
return $default(_that.id,_that.name,_that.edition,_that.portraitUrl,_that.raceName,_that.raceId,_that.subraceName,_that.subraceId,_that.raceCustomText,_that.lineageId,_that.racialSpellcastingAbility,_that.racialSpellcastingAbilityOptions,_that.backgroundName,_that.backgroundCustomText,_that.alignmentName,_that.alignmentId,_that.classes,_that.currentHp,_that.maxHp,_that.temporaryHp,_that.isDead,_that.isArchived,_that.inspiration,_that.conditions,_that.unknownConditionKeys,_that.speed,_that.armorClassBonus,_that.activeWeaponSlot,_that.shareToken,_that.abilityScores,_that.skills,_that.classFeatures,_that.magicalTinkeringActiveProperties,_that.knownInfusions,_that.racialTraits,_that.classChoices,_that.raceSkillChoiceNames,_that.raceToolChoiceNames,_that.armorProficiencyNames,_that.weaponProficiencyNames,_that.toolProficiencyNames,_that.knownLanguageNames,_that.spells,_that.spellSlots,_that.pactSpellSlot,_that.knownInvocationNames,_that.featNames,_that.feats,_that.pactWeapon,_that.currencyGp,_that.currencyPp,_that.currencyEp,_that.currencySp,_that.currencyCp,_that.inventory,_that.sexe,_that.age,_that.height,_that.weight,_that.eyes,_that.skin,_that.hair,_that.appearanceText,_that.traitsText,_that.idealsText,_that.bondsText,_that.flawsText,_that.backstoryText,_that.alliesText,_that.featuresText,_that.treasureText,_that.adventures,_that.galleryPhotos,_that.journalEntries);case _:
  return null;

}
}

}

/// @nodoc


class _CharacterDetail extends CharacterDetail {
  const _CharacterDetail({required this.id, required this.name, this.edition = '2014', this.portraitUrl, this.raceName, this.raceId, this.subraceName, this.subraceId, this.raceCustomText, this.lineageId, this.racialSpellcastingAbility,  List<String> racialSpellcastingAbilityOptions = const <String>[], this.backgroundName, this.backgroundCustomText, this.alignmentName, this.alignmentId, required  List<CharacterDetailClassRow> classes, required this.currentHp, required this.maxHp, required this.temporaryHp, this.isDead = false, this.isArchived = false, this.inspiration = false,  List<ConditionType> conditions = const <ConditionType>[],  List<String> unknownConditionKeys = const <String>[], this.speed, this.armorClassBonus = 0, this.activeWeaponSlot = WeaponSlot.principal, this.shareToken, required  Map<String, int> abilityScores,  List<CharacterSkillRow> skills = const <CharacterSkillRow>[],  List<CharacterClassFeature> classFeatures = const <CharacterClassFeature>[],  List<MagicalTinkeringProperty> magicalTinkeringActiveProperties = const <MagicalTinkeringProperty>[],  List<KnownInfusion> knownInfusions = const <KnownInfusion>[],  List<CharacterRacialTrait> racialTraits = const <CharacterRacialTrait>[],  List<CharacterClassChoice> classChoices = const <CharacterClassChoice>[],  List<String> raceSkillChoiceNames = const <String>[],  List<String> raceToolChoiceNames = const <String>[],  List<String> armorProficiencyNames = const <String>[],  List<String> weaponProficiencyNames = const <String>[],  List<String> toolProficiencyNames = const <String>[],  List<String> knownLanguageNames = const <String>[],  List<CharacterSpellEntry> spells = const <CharacterSpellEntry>[],  List<CharacterSpellSlot> spellSlots = const <CharacterSpellSlot>[], this.pactSpellSlot,  List<String> knownInvocationNames = const <String>[],  List<String> featNames = const <String>[],  List<CharacterFeatSummary> feats = const <CharacterFeatSummary>[], this.pactWeapon, this.currencyGp = 0, this.currencyPp = 0, this.currencyEp = 0, this.currencySp = 0, this.currencyCp = 0,  List<CharacterInventoryItem> inventory = const <CharacterInventoryItem>[], this.sexe = '', this.age = '', this.height = '', this.weight = '', this.eyes = '', this.skin = '', this.hair = '', this.appearanceText = '', this.traitsText = '', this.idealsText = '', this.bondsText = '', this.flawsText = '', this.backstoryText = '', this.alliesText = '', this.featuresText = '', this.treasureText = '',  List<CharacterAdventure> adventures = const <CharacterAdventure>[],  List<CharacterGalleryPhoto> galleryPhotos = const <CharacterGalleryPhoto>[],  List<CharacterJournalEntry> journalEntries = const <CharacterJournalEntry>[]}): _racialSpellcastingAbilityOptions = racialSpellcastingAbilityOptions,_classes = classes,_conditions = conditions,_unknownConditionKeys = unknownConditionKeys,_abilityScores = abilityScores,_skills = skills,_classFeatures = classFeatures,_magicalTinkeringActiveProperties = magicalTinkeringActiveProperties,_knownInfusions = knownInfusions,_racialTraits = racialTraits,_classChoices = classChoices,_raceSkillChoiceNames = raceSkillChoiceNames,_raceToolChoiceNames = raceToolChoiceNames,_armorProficiencyNames = armorProficiencyNames,_weaponProficiencyNames = weaponProficiencyNames,_toolProficiencyNames = toolProficiencyNames,_knownLanguageNames = knownLanguageNames,_spells = spells,_spellSlots = spellSlots,_knownInvocationNames = knownInvocationNames,_featNames = featNames,_feats = feats,_inventory = inventory,_adventures = adventures,_galleryPhotos = galleryPhotos,_journalEntries = journalEntries,super._();
  

@override final  String id;
@override final  String name;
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
@override@JsonKey() final  String edition;
/// URL publique du portrait (`characters.portrait_url`), `null` si le
/// joueur n'en a pas encore défini un.
@override final  String? portraitUrl;
/// Nom de race traduit, `null` si non résolu (race personnalisée ou
/// `race_id` nul).
@override final  String? raceName;
/// `characters.race_id` brut, `null` si race personnalisée ou non
/// renseignée — contrairement à [raceName] (toujours une traduction),
/// nécessaire pour résoudre les sorts innés raciaux (`racial_innate_spells`,
/// voir `data/racial_innate_spell_repository.dart`), qui se lient à cet
/// identifiant plutôt qu'à un nom.
@override final  int? raceId;
/// Nom de sous-race traduit, `null` si le personnage n'a pas de
/// sous-race.
@override final  String? subraceName;
/// `characters.subrace_id` brut, `null` si le personnage n'a pas de
/// sous-race — même rationale que [raceId].
@override final  int? subraceId;
/// Texte libre de race personnalisée (`characters.race_custom_text`),
/// `null` si le personnage a une race du catalogue.
@override final  String? raceCustomText;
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
@override final  int? lineageId;
/// `characters.racial_spellcasting_ability` (DeepCore `20261225090000`,
/// ticket Nexus #384) : caractéristique d'incantation des sorts innés
/// raciaux choisie ('int'/'wis'/'cha'), `null` si non choisie, colonne
/// absente ou ancien cache — voir `domain/racial_spellcasting_ability
/// .dart` pour le repli.
@override final  String? racialSpellcastingAbility;
/// Caractéristiques proposées par les règles `ability_used_for_dc` des
/// sorts innés raciaux du personnage (ex. ['int', 'wis', 'cha'] pour un
/// Tieffelin 2024), liste vide si aucune ne laisse de choix — voir
/// [needsRacialSpellcastingAbilityChoice].
 final  List<String> _racialSpellcastingAbilityOptions;
/// Caractéristiques proposées par les règles `ability_used_for_dc` des
/// sorts innés raciaux du personnage (ex. ['int', 'wis', 'cha'] pour un
/// Tieffelin 2024), liste vide si aucune ne laisse de choix — voir
/// [needsRacialSpellcastingAbilityChoice].
@override@JsonKey() List<String> get racialSpellcastingAbilityOptions {
  if (_racialSpellcastingAbilityOptions is EqualUnmodifiableListView) return _racialSpellcastingAbilityOptions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_racialSpellcastingAbilityOptions);
}

/// Nom d'historique traduit, `null` si `background_id` est nul.
@override final  String? backgroundName;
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
@override final  String? backgroundCustomText;
/// Nom d'alignement traduit, `null` si `alignment_id` est nul.
@override final  String? alignmentName;
/// `characters.alignment_id` brut, `null` si non renseigné — prérequis
/// d'harmonisation « alignement » (ticket Nexus #379) : absent = non
/// vérifiable. Même rationale que [raceId].
@override final  int? alignmentId;
/// Toutes les lignes `character_classes` du personnage (multiclassage
/// inclus), dans l'ordre renvoyé par PostgREST.
 final  List<CharacterDetailClassRow> _classes;
/// Toutes les lignes `character_classes` du personnage (multiclassage
/// inclus), dans l'ordre renvoyé par PostgREST.
@override List<CharacterDetailClassRow> get classes {
  if (_classes is EqualUnmodifiableListView) return _classes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_classes);
}

@override final  int currentHp;
@override final  int maxHp;
@override final  int temporaryHp;
/// `characters.is_dead` — statut "mort" manuel (flag simple, sans
/// simulation des règles de mort complètes, voir
/// `docs/cahier-des-charges/12-partage-et-groupes.md` section 2.2).
/// Bascule via le lien "Marquer comme mort"/"Ressusciter" de l'onglet
/// "Personnage" (`CharacterVitalsCard`) — voir
/// `CharacterRepository.setDead`. `@Default(false)` comme les autres
/// champs ajoutés après la première version de ce modèle (voir la
/// remarque sur [currencyGp] ci-dessous).
@override@JsonKey() final  bool isDead;
/// `characters.is_archived` — voir `CharacterSummary.isArchived` pour le
/// rationale complet (statut "archivé" manuel, même principe que
/// [isDead]). Bascule via le lien "Archiver ce personnage"/"Désarchiver"
/// de l'onglet "Personnage" (`CharacterVitalsCard`) — voir
/// `CharacterRepository.setArchived`.
@override@JsonKey() final  bool isArchived;
/// `characters.inspiration` — jeton d'Inspiration D&D 5e, accordé
/// manuellement par le MJ (`docs/cahier-des-charges/`
/// 11-fonctionnalites-a-ajouter.md, section "Onglet Personnage"). Même
/// principe que [isDead]/[isArchived] : un flag simple, sans
/// modélisation d'une transaction MJ↔joueur. Bascule via la pastille
/// "Inspiration" de l'onglet "Personnage"
/// (`CharacterStatPillsRow`) — voir `CharacterRepository.setInspiration`.
@override@JsonKey() final  bool inspiration;
/// `characters.conditions` — conditions D&D 5e (2014) actives, **purement
/// informatives** (P6) : aucune ne modifie un calcul. Lecture tolérante
/// ([ConditionType.parse]) : clé inconnue ignorée, colonne absente d'un
/// ancien cache ou d'un ancien payload de fiche partagée = liste vide.
/// Écrite via `CharacterRepository.setConditions` (remplacement complet).
 final  List<ConditionType> _conditions;
/// `characters.conditions` — conditions D&D 5e (2014) actives, **purement
/// informatives** (P6) : aucune ne modifie un calcul. Lecture tolérante
/// ([ConditionType.parse]) : clé inconnue ignorée, colonne absente d'un
/// ancien cache ou d'un ancien payload de fiche partagée = liste vide.
/// Écrite via `CharacterRepository.setConditions` (remplacement complet).
@override@JsonKey() List<ConditionType> get conditions {
  if (_conditions is EqualUnmodifiableListView) return _conditions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conditions);
}

/// Clés brutes de `characters.conditions` non reconnues par cette version
/// (ajoutées par une version plus récente) : jamais affichées, mais
/// réinjectées à l'écriture pour ne pas être supprimées.
 final  List<String> _unknownConditionKeys;
/// Clés brutes de `characters.conditions` non reconnues par cette version
/// (ajoutées par une version plus récente) : jamais affichées, mais
/// réinjectées à l'écriture pour ne pas être supprimées.
@override@JsonKey() List<String> get unknownConditionKeys {
  if (_unknownConditionKeys is EqualUnmodifiableListView) return _unknownConditionKeys;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unknownConditionKeys);
}

/// Vitesse de déplacement en PIEDS (`races.speed`, convertie en mètres à
/// l'affichage par `SpeedConverter`), `null` si la race
/// n'a pas pu être résolue (race personnalisée/non renseignée) — voir
/// `docs/cahier-des-charges/11-fonctionnalites-a-ajouter.md`, section
/// "Onglet Personnage". Valeur brute de la race en pieds, sans ajustement de règles (armure
/// lourde trop forte pour la Force, traits raciaux conditionnels...) : seule la conversion
/// en mètres s'applique à l'affichage. Même principe que [isDead] ("reste un simple affichage, sans
/// simulation des règles complètes").
@override final  int? speed;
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
@override@JsonKey() final  int armorClassBonus;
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
@override@JsonKey() final  WeaponSlot activeWeaponSlot;
/// `characters.share_token` — jeton de partage en lecture seule
/// (`docs/cahier-des-charges/12-partage-et-groupes.md` section 1),
/// `null` si le partage n'a jamais été activé ou a été désactivé. Ne
/// jamais écrire directement : régénéré via
/// `CharacterSharingRepository.regenerateShareToken` (génération
/// côté serveur, `public.regenerate_character_share_token`), désactivé
/// via `disableShareToken` (`share_token = null`). Consommé côté lecteur
/// anonyme par `public.get_shared_character(p_token)`.
@override final  String? shareToken;
/// Scores finaux par caractéristique (`character_ability_scores`), clé
/// 'str'/'dex'/'con'/'int'/'wis'/'cha' — déjà le score final en base,
/// aucun bonus racial à recalculer ici (voir
/// `character_creation/domain/final_ability_scores_resolver.dart` pour
/// l'endroit où ce calcul a déjà eu lieu, à la création).
 final  Map<String, int> _abilityScores;
/// Scores finaux par caractéristique (`character_ability_scores`), clé
/// 'str'/'dex'/'con'/'int'/'wis'/'cha' — déjà le score final en base,
/// aucun bonus racial à recalculer ici (voir
/// `character_creation/domain/final_ability_scores_resolver.dart` pour
/// l'endroit où ce calcul a déjà eu lieu, à la création).
@override Map<String, int> get abilityScores {
  if (_abilityScores is EqualUnmodifiableMapView) return _abilityScores;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_abilityScores);
}

/// Les 18 compétences résolues (nom, caractéristique, maîtrise) —
/// onglet "Compétences", carte "LES 18 COMPÉTENCES". Liste vide tant
/// qu'aucune compétence de référence n'a pu être résolue (ne devrait
/// arriver que pour un stack de contenu vide).
 final  List<CharacterSkillRow> _skills;
/// Les 18 compétences résolues (nom, caractéristique, maîtrise) —
/// onglet "Compétences", carte "LES 18 COMPÉTENCES". Liste vide tant
/// qu'aucune compétence de référence n'a pu être résolue (ne devrait
/// arriver que pour un stack de contenu vide).
@override@JsonKey() List<CharacterSkillRow> get skills {
  if (_skills is EqualUnmodifiableListView) return _skills;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_skills);
}

/// Aptitudes de classe (et de sous-classe, pour une classe dont la
/// sous-classe est déjà choisie) déjà atteintes par le niveau actuel du
/// personnage — onglet "Compétences", carte "APTITUDES DE CLASSE". Voir
/// la documentation de classe de [CharacterClassFeature] pour la portée
/// exacte.
 final  List<CharacterClassFeature> _classFeatures;
/// Aptitudes de classe (et de sous-classe, pour une classe dont la
/// sous-classe est déjà choisie) déjà atteintes par le niveau actuel du
/// personnage — onglet "Compétences", carte "APTITUDES DE CLASSE". Voir
/// la documentation de classe de [CharacterClassFeature] pour la portée
/// exacte.
@override@JsonKey() List<CharacterClassFeature> get classFeatures {
  if (_classFeatures is EqualUnmodifiableListView) return _classFeatures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_classFeatures);
}

/// Objets actuellement actifs de "Bricolage magique" (Artificier,
/// `character_magical_tinkering_properties`, ticket Project #7 #374) —
/// voir [magicalTinkeringState] pour la vue consommée par la carte
/// "APTITUDES DE CLASSE" (plafond dynamique déjà combiné). Liste vide
/// pour tout personnage sans cette aptitude, ou pour un ancien cache
/// hors-ligne écrit avant l'ajout de cette relation.
 final  List<MagicalTinkeringProperty> _magicalTinkeringActiveProperties;
/// Objets actuellement actifs de "Bricolage magique" (Artificier,
/// `character_magical_tinkering_properties`, ticket Project #7 #374) —
/// voir [magicalTinkeringState] pour la vue consommée par la carte
/// "APTITUDES DE CLASSE" (plafond dynamique déjà combiné). Liste vide
/// pour tout personnage sans cette aptitude, ou pour un ancien cache
/// hors-ligne écrit avant l'ajout de cette relation.
@override@JsonKey() List<MagicalTinkeringProperty> get magicalTinkeringActiveProperties {
  if (_magicalTinkeringActiveProperties is EqualUnmodifiableListView) return _magicalTinkeringActiveProperties;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_magicalTinkeringActiveProperties);
}

/// Infusions connues de l'Artificier (`character_class_options` dont la
/// ligne `class_features` associée porte `choice_type = 'infusion'`),
/// avec leur éventuelle assignation à un objet d'inventaire précis
/// (`character_infused_items`, ticket Project #7 #375 — lève D93). Voir
/// [infusedItemsState] pour la vue consommée par la sheet "Gérer mes
/// infusions" (plafond dynamique déjà combiné). Liste vide pour tout
/// personnage sans cette aptitude, ou pour un ancien cache hors-ligne
/// écrit avant l'ajout de cette relation.
 final  List<KnownInfusion> _knownInfusions;
/// Infusions connues de l'Artificier (`character_class_options` dont la
/// ligne `class_features` associée porte `choice_type = 'infusion'`),
/// avec leur éventuelle assignation à un objet d'inventaire précis
/// (`character_infused_items`, ticket Project #7 #375 — lève D93). Voir
/// [infusedItemsState] pour la vue consommée par la sheet "Gérer mes
/// infusions" (plafond dynamique déjà combiné). Liste vide pour tout
/// personnage sans cette aptitude, ou pour un ancien cache hors-ligne
/// écrit avant l'ajout de cette relation.
@override@JsonKey() List<KnownInfusion> get knownInfusions {
  if (_knownInfusions is EqualUnmodifiableListView) return _knownInfusions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_knownInfusions);
}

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
 final  List<CharacterRacialTrait> _racialTraits;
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
@override@JsonKey() List<CharacterRacialTrait> get racialTraits {
  if (_racialTraits is EqualUnmodifiableListView) return _racialTraits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_racialTraits);
}

/// Choix de classe résolus par niveau ("Style de combat"/"Ennemi juré",
/// `character_class_options`) — onglet "Compétences", carte "CHOIX DE
/// CLASSE". Même gap de lecture que [classes]`.subclassName` — voir la
/// documentation de classe de [CharacterClassChoice].
 final  List<CharacterClassChoice> _classChoices;
/// Choix de classe résolus par niveau ("Style de combat"/"Ennemi juré",
/// `character_class_options`) — onglet "Compétences", carte "CHOIX DE
/// CLASSE". Même gap de lecture que [classes]`.subclassName` — voir la
/// documentation de classe de [CharacterClassChoice].
@override@JsonKey() List<CharacterClassChoice> get classChoices {
  if (_classChoices is EqualUnmodifiableListView) return _classChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_classChoices);
}

/// Compétence(s) accordée(s) par le trait racial à choix résolues
/// (`character_race_choices.kind = 'competence'`, noms déjà traduits) —
/// onglet "Compétences", carte "CHOIX DE RACE"
/// (`presentation/widgets/character_race_choices_card.dart`). Couvre à
/// la fois un choix interactif fait à la création (ex. Changelin) et un
/// octroi automatique (Satyre) : les deux écrivent une ligne dans cette
/// table, voir `character_creation/data/character_creation_repository
/// .dart::createCharacter`. Vide pour toute race sans ce genre de trait
/// (la grande majorité).
 final  List<String> _raceSkillChoiceNames;
/// Compétence(s) accordée(s) par le trait racial à choix résolues
/// (`character_race_choices.kind = 'competence'`, noms déjà traduits) —
/// onglet "Compétences", carte "CHOIX DE RACE"
/// (`presentation/widgets/character_race_choices_card.dart`). Couvre à
/// la fois un choix interactif fait à la création (ex. Changelin) et un
/// octroi automatique (Satyre) : les deux écrivent une ligne dans cette
/// table, voir `character_creation/data/character_creation_repository
/// .dart::createCharacter`. Vide pour toute race sans ce genre de trait
/// (la grande majorité).
@override@JsonKey() List<String> get raceSkillChoiceNames {
  if (_raceSkillChoiceNames is EqualUnmodifiableListView) return _raceSkillChoiceNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_raceSkillChoiceNames);
}

/// Même principe que [raceSkillChoiceNames], pour les outils
/// (`character_race_choices.kind = 'outil'`).
 final  List<String> _raceToolChoiceNames;
/// Même principe que [raceSkillChoiceNames], pour les outils
/// (`character_race_choices.kind = 'outil'`).
@override@JsonKey() List<String> get raceToolChoiceNames {
  if (_raceToolChoiceNames is EqualUnmodifiableListView) return _raceToolChoiceNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_raceToolChoiceNames);
}

/// Tokens de maîtrise d'armures, fusionnés/dédupliqués sur toutes les
/// classes du personnage — onglet "Compétences", carte "MAÎTRISES
/// D'ARMURES". Voir `data/character_detail_row_mapper.dart`
/// (`mergeArmorProficiencyNames`) pour l'algorithme de fusion (classe
/// primaire d'abord, puis les classes secondaires via les tables RAW de
/// multiclassage, jamais retirées une fois acquises).
 final  List<String> _armorProficiencyNames;
/// Tokens de maîtrise d'armures, fusionnés/dédupliqués sur toutes les
/// classes du personnage — onglet "Compétences", carte "MAÎTRISES
/// D'ARMURES". Voir `data/character_detail_row_mapper.dart`
/// (`mergeArmorProficiencyNames`) pour l'algorithme de fusion (classe
/// primaire d'abord, puis les classes secondaires via les tables RAW de
/// multiclassage, jamais retirées une fois acquises).
@override@JsonKey() List<String> get armorProficiencyNames {
  if (_armorProficiencyNames is EqualUnmodifiableListView) return _armorProficiencyNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_armorProficiencyNames);
}

/// Même principe que [armorProficiencyNames], pour les maîtrises d'armes
/// — carte "MAÎTRISES D'ARMES".
 final  List<String> _weaponProficiencyNames;
/// Même principe que [armorProficiencyNames], pour les maîtrises d'armes
/// — carte "MAÎTRISES D'ARMES".
@override@JsonKey() List<String> get weaponProficiencyNames {
  if (_weaponProficiencyNames is EqualUnmodifiableListView) return _weaponProficiencyNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weaponProficiencyNames);
}

/// Noms des outils dont le personnage est compétent (texte libre inclus)
/// — onglet "Compétences", carte "MAÎTRISES D'OUTILS".
 final  List<String> _toolProficiencyNames;
/// Noms des outils dont le personnage est compétent (texte libre inclus)
/// — onglet "Compétences", carte "MAÎTRISES D'OUTILS".
@override@JsonKey() List<String> get toolProficiencyNames {
  if (_toolProficiencyNames is EqualUnmodifiableListView) return _toolProficiencyNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_toolProficiencyNames);
}

/// Noms des langues connues — onglet "Compétences", carte "LANGUES
/// CONNUES".
 final  List<String> _knownLanguageNames;
/// Noms des langues connues — onglet "Compétences", carte "LANGUES
/// CONNUES".
@override@JsonKey() List<String> get knownLanguageNames {
  if (_knownLanguageNames is EqualUnmodifiableListView) return _knownLanguageNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_knownLanguageNames);
}

/// Sorts connus/préparés du personnage — onglet "Compétences", section
/// "SORTS". Liste vide pour un personnage qui ne lance pas de sorts (pas
/// de distinction stockée entre "classe non lanceuse" et "lanceuse sans
/// sort encore choisi" : les deux cas affichent simplement une section
/// absente, voir `presentation/widgets/character_skills_tab_body.dart`).
 final  List<CharacterSpellEntry> _spells;
/// Sorts connus/préparés du personnage — onglet "Compétences", section
/// "SORTS". Liste vide pour un personnage qui ne lance pas de sorts (pas
/// de distinction stockée entre "classe non lanceuse" et "lanceuse sans
/// sort encore choisi" : les deux cas affichent simplement une section
/// absente, voir `presentation/widgets/character_skills_tab_body.dart`).
@override@JsonKey() List<CharacterSpellEntry> get spells {
  if (_spells is EqualUnmodifiableListView) return _spells;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_spells);
}

/// Emplacements de sorts par niveau (1 à 9) — onglet "Compétences",
/// section "SORTS".
 final  List<CharacterSpellSlot> _spellSlots;
/// Emplacements de sorts par niveau (1 à 9) — onglet "Compétences",
/// section "SORTS".
@override@JsonKey() List<CharacterSpellSlot> get spellSlots {
  if (_spellSlots is EqualUnmodifiableListView) return _spellSlots;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_spellSlots);
}

/// Magie de pacte de l'Occultiste (`character_pact_slots`, table séparée
/// de [spellSlots] — voir `domain/spell_slot_progression.dart`), `null`
/// si le personnage n'a pas de ligne `character_pact_slots` (pas
/// d'Occultiste, ou jamais recalculée depuis — même gap assumé que
/// [spellSlots], voir la doc de
/// `data/character_repository.dart::_resetSpellSlots`). Toujours
/// `isPact: true` quand non `null`.
@override final  CharacterSpellSlot? pactSpellSlot;
/// Invocations occultistes connues (`character_invocations`), noms déjà
/// traduits — onglet "Compétences", carte "INVOCATIONS CONNUES".
/// Toujours vide pour un personnage non Occultiste. Même gap de lecture
/// que [pactSpellSlot] avant cet ajout : écrites par la montée de niveau
/// (`data/character_repository.dart::applyLevelUp`, choix
/// "invocation"), jamais relues par `fetchCharacterDetail`.
 final  List<String> _knownInvocationNames;
/// Invocations occultistes connues (`character_invocations`), noms déjà
/// traduits — onglet "Compétences", carte "INVOCATIONS CONNUES".
/// Toujours vide pour un personnage non Occultiste. Même gap de lecture
/// que [pactSpellSlot] avant cet ajout : écrites par la montée de niveau
/// (`data/character_repository.dart::applyLevelUp`, choix
/// "invocation"), jamais relues par `fetchCharacterDetail`.
@override@JsonKey() List<String> get knownInvocationNames {
  if (_knownInvocationNames is EqualUnmodifiableListView) return _knownInvocationNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_knownInvocationNames);
}

/// Noms (FR) des dons possédés (`character_feats`) — sert notamment au
/// bonus de PV du don Robuste (`HitPointBonusRules`).
 final  List<String> _featNames;
/// Noms (FR) des dons possédés (`character_feats`) — sert notamment au
/// bonus de PV du don Robuste (`HitPointBonusRules`).
@override@JsonKey() List<String> get featNames {
  if (_featNames is EqualUnmodifiableListView) return _featNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_featNames);
}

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
 final  List<CharacterFeatSummary> _feats;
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
@override@JsonKey() List<CharacterFeatSummary> get feats {
  if (_feats is EqualUnmodifiableListView) return _feats;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_feats);
}

/// Forme courante de l'arme de pacte (`character_pact_weapons`, Pacte de
/// la lame), `null` si aucune forme n'a été choisie — ou pour un ancien
/// cache hors-ligne écrit avant l'introduction de cette donnée. Lue
/// seulement pour un personnage ayant choisi le Pacte de la lame (voir
/// [hasBladePact]).
@override final  PactWeaponOption? pactWeapon;
/// Monnaie du personnage (`characters.currency_gp/pp/ep/sp/cp`) — onglet
/// "Inventaire", rangée de stat boxes (voir
/// `domain/inventory_stat_boxes_resolver.dart`). `@Default(0)` comme les
/// autres champs ajoutés après la première version de ce modèle
/// (`skills`/`classFeatures`/...) : évite de devoir toucher tous les
/// sites de construction directe de [CharacterDetail] déjà existants
/// dans les tests (voir la même remarque sur ces champs ci-dessus).
@override@JsonKey() final  int currencyGp;
@override@JsonKey() final  int currencyPp;
@override@JsonKey() final  int currencyEp;
@override@JsonKey() final  int currencySp;
@override@JsonKey() final  int currencyCp;
/// Inventaire résolu du personnage — onglet "Inventaire", liste de
/// cartes. Comme [skills]/[classFeatures]/..., a besoin d'une requête
/// PostgREST séparée (résolution des noms d'objets du catalogue via
/// `translations`), voir
/// `SupabaseCharacterRepository._buildCharacterDetailPayload`/
/// `_mapCharacterDetailPayload`.
 final  List<CharacterInventoryItem> _inventory;
/// Inventaire résolu du personnage — onglet "Inventaire", liste de
/// cartes. Comme [skills]/[classFeatures]/..., a besoin d'une requête
/// PostgREST séparée (résolution des noms d'objets du catalogue via
/// `translations`), voir
/// `SupabaseCharacterRepository._buildCharacterDetailPayload`/
/// `_mapCharacterDetailPayload`.
@override@JsonKey() List<CharacterInventoryItem> get inventory {
  if (_inventory is EqualUnmodifiableListView) return _inventory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_inventory);
}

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
@override@JsonKey() final  String sexe;
@override@JsonKey() final  String age;
@override@JsonKey() final  String height;
@override@JsonKey() final  String weight;
@override@JsonKey() final  String eyes;
@override@JsonKey() final  String skin;
@override@JsonKey() final  String hair;
/// Les 9 champs de texte libre de l'onglet "Histoire" — voir
/// `presentation/widgets/character_story_tab_body.dart`. Colonnes
/// `characters.*_text`, toutes `not null default ''` en base (vérifié
/// contre `20260825090400_create_character_tables.sql` côté dépôt web) :
/// jamais `null` ici, une chaîne vide signifie "jamais renseigné" — même
/// convention que [name]. `@Default('')` comme les autres champs ajoutés
/// après la première version de ce modèle (voir la remarque sur
/// [currencyGp] ci-dessus).
@override@JsonKey() final  String appearanceText;
@override@JsonKey() final  String traitsText;
@override@JsonKey() final  String idealsText;
@override@JsonKey() final  String bondsText;
@override@JsonKey() final  String flawsText;
@override@JsonKey() final  String backstoryText;
@override@JsonKey() final  String alliesText;
@override@JsonKey() final  String featuresText;
@override@JsonKey() final  String treasureText;
/// Histoires rattachées à ce personnage (`character_campaigns`, onglet
/// "Personnage", carte "Aventures") — voir
/// `presentation/widgets/character_adventures_card.dart` et la
/// documentation de classe de [CharacterAdventure] pour une limite RLS
/// connue qui peut faire disparaître silencieusement une ligne dont le
/// titre/couverture n'est pas encore résolvable.
 final  List<CharacterAdventure> _adventures;
/// Histoires rattachées à ce personnage (`character_campaigns`, onglet
/// "Personnage", carte "Aventures") — voir
/// `presentation/widgets/character_adventures_card.dart` et la
/// documentation de classe de [CharacterAdventure] pour une limite RLS
/// connue qui peut faire disparaître silencieusement une ligne dont le
/// titre/couverture n'est pas encore résolvable.
@override@JsonKey() List<CharacterAdventure> get adventures {
  if (_adventures is EqualUnmodifiableListView) return _adventures;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_adventures);
}

/// Galerie de photos complémentaires de l'onglet "Histoire"
/// (`character_photos`), triée du plus récent au plus ancien (voir
/// `data/character_detail_row_mapper.dart::parseGalleryPhotos`) — voir
/// `presentation/widgets/character_gallery_card.dart`.
 final  List<CharacterGalleryPhoto> _galleryPhotos;
/// Galerie de photos complémentaires de l'onglet "Histoire"
/// (`character_photos`), triée du plus récent au plus ancien (voir
/// `data/character_detail_row_mapper.dart::parseGalleryPhotos`) — voir
/// `presentation/widgets/character_gallery_card.dart`.
@override@JsonKey() List<CharacterGalleryPhoto> get galleryPhotos {
  if (_galleryPhotos is EqualUnmodifiableListView) return _galleryPhotos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_galleryPhotos);
}

/// Journal de campagne / notes de séance de l'onglet "Histoire"
/// (`character_journal_entries`), même ordre que [galleryPhotos] — voir
/// `presentation/widgets/character_journal_card.dart`.
 final  List<CharacterJournalEntry> _journalEntries;
/// Journal de campagne / notes de séance de l'onglet "Histoire"
/// (`character_journal_entries`), même ordre que [galleryPhotos] — voir
/// `presentation/widgets/character_journal_card.dart`.
@override@JsonKey() List<CharacterJournalEntry> get journalEntries {
  if (_journalEntries is EqualUnmodifiableListView) return _journalEntries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_journalEntries);
}


/// Create a copy of CharacterDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CharacterDetailCopyWith<_CharacterDetail> get copyWith => __$CharacterDetailCopyWithImpl<_CharacterDetail>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CharacterDetail&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.edition, edition) || other.edition == edition)&&(identical(other.portraitUrl, portraitUrl) || other.portraitUrl == portraitUrl)&&(identical(other.raceName, raceName) || other.raceName == raceName)&&(identical(other.raceId, raceId) || other.raceId == raceId)&&(identical(other.subraceName, subraceName) || other.subraceName == subraceName)&&(identical(other.subraceId, subraceId) || other.subraceId == subraceId)&&(identical(other.raceCustomText, raceCustomText) || other.raceCustomText == raceCustomText)&&(identical(other.lineageId, lineageId) || other.lineageId == lineageId)&&(identical(other.racialSpellcastingAbility, racialSpellcastingAbility) || other.racialSpellcastingAbility == racialSpellcastingAbility)&&const DeepCollectionEquality().equals(other._racialSpellcastingAbilityOptions, _racialSpellcastingAbilityOptions)&&(identical(other.backgroundName, backgroundName) || other.backgroundName == backgroundName)&&(identical(other.backgroundCustomText, backgroundCustomText) || other.backgroundCustomText == backgroundCustomText)&&(identical(other.alignmentName, alignmentName) || other.alignmentName == alignmentName)&&(identical(other.alignmentId, alignmentId) || other.alignmentId == alignmentId)&&const DeepCollectionEquality().equals(other._classes, _classes)&&(identical(other.currentHp, currentHp) || other.currentHp == currentHp)&&(identical(other.maxHp, maxHp) || other.maxHp == maxHp)&&(identical(other.temporaryHp, temporaryHp) || other.temporaryHp == temporaryHp)&&(identical(other.isDead, isDead) || other.isDead == isDead)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.inspiration, inspiration) || other.inspiration == inspiration)&&const DeepCollectionEquality().equals(other._conditions, _conditions)&&const DeepCollectionEquality().equals(other._unknownConditionKeys, _unknownConditionKeys)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.armorClassBonus, armorClassBonus) || other.armorClassBonus == armorClassBonus)&&(identical(other.activeWeaponSlot, activeWeaponSlot) || other.activeWeaponSlot == activeWeaponSlot)&&(identical(other.shareToken, shareToken) || other.shareToken == shareToken)&&const DeepCollectionEquality().equals(other._abilityScores, _abilityScores)&&const DeepCollectionEquality().equals(other._skills, _skills)&&const DeepCollectionEquality().equals(other._classFeatures, _classFeatures)&&const DeepCollectionEquality().equals(other._magicalTinkeringActiveProperties, _magicalTinkeringActiveProperties)&&const DeepCollectionEquality().equals(other._knownInfusions, _knownInfusions)&&const DeepCollectionEquality().equals(other._racialTraits, _racialTraits)&&const DeepCollectionEquality().equals(other._classChoices, _classChoices)&&const DeepCollectionEquality().equals(other._raceSkillChoiceNames, _raceSkillChoiceNames)&&const DeepCollectionEquality().equals(other._raceToolChoiceNames, _raceToolChoiceNames)&&const DeepCollectionEquality().equals(other._armorProficiencyNames, _armorProficiencyNames)&&const DeepCollectionEquality().equals(other._weaponProficiencyNames, _weaponProficiencyNames)&&const DeepCollectionEquality().equals(other._toolProficiencyNames, _toolProficiencyNames)&&const DeepCollectionEquality().equals(other._knownLanguageNames, _knownLanguageNames)&&const DeepCollectionEquality().equals(other._spells, _spells)&&const DeepCollectionEquality().equals(other._spellSlots, _spellSlots)&&(identical(other.pactSpellSlot, pactSpellSlot) || other.pactSpellSlot == pactSpellSlot)&&const DeepCollectionEquality().equals(other._knownInvocationNames, _knownInvocationNames)&&const DeepCollectionEquality().equals(other._featNames, _featNames)&&const DeepCollectionEquality().equals(other._feats, _feats)&&(identical(other.pactWeapon, pactWeapon) || other.pactWeapon == pactWeapon)&&(identical(other.currencyGp, currencyGp) || other.currencyGp == currencyGp)&&(identical(other.currencyPp, currencyPp) || other.currencyPp == currencyPp)&&(identical(other.currencyEp, currencyEp) || other.currencyEp == currencyEp)&&(identical(other.currencySp, currencySp) || other.currencySp == currencySp)&&(identical(other.currencyCp, currencyCp) || other.currencyCp == currencyCp)&&const DeepCollectionEquality().equals(other._inventory, _inventory)&&(identical(other.sexe, sexe) || other.sexe == sexe)&&(identical(other.age, age) || other.age == age)&&(identical(other.height, height) || other.height == height)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.eyes, eyes) || other.eyes == eyes)&&(identical(other.skin, skin) || other.skin == skin)&&(identical(other.hair, hair) || other.hair == hair)&&(identical(other.appearanceText, appearanceText) || other.appearanceText == appearanceText)&&(identical(other.traitsText, traitsText) || other.traitsText == traitsText)&&(identical(other.idealsText, idealsText) || other.idealsText == idealsText)&&(identical(other.bondsText, bondsText) || other.bondsText == bondsText)&&(identical(other.flawsText, flawsText) || other.flawsText == flawsText)&&(identical(other.backstoryText, backstoryText) || other.backstoryText == backstoryText)&&(identical(other.alliesText, alliesText) || other.alliesText == alliesText)&&(identical(other.featuresText, featuresText) || other.featuresText == featuresText)&&(identical(other.treasureText, treasureText) || other.treasureText == treasureText)&&const DeepCollectionEquality().equals(other._adventures, _adventures)&&const DeepCollectionEquality().equals(other._galleryPhotos, _galleryPhotos)&&const DeepCollectionEquality().equals(other._journalEntries, _journalEntries));
}


@override
int get hashCode => Object.hashAll([runtimeType,id,name,edition,portraitUrl,raceName,raceId,subraceName,subraceId,raceCustomText,lineageId,racialSpellcastingAbility,const DeepCollectionEquality().hash(_racialSpellcastingAbilityOptions),backgroundName,backgroundCustomText,alignmentName,alignmentId,const DeepCollectionEquality().hash(_classes),currentHp,maxHp,temporaryHp,isDead,isArchived,inspiration,const DeepCollectionEquality().hash(_conditions),const DeepCollectionEquality().hash(_unknownConditionKeys),speed,armorClassBonus,activeWeaponSlot,shareToken,const DeepCollectionEquality().hash(_abilityScores),const DeepCollectionEquality().hash(_skills),const DeepCollectionEquality().hash(_classFeatures),const DeepCollectionEquality().hash(_magicalTinkeringActiveProperties),const DeepCollectionEquality().hash(_knownInfusions),const DeepCollectionEquality().hash(_racialTraits),const DeepCollectionEquality().hash(_classChoices),const DeepCollectionEquality().hash(_raceSkillChoiceNames),const DeepCollectionEquality().hash(_raceToolChoiceNames),const DeepCollectionEquality().hash(_armorProficiencyNames),const DeepCollectionEquality().hash(_weaponProficiencyNames),const DeepCollectionEquality().hash(_toolProficiencyNames),const DeepCollectionEquality().hash(_knownLanguageNames),const DeepCollectionEquality().hash(_spells),const DeepCollectionEquality().hash(_spellSlots),pactSpellSlot,const DeepCollectionEquality().hash(_knownInvocationNames),const DeepCollectionEquality().hash(_featNames),const DeepCollectionEquality().hash(_feats),pactWeapon,currencyGp,currencyPp,currencyEp,currencySp,currencyCp,const DeepCollectionEquality().hash(_inventory),sexe,age,height,weight,eyes,skin,hair,appearanceText,traitsText,idealsText,bondsText,flawsText,backstoryText,alliesText,featuresText,treasureText,const DeepCollectionEquality().hash(_adventures),const DeepCollectionEquality().hash(_galleryPhotos),const DeepCollectionEquality().hash(_journalEntries)]);

@override
String toString() {
  return 'CharacterDetail(id: $id, name: $name, edition: $edition, portraitUrl: $portraitUrl, raceName: $raceName, raceId: $raceId, subraceName: $subraceName, subraceId: $subraceId, raceCustomText: $raceCustomText, lineageId: $lineageId, racialSpellcastingAbility: $racialSpellcastingAbility, racialSpellcastingAbilityOptions: $racialSpellcastingAbilityOptions, backgroundName: $backgroundName, backgroundCustomText: $backgroundCustomText, alignmentName: $alignmentName, alignmentId: $alignmentId, classes: $classes, currentHp: $currentHp, maxHp: $maxHp, temporaryHp: $temporaryHp, isDead: $isDead, isArchived: $isArchived, inspiration: $inspiration, conditions: $conditions, unknownConditionKeys: $unknownConditionKeys, speed: $speed, armorClassBonus: $armorClassBonus, activeWeaponSlot: $activeWeaponSlot, shareToken: $shareToken, abilityScores: $abilityScores, skills: $skills, classFeatures: $classFeatures, magicalTinkeringActiveProperties: $magicalTinkeringActiveProperties, knownInfusions: $knownInfusions, racialTraits: $racialTraits, classChoices: $classChoices, raceSkillChoiceNames: $raceSkillChoiceNames, raceToolChoiceNames: $raceToolChoiceNames, armorProficiencyNames: $armorProficiencyNames, weaponProficiencyNames: $weaponProficiencyNames, toolProficiencyNames: $toolProficiencyNames, knownLanguageNames: $knownLanguageNames, spells: $spells, spellSlots: $spellSlots, pactSpellSlot: $pactSpellSlot, knownInvocationNames: $knownInvocationNames, featNames: $featNames, feats: $feats, pactWeapon: $pactWeapon, currencyGp: $currencyGp, currencyPp: $currencyPp, currencyEp: $currencyEp, currencySp: $currencySp, currencyCp: $currencyCp, inventory: $inventory, sexe: $sexe, age: $age, height: $height, weight: $weight, eyes: $eyes, skin: $skin, hair: $hair, appearanceText: $appearanceText, traitsText: $traitsText, idealsText: $idealsText, bondsText: $bondsText, flawsText: $flawsText, backstoryText: $backstoryText, alliesText: $alliesText, featuresText: $featuresText, treasureText: $treasureText, adventures: $adventures, galleryPhotos: $galleryPhotos, journalEntries: $journalEntries)';
}


}

/// @nodoc
abstract mixin class _$CharacterDetailCopyWith<$Res> implements $CharacterDetailCopyWith<$Res> {
  factory _$CharacterDetailCopyWith(_CharacterDetail value, $Res Function(_CharacterDetail) _then) = __$CharacterDetailCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, String edition, String? portraitUrl, String? raceName, int? raceId, String? subraceName, int? subraceId, String? raceCustomText, int? lineageId, String? racialSpellcastingAbility, List<String> racialSpellcastingAbilityOptions, String? backgroundName, String? backgroundCustomText, String? alignmentName, int? alignmentId, List<CharacterDetailClassRow> classes, int currentHp, int maxHp, int temporaryHp, bool isDead, bool isArchived, bool inspiration, List<ConditionType> conditions, List<String> unknownConditionKeys, int? speed, int armorClassBonus, WeaponSlot activeWeaponSlot, String? shareToken, Map<String, int> abilityScores, List<CharacterSkillRow> skills, List<CharacterClassFeature> classFeatures, List<MagicalTinkeringProperty> magicalTinkeringActiveProperties, List<KnownInfusion> knownInfusions, List<CharacterRacialTrait> racialTraits, List<CharacterClassChoice> classChoices, List<String> raceSkillChoiceNames, List<String> raceToolChoiceNames, List<String> armorProficiencyNames, List<String> weaponProficiencyNames, List<String> toolProficiencyNames, List<String> knownLanguageNames, List<CharacterSpellEntry> spells, List<CharacterSpellSlot> spellSlots, CharacterSpellSlot? pactSpellSlot, List<String> knownInvocationNames, List<String> featNames, List<CharacterFeatSummary> feats, PactWeaponOption? pactWeapon, int currencyGp, int currencyPp, int currencyEp, int currencySp, int currencyCp, List<CharacterInventoryItem> inventory, String sexe, String age, String height, String weight, String eyes, String skin, String hair, String appearanceText, String traitsText, String idealsText, String bondsText, String flawsText, String backstoryText, String alliesText, String featuresText, String treasureText, List<CharacterAdventure> adventures, List<CharacterGalleryPhoto> galleryPhotos, List<CharacterJournalEntry> journalEntries
});


@override $PactWeaponOptionCopyWith<$Res>? get pactWeapon;

}
/// @nodoc
class __$CharacterDetailCopyWithImpl<$Res>
    implements _$CharacterDetailCopyWith<$Res> {
  __$CharacterDetailCopyWithImpl(this._self, this._then);

  final _CharacterDetail _self;
  final $Res Function(_CharacterDetail) _then;

/// Create a copy of CharacterDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? edition = null,Object? portraitUrl = freezed,Object? raceName = freezed,Object? raceId = freezed,Object? subraceName = freezed,Object? subraceId = freezed,Object? raceCustomText = freezed,Object? lineageId = freezed,Object? racialSpellcastingAbility = freezed,Object? racialSpellcastingAbilityOptions = null,Object? backgroundName = freezed,Object? backgroundCustomText = freezed,Object? alignmentName = freezed,Object? alignmentId = freezed,Object? classes = null,Object? currentHp = null,Object? maxHp = null,Object? temporaryHp = null,Object? isDead = null,Object? isArchived = null,Object? inspiration = null,Object? conditions = null,Object? unknownConditionKeys = null,Object? speed = freezed,Object? armorClassBonus = null,Object? activeWeaponSlot = null,Object? shareToken = freezed,Object? abilityScores = null,Object? skills = null,Object? classFeatures = null,Object? magicalTinkeringActiveProperties = null,Object? knownInfusions = null,Object? racialTraits = null,Object? classChoices = null,Object? raceSkillChoiceNames = null,Object? raceToolChoiceNames = null,Object? armorProficiencyNames = null,Object? weaponProficiencyNames = null,Object? toolProficiencyNames = null,Object? knownLanguageNames = null,Object? spells = null,Object? spellSlots = null,Object? pactSpellSlot = freezed,Object? knownInvocationNames = null,Object? featNames = null,Object? feats = null,Object? pactWeapon = freezed,Object? currencyGp = null,Object? currencyPp = null,Object? currencyEp = null,Object? currencySp = null,Object? currencyCp = null,Object? inventory = null,Object? sexe = null,Object? age = null,Object? height = null,Object? weight = null,Object? eyes = null,Object? skin = null,Object? hair = null,Object? appearanceText = null,Object? traitsText = null,Object? idealsText = null,Object? bondsText = null,Object? flawsText = null,Object? backstoryText = null,Object? alliesText = null,Object? featuresText = null,Object? treasureText = null,Object? adventures = null,Object? galleryPhotos = null,Object? journalEntries = null,}) {
  return _then(_CharacterDetail(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,edition: null == edition ? _self.edition : edition // ignore: cast_nullable_to_non_nullable
as String,portraitUrl: freezed == portraitUrl ? _self.portraitUrl : portraitUrl // ignore: cast_nullable_to_non_nullable
as String?,raceName: freezed == raceName ? _self.raceName : raceName // ignore: cast_nullable_to_non_nullable
as String?,raceId: freezed == raceId ? _self.raceId : raceId // ignore: cast_nullable_to_non_nullable
as int?,subraceName: freezed == subraceName ? _self.subraceName : subraceName // ignore: cast_nullable_to_non_nullable
as String?,subraceId: freezed == subraceId ? _self.subraceId : subraceId // ignore: cast_nullable_to_non_nullable
as int?,raceCustomText: freezed == raceCustomText ? _self.raceCustomText : raceCustomText // ignore: cast_nullable_to_non_nullable
as String?,lineageId: freezed == lineageId ? _self.lineageId : lineageId // ignore: cast_nullable_to_non_nullable
as int?,racialSpellcastingAbility: freezed == racialSpellcastingAbility ? _self.racialSpellcastingAbility : racialSpellcastingAbility // ignore: cast_nullable_to_non_nullable
as String?,racialSpellcastingAbilityOptions: null == racialSpellcastingAbilityOptions ? _self._racialSpellcastingAbilityOptions : racialSpellcastingAbilityOptions // ignore: cast_nullable_to_non_nullable
as List<String>,backgroundName: freezed == backgroundName ? _self.backgroundName : backgroundName // ignore: cast_nullable_to_non_nullable
as String?,backgroundCustomText: freezed == backgroundCustomText ? _self.backgroundCustomText : backgroundCustomText // ignore: cast_nullable_to_non_nullable
as String?,alignmentName: freezed == alignmentName ? _self.alignmentName : alignmentName // ignore: cast_nullable_to_non_nullable
as String?,alignmentId: freezed == alignmentId ? _self.alignmentId : alignmentId // ignore: cast_nullable_to_non_nullable
as int?,classes: null == classes ? _self._classes : classes // ignore: cast_nullable_to_non_nullable
as List<CharacterDetailClassRow>,currentHp: null == currentHp ? _self.currentHp : currentHp // ignore: cast_nullable_to_non_nullable
as int,maxHp: null == maxHp ? _self.maxHp : maxHp // ignore: cast_nullable_to_non_nullable
as int,temporaryHp: null == temporaryHp ? _self.temporaryHp : temporaryHp // ignore: cast_nullable_to_non_nullable
as int,isDead: null == isDead ? _self.isDead : isDead // ignore: cast_nullable_to_non_nullable
as bool,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,inspiration: null == inspiration ? _self.inspiration : inspiration // ignore: cast_nullable_to_non_nullable
as bool,conditions: null == conditions ? _self._conditions : conditions // ignore: cast_nullable_to_non_nullable
as List<ConditionType>,unknownConditionKeys: null == unknownConditionKeys ? _self._unknownConditionKeys : unknownConditionKeys // ignore: cast_nullable_to_non_nullable
as List<String>,speed: freezed == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as int?,armorClassBonus: null == armorClassBonus ? _self.armorClassBonus : armorClassBonus // ignore: cast_nullable_to_non_nullable
as int,activeWeaponSlot: null == activeWeaponSlot ? _self.activeWeaponSlot : activeWeaponSlot // ignore: cast_nullable_to_non_nullable
as WeaponSlot,shareToken: freezed == shareToken ? _self.shareToken : shareToken // ignore: cast_nullable_to_non_nullable
as String?,abilityScores: null == abilityScores ? _self._abilityScores : abilityScores // ignore: cast_nullable_to_non_nullable
as Map<String, int>,skills: null == skills ? _self._skills : skills // ignore: cast_nullable_to_non_nullable
as List<CharacterSkillRow>,classFeatures: null == classFeatures ? _self._classFeatures : classFeatures // ignore: cast_nullable_to_non_nullable
as List<CharacterClassFeature>,magicalTinkeringActiveProperties: null == magicalTinkeringActiveProperties ? _self._magicalTinkeringActiveProperties : magicalTinkeringActiveProperties // ignore: cast_nullable_to_non_nullable
as List<MagicalTinkeringProperty>,knownInfusions: null == knownInfusions ? _self._knownInfusions : knownInfusions // ignore: cast_nullable_to_non_nullable
as List<KnownInfusion>,racialTraits: null == racialTraits ? _self._racialTraits : racialTraits // ignore: cast_nullable_to_non_nullable
as List<CharacterRacialTrait>,classChoices: null == classChoices ? _self._classChoices : classChoices // ignore: cast_nullable_to_non_nullable
as List<CharacterClassChoice>,raceSkillChoiceNames: null == raceSkillChoiceNames ? _self._raceSkillChoiceNames : raceSkillChoiceNames // ignore: cast_nullable_to_non_nullable
as List<String>,raceToolChoiceNames: null == raceToolChoiceNames ? _self._raceToolChoiceNames : raceToolChoiceNames // ignore: cast_nullable_to_non_nullable
as List<String>,armorProficiencyNames: null == armorProficiencyNames ? _self._armorProficiencyNames : armorProficiencyNames // ignore: cast_nullable_to_non_nullable
as List<String>,weaponProficiencyNames: null == weaponProficiencyNames ? _self._weaponProficiencyNames : weaponProficiencyNames // ignore: cast_nullable_to_non_nullable
as List<String>,toolProficiencyNames: null == toolProficiencyNames ? _self._toolProficiencyNames : toolProficiencyNames // ignore: cast_nullable_to_non_nullable
as List<String>,knownLanguageNames: null == knownLanguageNames ? _self._knownLanguageNames : knownLanguageNames // ignore: cast_nullable_to_non_nullable
as List<String>,spells: null == spells ? _self._spells : spells // ignore: cast_nullable_to_non_nullable
as List<CharacterSpellEntry>,spellSlots: null == spellSlots ? _self._spellSlots : spellSlots // ignore: cast_nullable_to_non_nullable
as List<CharacterSpellSlot>,pactSpellSlot: freezed == pactSpellSlot ? _self.pactSpellSlot : pactSpellSlot // ignore: cast_nullable_to_non_nullable
as CharacterSpellSlot?,knownInvocationNames: null == knownInvocationNames ? _self._knownInvocationNames : knownInvocationNames // ignore: cast_nullable_to_non_nullable
as List<String>,featNames: null == featNames ? _self._featNames : featNames // ignore: cast_nullable_to_non_nullable
as List<String>,feats: null == feats ? _self._feats : feats // ignore: cast_nullable_to_non_nullable
as List<CharacterFeatSummary>,pactWeapon: freezed == pactWeapon ? _self.pactWeapon : pactWeapon // ignore: cast_nullable_to_non_nullable
as PactWeaponOption?,currencyGp: null == currencyGp ? _self.currencyGp : currencyGp // ignore: cast_nullable_to_non_nullable
as int,currencyPp: null == currencyPp ? _self.currencyPp : currencyPp // ignore: cast_nullable_to_non_nullable
as int,currencyEp: null == currencyEp ? _self.currencyEp : currencyEp // ignore: cast_nullable_to_non_nullable
as int,currencySp: null == currencySp ? _self.currencySp : currencySp // ignore: cast_nullable_to_non_nullable
as int,currencyCp: null == currencyCp ? _self.currencyCp : currencyCp // ignore: cast_nullable_to_non_nullable
as int,inventory: null == inventory ? _self._inventory : inventory // ignore: cast_nullable_to_non_nullable
as List<CharacterInventoryItem>,sexe: null == sexe ? _self.sexe : sexe // ignore: cast_nullable_to_non_nullable
as String,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String,eyes: null == eyes ? _self.eyes : eyes // ignore: cast_nullable_to_non_nullable
as String,skin: null == skin ? _self.skin : skin // ignore: cast_nullable_to_non_nullable
as String,hair: null == hair ? _self.hair : hair // ignore: cast_nullable_to_non_nullable
as String,appearanceText: null == appearanceText ? _self.appearanceText : appearanceText // ignore: cast_nullable_to_non_nullable
as String,traitsText: null == traitsText ? _self.traitsText : traitsText // ignore: cast_nullable_to_non_nullable
as String,idealsText: null == idealsText ? _self.idealsText : idealsText // ignore: cast_nullable_to_non_nullable
as String,bondsText: null == bondsText ? _self.bondsText : bondsText // ignore: cast_nullable_to_non_nullable
as String,flawsText: null == flawsText ? _self.flawsText : flawsText // ignore: cast_nullable_to_non_nullable
as String,backstoryText: null == backstoryText ? _self.backstoryText : backstoryText // ignore: cast_nullable_to_non_nullable
as String,alliesText: null == alliesText ? _self.alliesText : alliesText // ignore: cast_nullable_to_non_nullable
as String,featuresText: null == featuresText ? _self.featuresText : featuresText // ignore: cast_nullable_to_non_nullable
as String,treasureText: null == treasureText ? _self.treasureText : treasureText // ignore: cast_nullable_to_non_nullable
as String,adventures: null == adventures ? _self._adventures : adventures // ignore: cast_nullable_to_non_nullable
as List<CharacterAdventure>,galleryPhotos: null == galleryPhotos ? _self._galleryPhotos : galleryPhotos // ignore: cast_nullable_to_non_nullable
as List<CharacterGalleryPhoto>,journalEntries: null == journalEntries ? _self._journalEntries : journalEntries // ignore: cast_nullable_to_non_nullable
as List<CharacterJournalEntry>,
  ));
}

/// Create a copy of CharacterDetail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PactWeaponOptionCopyWith<$Res>? get pactWeapon {
    if (_self.pactWeapon == null) {
    return null;
  }

  return $PactWeaponOptionCopyWith<$Res>(_self.pactWeapon!, (value) {
    return _then(_self.copyWith(pactWeapon: value));
  });
}
}

// dart format on
