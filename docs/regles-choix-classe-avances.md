# Choix de classe/sous-classe gagnés à un niveau de classe > 1 — inventaire RAW

Produit par l'agent `regles-dnd`, ticket Project #7 « Créer des personnages de niveau
supérieur à 1 », PR 5/6. Édition **2014 uniquement** (décision déjà actée, D280). Sources :
SRD 5.1 CC BY 4.0 pour les 12 classes du socle ; pour l'Artificier (hors SRD, *Tasha's
Cauldron of Everything*), les valeurs déjà adoptées ailleurs dans ce dépôt (D41) sont
reprises sans nouvelle vérification externe — **jamais de citation du texte commercial**,
conformément à la limite de licence déjà actée pour ce projet (étape 2/3 du chantier
licence, `docs/dette-technique.md`).

Convention de confiance : **haute** = SRD 5.1 ou valeur déjà en production dans ce dépôt
(donc déjà auditée) ; **moyenne** = rappel de mémoire non revérifié mot pour mot ; **faible**
= contenu hors SRD sans précédent dans ce dépôt (aucun cas de ce type ici : tout ce qui suit
a déjà un précédent de production).

## Méthode

Catalogue vérifié par lecture de :
- `docs/cahier-des-charges/02-modele-donnees.md` (tables `class_features`, `class_options`,
  `invocations`, `character_class_options`, `character_invocations`).
- Le flux de montée de niveau existant : `lib/features/characters/presentation/level_up_screen.dart`,
  `lib/features/characters/presentation/providers/level_up_provider.dart`,
  `lib/features/characters/domain/level_up_choice_kind.dart`,
  `lib/features/characters/domain/level_up_block_reason.dart`, et les 8 fichiers
  `lib/features/characters/domain/*_known_progression.dart` (une table de progression par
  mécanique — invocations, disciplines élémentaires, manœuvres, tirs arcaniques, runes,
  infusions, métamagie, expertise).
- Le module `character_creation` au complet (`lib/features/character_creation/domain/`,
  `data/character_creation_repository.dart`) pour vérifier, mécanique par mécanique, ce qui
  est DÉJÀ câblé à la création directe (PR 1/6 à 4/6) et ce qui ne l'est pas.
- `docs/spec-creation-niveau-n.md` et `docs/regles-creation-niveau-n.md` (spec déjà produite
  pour ce ticket) : confirmé qu'aucun des deux documents ne couvre les mécaniques listées
  ci-dessous — section 9.6 de `regles-creation-niveau-n.md` se contente de dire que
  `class_features.level`/`subclass_id` se lisent par classe, sans détailler ces choix précis.

Aucune sous-classe non modélisée dans ce dépôt n'est documentée ci-dessous (vérifié : les
seules sous-classes avec un choix progressif de ce type, dans le catalogue réel, sont Maître
de guerre, Archer arcanique et Chevalier runique pour le Guerrier, et Voie des quatre
éléments pour le Moine — aucune autre sous-classe de Guerrier/Moine n'a ce genre de
mécanique, et aucune sous-classe équivalente d'une autre classe du socle n'existe en SRD
5.1 à ma connaissance).

## 0. Ce qui est DÉJÀ couvert par la création directe (PR 1/6 à 4/6) — pour mémoire, hors périmètre de la PR 5/6

Ces choix correspondent pourtant exactement à la définition « choix de classe/sous-classe
à un niveau > 1 » et méritent d'être listés pour qu'ils ne soient pas retravaillés par
erreur :

