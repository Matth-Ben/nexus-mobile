// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'character_creation_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CharacterCreationDraft {

/// Édition de règles choisie à l'étape 1 "Édition" (TOUTE PREMIÈRE étape
/// de l'assistant, avant même la Race) — `'2014'` (Manuel des Joueurs) ou
/// `'2024'` (Manuel des Joueurs revu), persistée immuable sur
/// `characters.edition` par `createCharacter`. `@Default('2014')` plutôt
/// que `String?` : même convention que [abilityScoreMethod] (un champ
/// jamais "non choisi" visuellement, l'écran préselectionne toujours une
/// tuile) — contrairement à [abilityScoreMethod], cette valeur par
/// défaut correspond aussi au défaut DB (`characters.edition not null
/// default '2014'`, voir la migration du dépôt web), donc un personnage
/// créé sans jamais toucher à cet écran (ne devrait pas arriver, "Suivant"
/// de `EditionStepScreen` l'écrit toujours explicitement) resterait de
/// toute façon cohérent avec la base. Pilote le filtre d'édition sur le
/// contenu Métamagie/Expertise à la création (voir
/// `data/character_creation_repository.dart::createCharacter`) et le
/// gating de la substitution outils de voleur du Roublard (voir
/// [expertiseThievesToolsSubstitution]).
 String get edition;/// Race choisie à l'étape 1, `null` si race personnalisée ou pas encore
/// choisie.
 int? get raceId;/// Sous-race choisie à l'étape 1, `null` si la race n'a pas de sous-race
/// ou pas encore choisie.
 int? get subraceId;/// Texte libre de race personnalisée (étape 1), `null` si une race du
/// catalogue a été choisie à la place.
 String? get raceCustomText;/// Lignée 2024 choisie à l'étape 1 (`race_lineages.id`), uniquement pour
/// les races qui en ont un choix explicite SANS sous-race (Drakéide,
/// Tieffelin, Goliath à ce jour — voir
/// `domain/lineage_choice_catalog.dart` et
/// `presentation/lineage_step_screen.dart`). `null` pour toutes les
/// autres races, ou tant que rien n'est choisi. Pour les races dont la
/// lignée se déduit de la sous-race choisie (Gnome, Génasi), ce champ
/// reste `null` : la résolution se fait côté serveur à la création, voir
/// `data/character_creation_repository.dart::createCharacter`.
 int? get lineageId;/// Caractéristique d'incantation des sorts innés raciaux ('int'/'wis'/
/// 'cha', ticket Nexus #384) — choisie avec le legs à l'écran « Lignée »
/// en 2024 (lignée à sorts innés), fixée au Charisme pour le Tieffelin
/// 2014 par `presentation/race_step_screen.dart`. Écrite dans
/// `characters.racial_spellcasting_ability` par `createCharacter`.
/// `null` pour toute autre race. Effacée avec la lignée.
 String? get racialSpellcastingAbility;/// Classe choisie à l'étape 2, `null` si pas encore choisie. Pas de
/// "classe personnalisée" à cette étape (décision du chef de projet, voir
/// `domain/class_catalog.dart`).
 int? get classId;/// Sous-classe choisie à l'étape 2 (`subclasses.id`), uniquement pour les
/// classes qui la choisissent au niveau 1 (Clerc, Occultiste,
/// Ensorceleur — voir `domain/subclass_choice_catalog.dart`). `null`
/// pour toutes les autres classes ou tant que rien n'est choisi.
 int? get subclassId;/// Historique choisi à l'étape 3, `null` si pas encore choisi. Pas
/// d'historique personnalisé à cette étape (décision du chef de projet,
/// voir `domain/background_catalog.dart`).
 int? get backgroundId;/// Méthode de génération des scores de caractéristiques choisie à
/// l'étape 4, `null` si pas encore choisie (l'écran retombe alors sur
/// `AbilityScoreMethod.standardArray` par défaut — voir
/// `presentation/ability_score_step_screen.dart`).
 AbilityScoreMethod? get abilityScoreMethod;/// Scores de base choisis à l'étape 4, clés
/// 'str'/'dex'/'con'/'int'/'wis'/'cha' — **avant** application du bonus
/// racial (voir `domain/ability_score_modifier_calculator.dart` pour le
/// calcul du modificateur final affiché, qui l'ajoute). `null` si pas
/// encore choisis.
 Map<String, int>? get abilityScores;/// Bonus raciaux au choix répartis à l'étape 4 (clé de caractéristique →
/// bonus), pour les races à `choice_others`/`choice_flexible` — voir
/// `domain/racial_bonus_choice.dart`. Vide pour une race sans choix ;
/// effacé quand la race ou la sous-race change.
 Map<String, int> get racialBonusChoices;/// Compétences de classe choisies à l'étape 5 (noms affichés, ex.
/// "Arcanes", pas des ids `skills.id`). Liste vide tant qu'aucune n'est
/// choisie.
///
/// Décision assumée (voir `presentation/skills_and_tools_step_screen.dart`)
/// : le brouillon garde des **noms** plutôt que des ids `skills`/`tools`/
/// `languages` réels pour les trois champs de cette étape — la
/// résolution fine vers ces ids est repoussée à l'étape 9
/// "Récapitulatif" (pas encore implémentée), seule étape qui écrira
/// réellement des lignes en base. Ce choix évite de faire porter à cette
/// étape une jointure supplémentaire (nom -> id) dont le résultat
/// n'est utile qu'au moment d'écrire en base, à l'étape 9.
 List<String> get classSkillChoices;/// Outils/instruments de classe choisis à l'étape 5 (noms affichés),
/// vide si la classe n'a pas de choix interactif d'outils
/// (`ClassOption.toolChoice` `null`) ou si aucun n'est encore choisi.
/// Même décision noms-plutôt-qu'ids que [classSkillChoices].
 List<String> get classToolChoices;/// Langues d'historique choisies à l'étape 5 (noms affichés), vide si
/// l'historique n'offre pas de choix de langue
/// (`BackgroundOption.languageChoiceCount` `null`) ou si aucune n'est
/// encore choisie. Même décision noms-plutôt-qu'ids que
/// [classSkillChoices].
 List<String> get backgroundLanguageChoices;/// Compétence(s) de race choisies à l'étape 5 (noms affichés), vide si
/// la race n'a pas de choix interactif de compétence
/// (`RaceOption.skillChoice` `null`) ou si aucune n'est encore choisie.
/// Même décision noms-plutôt-qu'ids que [classSkillChoices]. N'inclut
/// jamais l'octroi automatique (`RaceOption.skillProficiencies`, Satyre
/// uniquement) : celui-ci n'est pas un choix, donc jamais porté par le
/// brouillon, résolu directement depuis le catalogue à l'étape 9
/// "Récapitulatif" (voir `data/character_creation_repository.dart
/// ::createCharacter`).
 List<String> get raceSkillChoices;/// Outil(s) de race choisis à l'étape 5 (noms affichés), vide si la race
/// n'a pas de choix interactif d'outil (`RaceOption.toolChoice` `null`)
/// ou si aucun n'est encore choisi. Même décision noms-plutôt-qu'ids que
/// [classSkillChoices].
 List<String> get raceToolChoices;/// Sorts mineurs ("cantrips") choisis à l'étape 6 (noms affichés). Vide
/// tant qu'aucun n'est choisi, et reste vide en permanence pour une
/// classe non lanceuse de sorts ou une classe lanceuse sans quota de
/// cantrips (Paladin/Rôdeur, voir `domain/spellcasting_rules.dart`) —
/// cette étape est alors sautée entièrement (voir
/// `presentation/skills_and_tools_step_screen.dart`). Même décision
/// noms-plutôt-qu'ids que [classSkillChoices].
 List<String> get classCantripChoices;/// Sorts de niveau 1 choisis à l'étape 6 (noms affichés), même rationale
/// que [classCantripChoices].
 List<String> get classLevelOneSpellChoices;/// Onglet actif de l'étape 7 "Équipement de départ" au moment de
/// "Suivant", `null` tant que l'étape n'a pas encore été validée une
/// première fois. Détermine lequel de [purchasedEquipment] ou de
/// l'équipement de l'historique choisi (recalculé à l'étape 9
/// "Récapitulatif" à partir de `backgroundId`, jamais dupliqué ici) est
/// retenu — voir `domain/equipment_choice_tab.dart` pour le rationale du
/// choix mutuellement exclusif.
 EquipmentChoiceTab? get equipmentChoiceTab;/// Panier de l'onglet "Acheter" de l'étape 7 (`{nom d'objet: quantité}`),
/// même décision noms-plutôt-qu'ids que [classSkillChoices]. Conservé
/// même si [equipmentChoiceTab] vaut `EquipmentChoiceTab.background` au
/// moment de "Suivant" (panier préservé au changement d'onglet, voir
/// `presentation/equipment_step_screen.dart`) : c'est
/// [equipmentChoiceTab], pas la présence de ce champ, qui détermine ce
/// qui est effectivement retenu à l'étape 9.
 Map<String, int> get purchasedEquipment;/// Option d'équipement de départ de classe retenue à l'étape 7 ("A",
/// "B"...), voir `domain/class_starting_equipment.dart` — `null` = option
/// A par défaut. Effacée quand la classe change.
 String? get classEquipmentOption;/// Les 9 champs texte libres de l'étape 8 "Apparence, histoire et
/// portrait" (`presentation/appearance_and_backstory_step_screen.dart`),
/// tous optionnels — `null` tant que le champ n'a jamais été renseigné.
/// Ordre canonique du XML aidedd.org / des colonnes `characters.*` (voir
/// le commentaire de classe de `AppearanceAndBackstoryStepScreen`), pas
/// l'ordre partiel visible sur la maquette (extrait tronqué). Aucune
/// résolution supplémentaire nécessaire à l'étape 9 contrairement aux
/// autres champs du brouillon : ce sont déjà les valeurs texte finales
/// destinées aux colonnes `characters.appearance_text`/`traits_text`/...
 String? get appearanceText;/// Identité physique saisie à l'étape 8 (champs courts, texte libre) —
/// colonnes `characters.sexe`/`age`/`height`/`weight`/`eyes`/`skin`/
/// `hair`, toutes `text` nullables. `null` = jamais renseigné.
 String? get sexe;/// Voir [sexe] — `characters.age`.
 String? get age;/// Voir [sexe] — `characters.height`.
 String? get height;/// Voir [sexe] — `characters.weight`.
 String? get weight;/// Voir [sexe] — `characters.eyes`.
 String? get eyes;/// Voir [sexe] — `characters.skin`.
 String? get skin;/// Voir [sexe] — `characters.hair`.
 String? get hair;/// Voir [appearanceText] — `characters.traits_text`.
 String? get traitsText;/// Voir [appearanceText] — `characters.ideals_text`.
 String? get idealsText;/// Voir [appearanceText] — `characters.bonds_text`.
 String? get bondsText;/// Voir [appearanceText] — `characters.flaws_text`.
 String? get flawsText;/// Voir [appearanceText] — `characters.backstory_text`.
 String? get backstoryText;/// Voir [appearanceText] — `characters.allies_text`.
 String? get alliesText;/// Voir [appearanceText] — `characters.features_text`.
 String? get featuresText;/// Voir [appearanceText] — `characters.treasure_text`.
 String? get treasureText;/// Nom du personnage, saisi à l'étape 9 "Récapitulatif" (`characters
/// .name`) — `null` tant qu'il n'a jamais été renseigné. Aucune étape 1-8
/// ne capture ce champ (gap identifié et validé avec l'utilisateur lors
/// de l'implémentation de l'étape 9) : contrairement aux autres champs de
/// ce brouillon, il n'a donc pas d'étape "propriétaire" antérieure,
/// seule `presentation/summary_step_screen.dart` le lit/l'écrit.
 String? get characterName;/// Portrait choisi et recadré à l'étape 8 (PNG carré, sortie de
/// `PortraitCropScreen` en mode local) — `null` si aucun. Gardé en
/// mémoire uniquement (le brouillon n'est jamais persisté) et envoyé
/// dans Storage juste après la création du personnage à l'étape 9, une
/// fois son identifiant connu (voir `summary_step_screen.dart`).
 Uint8List? get portraitBytes;/// Alignement choisi à l'étape 8 (`characters.alignment_id`), `null` si
/// aucun.
 int? get alignmentId;/// Choix nommé de CLASSE fait dès le niveau 1, à l'écran
/// `ClassChoiceStepScreen` poussé juste après `ClassStepScreen` —
/// correctif D99 (`docs/dette-technique.md`). Libellé choisi dans
/// `LevelUpChoiceOptions.fightingStyles`/`.favoredEnemies` selon la
/// classe (voir `domain/class_choice_rules.dart`) : Style de combat du
/// Guerrier, Ennemi juré du Rôdeur. `null` tant qu'aucune classe
/// concernée n'est choisie, ou que rien n'est encore choisi. N'inclut
/// PAS l'Expertise du Roublard (voir [expertiseSkillChoices]), ni
/// l'Ancêtre draconique (voir [subclassFeatureChoiceValue]) — chacun son
/// propre champ, pour ne jamais mélanger les 3 écritures distinctes de
/// `character_class_options` au moment de `createCharacter` (voir
/// `data/character_creation_repository.dart`).
 String? get classFeatureChoiceValue;/// Second choix de niveau 1 propre à la SOUS-CLASSE choisie (ex. type de
/// dragon pour l'Ancêtre draconique du Lignage draconique, Ensorceleur),
/// fait sur `SubclassStepScreen` via `SubclassFeatureChoiceBlock` —
/// correctif D99. Nom de l'option choisie (ex. "Dragon rouge"), `null`
/// tant qu'aucune sous-classe concernée n'est choisie, ou que rien n'est
/// encore choisi. Voir `domain/subclass_feature_choice.dart`.
 String? get subclassFeatureChoiceValue;/// Compétences choisies pour l'Expertise du Roublard au niveau 1, à
