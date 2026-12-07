# Spec : choix de classe/sous-classe gagnés à un niveau de classe > 1 (9 mécaniques)

Rédigée par `direction-artistique`. Ticket Project #7 « Créer des personnages de niveau
supérieur à 1 (assistant de création) », PR 5/6 — dernière PR de ce chantier. Référence RAW
complète : `docs/regles-choix-classe-avances.md` (agent `regles-dnd`). Complète
`docs/spec-creation-niveau-n.md` (PR 1/6 à 4/6, déjà actée, non rediscutée ici) : même édition
2014 uniquement, même principe « un seul écran récapitulatif par mécanique, jamais un écran par
palier RAW intermédiaire » (section 0 de la RAW doc, section 2 de l'inventaire).

## 0. Constat de lecture de code

- Les 6 mécaniques du Groupe A (Manœuvres/Tirs arcaniques/Runes/Disciplines élémentaires/
  Métamagie/Infusions) sont **déjà entièrement câblées côté montée de niveau**
  (`lib/features/characters/presentation/level_up_screen.dart`, méthodes `_build*Step` +
  tuiles `_maneuverTile`/`_arcaneShotTile`/`_runeTile`/`_elementalDisciplineTile`/
  `_metamagicTile`/`_infusionTile`) avec un vocabulaire visuel **strictement identique** d'une
  mécanique à l'autre : `CheckableOptionTile` + `AccentIconBadge(index, icon, color)` +
  `_QuotaBadge` (« X / Y ») + `showFeatInfoPanel` sur le bouton ⓘ + état vide dédié + pied
  Retour/Suivant actif seulement au quota atteint. Seuls changent : l'icône, la couleur
  d'accent, le texte du titre de section, et la source du catalogue. Table de reprise exacte :

  | Mécanique | Icône | Couleur d'accent | Sous-titre de tuile |
  |---|---|---|---|
  | Manœuvres | `Icons.shield_moon` | `AppColors.accentBlue` | description |
  | Tirs arcaniques | `Icons.gps_fixed` | `AppColors.accentBrick` | description |
  | Runes | `Icons.font_download` | `AppColors.accentTeal` | description |
  | Disciplines élémentaires | `Icons.whatshot` | `AppColors.accentBrick` | description |
  | Métamagie | `Icons.auto_fix_high` | `AppColors.accentViolet` | description + coût si renseigné |
  | Infusions | `Icons.science` | `AppColors.accentViolet` | description + prérequis de support d'objet si renseigné (texte informatif uniquement, jamais un widget de sélection d'objet — confirmé : aucune notion d'« objet infusé » n'existe dans le modèle d'inventaire de l'app, `infusions_known_progression.dart` doc de classe) |
  | Invocations | `Icons.remove_red_eye` | `AppColors.accentViolet` | prérequis (texte RAW) ou raison d'inéligibilité |
  | Expertise | `Icons.star` (+ `Icons.construction` pour la substitution outils de voleur) | `AppColors.accentViolet` | aucun |

  **Réutilisation de couleur d'accent déjà acceptée dans le code existant** (commentaire de
  `level_up_screen.dart` sur `_elementalDisciplineTile` : « accentBrick choisi faute de couleur
  dédiée ») : pas une nouvelle décision, juste une confirmation que la même économie de 4
  couleurs d'accent (bleu/brique/sarcelle/violet, `10-design-system.md`) suffit pour les 9
  mécaniques transposées — aucune mécanique du Groupe A/B/C ne cohabite jamais à l'écran avec
  une autre partageant sa couleur (chaque classe ne déclenche jamais deux de ces 9 mécaniques
  à la fois).
- `lib/features/character_creation/presentation/multiclass_choice_loop_screen.dart` (PR 2/6)
  est le patron exact à reproduire pour une boucle « plusieurs itérations, un écran chacune,
  écriture immédiate dans le brouillon, pied Retour qui décrémente l'index de boucle avant de
  dépiler la route » — avec son header dupliqué (`_Header` privé, bandeau bois +
  `StepProgressBar` + `ClassProgressBadge` optionnel sous la barre) et son
  redirection-silencieuse-si-liste-vide (`addPostFrameCallback`).
