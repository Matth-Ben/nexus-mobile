# Règles de création d'un personnage de niveau N (1 à 20), mono ou multiclasse

Spec produite par l'agent `regles-dnd`, avant implémentation, pour le ticket Project #7
« Créer des personnages de niveau supérieur à 1 ». Édition **2014 uniquement** (décision
actée). Sources : SRD 5.1 (CC BY 4.0) pour le contenu générique des 12 classes du socle ;
pour l'Artificier (hors SRD, *Tasha's Cauldron of Everything*), les valeurs utilisées sont
celles **déjà adoptées et documentées ailleurs dans ce dépôt** (D41 et fichiers cités), pas
une nouvelle lecture indépendante — confiance notée au cas par cas.

Convention de confiance utilisée dans tout ce document :
- **Haute** : SRD 5.1, ou valeur déjà présente dans le code de production de ce dépôt (donc
  déjà vérifiée par un audit RAW antérieur).
- **Moyenne** : rappelée de mémoire, non vérifiée mot pour mot contre une source primaire —
  recommandé de confirmer avant un report de bug si un joueur signale un écart.
- **Faible** : contenu hors SRD (Artificier) sans précédent dans ce dépôt — signalé
  explicitement, jamais affirmé comme certain.

## 0. Principe général : pas besoin d'un ordre chronologique des N niveaux

Point important pour le calibrage de l'écran : la saisie directe n'a besoin que de
**(a)** un total de niveaux par classe (ex. Guerrier 3 / Roublard 2) et **(b)** la
désignation d'**une seule** classe comme « classe de départ » (`character_classes.is_primary`,
déjà le nom de colonne existant). Aucune mécanique RAW ci-dessous n'a besoin de savoir
« à quel niveau précis du personnage chaque niveau de classe a été pris » — ordre et
chronologie n'affectent ni les PV, ni les emplacements de sorts, ni les dons, ni les
sous-classes, ni les maîtrises. Seule la classe de départ compte, et seulement pour :
le bonus de PV de « niveau 1 du personnage » (section 2), l'équipement de départ et les
maîtrises complètes vs réduites (section 9). **Ne pas construire un écran qui demande un
séquençage niveau par niveau** — ce serait un contre-sens coûteux en UX pour une règle qui
ne le demande pas.

## 1. Bonus de maîtrise (table par niveau TOTAL du personnage)

Confiance : haute (SRD 5.1).

| Niveau total | Bonus |
|---|---|
| 1-4 | +2 |
| 5-8 | +3 |
| 9-12 | +4 |
| 13-16 | +5 |
| 17-20 | +6 |

Garde-fou : calculé une seule fois sur la somme des niveaux de TOUTES les classes, jamais
par classe.

## 2. Points de vie maximum

### 2.1 Dé de vie par classe

Confiance haute pour les 12 classes du socle (SRD 5.1, et déjà `classes.hit_die` en base —
**lire cette colonne, ne jamais recoder un dé en dur**). Artificier : confiance moyenne
(hors SRD), valeur déjà utilisée ailleurs dans ce dépôt sans contestation.

| Classe | Dé | Valeur moyenne (`⌈dé/2⌉+1`) | Valeur max (niveau 1 seulement) |
|---|---|---|---|
| Ensorceleur, Magicien | d6 | 4 | 6 |
| Barde, Clerc, Druide, Moine, Occultiste, Roublard, **Artificier** (confiance moyenne) | d8 | 5 | 8 |
| Guerrier, Paladin, Rôdeur | d10 | 6 | 10 |
| Barbare | d12 | 7 | 12 |

### 2.2 Formule complète (déjà celle de ce dépôt — `HitPointsCalculator` + `LevelUpHitPointsCalculator` + `HitPointBonusRules`, à combiner en une seule passe plutôt que rejouée niveau par niveau)

1. **Niveau 1 du personnage** (toujours celui de la **classe de départ**, `is_primary`,
   jamais un autre niveau) :
   `max(1, maxDie(classeDeDépart) + modCON) + perLevelBonus(niveau 1, classeDeDépart, sousClasseDeDépart)`