/// l'écran `ClassChoiceStepScreen` poussé par `SkillsAndToolsStepScreen`
/// APRÈS la résolution des choix de compétences de cette étape (pas
/// juste après la classe : les compétences candidates n'existent pas
/// encore à ce stade) — correctif D99. Noms affichés, même décision
/// noms-plutôt-qu'ids que [classSkillChoices]. Quota RAW 2, qui peut
/// être réduit à 1 (voir [expertiseThievesToolsSubstitution]) — voir
/// `domain/expertise_step_selection.dart`. Vide tant que rien n'est
/// encore choisi, ou pour toute classe autre que le Roublard.
 List<String> get expertiseSkillChoices;/// `true` si une des 2 "cases" d'Expertise du Roublard est utilisée sur
/// sa maîtrise d'outils de voleur plutôt que sur une compétence (RAW
/// 2014 PHB : "deux compétences, OU une compétence et les outils de
/// voleur") — purement descriptif à la persistance, voir
/// `domain/expertise_step_selection.dart` pour le rationale de l'absence
/// de bonus chiffré associé. `false` par défaut/tant que rien n'est
/// choisi. Chantier édition (`docs/cahier-des-charges`, choix
/// 2014/2024) : cette substitution n'existe RAW qu'en édition 2014 (le
/// texte 2024 l'a supprimée) — seulement exploitable quand [edition]
/// vaut `'2014'`, voir `presentation/class_choice_step_screen.dart`.
 bool get expertiseThievesToolsSubstitution;/// Niveau total du personnage (1 à 20), nouvelle étape "Niveau" —
/// ticket Project #7 "Créer des personnages de niveau supérieur à 1",
/// voir `docs/regles-creation-niveau-n.md`. `1` par défaut (comportement
/// actuel inchangé pour un personnage mono-classe niveau 1, cas
/// majoritaire — `docs/spec-creation-niveau-n.md` section 8).
///
/// Fondations uniquement à ce stade (voir le rapport de tâche) :
/// `presentation/level_step_screen.dart` désactive "Suivant" tant que ce
/// champ n'est pas `1` — le reste de l'assistant (sorts/équipement/
/// récapitulatif/`createCharacter`) ne sait pas encore construire un
/// personnage de niveau > 1, mono ou multiclasse.
 int get totalLevel;/// Niveau DANS la classe de départ ([classId]) — voir [totalLevel]. Les
/// classes ADDITIONNELLES (multiclassage) sont dans [additionalClasses],
/// jamais ici.
 int get primaryClassLevel;/// Classes ajoutées au-delà de la classe de départ, à l'étape "Niveau"
/// (bouton "+ Ajouter une classe") — vide en mono-classe. Voir
/// [ClassLevelEntry] et [totalLevel].
 List<ClassLevelEntry> get additionalClasses;/// Sorts choisis à la boucle généralisée "Sorts" (ticket Project #7
/// PR 2/6, `docs/spec-creation-niveau-n.md` sections 5-6), clé =
/// `classes.id` — couvre TOUTES les classes lanceuses "non-pacte" du
/// build (classe de départ ET additionnelles, rangées dans la MÊME
/// carte, par opposition à [additionalClasses] qui ne porte, lui, que
/// les classes additionnelles : un seul endroit à consulter pour
/// résoudre les sorts de n'importe quelle classe du build, pas une
/// duplication champ-par-champ-additionnel comme [ClassLevelEntry
/// .subclassId] et consorts). L'Occultiste (magie de pacte) n'y figure
/// JAMAIS : voir [warlockPactKey]/[warlockPactCantrips], toujours à
/// part (RAW doc section 5.1).
///
/// Utilisée UNIQUEMENT quand [totalLevel] > 1 — voir
/// [ClassSpellSelection] pour le rationale complet de ce champ par
/// rapport à [classCantripChoices]/[classLevelOneSpellChoices]
/// (comportement mono-classe niveau 1 strictement inchangé).
 Map<int, ClassSpellSelection> get multiclassSpellSelections;/// Pacte choisi pour l'Occultiste du build (`WarlockPact.key` — RAW doc
/// section 5.4/`domain/warlock_pact.dart`), `null` tant que non choisi,
/// si aucune classe du build n'est l'Occultiste, ou si son niveau n'a
/// pas encore atteint 3 (faveur de pacte, `class_features.choice_type =
/// 'pacte'`). Résolu par la boucle généralisée "Sorts", onglet "Pacte"
/// (`docs/spec-creation-niveau-n.md` section 5-6, réutilisation du
/// mécanisme déjà construit pour la montée de niveau,
/// `features/characters/presentation/level_up_screen.dart
/// ::_SpellSelectionTab.pact`).
 String? get warlockPactKey;/// Sorts mineurs du Livre des ombres (pacte du grimoire UNIQUEMENT, voir
/// [warlockPactKey] et `domain/warlock_pact_rewards.dart
/// ::WarlockPactRewards.tomeCantripCount`), noms affichés — vide pour
/// tout autre pacte, ou tant qu'ils ne sont pas encore choisis.
 List<String> get warlockPactCantrips;/// Choix faits à l'écran "Dons & augmentations" (ticket Project #7 PR
/// 3/6, `docs/spec-creation-niveau-n.md` section 4), clé =
/// `AsiCardItem.cardKey` (`domain/direct_creation_asi_step_planner.dart`)
/// — une entrée par carte (une classe/un seuil ASI par carte), jamais
/// fusionnée entre cartes. Utilisée UNIQUEMENT quand [totalLevel] > 1 ET
/// qu'au moins une classe du build atteint un seuil ASI — vide sinon
/// (comportement mono-classe niveau 1 strictement inchangé, même
/// convention que [multiclassSpellSelections]).
 Map<String, AsiCardSelection> get asiCardSelections;/// Choix faits à la boucle généralisée "Groupe A" (Manœuvres/Tirs
/// arcaniques/Runes/Disciplines élémentaires/Métamagie/Infusions —
/// ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md`
/// section 1), clé = `classes.id` de la classe qui déclenche la
/// mécanique — une classe du build ne déclenche jamais plus d'une de
/// ces 6 mécaniques simultanément (RAW doc section 1), donc jamais
/// d'ambiguïté sur quelle mécanique une entrée représente. Noms
/// affichés (même décision noms-plutôt-qu'ids que [classSkillChoices]).
/// Vide tant qu'aucune de ces mécaniques n'est déclenchée par aucune
/// classe du build.
 Map<int, List<String>> get classFeatureOptionChoices;/// Invocations occultistes choisies à `InvocationsStepScreen` (Groupe
/// B, ticket Project #7 PR 5/6,
/// `docs/spec-choix-classe-avances.md` section 2), noms affichés — vide
/// si l'Occultiste n'est pas dans le build ou que son quota
/// d'invocations à son niveau final est nul.
 List<String> get warlockInvocationChoices;/// Compétences choisies pour l'Expertise du Roublard (niveau >= 6) ET/OU
/// du Barde (niveau >= 3/10) à `ExpertiseStepScreen` (Groupe C, ticket
/// Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 3) —
/// pool PARTAGÉ et EXCLUSIF entre les deux classes, distinct de
/// [expertiseSkillChoices] (niveau 1 du Roublard, déjà résolu plus tôt
/// dans le parcours, jamais réoffert ici). Noms affichés, même décision
/// que [classSkillChoices]. Vide tant qu'aucun déclenchement concerné
/// n'est atteint.
 List<String> get expertiseLevelNSkillChoices;/// `true` si l'un des emplacements d'Expertise de [expertiseLevelNSkillChoices]
/// est utilisé sur la maîtrise des outils de voleur plutôt que sur une
/// compétence (RAW 2014 PHB, substitution Roublard uniquement, voir
/// `ExpertiseKnownProgression.allowsThievesToolsSubstitution`) —
/// déclenchement INDÉPENDANT de [expertiseThievesToolsSubstitution]
/// (niveau 1, déjà résolu) : RAW doc Groupe C, "la substitution
/// s'applique aux DEUX déclenchements du Roublard (1 et 6)
/// indépendamment l'un de l'autre". `false` par défaut/tant que rien
/// n'est choisi.
 bool get expertiseLevelNThievesToolsSubstitution;
/// Create a copy of CharacterCreationDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CharacterCreationDraftCopyWith<CharacterCreationDraft> get copyWith => _$CharacterCreationDraftCopyWithImpl<CharacterCreationDraft>(this as CharacterCreationDraft, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CharacterCreationDraft&&(identical(other.edition, edition) || other.edition == edition)&&(identical(other.raceId, raceId) || other.raceId == raceId)&&(identical(other.subraceId, subraceId) || other.subraceId == subraceId)&&(identical(other.raceCustomText, raceCustomText) || other.raceCustomText == raceCustomText)&&(identical(other.lineageId, lineageId) || other.lineageId == lineageId)&&(identical(other.racialSpellcastingAbility, racialSpellcastingAbility) || other.racialSpellcastingAbility == racialSpellcastingAbility)&&(identical(other.classId, classId) || other.classId == classId)&&(identical(other.subclassId, subclassId) || other.subclassId == subclassId)&&(identical(other.backgroundId, backgroundId) || other.backgroundId == backgroundId)&&(identical(other.abilityScoreMethod, abilityScoreMethod) || other.abilityScoreMethod == abilityScoreMethod)&&const DeepCollectionEquality().equals(other.abilityScores, abilityScores)&&const DeepCollectionEquality().equals(other.racialBonusChoices, racialBonusChoices)&&const DeepCollectionEquality().equals(other.classSkillChoices, classSkillChoices)&&const DeepCollectionEquality().equals(other.classToolChoices, classToolChoices)&&const DeepCollectionEquality().equals(other.backgroundLanguageChoices, backgroundLanguageChoices)&&const DeepCollectionEquality().equals(other.raceSkillChoices, raceSkillChoices)&&const DeepCollectionEquality().equals(other.raceToolChoices, raceToolChoices)&&const DeepCollectionEquality().equals(other.classCantripChoices, classCantripChoices)&&const DeepCollectionEquality().equals(other.classLevelOneSpellChoices, classLevelOneSpellChoices)&&(identical(other.equipmentChoiceTab, equipmentChoiceTab) || other.equipmentChoiceTab == equipmentChoiceTab)&&const DeepCollectionEquality().equals(other.purchasedEquipment, purchasedEquipment)&&(identical(other.classEquipmentOption, classEquipmentOption) || other.classEquipmentOption == classEquipmentOption)&&(identical(other.appearanceText, appearanceText) || other.appearanceText == appearanceText)&&(identical(other.sexe, sexe) || other.sexe == sexe)&&(identical(other.age, age) || other.age == age)&&(identical(other.height, height) || other.height == height)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.eyes, eyes) || other.eyes == eyes)&&(identical(other.skin, skin) || other.skin == skin)&&(identical(other.hair, hair) || other.hair == hair)&&(identical(other.traitsText, traitsText) || other.traitsText == traitsText)&&(identical(other.idealsText, idealsText) || other.idealsText == idealsText)&&(identical(other.bondsText, bondsText) || other.bondsText == bondsText)&&(identical(other.flawsText, flawsText) || other.flawsText == flawsText)&&(identical(other.backstoryText, backstoryText) || other.backstoryText == backstoryText)&&(identical(other.alliesText, alliesText) || other.alliesText == alliesText)&&(identical(other.featuresText, featuresText) || other.featuresText == featuresText)&&(identical(other.treasureText, treasureText) || other.treasureText == treasureText)&&(identical(other.characterName, characterName) || other.characterName == characterName)&&const DeepCollectionEquality().equals(other.portraitBytes, portraitBytes)&&(identical(other.alignmentId, alignmentId) || other.alignmentId == alignmentId)&&(identical(other.classFeatureChoiceValue, classFeatureChoiceValue) || other.classFeatureChoiceValue == classFeatureChoiceValue)&&(identical(other.subclassFeatureChoiceValue, subclassFeatureChoiceValue) || other.subclassFeatureChoiceValue == subclassFeatureChoiceValue)&&const DeepCollectionEquality().equals(other.expertiseSkillChoices, expertiseSkillChoices)&&(identical(other.expertiseThievesToolsSubstitution, expertiseThievesToolsSubstitution) || other.expertiseThievesToolsSubstitution == expertiseThievesToolsSubstitution)&&(identical(other.totalLevel, totalLevel) || other.totalLevel == totalLevel)&&(identical(other.primaryClassLevel, primaryClassLevel) || other.primaryClassLevel == primaryClassLevel)&&const DeepCollectionEquality().equals(other.additionalClasses, additionalClasses)&&const DeepCollectionEquality().equals(other.multiclassSpellSelections, multiclassSpellSelections)&&(identical(other.warlockPactKey, warlockPactKey) || other.warlockPactKey == warlockPactKey)&&const DeepCollectionEquality().equals(other.warlockPactCantrips, warlockPactCantrips)&&const DeepCollectionEquality().equals(other.asiCardSelections, asiCardSelections)&&const DeepCollectionEquality().equals(other.classFeatureOptionChoices, classFeatureOptionChoices)&&const DeepCollectionEquality().equals(other.warlockInvocationChoices, warlockInvocationChoices)&&const DeepCollectionEquality().equals(other.expertiseLevelNSkillChoices, expertiseLevelNSkillChoices)&&(identical(other.expertiseLevelNThievesToolsSubstitution, expertiseLevelNThievesToolsSubstitution) || other.expertiseLevelNThievesToolsSubstitution == expertiseLevelNThievesToolsSubstitution));
}


@override
int get hashCode => Object.hashAll([runtimeType,edition,raceId,subraceId,raceCustomText,lineageId,racialSpellcastingAbility,classId,subclassId,backgroundId,abilityScoreMethod,const DeepCollectionEquality().hash(abilityScores),const DeepCollectionEquality().hash(racialBonusChoices),const DeepCollectionEquality().hash(classSkillChoices),const DeepCollectionEquality().hash(classToolChoices),const DeepCollectionEquality().hash(backgroundLanguageChoices),const DeepCollectionEquality().hash(raceSkillChoices),const DeepCollectionEquality().hash(raceToolChoices),const DeepCollectionEquality().hash(classCantripChoices),const DeepCollectionEquality().hash(classLevelOneSpellChoices),equipmentChoiceTab,const DeepCollectionEquality().hash(purchasedEquipment),classEquipmentOption,appearanceText,sexe,age,height,weight,eyes,skin,hair,traitsText,idealsText,bondsText,flawsText,backstoryText,alliesText,featuresText,treasureText,characterName,const DeepCollectionEquality().hash(portraitBytes),alignmentId,classFeatureChoiceValue,subclassFeatureChoiceValue,const DeepCollectionEquality().hash(expertiseSkillChoices),expertiseThievesToolsSubstitution,totalLevel,primaryClassLevel,const DeepCollectionEquality().hash(additionalClasses),const DeepCollectionEquality().hash(multiclassSpellSelections),warlockPactKey,const DeepCollectionEquality().hash(warlockPactCantrips),const DeepCollectionEquality().hash(asiCardSelections),const DeepCollectionEquality().hash(classFeatureOptionChoices),const DeepCollectionEquality().hash(warlockInvocationChoices),const DeepCollectionEquality().hash(expertiseLevelNSkillChoices),expertiseLevelNThievesToolsSubstitution]);