| Choix | Classe | Niveau de classe | Où c'est déjà câblé |
|---|---|---|---|
| Faveur de pacte (`choice_type = 'pacte'`) | Occultiste | **3** | `character_creation_repository.dart` (commentaire explicite « ticket Project #7 PR 4/6 »), `multiclass_spellcasting_loop_planner.dart`, `multiclass_spells_step_view.dart`. Les 3 pactes (Chaîne/Lame/Grimoire) sont proposés, et pour le Pacte du Grimoire les 3 sorts mineurs du Livre des ombres sont demandés au même écran. |
| Ascendance draconique (`choice_type = 'ancetre_draconique'`) | Ensorceleur (Lignage draconique) | 1 **de la sous-classe**, donc toujours niveau 1 du personnage pour cette classe (disponible dès le niveau 1) | `subclass_feature_choice.dart`/`subclass_feature_choice_block.dart`, mécanisme générique « second choix de niveau 1 de sous-classe », en boucle par classe (RAW doc section 3). |
| Style de combat / Ennemi juré / Expertise (niveau 1 du Roublard) | Guerrier / Rôdeur / Roublard | 1 | `class_choice_rules.dart` + `expertise_step_selection.dart`, en boucle par classe (RAW doc section 3). |
| Sous-classe elle-même | Les 13 classes | selon `available_from_level` | `subclass_step_selection.dart`, en boucle. |

**Ne rien refaire sur ces 4 lignes** — seulement vérifier, pendant le QA de la PR 5/6, que la
boucle « plusieurs classes » ne les casse pas (risque déjà couvert par la spec
`docs/spec-creation-niveau-n.md` section 3).

## 1. Inventaire des trous — classé du risque le plus bas au plus haut

### Groupe A — même patron exact, déjà prouvé 6 fois en montée de niveau (risque bas)

Ces 6 mécaniques partagent STRICTEMENT le même squelette : une table `XxxKnownProgression`
(delta cumulatif par niveau de classe, jamais négatif, jamais de retrait), un catalogue
fermé en base (`class_options`, `option_type = '...'`), filtré par `min_level <=
niveauCible`, moins les options déjà connues. Généraliser à la création directe = calculer
le delta non pas entre deux niveaux consécutifs d'une montée de niveau, mais entre niveau 0
et le niveau final N de la classe (donc directement `table[N]`, sans sommer des deltas
intermédiaires — même principe que pour les sorts, déjà généralisé en PR 1/6-4/6), puis
proposer exactement ce nombre d'options en une seule fois.

| # | Nom exact (FR, étape existante) | Classe / sous-classe | Niveau de 1er gain | Progression (niveaux suivants) | Nature | Déjà modélisé où | Total à niveau 20 |
|---|---|---|---|---|---|---|---|
| A1 | **Manœuvres** | Guerrier, **Maître de guerre** | 3 | +2 aux niveaux 7, 10, 15 | Liste fermée (`class_options`, `option_type='manoeuvre'`, `min_level` ∈ {3,7}) | Montée de niveau SEULEMENT (`maneuvers_known_progression.dart`, `level_up_maneuver_option.dart`, `level_up_maneuver_row_mapper.dart`) — **aucune trace dans `character_creation`** | **9** manœuvres |
| A2 | **Tirs arcaniques** | Guerrier, **Archer arcanique** | 3 | +1 aux niveaux 7, 10, 15, 18 | Liste fermée (`class_options`, `option_type='tir_arcanique'`, tous `min_level=3`) | Montée de niveau SEULEMENT (`arcane_shots_known_progression.dart`) — **aucune trace dans `character_creation`** | **6** tirs arcaniques |
| A3 | **Runes** | Guerrier, **Chevalier runique** | 3 | +1 au niveau 10, puis TOUTES les restantes au niveau 18 (6 au total) | Liste fermée (`class_options`, `option_type='rune'`, `min_level` ∈ {3,7} — le `min_level=7` est un prérequis de 2 runes précises, pas un palier de gain) | Montée de niveau SEULEMENT (`runes_known_progression.dart`) — **aucune trace dans `character_creation`** | **6** runes (= toutes celles du catalogue) |
| A4 | **Disciplines élémentaires** | Moine, **Voie des quatre éléments** | 3 | +1 aux niveaux 6, 11, 17 | Liste fermée (`class_options`, `option_type='discipline_elementaire'`) | Montée de niveau SEULEMENT (`elemental_disciplines_known_progression.dart`) — **aucune trace dans `character_creation`** | **5** disciplines |
| A5 | **Métamagie** | Ensorceleur (aptitude de CLASSE, pas de sous-classe) | 3 | +1 (2→3) au niveau 10, +1 (3→4) au niveau 17 | Liste fermée (`class_options`, `option_type='metamagie'`, `class_id` rempli, 3 lignes `class_features` 3/10/17) | Montée de niveau SEULEMENT (`metamagic_known_progression.dart`) — **aucune trace dans `character_creation`** | **4** options (table 2014 — voir note édition ci-dessous, la table 2024 existe dans le code mais n'est pas utilisable, le projet verrouille 2014) |
| A6 | **Infusions** | Artificier (aptitude de CLASSE, confiance moyenne hors SRD, D41) | 2 | +2 aux niveaux 6, 10, 14, 18 | Liste fermée (`class_options`, `option_type='infusion'`, `class_id` rempli, 1 ligne `class_features` id=1296) | Montée de niveau SEULEMENT (`infusions_known_progression.dart`) — **aucune trace dans `character_creation`** | **12** infusions |

Note importante sur ces 6 : en montée de niveau, Métamagie et Infusions permettent EN PLUS
un « échange » RAW (remplacer une option connue par une autre, à CHAQUE niveau de la classe,
indépendamment des paliers de gain) — Manœuvres/Tirs arcaniques/Runes/Disciplines
élémentaires n'ont PAS cet échange (simplification assumée, documentée dans leurs fichiers
respectifs). **Pour la création directe, cet échange n'a aucune pertinence** : on choisit
directement l'ensemble final de N options connues en une fois, sans recréer d'historique
d'échanges intermédiaires — ne pas porter cette mécanique d'échange dans la PR 5/6.

### Groupe B — même patron, catalogue différent (risque bas, même simplicité)

| # | Nom exact (FR) | Classe | Niveau de 1er gain | Progression | Nature | Déjà modélisé où | Total à niveau 20 |
|---|---|---|---|---|---|---|---|
| B1 | **Invocations** (occultes) | Occultiste (aptitude de CLASSE) | 2 | +1 (2→... en réalité delta irrégulier) aux niveaux 5, 7, 9, 12, 15, 18 — table : 2→2, 5→3, 7→4, 9→5, 12→6, 15→7, 18→8 | Liste fermée, mais table **dédiée** `invocations` (pas `class_options`) + `character_invocations`, filtrée par `invocations.prerequisites` (niveau/pacte) | Montée de niveau SEULEMENT (`invocations_known_progression.dart`, `level_up_invocation_option.dart`) — **aucune trace dans `character_creation`** | **8** invocations |

Seule différence avec le Groupe A : la source du catalogue (`invocations`/`character_invocations`
au lieu de `class_options`/`character_class_options`) et le filtre de prérequis
(`prerequisites->>'text'`/niveau/pacte au lieu de `min_level`). Le filtre sur « pacte choisi »
suppose que le Pacte Boon (section 0 ci-dessus) est déjà résolu avant cette étape — ordre de
dépendance à respecter dans le nouvel écran (même ordre que la montée de niveau existante :
Pacte avant Invocations).

### Groupe C — nature différente : pas de catalogue externe, pool = compétences déjà maîtrisées du personnage (risque moyen)

| # | Nom exact (FR) | Classe | Niveau de 1er gain | Progression | Nature | Déjà modélisé où | Total à niveau 20 |
|---|---|---|---|---|---|---|---|
| C1 | **Expertise** — déclenchement Roublard niveau 6 | Roublard | **6** (le niveau 1 est DÉJÀ couvert, voir section 0) | Fixe : exactement 2 compétences à ce seul déclenchement (pas de 3ᵉ déclenchement) | Pool = compétences déjà `character_skill_proficiencies` du personnage, PAS en Expertise — aucune table catalogue dédiée (RAW : pas de « catalogue » pour l'Expertise) | Montée de niveau SEULEMENT (`expertise_known_progression.dart`, `requiresExpertiseSelection` dans `level_up_provider.dart`) — **aucune trace dans `character_creation`** pour ce déclenchement précis | **2** compétences supplémentaires (en plus des 2 déjà couvertes au niveau 1, pour un Roublard niveau ≥6) |
| C2 | **Expertise** — Barde, les DEUX déclenchements | Barde | **3** | +1 déclenchement au niveau **10** | Même nature que C1 | Montée de niveau SEULEMENT — **aucune trace dans `character_creation`**, y compris le PREMIER déclenchement (contrairement au Roublard, le Barde n'a RIEN de câblé à la création, pas même son niveau 3) | **4** compétences au total (2+2, aux deux déclenchements) si Barde niveau ≥10 |

**Pourquoi risque moyen plutôt que bas** : contrairement au Groupe A/B, le pool de choix
dépend de l'état déjà construit du personnage (quelles compétences sont déjà maîtrisées,
toutes sources confondues — classe, race, historique), donc cette étape doit être placée
APRÈS la résolution complète des maîtrises de compétences dans le nouveau parcours multi-
classe (même contrainte que `ExpertiseStepSelection` l'applique déjà pour le Roublard niveau
1, placé après l'étape « Compétences et outils » — voir sa doc de classe citée dans le
corps de la tâche). Pour un build multiclasse (ex. Roublard 6 / Barde 10), **les deux
déclenchements piochent dans le MÊME pool global** (RAW : l'Expertise n'est pas per-classe,
c'est juste « une compétence déjà maîtrisée, n'importe laquelle ») — à vérifier qu'aucune
compétence déjà promue en Expertise par un déclenchement n'est réoffferte à l'autre
déclenchement dans la même session de création (exclusion cumulative, pas juste par
classe).

**Sous-cas Roublard spécifique à vérifier** : la substitution « maîtrise des outils de
voleur » (RAW 2014 PHB, voir `expertise_known_progression.dart` doc de classe) s'applique
aux DEUX déclenchements du Roublard (1 et 6) indépendamment — si le niveau 6 est généralisé,
cette substitution doit être proposée à CE déclenchement aussi, pas seulement au niveau 1
déjà câblé.

## 2. Récapitulatif — nombre de nouveaux écrans/étapes à boucler pour la PR 5/6

| Mécanique | Nombre de « paliers » à proposer en un seul écran si le personnage est créé directement à son niveau final (pas un écran par palier intermédiaire) |
|---|---|
| Manœuvres (A1) | 1 écran, quota total = table[niveau Guerrier] |
| Tirs arcaniques (A2) | 1 écran, quota total = table[niveau Guerrier] |
| Runes (A3) | 1 écran, quota total = table[niveau Guerrier] |
| Disciplines élémentaires (A4) | 1 écran, quota total = table[niveau Moine] |
| Métamagie (A5) | 1 écran, quota total = table[niveau Ensorceleur] (table 2014 uniquement) |
| Infusions (A6) | 1 écran, quota total = table[niveau Artificier] |
| Invocations (B1) | 1 écran, quota total = table[niveau Occultiste], après le Pacte |
| Expertise Roublard déclenchement 6 (C1) | 1 écran (ou fusionné avec C2), quota = 2, pool cumulatif avec C2 et avec le niveau 1 déjà choisi |
| Expertise Barde (C2) | 1 écran (ou fusionné avec C1), quota = 2 ou 4 selon niveau Barde, même pool cumulatif |

Même principe déjà retenu pour les Dons/ASI (`docs/spec-creation-niveau-n.md` section 4) :
**un seul écran récapitulatif par mécanique**, pas un écran par palier RAW intermédiaire —
cohérent avec la décision déjà actée pour cette fonctionnalité (pas de séquençage
chronologique nécessaire, voir `docs/regles-creation-niveau-n.md` section 0).

## 3. Points à signaler, pas à trancher ici

1. **Édition verrouillée 2014 (D280, déjà actée)** : `MetamagicKnownProgression` et
   `ExpertiseKnownProgression` portent déjà un paramètre `edition` avec une branche `'2024'`
   codée (plus généreuse/précoce). **Ne jamais l'utiliser** pour cette PR : le projet
   verrouille les personnages en 2014 — seule la branche 2014 doit être appelée (`edition:
   '2014'` explicite ou valeur par défaut, à ne pas laisser un futur changement de défaut
   affecter silencieusement cette fonctionnalité).
2. **Multiclassage et maîtrise de compétence « au choix » du Rôdeur/Roublard/Barde**
   (`MulticlassProficiencies`, ex. « Maîtrise d'une compétence au choix (liste du
   Roublard) ») : ceci n'est **pas** dans le périmètre que ce document inventorie (c'est un
   octroi de maîtrise au niveau 1 d'une classe secondaire, pas un choix de niveau > 1), mais
   je le signale car c'est une lacune adjacente et PRÉEXISTANTE (déjà présente dans le flux
   de montée de niveau, pas introduite par ce ticket) : cette phrase n'est **jamais
   résolue en un vrai choix** (`multiclassProficienciesFor`, doc de classe : « jamais
   persistées ni reflétées ailleurs », uniquement un texte informatif affiché une fois). La
   RAW doc de ce ticket (`docs/regles-creation-niveau-n.md` section 9.4) demande explicitement
   de réutiliser ce mécanisme tel quel pour la création directe — donc la PR 5/6 ne
   l'aggrave pas, mais ne la corrige pas non plus. Ni cette PR ni ce document ne tranchent
   s'il faut la corriger un jour ; à consigner séparément dans `docs/dette-technique.md` si
   le chef de projet souhaite la traiter (aucune entrée D existante ne la couvre à ce jour,
   vérifié).