2. **Chaque autre niveau** (2 à N, quelle que soit la classe à laquelle il appartient, y
   compris les niveaux ≥2 de la classe de départ elle-même) :
   `max(1, average(dé de CETTE classe) + modCON) + perLevelBonus(ce niveau, cette classe, cette sous-classe)`
   — le plancher à 1 s'applique **à chaque niveau individuellement**, jamais après avoir
   sommé (un modificateur de Constitution très négatif ne peut pas faire descendre un
   niveau sous 1, mais ne peut pas non plus être « rattrapé » en sommant d'abord puis en
   plafonnant une seule fois).
3. **Total** = somme de 1. et des (N-1) termes de 2., PLUS les bonus ponctuels suivants
   s'ils s'appliquent (`HitPointBonusRules`, déjà en place, à réutiliser — ne pas
   réécrire) :

| Bonus | Montant | Portée | Confiance |
|---|---|---|---|
| Nain des collines (Robustesse naine) | +1 | × niveau TOTAL du personnage | Haute (SRD) |
| Don Robuste physiquement (Tough) | +2 | × niveau TOTAL du personnage | Haute (SRD) |
| Ensorceleur, Lignage draconique (Résilience draconique) | +1 | × niveau dans la classe **Ensorceleur seulement**, pas le total | Haute (déjà en prod) |
| Faveur de robustesse (épique) | +40 | une fois, si choisie | Voir ambiguïté A ci-dessous |

Important : pour une construction DIRECTE (pas un rejeu de montées de niveau), ces bonus
« ×niveau » s'appliquent sur la totalité des niveaux concernés en une fois — il n'y a pas
de logique rétroactive à gérer (`toughFeatRetroactiveBonus`/`perLevelBonus` double
mécanisme du flux de montée de niveau existant ne s'applique pas ici, un seul calcul en
une passe suffit).

**Risque identifié si non traité explicitement** : si `dev-flutter` écrit une nouvelle
formule « dé moyen + Constitution » sans relire `HitPointBonusRules`, un Nain des collines
ou un porteur du don Robuste créé directement à un niveau élevé aura des PV manifestement
inférieurs à un personnage équivalent monté niveau par niveau — **règle fausse visible**.

## 3. Niveau de déverrouillage de la sous-classe (par classe)

Confiance haute (SRD 5.1) pour les 12 classes du socle ; moyenne pour l'Artificier (hors
SRD, mais cohérent avec le reste du contenu déjà peuplé en base,
`subclasses.available_from_level` — **lire cette colonne en base plutôt que coder cette
table en dur**, elle sert ici de table de référence pour un contrôle croisé, pas de
source à dupliquer dans le code).

| Niveau de déverrouillage | Classes |
|---|---|
| 1 | Clerc, Ensorceleur, Occultiste |
| 2 | Magicien, Druide |
| 3 | Barbare, Barde, Guerrier, Moine, Paladin, Rôdeur, Roublard, Artificier (confiance moyenne) |

**Garde-fou** : pour CHAQUE classe du personnage, si son niveau dans cette classe est
`>=` son `available_from_level`, une sous-classe DOIT être choisie (ne pas laisser passer
null) ; si son niveau est `<`, aucune sous-classe ne doit être proposée/acceptée (`null`
obligatoire). Vérifié classe par classe, jamais sur le niveau total du personnage.

## 4. Dons / ASI (Augmentation de caractéristique)

**Décision déjà actée dans ce dépôt, à respecter sans la rouvrir** : contrairement au RAW
strict (voir ci-dessous), ce projet applique **les mêmes niveaux pour les 13 classes**,
sans l'exception Guerrier/Roublard — décision produit explicite, documentée dans
`lib/features/characters/domain/level_up_block_reason.dart` (commentaire de
`abilityScoreImprovementLevels`) : *« codés en dur [...], sans exception de classe gérée
(ex. Guerrier/Voleur, qui en ont RAW davantage : hors périmètre, décision produit
explicite) »*.