@override
String toString() {
  return 'CharacterCreationDraft(edition: $edition, raceId: $raceId, subraceId: $subraceId, raceCustomText: $raceCustomText, lineageId: $lineageId, racialSpellcastingAbility: $racialSpellcastingAbility, classId: $classId, subclassId: $subclassId, backgroundId: $backgroundId, abilityScoreMethod: $abilityScoreMethod, abilityScores: $abilityScores, racialBonusChoices: $racialBonusChoices, classSkillChoices: $classSkillChoices, classToolChoices: $classToolChoices, backgroundLanguageChoices: $backgroundLanguageChoices, raceSkillChoices: $raceSkillChoices, raceToolChoices: $raceToolChoices, classCantripChoices: $classCantripChoices, classLevelOneSpellChoices: $classLevelOneSpellChoices, equipmentChoiceTab: $equipmentChoiceTab, purchasedEquipment: $purchasedEquipment, classEquipmentOption: $classEquipmentOption, appearanceText: $appearanceText, sexe: $sexe, age: $age, height: $height, weight: $weight, eyes: $eyes, skin: $skin, hair: $hair, traitsText: $traitsText, idealsText: $idealsText, bondsText: $bondsText, flawsText: $flawsText, backstoryText: $backstoryText, alliesText: $alliesText, featuresText: $featuresText, treasureText: $treasureText, characterName: $characterName, portraitBytes: $portraitBytes, alignmentId: $alignmentId, classFeatureChoiceValue: $classFeatureChoiceValue, subclassFeatureChoiceValue: $subclassFeatureChoiceValue, expertiseSkillChoices: $expertiseSkillChoices, expertiseThievesToolsSubstitution: $expertiseThievesToolsSubstitution, totalLevel: $totalLevel, primaryClassLevel: $primaryClassLevel, additionalClasses: $additionalClasses, multiclassSpellSelections: $multiclassSpellSelections, warlockPactKey: $warlockPactKey, warlockPactCantrips: $warlockPactCantrips, asiCardSelections: $asiCardSelections, classFeatureOptionChoices: $classFeatureOptionChoices, warlockInvocationChoices: $warlockInvocationChoices, expertiseLevelNSkillChoices: $expertiseLevelNSkillChoices, expertiseLevelNThievesToolsSubstitution: $expertiseLevelNThievesToolsSubstitution)';
}


}