3. **Confiance Artificier (A6, Infusions)** : confiance moyenne, hors SRD (*Tasha's Cauldron
   of Everything*), reprise telle quelle de `infusions_known_progression.dart` — déjà
   acceptée ailleurs dans ce dépôt (D41/D93), pas une nouvelle lecture indépendante de ma
   part. Aucun texte commercial cité ici.
4. **Aucune ambiguïté RAW résiduelle** sur les 8 tables de progression elles-mêmes : toutes
   proviennent de fichiers dont la javadoc affirme déjà une confiance haute (confirmée par un
   audit RAW antérieur de cet agent, pas une nouvelle hypothèse). Si un doute apparaissait
   un jour sur l'une d'elles, il porterait sur le contenu déjà en production (donc une
   régression éventuelle à signaler séparément), pas sur cet inventaire.
5. **Ordre inter-étapes recommandé** (pas un choix produit, une simple dépendance de
   données) : Pacte (Occultiste) → Invocations (B1) ; Compétences/outils → Expertise (C1/C2).
   Les mécaniques du Groupe A (Manœuvres/Tirs arcaniques/Runes/Disciplines élémentaires/
   Métamagie/Infusions) n'ont aucune dépendance d'ordre entre elles ni avec le reste du
   parcours, au-delà de « la sous-classe concernée doit déjà être choisie » (déjà garanti par
   la boucle de sous-classe en amont, section 3 de `docs/spec-creation-niveau-n.md`).

## 4. Ce que cette PR ne doit PAS réintroduire

Aucune des mécaniques d'échange (Métamagie/Infusions) ni aucun garde-fou de « progression
niveau par niveau » (deltas successifs) n'a sa place dans un écran de création directe : tout
doit se résoudre comme pour les Dons/ASI déjà actés — un quota final calculé une fois,
jamais un rejeu des 20 niveaux.