| | RAW strict (SRD 5.1, pour mémoire — NE PAS implémenter) | Règle à implémenter (déjà actée) |
|---|---|---|
| Guerrier | 4, 6, 8, 12, 14, 16, 19 (7 ASI) | 4, 8, 12, 16, 19 (5 ASI) |
| Roublard | 4, 8, 10, 12, 16, 19 (6 ASI) | 4, 8, 12, 16, 19 (5 ASI) |
| Toute autre classe (dont Artificier) | 4, 8, 12, 16, 19 (5 ASI) | 4, 8, 12, 16, 19 (5 ASI) |

**La règle à implémenter est donc UNIFORME sur les 13 classes** : réutiliser directement
`LevelUpBlockRules.abilityScoreImprovementLevels`. Le seuil se compte sur le **niveau DANS
la classe concernée**, pas le niveau total du personnage — en multiclassage, chaque classe
calcule ses propres seuils atteints indépendamment.

Table cumulative (niveau dans une classe → nombre d'ASI/dons gagnés dans CETTE classe) :

| Niveau de classe | 1-3 | 4-7 | 8-11 | 12-15 | 16-18 | 19-20 |
|---|---|---|---|---|---|---|
| ASI cumulés | 0 | 1 | 2 | 3 | 4 | 5 |

Total pour une combinaison = somme de cette table appliquée au niveau de CHAQUE classe
séparément (ex. Guerrier 3 / Roublard 2 → 0 + 0 = 0 ASI au total ; Guerrier 10 / Roublard 5
→ 2 + 1 = 3 ASI au total).

**Garde-fous complémentaires (RAW, indépendants de la décision ci-dessus)** :
- Chaque ASI permet +2 à une caractéristique OU +1 à deux, OU de prendre un don à la place
  (règle standard 2014, pas une option — déjà le comportement du flux de montée de niveau
  existant, `level_up_choice_selection.dart`, à répliquer).
- Plafond : aucune caractéristique ne peut dépasser 20 via une augmentation d'ASI (hors
  magie, hors scope de cette création).

## 5. Emplacements de sorts — multiclassage

Classification par classe (déjà dans `core/rules/class_spellcasting_rule.dart`, à
réutiliser tel quel, confiance haute car déjà vérifié en production) :

| Type | Classes |
|---|---|
| Lanceur complet | Barde, Clerc, Druide, Ensorceleur, Magicien |
| Demi-lanceur | Paladin, Rôdeur, **Artificier** (simplification assumée, voir note D41 ci-dessous) |
| Magie de pacte (à part) | Occultiste |
| Aucun | Barbare, Guerrier, Moine, Roublard |