/// @nodoc
abstract mixin class $CharacterCreationDraftCopyWith<$Res>  {
  factory $CharacterCreationDraftCopyWith(CharacterCreationDraft value, $Res Function(CharacterCreationDraft) _then) = _$CharacterCreationDraftCopyWithImpl;
@useResult
$Res call({
 String edition, int? raceId, int? subraceId, String? raceCustomText, int? lineageId, String? racialSpellcastingAbility, int? classId, int? subclassId, int? backgroundId, AbilityScoreMethod? abilityScoreMethod, Map<String, int>? abilityScores, Map<String, int> racialBonusChoices, List<String> classSkillChoices, List<String> classToolChoices, List<String> backgroundLanguageChoices, List<String> raceSkillChoices, List<String> raceToolChoices, List<String> classCantripChoices, List<String> classLevelOneSpellChoices, EquipmentChoiceTab? equipmentChoiceTab, Map<String, int> purchasedEquipment, String? classEquipmentOption, String? appearanceText, String? sexe, String? age, String? height, String? weight, String? eyes, String? skin, String? hair, String? traitsText, String? idealsText, String? bondsText, String? flawsText, String? backstoryText, String? alliesText, String? featuresText, String? treasureText, String? characterName, Uint8List? portraitBytes, int? alignmentId, String? classFeatureChoiceValue, String? subclassFeatureChoiceValue, List<String> expertiseSkillChoices, bool expertiseThievesToolsSubstitution, int totalLevel, int primaryClassLevel, List<ClassLevelEntry> additionalClasses, Map<int, ClassSpellSelection> multiclassSpellSelections, String? warlockPactKey, List<String> warlockPactCantrips, Map<String, AsiCardSelection> asiCardSelections, Map<int, List<String>> classFeatureOptionChoices, List<String> warlockInvocationChoices, List<String> expertiseLevelNSkillChoices, bool expertiseLevelNThievesToolsSubstitution
});




}
/// @nodoc
class _$CharacterCreationDraftCopyWithImpl<$Res>
    implements $CharacterCreationDraftCopyWith<$Res> {
  _$CharacterCreationDraftCopyWithImpl(this._self, this._then);

  final CharacterCreationDraft _self;
  final $Res Function(CharacterCreationDraft) _then;

/// Create a copy of CharacterCreationDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? edition = null,Object? raceId = freezed,Object? subraceId = freezed,Object? raceCustomText = freezed,Object? lineageId = freezed,Object? racialSpellcastingAbility = freezed,Object? classId = freezed,Object? subclassId = freezed,Object? backgroundId = freezed,Object? abilityScoreMethod = freezed,Object? abilityScores = freezed,Object? racialBonusChoices = null,Object? classSkillChoices = null,Object? classToolChoices = null,Object? backgroundLanguageChoices = null,Object? raceSkillChoices = null,Object? raceToolChoices = null,Object? classCantripChoices = null,Object? classLevelOneSpellChoices = null,Object? equipmentChoiceTab = freezed,Object? purchasedEquipment = null,Object? classEquipmentOption = freezed,Object? appearanceText = freezed,Object? sexe = freezed,Object? age = freezed,Object? height = freezed,Object? weight = freezed,Object? eyes = freezed,Object? skin = freezed,Object? hair = freezed,Object? traitsText = freezed,Object? idealsText = freezed,Object? bondsText = freezed,Object? flawsText = freezed,Object? backstoryText = freezed,Object? alliesText = freezed,Object? featuresText = freezed,Object? treasureText = freezed,Object? characterName = freezed,Object? portraitBytes = freezed,Object? alignmentId = freezed,Object? classFeatureChoiceValue = freezed,Object? subclassFeatureChoiceValue = freezed,Object? expertiseSkillChoices = null,Object? expertiseThievesToolsSubstitution = null,Object? totalLevel = null,Object? primaryClassLevel = null,Object? additionalClasses = null,Object? multiclassSpellSelections = null,Object? warlockPactKey = freezed,Object? warlockPactCantrips = null,Object? asiCardSelections = null,Object? classFeatureOptionChoices = null,Object? warlockInvocationChoices = null,Object? expertiseLevelNSkillChoices = null,Object? expertiseLevelNThievesToolsSubstitution = null,}) {
  return _then(CharacterCreationDraft(
edition: null == edition ? _self.edition : edition // ignore: cast_nullable_to_non_nullable
as String,raceId: freezed == raceId ? _self.raceId : raceId // ignore: cast_nullable_to_non_nullable
as int?,subraceId: freezed == subraceId ? _self.subraceId : subraceId // ignore: cast_nullable_to_non_nullable
as int?,raceCustomText: freezed == raceCustomText ? _self.raceCustomText : raceCustomText // ignore: cast_nullable_to_non_nullable
as String?,lineageId: freezed == lineageId ? _self.lineageId : lineageId // ignore: cast_nullable_to_non_nullable
as int?,racialSpellcastingAbility: freezed == racialSpellcastingAbility ? _self.racialSpellcastingAbility : racialSpellcastingAbility // ignore: cast_nullable_to_non_nullable
as String?,classId: freezed == classId ? _self.classId : classId // ignore: cast_nullable_to_non_nullable
as int?,subclassId: freezed == subclassId ? _self.subclassId : subclassId // ignore: cast_nullable_to_non_nullable
as int?,backgroundId: freezed == backgroundId ? _self.backgroundId : backgroundId // ignore: cast_nullable_to_non_nullable
as int?,abilityScoreMethod: freezed == abilityScoreMethod ? _self.abilityScoreMethod : abilityScoreMethod // ignore: cast_nullable_to_non_nullable
as AbilityScoreMethod?,abilityScores: freezed == abilityScores ? _self.abilityScores : abilityScores // ignore: cast_nullable_to_non_nullable
as Map<String, int>?,racialBonusChoices: null == racialBonusChoices ? _self.racialBonusChoices : racialBonusChoices // ignore: cast_nullable_to_non_nullable
as Map<String, int>,classSkillChoices: null == classSkillChoices ? _self.classSkillChoices : classSkillChoices // ignore: cast_nullable_to_non_nullable
as List<String>,classToolChoices: null == classToolChoices ? _self.classToolChoices : classToolChoices // ignore: cast_nullable_to_non_nullable
as List<String>,backgroundLanguageChoices: null == backgroundLanguageChoices ? _self.backgroundLanguageChoices : backgroundLanguageChoices // ignore: cast_nullable_to_non_nullable
as List<String>,raceSkillChoices: null == raceSkillChoices ? _self.raceSkillChoices : raceSkillChoices // ignore: cast_nullable_to_non_nullable
as List<String>,raceToolChoices: null == raceToolChoices ? _self.raceToolChoices : raceToolChoices // ignore: cast_nullable_to_non_nullable
as List<String>,classCantripChoices: null == classCantripChoices ? _self.classCantripChoices : classCantripChoices // ignore: cast_nullable_to_non_nullable
as List<String>,classLevelOneSpellChoices: null == classLevelOneSpellChoices ? _self.classLevelOneSpellChoices : classLevelOneSpellChoices // ignore: cast_nullable_to_non_nullable
as List<String>,equipmentChoiceTab: freezed == equipmentChoiceTab ? _self.equipmentChoiceTab : equipmentChoiceTab // ignore: cast_nullable_to_non_nullable
as EquipmentChoiceTab?,purchasedEquipment: null == purchasedEquipment ? _self.purchasedEquipment : purchasedEquipment // ignore: cast_nullable_to_non_nullable
as Map<String, int>,classEquipmentOption: freezed == classEquipmentOption ? _self.classEquipmentOption : classEquipmentOption // ignore: cast_nullable_to_non_nullable
as String?,appearanceText: freezed == appearanceText ? _self.appearanceText : appearanceText // ignore: cast_nullable_to_non_nullable
as String?,sexe: freezed == sexe ? _self.sexe : sexe // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String?,eyes: freezed == eyes ? _self.eyes : eyes // ignore: cast_nullable_to_non_nullable
as String?,skin: freezed == skin ? _self.skin : skin // ignore: cast_nullable_to_non_nullable
as String?,hair: freezed == hair ? _self.hair : hair // ignore: cast_nullable_to_non_nullable
as String?,traitsText: freezed == traitsText ? _self.traitsText : traitsText // ignore: cast_nullable_to_non_nullable
as String?,idealsText: freezed == idealsText ? _self.idealsText : idealsText // ignore: cast_nullable_to_non_nullable
as String?,bondsText: freezed == bondsText ? _self.bondsText : bondsText // ignore: cast_nullable_to_non_nullable
as String?,flawsText: freezed == flawsText ? _self.flawsText : flawsText // ignore: cast_nullable_to_non_nullable
as String?,backstoryText: freezed == backstoryText ? _self.backstoryText : backstoryText // ignore: cast_nullable_to_non_nullable
as String?,alliesText: freezed == alliesText ? _self.alliesText : alliesText // ignore: cast_nullable_to_non_nullable
as String?,featuresText: freezed == featuresText ? _self.featuresText : featuresText // ignore: cast_nullable_to_non_nullable
as String?,treasureText: freezed == treasureText ? _self.treasureText : treasureText // ignore: cast_nullable_to_non_nullable
as String?,characterName: freezed == characterName ? _self.characterName : characterName // ignore: cast_nullable_to_non_nullable
as String?,portraitBytes: freezed == portraitBytes ? _self.portraitBytes : portraitBytes // ignore: cast_nullable_to_non_nullable
as Uint8List?,alignmentId: freezed == alignmentId ? _self.alignmentId : alignmentId // ignore: cast_nullable_to_non_nullable
as int?,classFeatureChoiceValue: freezed == classFeatureChoiceValue ? _self.classFeatureChoiceValue : classFeatureChoiceValue // ignore: cast_nullable_to_non_nullable
as String?,subclassFeatureChoiceValue: freezed == subclassFeatureChoiceValue ? _self.subclassFeatureChoiceValue : subclassFeatureChoiceValue // ignore: cast_nullable_to_non_nullable
as String?,expertiseSkillChoices: null == expertiseSkillChoices ? _self.expertiseSkillChoices : expertiseSkillChoices // ignore: cast_nullable_to_non_nullable
as List<String>,expertiseThievesToolsSubstitution: null == expertiseThievesToolsSubstitution ? _self.expertiseThievesToolsSubstitution : expertiseThievesToolsSubstitution // ignore: cast_nullable_to_non_nullable
as bool,totalLevel: null == totalLevel ? _self.totalLevel : totalLevel // ignore: cast_nullable_to_non_nullable
as int,primaryClassLevel: null == primaryClassLevel ? _self.primaryClassLevel : primaryClassLevel // ignore: cast_nullable_to_non_nullable
as int,additionalClasses: null == additionalClasses ? _self.additionalClasses : additionalClasses // ignore: cast_nullable_to_non_nullable
as List<ClassLevelEntry>,multiclassSpellSelections: null == multiclassSpellSelections ? _self.multiclassSpellSelections : multiclassSpellSelections // ignore: cast_nullable_to_non_nullable
as Map<int, ClassSpellSelection>,warlockPactKey: freezed == warlockPactKey ? _self.warlockPactKey : warlockPactKey // ignore: cast_nullable_to_non_nullable
as String?,warlockPactCantrips: null == warlockPactCantrips ? _self.warlockPactCantrips : warlockPactCantrips // ignore: cast_nullable_to_non_nullable
as List<String>,asiCardSelections: null == asiCardSelections ? _self.asiCardSelections : asiCardSelections // ignore: cast_nullable_to_non_nullable
as Map<String, AsiCardSelection>,classFeatureOptionChoices: null == classFeatureOptionChoices ? _self.classFeatureOptionChoices : classFeatureOptionChoices // ignore: cast_nullable_to_non_nullable
as Map<int, List<String>>,warlockInvocationChoices: null == warlockInvocationChoices ? _self.warlockInvocationChoices : warlockInvocationChoices // ignore: cast_nullable_to_non_nullable
as List<String>,expertiseLevelNSkillChoices: null == expertiseLevelNSkillChoices ? _self.expertiseLevelNSkillChoices : expertiseLevelNSkillChoices // ignore: cast_nullable_to_non_nullable
as List<String>,expertiseLevelNThievesToolsSubstitution: null == expertiseLevelNThievesToolsSubstitution ? _self.expertiseLevelNThievesToolsSubstitution : expertiseLevelNThievesToolsSubstitution // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [CharacterCreationDraft].
extension CharacterCreationDraftPatterns on CharacterCreationDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CharacterCreationDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CharacterCreationDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CharacterCreationDraft value)  $default,){
final _that = this;
switch (_that) {
case _CharacterCreationDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CharacterCreationDraft value)?  $default,){
final _that = this;
switch (_that) {
case _CharacterCreationDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String edition,  int? raceId,  int? subraceId,  String? raceCustomText,  int? lineageId,  String? racialSpellcastingAbility,  int? classId,  int? subclassId,  int? backgroundId,  AbilityScoreMethod? abilityScoreMethod,  Map<String, int>? abilityScores,  Map<String, int> racialBonusChoices,  List<String> classSkillChoices,  List<String> classToolChoices,  List<String> backgroundLanguageChoices,  List<String> raceSkillChoices,  List<String> raceToolChoices,  List<String> classCantripChoices,  List<String> classLevelOneSpellChoices,  EquipmentChoiceTab? equipmentChoiceTab,  Map<String, int> purchasedEquipment,  String? classEquipmentOption,  String? appearanceText,  String? sexe,  String? age,  String? height,  String? weight,  String? eyes,  String? skin,  String? hair,  String? traitsText,  String? idealsText,  String? bondsText,  String? flawsText,  String? backstoryText,  String? alliesText,  String? featuresText,  String? treasureText,  String? characterName,  Uint8List? portraitBytes,  int? alignmentId,  String? classFeatureChoiceValue,  String? subclassFeatureChoiceValue,  List<String> expertiseSkillChoices,  bool expertiseThievesToolsSubstitution,  int totalLevel,  int primaryClassLevel,  List<ClassLevelEntry> additionalClasses,  Map<int, ClassSpellSelection> multiclassSpellSelections,  String? warlockPactKey,  List<String> warlockPactCantrips,  Map<String, AsiCardSelection> asiCardSelections,  Map<int, List<String>> classFeatureOptionChoices,  List<String> warlockInvocationChoices,  List<String> expertiseLevelNSkillChoices,  bool expertiseLevelNThievesToolsSubstitution)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CharacterCreationDraft() when $default != null:
return $default(_that.edition,_that.raceId,_that.subraceId,_that.raceCustomText,_that.lineageId,_that.racialSpellcastingAbility,_that.classId,_that.subclassId,_that.backgroundId,_that.abilityScoreMethod,_that.abilityScores,_that.racialBonusChoices,_that.classSkillChoices,_that.classToolChoices,_that.backgroundLanguageChoices,_that.raceSkillChoices,_that.raceToolChoices,_that.classCantripChoices,_that.classLevelOneSpellChoices,_that.equipmentChoiceTab,_that.purchasedEquipment,_that.classEquipmentOption,_that.appearanceText,_that.sexe,_that.age,_that.height,_that.weight,_that.eyes,_that.skin,_that.hair,_that.traitsText,_that.idealsText,_that.bondsText,_that.flawsText,_that.backstoryText,_that.alliesText,_that.featuresText,_that.treasureText,_that.characterName,_that.portraitBytes,_that.alignmentId,_that.classFeatureChoiceValue,_that.subclassFeatureChoiceValue,_that.expertiseSkillChoices,_that.expertiseThievesToolsSubstitution,_that.totalLevel,_that.primaryClassLevel,_that.additionalClasses,_that.multiclassSpellSelections,_that.warlockPactKey,_that.warlockPactCantrips,_that.asiCardSelections,_that.classFeatureOptionChoices,_that.warlockInvocationChoices,_that.expertiseLevelNSkillChoices,_that.expertiseLevelNThievesToolsSubstitution);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String edition,  int? raceId,  int? subraceId,  String? raceCustomText,  int? lineageId,  String? racialSpellcastingAbility,  int? classId,  int? subclassId,  int? backgroundId,  AbilityScoreMethod? abilityScoreMethod,  Map<String, int>? abilityScores,  Map<String, int> racialBonusChoices,  List<String> classSkillChoices,  List<String> classToolChoices,  List<String> backgroundLanguageChoices,  List<String> raceSkillChoices,  List<String> raceToolChoices,  List<String> classCantripChoices,  List<String> classLevelOneSpellChoices,  EquipmentChoiceTab? equipmentChoiceTab,  Map<String, int> purchasedEquipment,  String? classEquipmentOption,  String? appearanceText,  String? sexe,  String? age,  String? height,  String? weight,  String? eyes,  String? skin,  String? hair,  String? traitsText,  String? idealsText,  String? bondsText,  String? flawsText,  String? backstoryText,  String? alliesText,  String? featuresText,  String? treasureText,  String? characterName,  Uint8List? portraitBytes,  int? alignmentId,  String? classFeatureChoiceValue,  String? subclassFeatureChoiceValue,  List<String> expertiseSkillChoices,  bool expertiseThievesToolsSubstitution,  int totalLevel,  int primaryClassLevel,  List<ClassLevelEntry> additionalClasses,  Map<int, ClassSpellSelection> multiclassSpellSelections,  String? warlockPactKey,  List<String> warlockPactCantrips,  Map<String, AsiCardSelection> asiCardSelections,  Map<int, List<String>> classFeatureOptionChoices,  List<String> warlockInvocationChoices,  List<String> expertiseLevelNSkillChoices,  bool expertiseLevelNThievesToolsSubstitution)  $default,) {final _that = this;
switch (_that) {
case _CharacterCreationDraft():
return $default(_that.edition,_that.raceId,_that.subraceId,_that.raceCustomText,_that.lineageId,_that.racialSpellcastingAbility,_that.classId,_that.subclassId,_that.backgroundId,_that.abilityScoreMethod,_that.abilityScores,_that.racialBonusChoices,_that.classSkillChoices,_that.classToolChoices,_that.backgroundLanguageChoices,_that.raceSkillChoices,_that.raceToolChoices,_that.classCantripChoices,_that.classLevelOneSpellChoices,_that.equipmentChoiceTab,_that.purchasedEquipment,_that.classEquipmentOption,_that.appearanceText,_that.sexe,_that.age,_that.height,_that.weight,_that.eyes,_that.skin,_that.hair,_that.traitsText,_that.idealsText,_that.bondsText,_that.flawsText,_that.backstoryText,_that.alliesText,_that.featuresText,_that.treasureText,_that.characterName,_that.portraitBytes,_that.alignmentId,_that.classFeatureChoiceValue,_that.subclassFeatureChoiceValue,_that.expertiseSkillChoices,_that.expertiseThievesToolsSubstitution,_that.totalLevel,_that.primaryClassLevel,_that.additionalClasses,_that.multiclassSpellSelections,_that.warlockPactKey,_that.warlockPactCantrips,_that.asiCardSelections,_that.classFeatureOptionChoices,_that.warlockInvocationChoices,_that.expertiseLevelNSkillChoices,_that.expertiseLevelNThievesToolsSubstitution);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String edition,  int? raceId,  int? subraceId,  String? raceCustomText,  int? lineageId,  String? racialSpellcastingAbility,  int? classId,  int? subclassId,  int? backgroundId,  AbilityScoreMethod? abilityScoreMethod,  Map<String, int>? abilityScores,  Map<String, int> racialBonusChoices,  List<String> classSkillChoices,  List<String> classToolChoices,  List<String> backgroundLanguageChoices,  List<String> raceSkillChoices,  List<String> raceToolChoices,  List<String> classCantripChoices,  List<String> classLevelOneSpellChoices,  EquipmentChoiceTab? equipmentChoiceTab,  Map<String, int> purchasedEquipment,  String? classEquipmentOption,  String? appearanceText,  String? sexe,  String? age,  String? height,  String? weight,  String? eyes,  String? skin,  String? hair,  String? traitsText,  String? idealsText,  String? bondsText,  String? flawsText,  String? backstoryText,  String? alliesText,  String? featuresText,  String? treasureText,  String? characterName,  Uint8List? portraitBytes,  int? alignmentId,  String? classFeatureChoiceValue,  String? subclassFeatureChoiceValue,  List<String> expertiseSkillChoices,  bool expertiseThievesToolsSubstitution,  int totalLevel,  int primaryClassLevel,  List<ClassLevelEntry> additionalClasses,  Map<int, ClassSpellSelection> multiclassSpellSelections,  String? warlockPactKey,  List<String> warlockPactCantrips,  Map<String, AsiCardSelection> asiCardSelections,  Map<int, List<String>> classFeatureOptionChoices,  List<String> warlockInvocationChoices,  List<String> expertiseLevelNSkillChoices,  bool expertiseLevelNThievesToolsSubstitution)?  $default,) {final _that = this;
switch (_that) {
case _CharacterCreationDraft() when $default != null:
return $default(_that.edition,_that.raceId,_that.subraceId,_that.raceCustomText,_that.lineageId,_that.racialSpellcastingAbility,_that.classId,_that.subclassId,_that.backgroundId,_that.abilityScoreMethod,_that.abilityScores,_that.racialBonusChoices,_that.classSkillChoices,_that.classToolChoices,_that.backgroundLanguageChoices,_that.raceSkillChoices,_that.raceToolChoices,_that.classCantripChoices,_that.classLevelOneSpellChoices,_that.equipmentChoiceTab,_that.purchasedEquipment,_that.classEquipmentOption,_that.appearanceText,_that.sexe,_that.age,_that.height,_that.weight,_that.eyes,_that.skin,_that.hair,_that.traitsText,_that.idealsText,_that.bondsText,_that.flawsText,_that.backstoryText,_that.alliesText,_that.featuresText,_that.treasureText,_that.characterName,_that.portraitBytes,_that.alignmentId,_that.classFeatureChoiceValue,_that.subclassFeatureChoiceValue,_that.expertiseSkillChoices,_that.expertiseThievesToolsSubstitution,_that.totalLevel,_that.primaryClassLevel,_that.additionalClasses,_that.multiclassSpellSelections,_that.warlockPactKey,_that.warlockPactCantrips,_that.asiCardSelections,_that.classFeatureOptionChoices,_that.warlockInvocationChoices,_that.expertiseLevelNSkillChoices,_that.expertiseLevelNThievesToolsSubstitution);case _:
  return null;

}
}

}

/// @nodoc