- `asi_step_screen.dart` (PR 3/6) est le patron exact pour un écran « toutes les cartes
  affichées simultanément, pas de pagination » — **non retenu pour les 9 mécaniques de cette
  PR** : contrairement aux ASI (plusieurs occurrences indépendantes de la MÊME nature), les 6
  mécaniques du Groupe A sont de natures DIFFÉRENTES (catalogues différents, quotas différents)
  — le gabarit boucle (une itération = un écran) reste donc plus adapté et plus proche du
  vocabulaire déjà établi en montée de niveau (un écran par mécanique, jamais fusionnées).
- `multiclass_spells_step_view.dart` (PR 2/6) confirme le mécanisme « second écran de
  continuation, pas de nouvelle étape numérotée, mais qui lui-même contient une boucle interne
  » — c'est ce même mécanisme (continuation + boucle interne) qui sert de patron pour le
  nouvel écran du Groupe A (continuation de l'étape 4) : la boucle d'itérations vit ENTIÈREMENT
  dans un seul écran statefull, pas une route par itération.
- `_QuotaBadge`/`_SectionHeader` : motif dupliqué par fichier, déjà la convention de ce module
  (voir `docs/spec-creation-niveau-n.md` section 12 et les definitions dupliquées dans
  `spells_step_screen.dart`/`skills_and_tools_step_screen.dart`/`class_choice_step_screen.dart`/
  `equipment_step_screen.dart`) — les 3 nouveaux écrans de cette PR dupliquent, eux aussi, leur
  propre `_SectionHeader`/`_QuotaBadge`/`_EmptyState`/`_ErrorState`/`_Header` privés, jamais de
  nouveau composant partagé sauf mention contraire explicite ci-dessous.
- Mapping canonique path ↔ écran ↔ `currentStep` affiché (vérifié dans
  `lib/core/router/app_router.dart`, les noms de route ne correspondent PAS 1:1 au numéro
  affiché, c'est normal, historique) :

  | `currentStep` affiché | Écran | Route canonique |
  |---|---|---|
  | 1 | `EditionStepScreen` | `/characters/new/edition` |
  | 2 | `RaceStepScreen` (+ `subrace`/`lineage`, 2ᵉ écrans) | `/characters/new` |
  | 3 | `ClassStepScreen` (+ `subclass`/`class-choice`, 2ᵉ écrans, niveau 1 seulement) | `/characters/new/step-2` |
  | 4 | `LevelStepScreen` (+ `level/add-class`, `level/class-choices` = `MulticlassChoiceLoopScreen`, 2ᵉ/3ᵉ écrans) | `/characters/new/level` |
  | 5 | `BackgroundStepScreen` | `/characters/new/step-3` |
  | 6 | `AbilityScoreStepScreen` (+ `asi`, 2ᵉ écran) | `/characters/new/step-4` |
  | 7 | `SkillsAndToolsStepScreen` (+ `class-choice`, niveau 1 Roublard) | `/characters/new/step-5` |
  | 8 | `SpellsStepScreen` (corps interne `MulticlassSpellsStepView` si niveau > 1) | `/characters/new/step-6` |
  | 9 | `EquipmentStepScreen` | `/characters/new/step-7` |
  | 10 | `AppearanceAndBackstoryStepScreen` | `/characters/new/step-8` |
  | 11 | `SummaryStepScreen` | `/characters/new/step-9` |

  `_totalSteps` reste **11** pour les 3 nouveaux écrans de cette PR — aucun n'est une étape
  numérotée à part, tous sont des écrans de continuation (même convention que `AsiStepScreen`/
  `AddClassStepScreen`/`MulticlassChoiceLoopScreen`).

## 1. Groupe A — écran générique en boucle `ClassFeatureChoiceLoopScreen`

**Décision : un seul type d'écran, une boucle, 6 mécaniques interchangeables dans son corps**
(pas 6 écrans séparés, pas de particularité visuelle pour les Infusions malgré la suggestion de
contrainte « objet » — déjà réfutée au point 0 : c'est un texte informatif, pas un widget
distinct).

### Position dans le parcours
**3ᵉ écran de l'étape 4 « Niveau »**, poussé par `MulticlassChoiceLoopScreen` à la place de
`/characters/new/step-3` quand au moins une des 6 mécaniques du Groupe A est déclenchée par au
moins une classe du build — sinon `MulticlassChoiceLoopScreen` continue de pousser directement
`/characters/new/step-3` comme aujourd'hui (zéro changement pour un build sans Guerrier
Maître de guerre/Archer arcanique/Chevalier runique, sans Moine Voie des quatre éléments, sans
Ensorceleur niveau ≥ 10, sans Artificier niveau ≥ 2). Nouvelle route proposée :
`/characters/new/level/class-features`.

Pourquoi cette position (confirmée par la RAW doc section 3 « points à signaler ») : ces 6
mécaniques n'ont **aucune dépendance** au-delà de « la sous-classe concernée doit déjà être
choisie » — déjà garanti à la sortie de `MulticlassChoiceLoopScreen` (qui résout sous-classe +
choix nommé pour TOUTES les classes du build, seuil quel qu'il soit). Aucune des étapes
suivantes (Historique, Caractéristiques, Compétences, Sorts…) n'a besoin d'être passée avant.

`currentStep` affiché : **4** (inchangé), `_totalSteps` : **11** (inchangé) — même mécanisme
que `MulticlassChoiceLoopScreen` lui-même : titre de bandeau qui change à chaque itération
(« 4. Manœuvres », « 4. Métamagie »...), `StepProgressBar` identique au reste de l'étape 4.

### Ordre des itérations
**Ordre de build, pas ordre de mécanique** : classe de départ d'abord, puis
`draft.additionalClasses` dans leur ordre d'ajout — exactement la même convention que
`MulticlassChoiceLoopPlanner`/`MulticlassSpellcastingLoopPlanner` (jamais un ordre basé sur le
type de mécanique, RAW doc section 3 confirmant qu'aucun ordre n'est imposé entre les 6). Une
classe du build déclenche au plus UNE itération de ce groupe (chaque classe n'a jamais deux de
ces 6 mécaniques simultanément).

### Gabarit unique (une itération = un écran)
Réutilise **intégralement** `_Header` privé dupliqué (bandeau bois + titre + `StepProgressBar`
+ `ClassProgressBadge` optionnel), exactement copié de `MulticlassChoiceLoopScreen._Header`.

- Titre de bandeau : nom de la mécanique seul (« Manœuvres », « Tirs arcaniques », « Runes »,
  « Disciplines élémentaires », « Métamagie », « Infusions ») — jamais « Choix de classe »
  générique.
- `ClassProgressBadge(index, total, className, classLevel)` — **affiché uniquement si
  `total > 1`** (même règle que partout ailleurs dans ce chantier). `total` = nombre total
  d'itérations du Groupe A dans ce build (toutes mécaniques confondues), pas seulement celles
  de la même mécanique.
- Corps (`CreationStepBody`, `top` = instruction optionnelle si pertinent, `items` = liste) :
  - `_SectionHeader` (titre de section « {MÉCANIQUE AU PLURIEL} CONNU(E)S », `font.body`
    13/800 `textSecondary` majuscules) + `_QuotaBadge` (« {sélectionné} / {quota} ») à droite,
    motif dupliqué exact de `spells_step_screen.dart::_SectionHeader`/`_QuotaBadge`.
  - Liste de `CheckableOptionTile` (une par option du catalogue filtré, déjà moins les options
    déjà connues côté montée de niveau — ici directement « toutes les options du catalogue
    jusqu'au niveau final », RAW doc section 1 : `table[N]` en une fois, jamais de delta
    intermédiaire) : `title` = nom, `subtitle` = description (+ prérequis/coût informatif pour
    Infusions/Métamagie, EXACTEMENT comme en montée de niveau), `leading` =
    `AccentIconBadge(index, icon, color)` (table du point 0), `checked` = sélectionné, `onInfo`
    = `showFeatInfoPanel(context, name:, description:, prerequisiteText:)`, `enabled` = non
    verrouillé par quota (`SpellsStepSelection.isChoiceLocked`, déjà générique sur
    `List<String>`+quota, réutilisable sans changement).
  - Liste vide : `_EmptyState` dupliqué (icône neutre + message, même gabarit que
    `equipment_step_screen.dart::_EmptyState`) — ne devrait arriver que si le catalogue est
    entièrement épuisé par le quota RAW (improbable à N=20 mais défensif).
  - **Jamais de section « Échange »** (contrairement à `_buildInfusionsStep`/
    `_buildMetamagicStep` en montée de niveau) : la RAW doc section 4 l'interdit explicitement
    pour la création directe — ne pas porter `_infusionSwap*`/`_metamagicSwap*` dans ce nouvel
    écran.
- Pied : `SecondaryButton` « Retour » (décrémente l'index de boucle, ou dépile la route si
  `index == 0`) + `PrimaryButton` « Suivant » actif dès `sélectionné == quota` +
  `DraftAutosaveFooter` — motif exact de `MulticlassChoiceLoopScreen`.
- Bouton Aide : réutilise `CreationStepHelp.classStep` (même contenu d'aide que
  `MulticlassChoiceLoopScreen`, pas de nouveau contenu d'aide à rédiger pour cette PR — simple
  décision de réutilisation, pas une obligation RAW).

### États secondaires
Chargement/erreur : `CreationStatusBody` + `_ErrorState` dupliqué, identiques à
`MulticlassChoiceLoopScreen` (`CircularProgressIndicator(color: AppColors.woodMedium)`,
`Icon(Icons.error_outline, size: 48, color: AppColors.accentBrick)` + `SecondaryButton`
« Réessayer »). Liste d'itérations vide (aucune des 6 mécaniques déclenchée) : redirection
silencieuse avant la première peinture (`addPostFrameCallback`), même convention que
`MulticlassChoiceLoopScreen`/`AsiStepScreen`.

## 2. Groupe B — écran dédié `InvocationsStepScreen`

**Décision : écran séparé, jamais fusionné avec le Groupe A** (catalogue de nature différente —
table `invocations` dédiée, pas `class_options` — et dépendance d'ordre spécifique au Pacte,
RAW doc section « Groupe B »).

### Position dans le parcours
**2ᵉ écran de continuation de l'étape 8 « Sorts »**, poussé par `MulticlassSpellsStepView`
(interne à `SpellsStepScreen`) juste APRÈS que sa boucle interne (classes lanceuses +
Occultiste/Pacte en dernière itération) soit terminée — donc strictement après la résolution du
Pacte, conformément à la dépendance d'ordre déjà actée (RAW doc section « Groupe B » : « le
filtre sur pacte choisi suppose que le Pacte Boon est déjà résolu avant cette étape »). Affiché
uniquement si l'Occultiste est dans le build ET que son quota d'invocations à ce niveau est > 0
(RAW doc table B1 : jamais avant le niveau 2 d'Occultiste).

Route proposée : `/characters/new/step-6/invocations` (sibling de la route `step-6`, même
préfixage que `/characters/new/level/add-class` sous `/characters/new/level`). `_submit` de
`MulticlassSpellsStepView` pousse cette route à la place de `/characters/new/step-7` quand la
condition ci-dessus est vraie ; sinon comportement inchangé.

`currentStep` affiché : **8** (inchangé, continuation — même principe que `AsiStepScreen` pour
l'étape 6). Titre de bandeau : « Invocations ».

### Jamais de `ClassProgressBadge`
Un seul build ne peut jamais contenir deux fois la classe Occultiste : cet écran n'a donc
**jamais plus d'une itération possible** — ne jamais afficher `ClassProgressBadge` ici (ce
n'est même pas une boucle, un seul passage, pas de paramètre `index`/`total` à calculer).

### Gabarit
Transposition directe de `_buildInvocationsStep` (montée de niveau) en parchemin, même
composition que le Groupe A (section 1) : `_SectionHeader`/`_QuotaBadge` dupliqués
(« INVOCATIONS CONNUES » + badge « X / Y »), liste de `CheckableOptionTile` (icône
`Icons.remove_red_eye`, couleur `AppColors.accentViolet`, sous-titre = prérequis RAW si éligible
sinon raison d'inéligibilité — réutilise `LevelUpInvocationOption.eligibilityFor` tel quel,
déjà généralisable puisqu'il prend des paramètres bruts `warlockLevel`/`knownPact`/
`knownCantripSpellIds`, aucune dépendance à l'état de montée de niveau), `_EmptyState` si
catalogue épuisé, pied Retour/Suivant identique au Groupe A. Bouton Aide : réutilise
`CreationStepHelp.spells` (contenu existant de l'étape Sorts, pas de nouveau contenu à
rédiger).

## 3. Groupe C — écran fusionné `ExpertiseStepScreen`

**Décision tranchée (point 3 de la tâche) : UN SEUL écran « Expertise »**, pas deux itérations
distinctes de la boucle du Groupe A ou d'une boucle dédiée. Raison : le pool de compétences est
**partagé et exclusif** entre les deux déclenchements (RAW doc section Groupe C, confirmé) —
scinder en deux écrans obligerait à faire disparaître dynamiquement, dans l'écran B, une
compétence tout juste choisie dans l'écran A, ce qui est plus fragile visuellement (risque de
« saut » de liste pendant la frappe, contraire au principe « jamais d'état invalide affichable »
de `docs/spec-creation-niveau-n.md` section 7) qu'un seul écran avec un seul quota combiné.

### Position dans le parcours
**2ᵉ écran de continuation de l'étape 7 « Compétences et outils »**, poussé par
`SkillsAndToolsStepScreen._submit` **après** l'éventuel détour niveau 1 du Roublard
(`/characters/new/class-choice`, écran existant, inchangé) — donc, dans l'ordre : Compétences et
outils → (si Roublard niveau 1 : Expertise niveau 1, écran existant) → **Expertise niveau >1
(ce nouvel écran, si Roublard ≥ 6 ou Barde ≥ 3)** → Sorts/Équipement comme aujourd'hui.
Nécessaire : toutes les maîtrises de compétences (classe/race/historique, TOUTES les classes du
build) doivent être résolues avant ce calcul — déjà garanti à ce point du parcours (étape 7
couvre l'intégralité du build, pas une boucle par classe, vérifié par la structure actuelle de
`SkillsAndToolsStepScreen`).

Route proposée : `/characters/new/step-5/expertise` (sibling de `step-5`). `currentStep`
affiché : **7** (inchangé, continuation). Titre de bandeau : « Expertise ».

Affiché uniquement si le quota combiné (Roublard niveau ≥ 6 **et/ou** Barde niveau ≥ 3) est > 0
— sinon sauté silencieusement (comportement identique aux autres étapes conditionnelles de ce
module, ex. Sorts pour une classe non lanceuse).

### Jamais de `ClassProgressBadge`
Ce n'est pas une boucle à plusieurs itérations visuelles : même en multiclasse Roublard/Barde,
**un seul écran, un seul quota affiché**. Ne jamais afficher `ClassProgressBadge`.

### Gabarit
- `_SectionHeader`/`_QuotaBadge` dupliqués : « COMPÉTENCES EN EXPERTISE » + badge
  « {total sélectionné} / {quota combiné} » — quota combiné = somme RAW des deux déclenchements
  concernés (2 si seul Roublard ≥6 OU seul Barde ≥3 avec un seul palier atteint, jusqu'à 4 si
  Barde ≥ 10, jusqu'à 6 si Roublard ≥6 ET Barde ≥10 simultanément — calcul pur, hors périmètre
  visuel, à produire par `dev-flutter` en généralisant `ExpertiseStepSelection`/
  `LevelUpExpertiseOption`).
- Si Roublard atteint un palier concerné dans CETTE étape (niveau ≥ 6) : `CheckableOptionTile`
  de substitution « Maîtrise des outils de voleur » en tête de liste (icône
  `Icons.construction`, couleur `AppColors.accentViolet`), exactement comme
  `_buildExpertiseStep` en montée de niveau — consomme 1 emplacement du quota combiné, qu'il
  provienne ou non du sous-total Roublard (même simplification visuelle que la montée de
  niveau, qui ne distingue pas non plus la provenance de l'emplacement consommé).
- Liste de `CheckableOptionTile` (une par compétence déjà maîtrisée du personnage, TOUTES
  sources, MOINS celles déjà promues en Expertise par le niveau 1 du Roublard déjà résolu plus
  tôt dans le parcours) : icône `Icons.star`, couleur `AppColors.accentViolet`, pas de
  sous-titre (même choix que `_expertiseSkillTile` en montée de niveau — aucune description
  associée à une compétence).
- `_EmptyState` si, de façon défensive, aucune compétence candidate (ne devrait jamais arriver
  en pratique, Roublard/Barde ayant toujours plusieurs compétences maîtrisées à ce stade).
- Pied Retour/Suivant identique aux autres écrans. Bouton Aide : réutilise
  `CreationStepHelp.skillsAndTools` (contenu existant, pas de nouveau contenu à rédiger).

## 4. Mise à jour du récapitulatif final (section 9 de `docs/spec-creation-niveau-n.md`)

Extension de `SummaryStepScreen` (même gabarit tuple `(title, value, stepNumber)` déjà utilisé
par les lignes PR 4/6 — `stepNumber` pointe toujours vers l'ÉTAPE ANCRE, jamais directement vers
l'écran de continuation, exactement comme « Dons & augmentations » pointe vers `stepNumber: 6`
et non vers l'écran `AsiStepScreen` lui-même) :

| Ligne (`title`) | `value` | `stepNumber` | Condition d'affichage |
|---|---|---|---|
| Manœuvres | « {N} manœuvre(s) » | 4 | Guerrier Maître de guerre niveau ≥ 3 dans le build |
| Tirs arcaniques | « {N} tir(s) arcanique(s) » | 4 | Guerrier Archer arcanique niveau ≥ 3 |
| Runes | « {N} rune(s) » | 4 | Guerrier Chevalier runique niveau ≥ 3 |
| Disciplines élémentaires | « {N} discipline(s) » | 4 | Moine Voie des quatre éléments niveau ≥ 3 |
| Métamagie | « {N} option(s) de métamagie » | 4 | Ensorceleur niveau ≥ 3 |
| Infusions | « {N} infusion(s) » | 4 | Artificier niveau ≥ 2 |
| Invocations | « {N} invocation(s) » | 8 | Occultiste niveau ≥ 2 |
| Expertise | noms des compétences jointes par `, ` (même format que la ligne « Compétences » existante, PAS un simple compte — plus informatif) | 7 | Au moins une compétence en Expertise dans le build, **y compris le niveau 1 du Roublard déjà existant avant cette PR** (actuellement invisible, noyé dans la ligne « Compétences » — cette nouvelle ligne corrige cette omission par cohérence) |

**Décision du chef de projet (07/12/2026) sur le point laissé ouvert par direction-artistique** :
la ligne « Expertise » couvre bien le niveau 1 du Roublard en plus du niveau 6/Barde — adopté
tel que proposé, c'est une amélioration de cohérence raisonnable et à faible risque (lecture
seule, pas de nouvelle logique métier).

Toutes ces lignes suivent le gabarit `_SummaryRow` inchangé (icône crayon de retour à l'étape
ancre, sauf si `stepNumber: -1`) — aucune n'est en lecture seule ici (toutes pointent vers un
écran éditable). Insertion dans la liste `rows` : juste après la ligne « Dons & augmentations »
existante (même bloc `if (editSession == null) ...[`), avant la ligne « Caractéristiques ».

## 5. Composants réutilisés tels quels (aucune modification)

`CreationStepBody`/`CreationStatusBody`, `CheckableOptionTile`, `AccentIconBadge`,
`ClassProgressBadge`, `SecondaryButton`/`PrimaryButton`, `DraftAutosaveFooter`,
`StepProgressBar`, `CreationModeTitle`, `showFeatInfoPanel`, `showStepHelpSheet`,
`SpellsStepSelection.toggle`/`.isChoiceLocked` (déjà générique sur `List<String>` + quota),
`LevelUpInvocationOption.eligibilityFor`, `ExpertiseStepSelection` (à généraliser côté logique
par `dev-flutter`, pas un nouveau composant visuel). Chaque nouvel écran duplique son propre
`_Header`/`_SectionHeader`/`_QuotaBadge`/`_EmptyState`/`_ErrorState` privés, convention déjà en
place dans tout ce module.

## 6. Nouveaux composants

**Aucun nouveau composant partagé, aucun nouveau token.** Les 3 nouveaux écrans
(`ClassFeatureChoiceLoopScreen`, `InvocationsStepScreen`, `ExpertiseStepScreen`) sont des
compositions pures des éléments de la section 5, exactement comme les écrans des PR 1/6 à 4/6.

## 7. Clés `.arb` — reportées (même décision déjà actée, non redemandée)

Chaînes françaises codées en dur, cohérentes avec le reste du module `character_creation`
(aucun écran de ce module n'utilise `AppLocalizations` à ce jour, décision déjà actée section 15
point 5 de `docs/spec-creation-niveau-n.md`, dette D281). Aucune nouvelle clé à créer pour cette
PR.

## 8. États secondaires (rappel, identiques à section 10 de `docs/spec-creation-niveau-n.md`)

Chargement/erreur/vide : mêmes gabarits que le reste du module (`CircularProgressIndicator`
bois, `_ErrorState` avec `Icon(Icons.error_outline)` + « Réessayer », redirection silencieuse si
aucune itération concernée) — aucune nouveauté pour les 3 écrans de cette PR. Hors ligne : même
remarque que section 10, pas spécifique à cette fonctionnalité.

## 9. Accessibilité (rappel)

Aucune nouvelle combinaison de couleur/police hors de celles déjà validées dans ce module
(`textPrimary`/`textSecondary`/`textMuted`/4 couleurs d'accent sur `parchment.card`/
`parchment.bg`). Zones de tap des nouvelles `CheckableOptionTile`/boutons : déjà garanties
44×44 par les composants partagés, rien à vérifier manuellement. Taille de police la plus
petite introduite : 12px (`_QuotaBadge`/`ClassProgressBadge`), au-dessus du plancher 11px.

## 10. Parcours mono-classe : aucune complexité imposée (rappel du principe section 8 de
`docs/spec-creation-niveau-n.md`)

Pour un personnage mono-classe sans aucune des 9 mécaniques concernées (cas majoritaire,
notamment TOUJOURS le cas à niveau 1) : les 3 nouveaux écrans ne sont JAMAIS poussés
(redirections silencieuses), zéro changement visuel perçu. Pour un mono-classe Guerrier niveau
10 Maître de guerre : un seul écran Groupe A, jamais de `ClassProgressBadge` (une seule
itération). Pour un Occultiste niveau 9 mono-classe : Pacte (déjà existant) puis Invocations
(ce nouvel écran), jamais de badge.