**Note D41 (déjà actée, à ne pas rouvrir)** : l'Artificier a RAW sa propre table
d'emplacements (2 emplacements niveau 1 dès le niveau 1, contrairement à
Paladin/Rôdeur qui n'en ont aucun avant le niveau 2). Matthias a explicitement demandé de
réutiliser **la table de Paladin/Rôdeur** pour l'Artificier — simplification assumée, pas
un oubli. Le nouvel écran doit suivre la même simplification (pas de table dédiée à créer
pour l'Artificier).

Ce projet **ne modélise pas** les sous-classes "tiers-lanceur" (Chevalier occulte du
Guerrier, Voleur d'arcanes du Roublard) : aucun lanceur "tiers" n'existe dans ce dépôt,
donc la formule combinée n'a que deux termes (complet + demi), jamais un troisième.

### 5.1 Règle de sélection (déjà celle de `SpellSlotProgression.totalsForClasses`, à réutiliser)

- **0 classe lanceuse non-pacte** → aucun emplacement.
- **Exactement 1 classe lanceuse non-pacte** → utiliser la table STANDALONE de cette
  classe (section 5.2 ou 5.3 ci-dessous) à SON PROPRE niveau de classe — PAS la formule
  combinée (qui donnerait un résultat différent et RAW-faux pour un lanceur mono-classe,
  même multiclassé avec des classes non lanceuses).
- **2 classes lanceuses non-pacte ou plus** → niveau de lanceur combiné =
  `Σ(niveaux des classes complètes) + ⌊Σ(niveaux des classes demi-lanceuses) / 2⌋`
  (addition de TOUS les niveaux demi-lanceurs D'ABORD, puis une seule division — décision
  déjà actée le 09/10/2026, confirmée RAW stricte par Matthias : *« Paladin 3 / Rôdeur 3
  donne 3, une lecture par classe donnerait 2 »*). Chercher ce niveau combiné dans la table
  5.2 (identique à la table des lanceurs complets).
- **Occultiste** : toujours à part, jamais dans ce calcul, jamais mélangé — sa magie de
  pacte se calcule uniquement depuis SON PROPRE niveau (table 5.4), qu'il soit seul ou
  multiclassé avec n'importe quoi d'autre.

### 5.2 Table combinée / lanceur complet (niveau de personnage ou niveau combiné → emplacements de sort niveau 1 à 9)

Confiance haute (déjà en production, `SpellSlotProgression._fullCasterSlots`).

| Niveau | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 2 | | | | | | | | |
| 2 | 3 | | | | | | | | |
| 3 | 4 | 2 | | | | | | | |
| 4 | 4 | 3 | | | | | | | |
| 5 | 4 | 3 | 2 | | | | | | |
| 6 | 4 | 3 | 3 | | | | | | |
| 7 | 4 | 3 | 3 | 1 | | | | | |
| 8 | 4 | 3 | 3 | 2 | | | | | |
| 9 | 4 | 3 | 3 | 3 | 1 | | | | |
| 10 | 4 | 3 | 3 | 3 | 2 | | | | |
| 11 | 4 | 3 | 3 | 3 | 2 | 1 | | | |
| 12 | 4 | 3 | 3 | 3 | 2 | 1 | | | |
| 13 | 4 | 3 | 3 | 3 | 2 | 1 | 1 | | |
| 14 | 4 | 3 | 3 | 3 | 2 | 1 | 1 | | |
| 15 | 4 | 3 | 3 | 3 | 2 | 1 | 1 | 1 | |
| 16 | 4 | 3 | 3 | 3 | 2 | 1 | 1 | 1 | |
| 17 | 4 | 3 | 3 | 3 | 2 | 1 | 1 | 1 | 1 |
| 18 | 4 | 3 | 3 | 3 | 3 | 1 | 1 | 1 | 1 |
| 19 | 4 | 3 | 3 | 3 | 3 | 2 | 1 | 1 | 1 |
| 20 | 4 | 3 | 3 | 3 | 3 | 2 | 2 | 1 | 1 |

### 5.3 Table demi-lanceur STANDALONE (Paladin/Rôdeur/Artificier, mono-classe UNIQUEMENT)

Confiance haute (déjà en production, `SpellSlotProgression._halfCasterSlots`). À utiliser
seulement dans le cas « exactement 1 classe lanceuse non-pacte » de 5.1.

| Niveau de classe | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| 1 | 0 | | | | |
| 2 | 2 | | | | |
| 3 | 3 | | | | |
| 4 | 3 | | | | |
| 5 | 4 | 2 | | | |
| 6 | 4 | 2 | | | |
| 7 | 4 | 3 | | | |
| 8 | 4 | 3 | | | |
| 9 | 4 | 3 | 2 | | |
| 10 | 4 | 3 | 2 | | |
| 11 | 4 | 3 | 3 | | |
| 12 | 4 | 3 | 3 | | |
| 13 | 4 | 3 | 3 | 1 | |
| 14 | 4 | 3 | 3 | 1 | |
| 15 | 4 | 3 | 3 | 2 | |
| 16 | 4 | 3 | 3 | 2 | |
| 17 | 4 | 3 | 3 | 3 | 1 |
| 18 | 4 | 3 | 3 | 3 | 1 |
| 19 | 4 | 3 | 3 | 3 | 2 |
| 20 | 4 | 3 | 3 | 3 | 2 |

### 5.4 Magie de pacte de l'Occultiste (toujours à part)

Confiance haute (déjà en production, `SpellSlotProgression._pactMagicSlots`).

| Niveau | Charges | Niveau des charges |
|---|---|---|
| 1 | 1 | 1 |
| 2 | 2 | 1 |
| 3-4 | 2 | 2 |
| 5-6 | 2 | 3 |
| 7-8 | 2 | 4 |
| 9-10 | 2 | 5 |
| 11-16 | 3 | 5 |
| 17-20 | 4 | 5 |

## 6. Sorts connus / préparés — chaque classe garde sa propre règle

Principe (déjà architecturalement respecté, `ClassSpellcastingRule`/`PreparedSpellsLimit`
— ne jamais fusionner les quotas entre classes) :

| Classe | Mode | Formule |
|---|---|---|
| Barde, Ensorceleur, Occultiste, Rôdeur | Connus (fixe, table) | Table par niveau de CETTE classe, section 6.1 |
| Clerc, Druide, Paladin | Préparés | `modificateur + niveau DANS la classe`, min 1 |
| Artificier (demi-lanceur qui prépare) | Préparés | `modificateur + ⌊niveau Artificier / 2⌋`, min 1 |
| Magicien | Grimoire (sorts appris) + préparés | Grimoire : table 6.1 ; préparés/jour : `modificateur INT + niveau`, min 1 |

**⚠️ Point critique — à ne PAS reproduire pour cette fonctionnalité** :
`lib/features/character_creation/domain/spellcasting_rules.dart`
(`_levelOneSpellQuotaByClassName`/`_cantripQuotaByClassName`) contient des valeurs
**approximées, valables SEULEMENT au niveau 1** (son propre commentaire de classe le dit
explicitement : des valeurs fixes choisies « par cohérence avec le modificateur le plus
courant », pas une vraie formule). Si le nouvel écran de création niveau N réutilise ce
fichier pour un Barde/Ensorceleur/Rôdeur/Occultiste construit au-delà du niveau 1, il
produira un nombre de sorts connus FAUX et visible par le joueur.

**La bonne table existe déjà ailleurs et couvre les 20 niveaux** :
`lib/features/characters/domain/spells_known_progression.dart`
(`SpellsKnownProgression.spellsKnownByLevel`/`cantripsKnownByLevel`, confiance haute car
déjà vérifiées — les valeurs recoupent exactement ma propre mémoire RAW pour Barde,
Ensorceleur, Rôdeur et Occultiste, y compris les irrégularités du Barde — Secrets
magiques — et de l'Occultiste — Arcanes mystiques). **C'est cette table-là qu'il faut
utiliser**, en lisant `table[niveauDeLaClasse]` directement (valeur cumulative, pas un
delta) plutôt que `levelOneSpellQuotaFor`.

Pour les classes « préparées », `PreparedSpellsLimit.limitFor` est déjà généralisé à
n'importe quel niveau de classe (`classLevel` en paramètre, pas verrouillé à 1) — à
réutiliser directement, aucune nouvelle formule à écrire.

## 7. Dés de vie mixtes

Un ensemble de dés PAR CLASSE, jamais fusionné ni moyenné : le nombre de dés de chaque
type = le niveau dans la classe correspondante. Ex. Guerrier 3 / Roublard 2 →
`{3×d10, 2×d8}`, jamais `5×d9` ni un seul agrégat. Table des dés en section 2.1.

## 8. Prérequis de multiclassage

Déjà implémenté et RAW-vérifié dans `lib/features/characters/domain/multiclass_prerequisites.dart`
(`MulticlassPrerequisites`), confiance haute pour les 12 classes du socle, moyenne pour
l'Artificier (hors SRD, citée « Tasha's Cauldron of Everything » dans le commentaire de
classe existant).

| Classe | Prérequis |
|---|---|
| Barbare | Force 13 |
| Barde | Charisme 13 |
| Clerc | Sagesse 13 |
| Druide | Sagesse 13 |
| Ensorceleur | Charisme 13 |
| Guerrier | Force 13 **OU** Dexterité 13 |
| Magicien | Intelligence 13 |
| Moine | Dextérité 13 **ET** Sagesse 13 |
| Occultiste | Charisme 13 |
| Paladin | Force 13 **ET** Charisme 13 |
| Rôdeur | Dextérité 13 **ET** Sagesse 13 |
| Roublard | Dextérité 13 |
| Artificier (confiance moyenne) | Intelligence 13 |

Scores comparés : les scores FINAUX stockés (bonus raciaux déjà inclus), jamais le score
de base.

### 8.1 Garde-fou pour la construction directe à plusieurs classes (nuance demandée par le ticket)

**Pas une ambiguïté RAW — une règle déjà déduite et appliquée par ce dépôt pour le flux de
montée de niveau existant**, directement transposable :

- **Une seule classe au total** (mono-classe) → **aucun prérequis** à vérifier, quels que
  soient les scores (RAW : les prérequis de multiclassage ne s'appliquent jamais à la
  toute première classe prise seule — on démarre un personnage dans n'importe quelle
  classe avec n'importe quel score).
- **Deux classes ou plus** → **TOUTES** les classes du personnage doivent satisfaire leur
  propre clause, **y compris la classe de départ** (`is_primary`) — le commentaire de
  classe de `MulticlassPrerequisites` le documente explicitement : *« on ne peut jamais
  avoir de niveau dans une classe dont on ne remplit plus le prérequis, ce qui inclut de
  rester dans sa classe de départ »*. Ce n'est pas spécifique à la construction directe :
  c'est la même règle que celle déjà appliquée au multiclassage via la montée de niveau
  existante (`level_up_provider.dart`) — le nouvel écran doit simplement appliquer le même
  garde-fou, sans distinction de « classe de départ exemptée ».

Recommandation : réutiliser `MulticlassPrerequisites.meetsRequirement` tel quel, appelé une
fois par classe du personnage, dès que `classes.length >= 2`.

## 9. Autres garde-fous RAW nécessaires

| # | Règle | Garde-fou |
|---|---|---|
| 9.1 | Somme des niveaux de classe | Doit être EXACTEMENT égale à N ; chaque classe listée a un niveau ≥ 1 (pas de ligne à 0) |
| 9.2 | Classe de départ | Exactement UNE classe `is_primary = true` parmi celles choisies (jamais 0, jamais 2+) |
| 9.3 | Équipement de départ | RAW : l'équipement de départ (packs de classe) n'est accordé QUE par la classe de départ + l'historique — un multiclassage n'accorde JAMAIS de 2ᵉ pack d'équipement. L'écran ne doit proposer le choix d'équipement QUE pour la classe `is_primary`, jamais pour les autres classes du build, même si elles ont un équipement de départ normalement listé en base |
| 9.4 | Maîtrises (armure/armes/outils/compétences) | Déjà résolu ailleurs dans ce dépôt (`lib/features/characters/domain/multiclass_proficiencies.dart`, confiance haute pour le socle, moyenne pour l'Artificier) : la classe de départ reçoit ses maîtrises COMPLÈTES (`classes.armor_proficiencies`/`weapon_proficiencies`/`tool_proficiencies`/`skill_choices`), toute autre classe du build ne reçoit QUE les maîtrises réduites de `MulticlassProficiencies` (ex. Guerrier secondaire : armure légère+intermédiaire+boucliers, jamais l'armure lourde). À réutiliser directement — ne pas recoder |
| 9.5 | Plafond de niveau | 20 au total, déjà une décision actée du ticket — vérifier qu'aucune classe individuelle ne dépasse 20 non plus (trivial puisque la somme est bornée à 20, mais à tester explicitement) |
| 9.6 | Aptitudes de classe/sous-classe par niveau | `class_features.level`/`subclass_id` sont toujours lus au niveau DANS LA CLASSE concernée (jamais le niveau total du personnage) — à faire une fois par classe du build, séparément |
| 9.7 | Traits raciaux à seuil de niveau | Contrairement aux aptitudes de classe, certains traits raciaux (ex. magie innée de certaines lignées, à des niveaux de personnage fixes) sont indexés sur le niveau TOTAL du personnage, pas sur une classe — orthogonal au multiclassage, doit juste recevoir N en entrée, déjà le comportement des sorts innés raciaux existants (D08/D43) |
| 9.8 | Extra Attack / aptitudes non cumulables entre classes | RAW : obtenir la même aptitude de plusieurs classes (ex. Attaque supplémentaire) ne cumule jamais ses effets. Probablement déjà couvert par le multiclassage via montée de niveau existant (pas nouveau à cette fonctionnalité) — à vérifier par `qa-testeur` plutôt qu'à re-spécifier ici |
| 9.9 | Contenu filtré édition 2014 | Les sous-classes/dons/sorts proposés par le nouvel écran doivent suivre le même filtrage « édition 2014 » déjà en place ailleurs dans le catalogue — rappel de cohérence, pas une nouvelle règle |

## 10. Ambiguïtés / points à faire trancher par la conversation principale

Ces points ne sont PAS tranchés par cet agent, conformément à la consigne :

**A. Faveur de robustesse (épique, +40 PV)** — ce bonus est modélisé dans
`HitPointBonusRules` mais les faveurs épiques (« Epic Boons ») sont un contenu du DMG
**révision 2024**, alors que ce ticket et l'ensemble du projet verrouillent les
personnages en édition 2014. Je ne sais pas si ce contenu est actuellement proposable
indépendamment du tag d'édition du personnage (peut-être un choix de don générique non
filtré). **Pas nouveau à ce ticket** (le mécanisme existe déjà pour la montée de niveau) —
signalé ici seulement parce que la construction directe à niveau N le rend plus visible
(un personnage créé directement niveau 20 pourrait l'obtenir d'un coup). Recommandation :
vérifier avec `dev-flutter`/le catalogue si ce don est actuellement filtré par édition ;
si non, décision produit à prendre (laisser tel quel, ou l'exclure des personnages
`edition=2014`).

**B. Confiance des valeurs Artificier non-SRD** — toutes les valeurs marquées « confiance
moyenne » ci-dessus (dé de vie d8, sous-classe niveau 3, prérequis INT 13) proviennent de
*Tasha's Cauldron of Everything*, déjà utilisées ailleurs dans ce dépôt sans contestation
documentée. Je les reprends par cohérence avec l'existant, mais je ne les ai pas
re-vérifiées contre un texte source (licence : ce contenu n'est pas dans le SRD CC BY). Si
un doute survient un jour sur l'Artificier, il faudra une vérification externe, pas une
simple relecture de ce dépôt.

**C. Tiers-lanceurs (Chevalier occulte / Voleur d'arcanes)** — non modélisés dans ce
dépôt (Guerrier et Roublard sont toujours `CasterType.none`, quelle que soit la
sous-classe). Ce n'est pas une ambiguïté à trancher pour CETTE fonctionnalité (rien à faire
de plus que l'existant), mais je le note pour mémoire : si ces deux sous-classes sont
ajoutées un jour comme lanceuses, la formule de niveau combiné (section 5.1) devra gagner
un troisième terme `⌊niveau/3⌋`.

Aucun autre point de cette spec n'est resté ambigu : les questions potentiellement
délicates (classe de départ exemptée du prérequis de multiclassage, maîtrises réduites,
addition puis division pour les demi-lanceurs cumulés) avaient déjà une réponse actée et
codée ailleurs dans ce dépôt — je les ai reprises telles quelles plutôt que de les
rouvrir, conformément à la consigne du projet.