class _CharacterCreationDraft implements CharacterCreationDraft {
  const _CharacterCreationDraft({this.edition = '2014', this.raceId, this.subraceId, this.raceCustomText, this.lineageId, this.racialSpellcastingAbility, this.classId, this.subclassId, this.backgroundId, this.abilityScoreMethod,  Map<String, int>? abilityScores,  Map<String, int> racialBonusChoices = const <String, int>{},  List<String> classSkillChoices = const <String>[],  List<String> classToolChoices = const <String>[],  List<String> backgroundLanguageChoices = const <String>[],  List<String> raceSkillChoices = const <String>[],  List<String> raceToolChoices = const <String>[],  List<String> classCantripChoices = const <String>[],  List<String> classLevelOneSpellChoices = const <String>[], this.equipmentChoiceTab,  Map<String, int> purchasedEquipment = const <String, int>{}, this.classEquipmentOption, this.appearanceText, this.sexe, this.age, this.height, this.weight, this.eyes, this.skin, this.hair, this.traitsText, this.idealsText, this.bondsText, this.flawsText, this.backstoryText, this.alliesText, this.featuresText, this.treasureText, this.characterName, this.portraitBytes, this.alignmentId, this.classFeatureChoiceValue, this.subclassFeatureChoiceValue,  List<String> expertiseSkillChoices = const <String>[], this.expertiseThievesToolsSubstitution = false, this.totalLevel = 1, this.primaryClassLevel = 1,  List<ClassLevelEntry> additionalClasses = const <ClassLevelEntry>[],  Map<int, ClassSpellSelection> multiclassSpellSelections = const <int, ClassSpellSelection>{}, this.warlockPactKey,  List<String> warlockPactCantrips = const <String>[],  Map<String, AsiCardSelection> asiCardSelections = const <String, AsiCardSelection>{},  Map<int, List<String>> classFeatureOptionChoices = const <int, List<String>>{},  List<String> warlockInvocationChoices = const <String>[],  List<String> expertiseLevelNSkillChoices = const <String>[], this.expertiseLevelNThievesToolsSubstitution = false}): _abilityScores = abilityScores,_racialBonusChoices = racialBonusChoices,_classSkillChoices = classSkillChoices,_classToolChoices = classToolChoices,_backgroundLanguageChoices = backgroundLanguageChoices,_raceSkillChoices = raceSkillChoices,_raceToolChoices = raceToolChoices,_classCantripChoices = classCantripChoices,_classLevelOneSpellChoices = classLevelOneSpellChoices,_purchasedEquipment = purchasedEquipment,_expertiseSkillChoices = expertiseSkillChoices,_additionalClasses = additionalClasses,_multiclassSpellSelections = multiclassSpellSelections,_warlockPactCantrips = warlockPactCantrips,_asiCardSelections = asiCardSelections,_classFeatureOptionChoices = classFeatureOptionChoices,_warlockInvocationChoices = warlockInvocationChoices,_expertiseLevelNSkillChoices = expertiseLevelNSkillChoices;
  

/// Édition de règles choisie à l'étape 1 "Édition" (TOUTE PREMIÈRE étape
/// de l'assistant, avant même la Race) — `'2014'` (Manuel des Joueurs) ou
/// `'2024'` (Manuel des Joueurs revu), persistée immuable sur
/// `characters.edition` par `createCharacter`. `@Default('2014')` plutôt
/// que `String?` : même convention que [abilityScoreMethod] (un champ
/// jamais "non choisi" visuellement, l'écran préselectionne toujours une
/// tuile) — contrairement à [abilityScoreMethod], cette valeur par
/// défaut correspond aussi au défaut DB (`characters.edition not null
/// default '2014'`, voir la migration du dépôt web), donc un personnage
/// créé sans jamais toucher à cet écran (ne devrait pas arriver, "Suivant"
/// de `EditionStepScreen` l'écrit toujours explicitement) resterait de
/// toute façon cohérent avec la base. Pilote le filtre d'édition sur le
/// contenu Métamagie/Expertise à la création (voir
/// `data/character_creation_repository.dart::createCharacter`) et le
/// gating de la substitution outils de voleur du Roublard (voir
/// [expertiseThievesToolsSubstitution]).
@override@JsonKey() final  String edition;
/// Race choisie à l'étape 1, `null` si race personnalisée ou pas encore
/// choisie.
@override final  int? raceId;
/// Sous-race choisie à l'étape 1, `null` si la race n'a pas de sous-race
/// ou pas encore choisie.
@override final  int? subraceId;
/// Texte libre de race personnalisée (étape 1), `null` si une race du
/// catalogue a été choisie à la place.
@override final  String? raceCustomText;
/// Lignée 2024 choisie à l'étape 1 (`race_lineages.id`), uniquement pour
/// les races qui en ont un choix explicite SANS sous-race (Drakéide,
/// Tieffelin, Goliath à ce jour — voir
/// `domain/lineage_choice_catalog.dart` et
/// `presentation/lineage_step_screen.dart`). `null` pour toutes les
/// autres races, ou tant que rien n'est choisi. Pour les races dont la
/// lignée se déduit de la sous-race choisie (Gnome, Génasi), ce champ
/// reste `null` : la résolution se fait côté serveur à la création, voir
/// `data/character_creation_repository.dart::createCharacter`.
@override final  int? lineageId;
/// Caractéristique d'incantation des sorts innés raciaux ('int'/'wis'/
/// 'cha', ticket Nexus #384) — choisie avec le legs à l'écran « Lignée »
/// en 2024 (lignée à sorts innés), fixée au Charisme pour le Tieffelin
/// 2014 par `presentation/race_step_screen.dart`. Écrite dans
/// `characters.racial_spellcasting_ability` par `createCharacter`.
/// `null` pour toute autre race. Effacée avec la lignée.
@override final  String? racialSpellcastingAbility;
/// Classe choisie à l'étape 2, `null` si pas encore choisie. Pas de
/// "classe personnalisée" à cette étape (décision du chef de projet, voir
/// `domain/class_catalog.dart`).
@override final  int? classId;
/// Sous-classe choisie à l'étape 2 (`subclasses.id`), uniquement pour les
/// classes qui la choisissent au niveau 1 (Clerc, Occultiste,
/// Ensorceleur — voir `domain/subclass_choice_catalog.dart`). `null`
/// pour toutes les autres classes ou tant que rien n'est choisi.
@override final  int? subclassId;
/// Historique choisi à l'étape 3, `null` si pas encore choisi. Pas
/// d'historique personnalisé à cette étape (décision du chef de projet,
/// voir `domain/background_catalog.dart`).
@override final  int? backgroundId;
/// Méthode de génération des scores de caractéristiques choisie à
/// l'étape 4, `null` si pas encore choisie (l'écran retombe alors sur
/// `AbilityScoreMethod.standardArray` par défaut — voir
/// `presentation/ability_score_step_screen.dart`).
@override final  AbilityScoreMethod? abilityScoreMethod;
/// Scores de base choisis à l'étape 4, clés
/// 'str'/'dex'/'con'/'int'/'wis'/'cha' — **avant** application du bonus
/// racial (voir `domain/ability_score_modifier_calculator.dart` pour le
/// calcul du modificateur final affiché, qui l'ajoute). `null` si pas
/// encore choisis.
 final  Map<String, int>? _abilityScores;
/// Scores de base choisis à l'étape 4, clés
/// 'str'/'dex'/'con'/'int'/'wis'/'cha' — **avant** application du bonus
/// racial (voir `domain/ability_score_modifier_calculator.dart` pour le
/// calcul du modificateur final affiché, qui l'ajoute). `null` si pas
/// encore choisis.
@override Map<String, int>? get abilityScores {
  final value = _abilityScores;
  if (value == null) return null;
  if (_abilityScores is EqualUnmodifiableMapView) return _abilityScores;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

/// Bonus raciaux au choix répartis à l'étape 4 (clé de caractéristique →
/// bonus), pour les races à `choice_others`/`choice_flexible` — voir
/// `domain/racial_bonus_choice.dart`. Vide pour une race sans choix ;
/// effacé quand la race ou la sous-race change.
 final  Map<String, int> _racialBonusChoices;
/// Bonus raciaux au choix répartis à l'étape 4 (clé de caractéristique →
/// bonus), pour les races à `choice_others`/`choice_flexible` — voir
/// `domain/racial_bonus_choice.dart`. Vide pour une race sans choix ;
/// effacé quand la race ou la sous-race change.
@override@JsonKey() Map<String, int> get racialBonusChoices {
  if (_racialBonusChoices is EqualUnmodifiableMapView) return _racialBonusChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_racialBonusChoices);
}

/// Compétences de classe choisies à l'étape 5 (noms affichés, ex.
/// "Arcanes", pas des ids `skills.id`). Liste vide tant qu'aucune n'est
/// choisie.
///
/// Décision assumée (voir `presentation/skills_and_tools_step_screen.dart`)
/// : le brouillon garde des **noms** plutôt que des ids `skills`/`tools`/
/// `languages` réels pour les trois champs de cette étape — la
/// résolution fine vers ces ids est repoussée à l'étape 9
/// "Récapitulatif" (pas encore implémentée), seule étape qui écrira
/// réellement des lignes en base. Ce choix évite de faire porter à cette
/// étape une jointure supplémentaire (nom -> id) dont le résultat
/// n'est utile qu'au moment d'écrire en base, à l'étape 9.
 final  List<String> _classSkillChoices;
/// Compétences de classe choisies à l'étape 5 (noms affichés, ex.
/// "Arcanes", pas des ids `skills.id`). Liste vide tant qu'aucune n'est
/// choisie.
///
/// Décision assumée (voir `presentation/skills_and_tools_step_screen.dart`)
/// : le brouillon garde des **noms** plutôt que des ids `skills`/`tools`/
/// `languages` réels pour les trois champs de cette étape — la
/// résolution fine vers ces ids est repoussée à l'étape 9
/// "Récapitulatif" (pas encore implémentée), seule étape qui écrira
/// réellement des lignes en base. Ce choix évite de faire porter à cette
/// étape une jointure supplémentaire (nom -> id) dont le résultat
/// n'est utile qu'au moment d'écrire en base, à l'étape 9.
@override@JsonKey() List<String> get classSkillChoices {
  if (_classSkillChoices is EqualUnmodifiableListView) return _classSkillChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_classSkillChoices);
}

/// Outils/instruments de classe choisis à l'étape 5 (noms affichés),
/// vide si la classe n'a pas de choix interactif d'outils
/// (`ClassOption.toolChoice` `null`) ou si aucun n'est encore choisi.
/// Même décision noms-plutôt-qu'ids que [classSkillChoices].
 final  List<String> _classToolChoices;
/// Outils/instruments de classe choisis à l'étape 5 (noms affichés),
/// vide si la classe n'a pas de choix interactif d'outils
/// (`ClassOption.toolChoice` `null`) ou si aucun n'est encore choisi.
/// Même décision noms-plutôt-qu'ids que [classSkillChoices].
@override@JsonKey() List<String> get classToolChoices {
  if (_classToolChoices is EqualUnmodifiableListView) return _classToolChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_classToolChoices);
}

/// Langues d'historique choisies à l'étape 5 (noms affichés), vide si
/// l'historique n'offre pas de choix de langue
/// (`BackgroundOption.languageChoiceCount` `null`) ou si aucune n'est
/// encore choisie. Même décision noms-plutôt-qu'ids que
/// [classSkillChoices].
 final  List<String> _backgroundLanguageChoices;
/// Langues d'historique choisies à l'étape 5 (noms affichés), vide si
/// l'historique n'offre pas de choix de langue
/// (`BackgroundOption.languageChoiceCount` `null`) ou si aucune n'est
/// encore choisie. Même décision noms-plutôt-qu'ids que
/// [classSkillChoices].
@override@JsonKey() List<String> get backgroundLanguageChoices {
  if (_backgroundLanguageChoices is EqualUnmodifiableListView) return _backgroundLanguageChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_backgroundLanguageChoices);
}

/// Compétence(s) de race choisies à l'étape 5 (noms affichés), vide si
/// la race n'a pas de choix interactif de compétence
/// (`RaceOption.skillChoice` `null`) ou si aucune n'est encore choisie.
/// Même décision noms-plutôt-qu'ids que [classSkillChoices]. N'inclut
/// jamais l'octroi automatique (`RaceOption.skillProficiencies`, Satyre
/// uniquement) : celui-ci n'est pas un choix, donc jamais porté par le
/// brouillon, résolu directement depuis le catalogue à l'étape 9
/// "Récapitulatif" (voir `data/character_creation_repository.dart
/// ::createCharacter`).
 final  List<String> _raceSkillChoices;
/// Compétence(s) de race choisies à l'étape 5 (noms affichés), vide si
/// la race n'a pas de choix interactif de compétence
/// (`RaceOption.skillChoice` `null`) ou si aucune n'est encore choisie.
/// Même décision noms-plutôt-qu'ids que [classSkillChoices]. N'inclut
/// jamais l'octroi automatique (`RaceOption.skillProficiencies`, Satyre
/// uniquement) : celui-ci n'est pas un choix, donc jamais porté par le
/// brouillon, résolu directement depuis le catalogue à l'étape 9
/// "Récapitulatif" (voir `data/character_creation_repository.dart
/// ::createCharacter`).
@override@JsonKey() List<String> get raceSkillChoices {
  if (_raceSkillChoices is EqualUnmodifiableListView) return _raceSkillChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_raceSkillChoices);
}

/// Outil(s) de race choisis à l'étape 5 (noms affichés), vide si la race
/// n'a pas de choix interactif d'outil (`RaceOption.toolChoice` `null`)
/// ou si aucun n'est encore choisi. Même décision noms-plutôt-qu'ids que
/// [classSkillChoices].
 final  List<String> _raceToolChoices;
/// Outil(s) de race choisis à l'étape 5 (noms affichés), vide si la race
/// n'a pas de choix interactif d'outil (`RaceOption.toolChoice` `null`)
/// ou si aucun n'est encore choisi. Même décision noms-plutôt-qu'ids que
/// [classSkillChoices].
@override@JsonKey() List<String> get raceToolChoices {
  if (_raceToolChoices is EqualUnmodifiableListView) return _raceToolChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_raceToolChoices);
}

/// Sorts mineurs ("cantrips") choisis à l'étape 6 (noms affichés). Vide
/// tant qu'aucun n'est choisi, et reste vide en permanence pour une
/// classe non lanceuse de sorts ou une classe lanceuse sans quota de
/// cantrips (Paladin/Rôdeur, voir `domain/spellcasting_rules.dart`) —
/// cette étape est alors sautée entièrement (voir
/// `presentation/skills_and_tools_step_screen.dart`). Même décision
/// noms-plutôt-qu'ids que [classSkillChoices].
 final  List<String> _classCantripChoices;
/// Sorts mineurs ("cantrips") choisis à l'étape 6 (noms affichés). Vide
/// tant qu'aucun n'est choisi, et reste vide en permanence pour une
/// classe non lanceuse de sorts ou une classe lanceuse sans quota de
/// cantrips (Paladin/Rôdeur, voir `domain/spellcasting_rules.dart`) —
/// cette étape est alors sautée entièrement (voir
/// `presentation/skills_and_tools_step_screen.dart`). Même décision
/// noms-plutôt-qu'ids que [classSkillChoices].
@override@JsonKey() List<String> get classCantripChoices {
  if (_classCantripChoices is EqualUnmodifiableListView) return _classCantripChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_classCantripChoices);
}

/// Sorts de niveau 1 choisis à l'étape 6 (noms affichés), même rationale
/// que [classCantripChoices].
 final  List<String> _classLevelOneSpellChoices;
/// Sorts de niveau 1 choisis à l'étape 6 (noms affichés), même rationale
/// que [classCantripChoices].
@override@JsonKey() List<String> get classLevelOneSpellChoices {
  if (_classLevelOneSpellChoices is EqualUnmodifiableListView) return _classLevelOneSpellChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_classLevelOneSpellChoices);
}

/// Onglet actif de l'étape 7 "Équipement de départ" au moment de
/// "Suivant", `null` tant que l'étape n'a pas encore été validée une
/// première fois. Détermine lequel de [purchasedEquipment] ou de
/// l'équipement de l'historique choisi (recalculé à l'étape 9
/// "Récapitulatif" à partir de `backgroundId`, jamais dupliqué ici) est
/// retenu — voir `domain/equipment_choice_tab.dart` pour le rationale du
/// choix mutuellement exclusif.
@override final  EquipmentChoiceTab? equipmentChoiceTab;
/// Panier de l'onglet "Acheter" de l'étape 7 (`{nom d'objet: quantité}`),
/// même décision noms-plutôt-qu'ids que [classSkillChoices]. Conservé
/// même si [equipmentChoiceTab] vaut `EquipmentChoiceTab.background` au
/// moment de "Suivant" (panier préservé au changement d'onglet, voir
/// `presentation/equipment_step_screen.dart`) : c'est
/// [equipmentChoiceTab], pas la présence de ce champ, qui détermine ce
/// qui est effectivement retenu à l'étape 9.
 final  Map<String, int> _purchasedEquipment;
/// Panier de l'onglet "Acheter" de l'étape 7 (`{nom d'objet: quantité}`),
/// même décision noms-plutôt-qu'ids que [classSkillChoices]. Conservé
/// même si [equipmentChoiceTab] vaut `EquipmentChoiceTab.background` au
/// moment de "Suivant" (panier préservé au changement d'onglet, voir
/// `presentation/equipment_step_screen.dart`) : c'est
/// [equipmentChoiceTab], pas la présence de ce champ, qui détermine ce
/// qui est effectivement retenu à l'étape 9.
@override@JsonKey() Map<String, int> get purchasedEquipment {
  if (_purchasedEquipment is EqualUnmodifiableMapView) return _purchasedEquipment;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_purchasedEquipment);
}

/// Option d'équipement de départ de classe retenue à l'étape 7 ("A",
/// "B"...), voir `domain/class_starting_equipment.dart` — `null` = option
/// A par défaut. Effacée quand la classe change.
@override final  String? classEquipmentOption;
/// Les 9 champs texte libres de l'étape 8 "Apparence, histoire et
/// portrait" (`presentation/appearance_and_backstory_step_screen.dart`),
/// tous optionnels — `null` tant que le champ n'a jamais été renseigné.
/// Ordre canonique du XML aidedd.org / des colonnes `characters.*` (voir
/// le commentaire de classe de `AppearanceAndBackstoryStepScreen`), pas
/// l'ordre partiel visible sur la maquette (extrait tronqué). Aucune
/// résolution supplémentaire nécessaire à l'étape 9 contrairement aux
/// autres champs du brouillon : ce sont déjà les valeurs texte finales
/// destinées aux colonnes `characters.appearance_text`/`traits_text`/...
@override final  String? appearanceText;
/// Identité physique saisie à l'étape 8 (champs courts, texte libre) —
/// colonnes `characters.sexe`/`age`/`height`/`weight`/`eyes`/`skin`/
/// `hair`, toutes `text` nullables. `null` = jamais renseigné.
@override final  String? sexe;
/// Voir [sexe] — `characters.age`.
@override final  String? age;
/// Voir [sexe] — `characters.height`.
@override final  String? height;
/// Voir [sexe] — `characters.weight`.
@override final  String? weight;
/// Voir [sexe] — `characters.eyes`.
@override final  String? eyes;
/// Voir [sexe] — `characters.skin`.
@override final  String? skin;
/// Voir [sexe] — `characters.hair`.
@override final  String? hair;
/// Voir [appearanceText] — `characters.traits_text`.
@override final  String? traitsText;
/// Voir [appearanceText] — `characters.ideals_text`.
@override final  String? idealsText;
/// Voir [appearanceText] — `characters.bonds_text`.
@override final  String? bondsText;
/// Voir [appearanceText] — `characters.flaws_text`.
@override final  String? flawsText;
/// Voir [appearanceText] — `characters.backstory_text`.
@override final  String? backstoryText;
/// Voir [appearanceText] — `characters.allies_text`.
@override final  String? alliesText;
/// Voir [appearanceText] — `characters.features_text`.
@override final  String? featuresText;
/// Voir [appearanceText] — `characters.treasure_text`.
@override final  String? treasureText;
/// Nom du personnage, saisi à l'étape 9 "Récapitulatif" (`characters
/// .name`) — `null` tant qu'il n'a jamais été renseigné. Aucune étape 1-8
/// ne capture ce champ (gap identifié et validé avec l'utilisateur lors
/// de l'implémentation de l'étape 9) : contrairement aux autres champs de
/// ce brouillon, il n'a donc pas d'étape "propriétaire" antérieure,
/// seule `presentation/summary_step_screen.dart` le lit/l'écrit.
@override final  String? characterName;
/// Portrait choisi et recadré à l'étape 8 (PNG carré, sortie de
/// `PortraitCropScreen` en mode local) — `null` si aucun. Gardé en
/// mémoire uniquement (le brouillon n'est jamais persisté) et envoyé
/// dans Storage juste après la création du personnage à l'étape 9, une
/// fois son identifiant connu (voir `summary_step_screen.dart`).
@override final  Uint8List? portraitBytes;
/// Alignement choisi à l'étape 8 (`characters.alignment_id`), `null` si
/// aucun.
@override final  int? alignmentId;
/// Choix nommé de CLASSE fait dès le niveau 1, à l'écran
/// `ClassChoiceStepScreen` poussé juste après `ClassStepScreen` —
/// correctif D99 (`docs/dette-technique.md`). Libellé choisi dans
/// `LevelUpChoiceOptions.fightingStyles`/`.favoredEnemies` selon la
/// classe (voir `domain/class_choice_rules.dart`) : Style de combat du
/// Guerrier, Ennemi juré du Rôdeur. `null` tant qu'aucune classe
/// concernée n'est choisie, ou que rien n'est encore choisi. N'inclut
/// PAS l'Expertise du Roublard (voir [expertiseSkillChoices]), ni
/// l'Ancêtre draconique (voir [subclassFeatureChoiceValue]) — chacun son
/// propre champ, pour ne jamais mélanger les 3 écritures distinctes de
/// `character_class_options` au moment de `createCharacter` (voir
/// `data/character_creation_repository.dart`).
@override final  String? classFeatureChoiceValue;
/// Second choix de niveau 1 propre à la SOUS-CLASSE choisie (ex. type de
/// dragon pour l'Ancêtre draconique du Lignage draconique, Ensorceleur),
/// fait sur `SubclassStepScreen` via `SubclassFeatureChoiceBlock` —
/// correctif D99. Nom de l'option choisie (ex. "Dragon rouge"), `null`
/// tant qu'aucune sous-classe concernée n'est choisie, ou que rien n'est
/// encore choisi. Voir `domain/subclass_feature_choice.dart`.
@override final  String? subclassFeatureChoiceValue;
/// Compétences choisies pour l'Expertise du Roublard au niveau 1, à
/// l'écran `ClassChoiceStepScreen` poussé par `SkillsAndToolsStepScreen`
/// APRÈS la résolution des choix de compétences de cette étape (pas
/// juste après la classe : les compétences candidates n'existent pas
/// encore à ce stade) — correctif D99. Noms affichés, même décision
/// noms-plutôt-qu'ids que [classSkillChoices]. Quota RAW 2, qui peut
/// être réduit à 1 (voir [expertiseThievesToolsSubstitution]) — voir
/// `domain/expertise_step_selection.dart`. Vide tant que rien n'est
/// encore choisi, ou pour toute classe autre que le Roublard.
 final  List<String> _expertiseSkillChoices;
/// Compétences choisies pour l'Expertise du Roublard au niveau 1, à
/// l'écran `ClassChoiceStepScreen` poussé par `SkillsAndToolsStepScreen`
/// APRÈS la résolution des choix de compétences de cette étape (pas
/// juste après la classe : les compétences candidates n'existent pas
/// encore à ce stade) — correctif D99. Noms affichés, même décision
/// noms-plutôt-qu'ids que [classSkillChoices]. Quota RAW 2, qui peut
/// être réduit à 1 (voir [expertiseThievesToolsSubstitution]) — voir
/// `domain/expertise_step_selection.dart`. Vide tant que rien n'est
/// encore choisi, ou pour toute classe autre que le Roublard.
@override@JsonKey() List<String> get expertiseSkillChoices {
  if (_expertiseSkillChoices is EqualUnmodifiableListView) return _expertiseSkillChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_expertiseSkillChoices);
}

/// `true` si une des 2 "cases" d'Expertise du Roublard est utilisée sur
/// sa maîtrise d'outils de voleur plutôt que sur une compétence (RAW
/// 2014 PHB : "deux compétences, OU une compétence et les outils de
/// voleur") — purement descriptif à la persistance, voir
/// `domain/expertise_step_selection.dart` pour le rationale de l'absence
/// de bonus chiffré associé. `false` par défaut/tant que rien n'est
/// choisi. Chantier édition (`docs/cahier-des-charges`, choix
/// 2014/2024) : cette substitution n'existe RAW qu'en édition 2014 (le
/// texte 2024 l'a supprimée) — seulement exploitable quand [edition]
/// vaut `'2014'`, voir `presentation/class_choice_step_screen.dart`.
@override@JsonKey() final  bool expertiseThievesToolsSubstitution;
/// Niveau total du personnage (1 à 20), nouvelle étape "Niveau" —
/// ticket Project #7 "Créer des personnages de niveau supérieur à 1",
/// voir `docs/regles-creation-niveau-n.md`. `1` par défaut (comportement
/// actuel inchangé pour un personnage mono-classe niveau 1, cas
/// majoritaire — `docs/spec-creation-niveau-n.md` section 8).
///
/// Fondations uniquement à ce stade (voir le rapport de tâche) :
/// `presentation/level_step_screen.dart` désactive "Suivant" tant que ce
/// champ n'est pas `1` — le reste de l'assistant (sorts/équipement/
/// récapitulatif/`createCharacter`) ne sait pas encore construire un
/// personnage de niveau > 1, mono ou multiclasse.
@override@JsonKey() final  int totalLevel;
/// Niveau DANS la classe de départ ([classId]) — voir [totalLevel]. Les
/// classes ADDITIONNELLES (multiclassage) sont dans [additionalClasses],
/// jamais ici.
@override@JsonKey() final  int primaryClassLevel;
/// Classes ajoutées au-delà de la classe de départ, à l'étape "Niveau"
/// (bouton "+ Ajouter une classe") — vide en mono-classe. Voir
/// [ClassLevelEntry] et [totalLevel].
 final  List<ClassLevelEntry> _additionalClasses;
/// Classes ajoutées au-delà de la classe de départ, à l'étape "Niveau"
/// (bouton "+ Ajouter une classe") — vide en mono-classe. Voir
/// [ClassLevelEntry] et [totalLevel].
@override@JsonKey() List<ClassLevelEntry> get additionalClasses {
  if (_additionalClasses is EqualUnmodifiableListView) return _additionalClasses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_additionalClasses);
}

/// Sorts choisis à la boucle généralisée "Sorts" (ticket Project #7
/// PR 2/6, `docs/spec-creation-niveau-n.md` sections 5-6), clé =
/// `classes.id` — couvre TOUTES les classes lanceuses "non-pacte" du
/// build (classe de départ ET additionnelles, rangées dans la MÊME
/// carte, par opposition à [additionalClasses] qui ne porte, lui, que
/// les classes additionnelles : un seul endroit à consulter pour
/// résoudre les sorts de n'importe quelle classe du build, pas une
/// duplication champ-par-champ-additionnel comme [ClassLevelEntry
/// .subclassId] et consorts). L'Occultiste (magie de pacte) n'y figure
/// JAMAIS : voir [warlockPactKey]/[warlockPactCantrips], toujours à
/// part (RAW doc section 5.1).
///
/// Utilisée UNIQUEMENT quand [totalLevel] > 1 — voir
/// [ClassSpellSelection] pour le rationale complet de ce champ par
/// rapport à [classCantripChoices]/[classLevelOneSpellChoices]
/// (comportement mono-classe niveau 1 strictement inchangé).
 final  Map<int, ClassSpellSelection> _multiclassSpellSelections;
/// Sorts choisis à la boucle généralisée "Sorts" (ticket Project #7
/// PR 2/6, `docs/spec-creation-niveau-n.md` sections 5-6), clé =
/// `classes.id` — couvre TOUTES les classes lanceuses "non-pacte" du
/// build (classe de départ ET additionnelles, rangées dans la MÊME
/// carte, par opposition à [additionalClasses] qui ne porte, lui, que
/// les classes additionnelles : un seul endroit à consulter pour
/// résoudre les sorts de n'importe quelle classe du build, pas une
/// duplication champ-par-champ-additionnel comme [ClassLevelEntry
/// .subclassId] et consorts). L'Occultiste (magie de pacte) n'y figure
/// JAMAIS : voir [warlockPactKey]/[warlockPactCantrips], toujours à
/// part (RAW doc section 5.1).
///
/// Utilisée UNIQUEMENT quand [totalLevel] > 1 — voir
/// [ClassSpellSelection] pour le rationale complet de ce champ par
/// rapport à [classCantripChoices]/[classLevelOneSpellChoices]
/// (comportement mono-classe niveau 1 strictement inchangé).
@override@JsonKey() Map<int, ClassSpellSelection> get multiclassSpellSelections {
  if (_multiclassSpellSelections is EqualUnmodifiableMapView) return _multiclassSpellSelections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_multiclassSpellSelections);
}

/// Pacte choisi pour l'Occultiste du build (`WarlockPact.key` — RAW doc
/// section 5.4/`domain/warlock_pact.dart`), `null` tant que non choisi,
/// si aucune classe du build n'est l'Occultiste, ou si son niveau n'a
/// pas encore atteint 3 (faveur de pacte, `class_features.choice_type =
/// 'pacte'`). Résolu par la boucle généralisée "Sorts", onglet "Pacte"
/// (`docs/spec-creation-niveau-n.md` section 5-6, réutilisation du
/// mécanisme déjà construit pour la montée de niveau,
/// `features/characters/presentation/level_up_screen.dart
/// ::_SpellSelectionTab.pact`).
@override final  String? warlockPactKey;
/// Sorts mineurs du Livre des ombres (pacte du grimoire UNIQUEMENT, voir
/// [warlockPactKey] et `domain/warlock_pact_rewards.dart
/// ::WarlockPactRewards.tomeCantripCount`), noms affichés — vide pour
/// tout autre pacte, ou tant qu'ils ne sont pas encore choisis.
 final  List<String> _warlockPactCantrips;
/// Sorts mineurs du Livre des ombres (pacte du grimoire UNIQUEMENT, voir
/// [warlockPactKey] et `domain/warlock_pact_rewards.dart
/// ::WarlockPactRewards.tomeCantripCount`), noms affichés — vide pour
/// tout autre pacte, ou tant qu'ils ne sont pas encore choisis.
@override@JsonKey() List<String> get warlockPactCantrips {
  if (_warlockPactCantrips is EqualUnmodifiableListView) return _warlockPactCantrips;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warlockPactCantrips);
}

/// Choix faits à l'écran "Dons & augmentations" (ticket Project #7 PR
/// 3/6, `docs/spec-creation-niveau-n.md` section 4), clé =
/// `AsiCardItem.cardKey` (`domain/direct_creation_asi_step_planner.dart`)
/// — une entrée par carte (une classe/un seuil ASI par carte), jamais
/// fusionnée entre cartes. Utilisée UNIQUEMENT quand [totalLevel] > 1 ET
/// qu'au moins une classe du build atteint un seuil ASI — vide sinon
/// (comportement mono-classe niveau 1 strictement inchangé, même
/// convention que [multiclassSpellSelections]).
 final  Map<String, AsiCardSelection> _asiCardSelections;
/// Choix faits à l'écran "Dons & augmentations" (ticket Project #7 PR
/// 3/6, `docs/spec-creation-niveau-n.md` section 4), clé =
/// `AsiCardItem.cardKey` (`domain/direct_creation_asi_step_planner.dart`)
/// — une entrée par carte (une classe/un seuil ASI par carte), jamais
/// fusionnée entre cartes. Utilisée UNIQUEMENT quand [totalLevel] > 1 ET
/// qu'au moins une classe du build atteint un seuil ASI — vide sinon
/// (comportement mono-classe niveau 1 strictement inchangé, même
/// convention que [multiclassSpellSelections]).
@override@JsonKey() Map<String, AsiCardSelection> get asiCardSelections {
  if (_asiCardSelections is EqualUnmodifiableMapView) return _asiCardSelections;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_asiCardSelections);
}

/// Choix faits à la boucle généralisée "Groupe A" (Manœuvres/Tirs
/// arcaniques/Runes/Disciplines élémentaires/Métamagie/Infusions —
/// ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md`
/// section 1), clé = `classes.id` de la classe qui déclenche la
/// mécanique — une classe du build ne déclenche jamais plus d'une de
/// ces 6 mécaniques simultanément (RAW doc section 1), donc jamais
/// d'ambiguïté sur quelle mécanique une entrée représente. Noms
/// affichés (même décision noms-plutôt-qu'ids que [classSkillChoices]).
/// Vide tant qu'aucune de ces mécaniques n'est déclenchée par aucune
/// classe du build.
 final  Map<int, List<String>> _classFeatureOptionChoices;
/// Choix faits à la boucle généralisée "Groupe A" (Manœuvres/Tirs
/// arcaniques/Runes/Disciplines élémentaires/Métamagie/Infusions —
/// ticket Project #7 PR 5/6, `docs/spec-choix-classe-avances.md`
/// section 1), clé = `classes.id` de la classe qui déclenche la
/// mécanique — une classe du build ne déclenche jamais plus d'une de
/// ces 6 mécaniques simultanément (RAW doc section 1), donc jamais
/// d'ambiguïté sur quelle mécanique une entrée représente. Noms
/// affichés (même décision noms-plutôt-qu'ids que [classSkillChoices]).
/// Vide tant qu'aucune de ces mécaniques n'est déclenchée par aucune
/// classe du build.
@override@JsonKey() Map<int, List<String>> get classFeatureOptionChoices {
  if (_classFeatureOptionChoices is EqualUnmodifiableMapView) return _classFeatureOptionChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_classFeatureOptionChoices);
}

/// Invocations occultistes choisies à `InvocationsStepScreen` (Groupe
/// B, ticket Project #7 PR 5/6,
/// `docs/spec-choix-classe-avances.md` section 2), noms affichés — vide
/// si l'Occultiste n'est pas dans le build ou que son quota
/// d'invocations à son niveau final est nul.
 final  List<String> _warlockInvocationChoices;
/// Invocations occultistes choisies à `InvocationsStepScreen` (Groupe
/// B, ticket Project #7 PR 5/6,
/// `docs/spec-choix-classe-avances.md` section 2), noms affichés — vide
/// si l'Occultiste n'est pas dans le build ou que son quota
/// d'invocations à son niveau final est nul.
@override@JsonKey() List<String> get warlockInvocationChoices {
  if (_warlockInvocationChoices is EqualUnmodifiableListView) return _warlockInvocationChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_warlockInvocationChoices);
}

/// Compétences choisies pour l'Expertise du Roublard (niveau >= 6) ET/OU
/// du Barde (niveau >= 3/10) à `ExpertiseStepScreen` (Groupe C, ticket
/// Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 3) —
/// pool PARTAGÉ et EXCLUSIF entre les deux classes, distinct de
/// [expertiseSkillChoices] (niveau 1 du Roublard, déjà résolu plus tôt
/// dans le parcours, jamais réoffert ici). Noms affichés, même décision
/// que [classSkillChoices]. Vide tant qu'aucun déclenchement concerné
/// n'est atteint.
 final  List<String> _expertiseLevelNSkillChoices;
/// Compétences choisies pour l'Expertise du Roublard (niveau >= 6) ET/OU
/// du Barde (niveau >= 3/10) à `ExpertiseStepScreen` (Groupe C, ticket
/// Project #7 PR 5/6, `docs/spec-choix-classe-avances.md` section 3) —
/// pool PARTAGÉ et EXCLUSIF entre les deux classes, distinct de
/// [expertiseSkillChoices] (niveau 1 du Roublard, déjà résolu plus tôt
/// dans le parcours, jamais réoffert ici). Noms affichés, même décision
/// que [classSkillChoices]. Vide tant qu'aucun déclenchement concerné
/// n'est atteint.
@override@JsonKey() List<String> get expertiseLevelNSkillChoices {
  if (_expertiseLevelNSkillChoices is EqualUnmodifiableListView) return _expertiseLevelNSkillChoices;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_expertiseLevelNSkillChoices);
}

/// `true` si l'un des emplacements d'Expertise de [expertiseLevelNSkillChoices]
/// est utilisé sur la maîtrise des outils de voleur plutôt que sur une
/// compétence (RAW 2014 PHB, substitution Roublard uniquement, voir
/// `ExpertiseKnownProgression.allowsThievesToolsSubstitution`) —
/// déclenchement INDÉPENDANT de [expertiseThievesToolsSubstitution]
/// (niveau 1, déjà résolu) : RAW doc Groupe C, "la substitution
/// s'applique aux DEUX déclenchements du Roublard (1 et 6)
/// indépendamment l'un de l'autre". `false` par défaut/tant que rien
/// n'est choisi.
@override@JsonKey() final  bool expertiseLevelNThievesToolsSubstitution;

/// Create a copy of CharacterCreationDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CharacterCreationDraftCopyWith<_CharacterCreationDraft> get copyWith => __$CharacterCreationDraftCopyWithImpl<_CharacterCreationDraft>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CharacterCreationDraft&&(identical(other.edition, edition) || other.edition == edition)&&(identical(other.raceId, raceId) || other.raceId == raceId)&&(identical(other.subraceId, subraceId) || other.subraceId == subraceId)&&(identical(other.raceCustomText, raceCustomText) || other.raceCustomText == raceCustomText)&&(identical(other.lineageId, lineageId) || other.lineageId == lineageId)&&(identical(other.racialSpellcastingAbility, racialSpellcastingAbility) || other.racialSpellcastingAbility == racialSpellcastingAbility)&&(identical(other.classId, classId) || other.classId == classId)&&(identical(other.subclassId, subclassId) || other.subclassId == subclassId)&&(identical(other.backgroundId, backgroundId) || other.backgroundId == backgroundId)&&(identical(other.abilityScoreMethod, abilityScoreMethod) || other.abilityScoreMethod == abilityScoreMethod)&&const DeepCollectionEquality().equals(other._abilityScores, _abilityScores)&&const DeepCollectionEquality().equals(other._racialBonusChoices, _racialBonusChoices)&&const DeepCollectionEquality().equals(other._classSkillChoices, _classSkillChoices)&&const DeepCollectionEquality().equals(other._classToolChoices, _classToolChoices)&&const DeepCollectionEquality().equals(other._backgroundLanguageChoices, _backgroundLanguageChoices)&&const DeepCollectionEquality().equals(other._raceSkillChoices, _raceSkillChoices)&&const DeepCollectionEquality().equals(other._raceToolChoices, _raceToolChoices)&&const DeepCollectionEquality().equals(other._classCantripChoices, _classCantripChoices)&&const DeepCollectionEquality().equals(other._classLevelOneSpellChoices, _classLevelOneSpellChoices)&&(identical(other.equipmentChoiceTab, equipmentChoiceTab) || other.equipmentChoiceTab == equipmentChoiceTab)&&const DeepCollectionEquality().equals(other._purchasedEquipment, _purchasedEquipment)&&(identical(other.classEquipmentOption, classEquipmentOption) || other.classEquipmentOption == classEquipmentOption)&&(identical(other.appearanceText, appearanceText) || other.appearanceText == appearanceText)&&(identical(other.sexe, sexe) || other.sexe == sexe)&&(identical(other.age, age) || other.age == age)&&(identical(other.height, height) || other.height == height)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.eyes, eyes) || other.eyes == eyes)&&(identical(other.skin, skin) || other.skin == skin)&&(identical(other.hair, hair) || other.hair == hair)&&(identical(other.traitsText, traitsText) || other.traitsText == traitsText)&&(identical(other.idealsText, idealsText) || other.idealsText == idealsText)&&(identical(other.bondsText, bondsText) || other.bondsText == bondsText)&&(identical(other.flawsText, flawsText) || other.flawsText == flawsText)&&(identical(other.backstoryText, backstoryText) || other.backstoryText == backstoryText)&&(identical(other.alliesText, alliesText) || other.alliesText == alliesText)&&(identical(other.featuresText, featuresText) || other.featuresText == featuresText)&&(identical(other.treasureText, treasureText) || other.treasureText == treasureText)&&(identical(other.characterName, characterName) || other.characterName == characterName)&&const DeepCollectionEquality().equals(other.portraitBytes, portraitBytes)&&(identical(other.alignmentId, alignmentId) || other.alignmentId == alignmentId)&&(identical(other.classFeatureChoiceValue, classFeatureChoiceValue) || other.classFeatureChoiceValue == classFeatureChoiceValue)&&(identical(other.subclassFeatureChoiceValue, subclassFeatureChoiceValue) || other.subclassFeatureChoiceValue == subclassFeatureChoiceValue)&&const DeepCollectionEquality().equals(other._expertiseSkillChoices, _expertiseSkillChoices)&&(identical(other.expertiseThievesToolsSubstitution, expertiseThievesToolsSubstitution) || other.expertiseThievesToolsSubstitution == expertiseThievesToolsSubstitution)&&(identical(other.totalLevel, totalLevel) || other.totalLevel == totalLevel)&&(identical(other.primaryClassLevel, primaryClassLevel) || other.primaryClassLevel == primaryClassLevel)&&const DeepCollectionEquality().equals(other._additionalClasses, _additionalClasses)&&const DeepCollectionEquality().equals(other._multiclassSpellSelections, _multiclassSpellSelections)&&(identical(other.warlockPactKey, warlockPactKey) || other.warlockPactKey == warlockPactKey)&&const DeepCollectionEquality().equals(other._warlockPactCantrips, _warlockPactCantrips)&&const DeepCollectionEquality().equals(other._asiCardSelections, _asiCardSelections)&&const DeepCollectionEquality().equals(other._classFeatureOptionChoices, _classFeatureOptionChoices)&&const DeepCollectionEquality().equals(other._warlockInvocationChoices, _warlockInvocationChoices)&&const DeepCollectionEquality().equals(other._expertiseLevelNSkillChoices, _expertiseLevelNSkillChoices)&&(identical(other.expertiseLevelNThievesToolsSubstitution, expertiseLevelNThievesToolsSubstitution) || other.expertiseLevelNThievesToolsSubstitution == expertiseLevelNThievesToolsSubstitution));
}


@override
int get hashCode => Object.hashAll([runtimeType,edition,raceId,subraceId,raceCustomText,lineageId,racialSpellcastingAbility,classId,subclassId,backgroundId,abilityScoreMethod,const DeepCollectionEquality().hash(_abilityScores),const DeepCollectionEquality().hash(_racialBonusChoices),const DeepCollectionEquality().hash(_classSkillChoices),const DeepCollectionEquality().hash(_classToolChoices),const DeepCollectionEquality().hash(_backgroundLanguageChoices),const DeepCollectionEquality().hash(_raceSkillChoices),const DeepCollectionEquality().hash(_raceToolChoices),const DeepCollectionEquality().hash(_classCantripChoices),const DeepCollectionEquality().hash(_classLevelOneSpellChoices),equipmentChoiceTab,const DeepCollectionEquality().hash(_purchasedEquipment),classEquipmentOption,appearanceText,sexe,age,height,weight,eyes,skin,hair,traitsText,idealsText,bondsText,flawsText,backstoryText,alliesText,featuresText,treasureText,characterName,const DeepCollectionEquality().hash(portraitBytes),alignmentId,classFeatureChoiceValue,subclassFeatureChoiceValue,const DeepCollectionEquality().hash(_expertiseSkillChoices),expertiseThievesToolsSubstitution,totalLevel,primaryClassLevel,const DeepCollectionEquality().hash(_additionalClasses),const DeepCollectionEquality().hash(_multiclassSpellSelections),warlockPactKey,const DeepCollectionEquality().hash(_warlockPactCantrips),const DeepCollectionEquality().hash(_asiCardSelections),const DeepCollectionEquality().hash(_classFeatureOptionChoices),const DeepCollectionEquality().hash(_warlockInvocationChoices),const DeepCollectionEquality().hash(_expertiseLevelNSkillChoices),expertiseLevelNThievesToolsSubstitution]);

@override
String toString() {
  return 'CharacterCreationDraft(edition: $edition, raceId: $raceId, subraceId: $subraceId, raceCustomText: $raceCustomText, lineageId: $lineageId, racialSpellcastingAbility: $racialSpellcastingAbility, classId: $classId, subclassId: $subclassId, backgroundId: $backgroundId, abilityScoreMethod: $abilityScoreMethod, abilityScores: $abilityScores, racialBonusChoices: $racialBonusChoices, classSkillChoices: $classSkillChoices, classToolChoices: $classToolChoices, backgroundLanguageChoices: $backgroundLanguageChoices, raceSkillChoices: $raceSkillChoices, raceToolChoices: $raceToolChoices, classCantripChoices: $classCantripChoices, classLevelOneSpellChoices: $classLevelOneSpellChoices, equipmentChoiceTab: $equipmentChoiceTab, purchasedEquipment: $purchasedEquipment, classEquipmentOption: $classEquipmentOption, appearanceText: $appearanceText, sexe: $sexe, age: $age, height: $height, weight: $weight, eyes: $eyes, skin: $skin, hair: $hair, traitsText: $traitsText, idealsText: $idealsText, bondsText: $bondsText, flawsText: $flawsText, backstoryText: $backstoryText, alliesText: $alliesText, featuresText: $featuresText, treasureText: $treasureText, characterName: $characterName, portraitBytes: $portraitBytes, alignmentId: $alignmentId, classFeatureChoiceValue: $classFeatureChoiceValue, subclassFeatureChoiceValue: $subclassFeatureChoiceValue, expertiseSkillChoices: $expertiseSkillChoices, expertiseThievesToolsSubstitution: $expertiseThievesToolsSubstitution, totalLevel: $totalLevel, primaryClassLevel: $primaryClassLevel, additionalClasses: $additionalClasses, multiclassSpellSelections: $multiclassSpellSelections, warlockPactKey: $warlockPactKey, warlockPactCantrips: $warlockPactCantrips, asiCardSelections: $asiCardSelections, classFeatureOptionChoices: $classFeatureOptionChoices, warlockInvocationChoices: $warlockInvocationChoices, expertiseLevelNSkillChoices: $expertiseLevelNSkillChoices, expertiseLevelNThievesToolsSubstitution: $expertiseLevelNThievesToolsSubstitution)';
}


}

/// @nodoc
abstract mixin class _$CharacterCreationDraftCopyWith<$Res> implements $CharacterCreationDraftCopyWith<$Res> {
  factory _$CharacterCreationDraftCopyWith(_CharacterCreationDraft value, $Res Function(_CharacterCreationDraft) _then) = __$CharacterCreationDraftCopyWithImpl;
@override @useResult
$Res call({
 String edition, int? raceId, int? subraceId, String? raceCustomText, int? lineageId, String? racialSpellcastingAbility, int? classId, int? subclassId, int? backgroundId, AbilityScoreMethod? abilityScoreMethod, Map<String, int>? abilityScores, Map<String, int> racialBonusChoices, List<String> classSkillChoices, List<String> classToolChoices, List<String> backgroundLanguageChoices, List<String> raceSkillChoices, List<String> raceToolChoices, List<String> classCantripChoices, List<String> classLevelOneSpellChoices, EquipmentChoiceTab? equipmentChoiceTab, Map<String, int> purchasedEquipment, String? classEquipmentOption, String? appearanceText, String? sexe, String? age, String? height, String? weight, String? eyes, String? skin, String? hair, String? traitsText, String? idealsText, String? bondsText, String? flawsText, String? backstoryText, String? alliesText, String? featuresText, String? treasureText, String? characterName, Uint8List? portraitBytes, int? alignmentId, String? classFeatureChoiceValue, String? subclassFeatureChoiceValue, List<String> expertiseSkillChoices, bool expertiseThievesToolsSubstitution, int totalLevel, int primaryClassLevel, List<ClassLevelEntry> additionalClasses, Map<int, ClassSpellSelection> multiclassSpellSelections, String? warlockPactKey, List<String> warlockPactCantrips, Map<String, AsiCardSelection> asiCardSelections, Map<int, List<String>> classFeatureOptionChoices, List<String> warlockInvocationChoices, List<String> expertiseLevelNSkillChoices, bool expertiseLevelNThievesToolsSubstitution
});




}
/// @nodoc
class __$CharacterCreationDraftCopyWithImpl<$Res>
    implements _$CharacterCreationDraftCopyWith<$Res> {
  __$CharacterCreationDraftCopyWithImpl(this._self, this._then);

  final _CharacterCreationDraft _self;
  final $Res Function(_CharacterCreationDraft) _then;

/// Create a copy of CharacterCreationDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? edition = null,Object? raceId = freezed,Object? subraceId = freezed,Object? raceCustomText = freezed,Object? lineageId = freezed,Object? racialSpellcastingAbility = freezed,Object? classId = freezed,Object? subclassId = freezed,Object? backgroundId = freezed,Object? abilityScoreMethod = freezed,Object? abilityScores = freezed,Object? racialBonusChoices = null,Object? classSkillChoices = null,Object? classToolChoices = null,Object? backgroundLanguageChoices = null,Object? raceSkillChoices = null,Object? raceToolChoices = null,Object? classCantripChoices = null,Object? classLevelOneSpellChoices = null,Object? equipmentChoiceTab = freezed,Object? purchasedEquipment = null,Object? classEquipmentOption = freezed,Object? appearanceText = freezed,Object? sexe = freezed,Object? age = freezed,Object? height = freezed,Object? weight = freezed,Object? eyes = freezed,Object? skin = freezed,Object? hair = freezed,Object? traitsText = freezed,Object? idealsText = freezed,Object? bondsText = freezed,Object? flawsText = freezed,Object? backstoryText = freezed,Object? alliesText = freezed,Object? featuresText = freezed,Object? treasureText = freezed,Object? characterName = freezed,Object? portraitBytes = freezed,Object? alignmentId = freezed,Object? classFeatureChoiceValue = freezed,Object? subclassFeatureChoiceValue = freezed,Object? expertiseSkillChoices = null,Object? expertiseThievesToolsSubstitution = null,Object? totalLevel = null,Object? primaryClassLevel = null,Object? additionalClasses = null,Object? multiclassSpellSelections = null,Object? warlockPactKey = freezed,Object? warlockPactCantrips = null,Object? asiCardSelections = null,Object? classFeatureOptionChoices = null,Object? warlockInvocationChoices = null,Object? expertiseLevelNSkillChoices = null,Object? expertiseLevelNThievesToolsSubstitution = null,}) {
  return _then(_CharacterCreationDraft(
edition: null == edition ? _self.edition : edition // ignore: cast_nullable_to_non_nullable
as String,raceId: freezed == raceId ? _self.raceId : raceId // ignore: cast_nullable_to_non_nullable
as int?,subraceId: freezed == subraceId ? _self.subraceId : subraceId // ignore: cast_nullable_to_non_nullable
as int?,raceCustomText: freezed == raceCustomText ? _self.raceCustomText : raceCustomText // ignore: cast_nullable_to_non_nullable
as String?,lineageId: freezed == lineageId ? _self.lineageId : lineageId // ignore: cast_nullable_to_non_nullable
as int?,racialSpellcastingAbility: freezed == racialSpellcastingAbility ? _self.racialSpellcastingAbility : racialSpellcastingAbility // ignore: cast_nullable_to_non_nullable
as String?,classId: freezed == classId ? _self.classId : classId // ignore: cast_nullable_to_non_nullable
as int?,subclassId: freezed == subclassId ? _self.subclassId : subclassId // ignore: cast_nullable_to_non_nullable
as int?,backgroundId: freezed == backgroundId ? _self.backgroundId : backgroundId // ignore: cast_nullable_to_non_nullable
as int?,abilityScoreMethod: freezed == abilityScoreMethod ? _self.abilityScoreMethod : abilityScoreMethod // ignore: cast_nullable_to_non_nullable
as AbilityScoreMethod?,abilityScores: freezed == abilityScores ? _self._abilityScores : abilityScores // ignore: cast_nullable_to_non_nullable
as Map<String, int>?,racialBonusChoices: null == racialBonusChoices ? _self._racialBonusChoices : racialBonusChoices // ignore: cast_nullable_to_non_nullable
as Map<String, int>,classSkillChoices: null == classSkillChoices ? _self._classSkillChoices : classSkillChoices // ignore: cast_nullable_to_non_nullable
as List<String>,classToolChoices: null == classToolChoices ? _self._classToolChoices : classToolChoices // ignore: cast_nullable_to_non_nullable
as List<String>,backgroundLanguageChoices: null == backgroundLanguageChoices ? _self._backgroundLanguageChoices : backgroundLanguageChoices // ignore: cast_nullable_to_non_nullable
as List<String>,raceSkillChoices: null == raceSkillChoices ? _self._raceSkillChoices : raceSkillChoices // ignore: cast_nullable_to_non_nullable
as List<String>,raceToolChoices: null == raceToolChoices ? _self._raceToolChoices : raceToolChoices // ignore: cast_nullable_to_non_nullable
as List<String>,classCantripChoices: null == classCantripChoices ? _self._classCantripChoices : classCantripChoices // ignore: cast_nullable_to_non_nullable
as List<String>,classLevelOneSpellChoices: null == classLevelOneSpellChoices ? _self._classLevelOneSpellChoices : classLevelOneSpellChoices // ignore: cast_nullable_to_non_nullable
as List<String>,equipmentChoiceTab: freezed == equipmentChoiceTab ? _self.equipmentChoiceTab : equipmentChoiceTab // ignore: cast_nullable_to_non_nullable
as EquipmentChoiceTab?,purchasedEquipment: null == purchasedEquipment ? _self._purchasedEquipment : purchasedEquipment // ignore: cast_nullable_to_non_nullable
as Map<String, int>,classEquipmentOption: freezed == classEquipmentOption ? _self.classEquipmentOption : classEquipmentOption // ignore: cast_nullable_to_non_nullable
as String?,appearanceText: freezed == appearanceText ? _self.appearanceText : appearanceText // ignore: cast_nullable_to_non_nullable
as String?,sexe: freezed == sexe ? _self.sexe : sexe // ignore: cast_nullable_to_non_nullable
as String?,age: freezed == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as String?,height: freezed == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String?,weight: freezed == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String?,eyes: freezed == eyes ? _self.eyes : eyes // ignore: cast_nullable_to_non_nullable
as String?,skin: freezed == skin ? _self.skin : skin // ignore: cast_nullable_to_non_nullable
as String?,hair: freezed == hair ? _self.hair : hair // ignore: cast_nullable_to_non_nullable
as String?,traitsText: freezed == traitsText ? _self.traitsText : traitsText // ignore: cast_nullable_to_non_nullable
as String?,idealsText: freezed == idealsText ? _self.idealsText : idealsText // ignore: cast_nullable_to_non_nullable
as String?,bondsText: freezed == bondsText ? _self.bondsText : bondsText // ignore: cast_nullable_to_non_nullable
as String?,flawsText: freezed == flawsText ? _self.flawsText : flawsText // ignore: cast_nullable_to_non_nullable
as String?,backstoryText: freezed == backstoryText ? _self.backstoryText : backstoryText // ignore: cast_nullable_to_non_nullable
as String?,alliesText: freezed == alliesText ? _self.alliesText : alliesText // ignore: cast_nullable_to_non_nullable
as String?,featuresText: freezed == featuresText ? _self.featuresText : featuresText // ignore: cast_nullable_to_non_nullable
as String?,treasureText: freezed == treasureText ? _self.treasureText : treasureText // ignore: cast_nullable_to_non_nullable
as String?,characterName: freezed == characterName ? _self.characterName : characterName // ignore: cast_nullable_to_non_nullable
as String?,portraitBytes: freezed == portraitBytes ? _self.portraitBytes : portraitBytes // ignore: cast_nullable_to_non_nullable
as Uint8List?,alignmentId: freezed == alignmentId ? _self.alignmentId : alignmentId // ignore: cast_nullable_to_non_nullable
as int?,classFeatureChoiceValue: freezed == classFeatureChoiceValue ? _self.classFeatureChoiceValue : classFeatureChoiceValue // ignore: cast_nullable_to_non_nullable
as String?,subclassFeatureChoiceValue: freezed == subclassFeatureChoiceValue ? _self.subclassFeatureChoiceValue : subclassFeatureChoiceValue // ignore: cast_nullable_to_non_nullable
as String?,expertiseSkillChoices: null == expertiseSkillChoices ? _self._expertiseSkillChoices : expertiseSkillChoices // ignore: cast_nullable_to_non_nullable
as List<String>,expertiseThievesToolsSubstitution: null == expertiseThievesToolsSubstitution ? _self.expertiseThievesToolsSubstitution : expertiseThievesToolsSubstitution // ignore: cast_nullable_to_non_nullable
as bool,totalLevel: null == totalLevel ? _self.totalLevel : totalLevel // ignore: cast_nullable_to_non_nullable
as int,primaryClassLevel: null == primaryClassLevel ? _self.primaryClassLevel : primaryClassLevel // ignore: cast_nullable_to_non_nullable
as int,additionalClasses: null == additionalClasses ? _self._additionalClasses : additionalClasses // ignore: cast_nullable_to_non_nullable
as List<ClassLevelEntry>,multiclassSpellSelections: null == multiclassSpellSelections ? _self._multiclassSpellSelections : multiclassSpellSelections // ignore: cast_nullable_to_non_nullable
as Map<int, ClassSpellSelection>,warlockPactKey: freezed == warlockPactKey ? _self.warlockPactKey : warlockPactKey // ignore: cast_nullable_to_non_nullable
as String?,warlockPactCantrips: null == warlockPactCantrips ? _self._warlockPactCantrips : warlockPactCantrips // ignore: cast_nullable_to_non_nullable
as List<String>,asiCardSelections: null == asiCardSelections ? _self._asiCardSelections : asiCardSelections // ignore: cast_nullable_to_non_nullable
as Map<String, AsiCardSelection>,classFeatureOptionChoices: null == classFeatureOptionChoices ? _self._classFeatureOptionChoices : classFeatureOptionChoices // ignore: cast_nullable_to_non_nullable
as Map<int, List<String>>,warlockInvocationChoices: null == warlockInvocationChoices ? _self._warlockInvocationChoices : warlockInvocationChoices // ignore: cast_nullable_to_non_nullable
as List<String>,expertiseLevelNSkillChoices: null == expertiseLevelNSkillChoices ? _self._expertiseLevelNSkillChoices : expertiseLevelNSkillChoices // ignore: cast_nullable_to_non_nullable
as List<String>,expertiseLevelNThievesToolsSubstitution: null == expertiseLevelNThievesToolsSubstitution ? _self.expertiseLevelNThievesToolsSubstitution : expertiseLevelNThievesToolsSubstitution // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
