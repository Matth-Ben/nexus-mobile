# Spec : assistant de création d'un personnage de niveau > 1 (multiclassage inclus)

Rédigée par `direction-artistique`. Ticket Project #7 « Créer des personnages de niveau
supérieur à 1 (assistant de création) ». Référence RAW complète :
`docs/regles-creation-niveau-n.md` (agent `regles-dnd`). Édition 2014 uniquement, niveau
max 20, PV moyenne automatique, équipement de départ niveau 1 uniquement (classe de départ
seule), multiclassage géré dès la création — décisions déjà actées, non rediscutées ici.

## 0. Constat de lecture de code

- Les 10 écrans actuels de l'assistant (`/characters/new/edition` à `/characters/new/step-9`) suivent tous le même gabarit : bandeau bois plein (`AppColors.woodMedium`) avec titre d'étape + `StepProgressBar` + bouton Aide, corps `parchment.bg` via `CreationStepBody`/`CreationStatusBody`, pied `SecondaryButton` « Retour » + `PrimaryButton` « Suivant » + `DraftAutosaveFooter`. Niveau **parchemin** confirmé par `10-design-system.md` section 6 pour « Étapes de l'assistant de création ».
- Un précédent déjà établi et directement réutilisable : certaines étapes ont un **second écran qui ne fait pas avancer le compteur** (`SubclassStepScreen`, `ClassChoiceStepScreen` : `currentStep: 3` identique à `ClassStepScreen`, commentaire explicite « second écran de la même étape logique, pas une étape à part entière »). C'est le mécanisme exact qu'il faut réutiliser pour boucler sur plusieurs classes sans complexifier la numérotation.
- Le flux de montée de niveau (`level_up_screen.dart`, écran **scène**, registre visuel différent et volontairement découplé — voir sa doc de classe) a déjà tout le vocabulaire fonctionnel dont cette fonctionnalité a besoin, mais habillé en « scène » (fond bois, `AppColors.textOnWood`, `LevelUpHeader`) : choix de continuer/multiclasser une classe (`_buildClassDecision`, `SelectableOptionTile` + `AccentIconBadge`), allocation ASI/don (`_buildAsiOrFeatBody`, `SegmentedToggle` + lignes d'allocation avec `StepperCounter`-like +/-), sélection de sorts par quota (`SpellsStepSelection.toggle`, `CheckableOptionTile`). **Aucun de ces écrans n'est réutilisable tel quel** (registre scène vs parchemin) mais leur **logique de présentation** doit être transposée en parchemin pour les nouveaux écrans de création.
- `SpellLevelTabSelector`/`SegmentedToggle` sont déjà génériques (aucune limite de nombre d'options dans leur doc de classe) : réutilisables sans modification pour des onglets de sorts au-delà de « Mineurs »/« Niveau 1 ».
- `SpellcastingRules` (étape Sorts actuelle) ne contient que des quotas **valables niveau 1 uniquement** — la RAW doc section 6 l'interdit explicitement pour cette fonctionnalité. Rappel transmis à `dev-flutter` : utiliser `SpellsKnownProgression`/`PreparedSpellsLimit`, jamais ce fichier, au-delà du niveau 1.

## 1. Où choisir le niveau total N — nouvelle étape « Niveau »

**Décision** : une nouvelle étape dédiée, insérée **juste après l'étape « Classe » actuelle** (et après son éventuel second écran « Sous-classe »/« Choix nommé niveau 1 »), **avant** « Historique ». Renumérote toutes les étapes suivantes de +1 (10 → 11 étapes affichées). Nom d'étape : « Niveau ».

Pourquoi cette position (et pas avant la Classe) : le choix de classe de départ (today's simple liste à choix unique, INCHANGÉE) doit rester le point d'ancrage naturel — cette étape « Niveau » part toujours d'« une classe déjà choisie » et demande seulement « à quel niveau ? », avec un accès optionnel au multiclassage. Ça permet le parcours minimal du point 8 (voir plus bas) : pour un joueur qui ne veut qu'une classe, cette étape se résume à un seul stepper.

### Contenu de l'écran (gabarit identique aux autres étapes : bandeau bois + corps parchemin)

- Bandeau : titre « 4. Niveau » (numérotation indicative, à ajuster selon insertion finale), `StepProgressBar`.
- Instruction (texte courant, `font.body` 14px, comme les autres étapes) : « À quel niveau crées-tu ce personnage ? »
- **Tuile « Niveau total »** : réutilisation du composant « Tuile de statistique » du design système (`10-design-system.md` section 4, « carte compacte centrée [...] valeur en `font.body` 800 grande taille ») avec un `StepperCounter` (composant existant, inchangé) sous la valeur plutôt qu'à côté — mise en page spécifique à valider (voir section 7 « Nouveaux composants »).
  - Bornes : 1 à 20 (boutons +/- désactivés hors bornes, même pattern que `StepperButton` — `Opacity` 0.4, jamais de message d'erreur pour une borne, l'impossibilité est juste visuelle).
  - Valeur par défaut : 1 (comportement actuel inchangé si le joueur ne touche à rien).
- **Si N == 1** : rien d'autre à l'écran. « Suivant » toujours actif, va à « Historique ». Aucune mention de multiclassage, aucun texte additionnel — écran strictement plus simple que tout le reste de cette spec.
- **Si N > 1** : affichage progressif (pas de changement de route, juste une section qui apparaît sous la tuile) d'un bloc « Répartition par classe » — voir section 2.

## 2. Répartir N entre plusieurs classes (multiclassage à la création)

Affiché uniquement quand N > 1 (section 1). Titre de section : « RÉPARTITION PAR CLASSE » (gabarit `_SectionHeader` existant : `font.body` 13/800 `textSecondary` majuscules + badge à droite).

### Badge de total (réutilise `_QuotaBadge` existant tel quel, juste la logique de couleur)
« {somme} / {N} niveaux répartis » — bordure `wood.light` tant que `somme != N` **mais seulement si le joueur n'a pas fini de saisir** ; passe en bordure `color.accent.gold-end` (déjà le token « élément sélectionné mis en avant ») dès que `somme == N`. Jamais de bordure `accent.brick` sur ce badge seul (réservé aux vraies erreurs bloquantes, section 7) — un total encore incomplet pendant la saisie n'est pas une erreur, juste un état transitoire.

### Une ligne par classe du build (nouveau composant composite, voir section « Nouveaux composants » : `ClassLevelRow`)
Pour chaque classe déjà ajoutée (la classe de départ choisie à l'étape « Classe » apparaît toujours en première ligne, non supprimable) :
- Fond `parchment.card`, bordure `wood.light` (`border.card`), `radius.md` — même carte que `SelectableOptionTile`/`_SummaryRow`.
- Nom de la classe (`font.body` 14/700).
- `StepperCounter` (composant existant, inchangé) pour le niveau DANS cette classe, borné à 1 minimum ; le bouton « + » de CHAQUE ligne se désactive dès que l'incrémenter ferait dépasser N au total (garde-fou vivant, jamais d'état invalide affiché — voir section 7).
- Bouton radio (composant existant « Bouton radio (choix exclusif) ») « Classe de départ » — un seul coché à la fois parmi toutes les lignes, présélectionné sur la classe choisie à l'étape « Classe ». Changer ce radio ne déplace pas la ligne, juste la coche.
- Icône corbeille (`Icons.delete_outline`, `AppColors.textMuted`, zone de tap 44×44) pour retirer une classe — **absente sur la première ligne** (classe de départ par défaut non supprimable directement ; le joueur doit d'abord changer le radio sur une autre classe avant de pouvoir supprimer celle-ci, sinon il n'y aurait plus de classe de départ possible — règle UI, pas RAW).
- Message d'erreur inline (sous la ligne, `font.body` 12px `accent.brick`, même style que le texte d'erreur déjà utilisé dans `ClassChoiceStepScreen` ligne ~296) si cette classe ne remplit pas son prérequis de multiclassage (section 8 de la RAW doc) — ex. « Préfère 13 en Force ou en Dextérité pour multiclasser en Guerrier. » Cette ligne reste visible tant que le prérequis n'est pas rempli, « Suivant » désactivé globalement, mais **aucun blocage de la saisie elle-même** (les steppers restent utilisables).

### Bouton « + Ajouter une classe »
`SecondaryButton` pleine largeur sous la liste (surface parchemin, même variante que le bouton « Retour » des autres étapes). Ouvre un nouvel écran léger (pas une feuille modale, pour rester cohérent avec la navigation `push`/`pop` du reste de l'assistant) : **réutilisation intégrale** de la liste de `ClassStepScreen` (`SelectableOptionTile` + `AccentIconBadge`, catalogue des classes), filtrée pour exclure les classes déjà dans le build. Validation (bouton « Ajouter ») repousse vers l'étape « Niveau », nouvelle ligne ajoutée avec niveau = 1.

## 3. Choix de sous-classe PAR classe

**Décision : boucle, pas un choix global.** Réutilise le mécanisme déjà en place pour `SubclassStepScreen` (second écran qui ne fait pas avancer `currentStep`), étendu pour itérer sur CHAQUE classe du build dont le niveau atteint son seuil (`available_from_level`, section 3 de la RAW doc) — vérifié **classe par classe**, jamais sur le niveau total.

- Pour N == 1 (mono-classe), ce comportement est **identique à aujourd'hui** : une seule classe à vérifier, zéro changement visuel.
- Pour N > 1, chaque itération affiche, sous le titre d'étape habituel « Sous-classe », un petit badge de progression **nouveau** (`ClassProgressBadge`, voir section « Nouveaux composants ») : « Classe 2 sur 3 — Roublard (niveau 5) », gabarit identique à `_QuotaBadge` (fond `parchment.card-alt`, bordure `wood.light`, `font.body` 12/700 `textSecondary`) — **affiché uniquement si plus d'une classe est concernée par cette boucle**, jamais pour une seule (même règle que `SpellLevelTabSelector`, « pas de sélecteur à un seul choix »).
- Le même mécanisme de boucle s'applique au **choix nommé de niveau 1** existant (`ClassChoiceStepScreen` : Style de combat/Ennemi juré/Expertise) — chaque classe du build qui en a un (Guerrier, Rôdeur, Roublard) le propose une fois, dans la même boucle, avec le même badge de progression.

## 4. Dons / ASI gagnés

**Décision : UN seul écran « Dons & augmentations »**, pas un écran par ASI (contrairement à la montée de niveau existante qui chaîne niveau par niveau — section 0 de la RAW doc confirme qu'aucun ordre chronologique n'est requis, donc pas besoin de chaîner). Affiché uniquement si le total d'ASI calculé (RAW doc section 4, table cumulative par classe) est > 0 ; sinon l'étape est sautée silencieusement (même convention que les autres sautées, ex. étape Sorts pour une classe non lanceuse).

- Bandeau : titre « Dons & augmentations », `StepProgressBar`.
- Corps : une **carte par ASI gagné**, empilées verticalement dans une seule liste défilante (pas de pagination). Titre de carte : « Augmentation n°{index} — {NomClasse} (niveau {niveau dans la classe}) » (`font.body` 13/800 `textSecondary`, gabarit `_SectionHeader`).
- Dans chaque carte : **transposition en parchemin de `_buildAsiOrFeatBody`** (level-up) :
  - `SegmentedToggle` 2 segments (« Allouer des points » / « Choisir un don ») — composant existant, déjà utilisable sur fond parchemin sans changement (il est déjà pensé pour un écran parchemin, voir sa doc de classe : « conçu pour un écran "parchemin" »).
  - Mode allocation : budget 2 points partagé entre les 6 caractéristiques, une ligne par caractéristique avec `StepperCounter`, texte `color.text.primary` au lieu de `textOnWood` (seule adaptation de couleur nécessaire par rapport à `level_up_screen.dart`, le reste du layout est identique).
  - Mode don : liste `SelectableOptionTile` des dons disponibles, bouton ⓘ (`showFeatInfoPanel`, déjà existant), badge `FeatTagBadge` si applicable — réutilisation strictement identique à l'existant, juste posée sur fond parchemin.
- Chaque carte est indépendante (une classe/un niveau par carte) : pas de validation croisée entre cartes, « Suivant » actif dès que CHAQUE carte a un choix valide (budget entièrement alloué OU don choisi avec sa caractéristique si besoin).

## 5-6. Sorts connus/préparés — boucle par classe lanceuse

**Décision : boucle, même mécanisme que la sous-classe (section 3)**, une itération par classe lanceuse de sorts non-pacte du build, PLUS l'Occultiste toujours à part (magie de pacte, jamais mélangée, RAW doc section 5.1).

- Bandeau de chaque itération : titre « Sorts », `StepProgressBar`, ET le sélecteur d'onglets `SpellLevelTabSelector` (déjà posé sur le bandeau bois aujourd'hui, inchangé) — mais avec **autant d'onglets que de niveaux de sorts disponibles** pour cette classe à ce niveau (0 à son niveau de sort max, calculé via les tables RAW doc 5.2/5.3), pas seulement « Mineurs »/« Niveau 1 ». Le composant supporte déjà un nombre arbitraire d'options, aucune modification requise.
- Badge de progression `ClassProgressBadge` (section 3) si plus d'une classe lanceuse dans le build.
- Titre de section par onglet (`_SectionHeader` + `_QuotaBadge`, gabarit inchangé) : le libellé dépend du mode de la classe (`ClassSpellcastingRegistry.preparesSpells`) —
  - Lanceur « connu » (Barde, Ensorceleur, Occultiste, Rôdeur) : « SORTS {MINEURS|DE NIVEAU N} CONNUS » (libellé déjà existant, inchangé).
  - Lanceur « préparé » (Clerc, Druide, Paladin, Artificier) : **nouveau libellé** « SORTS {MINEURS|DE NIVEAU N} PRÉPARABLES » — le mécanisme de sélection (cocher dans la liste jusqu'au quota) reste visuellement identique, seul le mot change, pour ne pas faire croire à un joueur Clerc qu'il n'apprend "que" ces sorts alors qu'il pourra les changer en jeu.
  - Magicien : onglet « grimoire » traité comme « connu » (quota = table RAW 6.1) — **décision du chef de projet (04/12/2026, voir section 15)** : à la création, seul le grimoire est renseigné, exactement comme le fait déjà l'étape actuelle pour un Magicien de niveau 1 ; `dev-flutter` doit répliquer ce même mécanisme (pas de nouveau concept de « préparés/jour » à inventer pour cette fonctionnalité, c'est une mécanique de jeu quotidienne hors création).
- Occultiste (magie de pacte) : réutilise exactement le mécanisme `_SpellSelectionTab.pact`/`WarlockPactRewards` déjà construit pour la montée de niveau (choix du pacte si pas encore fixé, cantrips du Livre des ombres le cas échéant), transposé en parchemin — onglet additionnel « Pacte » dans le même sélecteur `SpellLevelTabSelector`.

## 7. Garde-fous visuels (validation en direct, jamais bloquante pendant la frappe)

Principe général déjà appliqué partout dans ce module : **jamais d'état invalide affichable** quand une désactivation de bouton suffit (pattern `StepperButton`/`Opacity(0.4)` déjà en place) ; le bandeau d'erreur (`AlertBanner`, fond `#FDECE0`/bordure `accent.brick`) est réservé aux cas qu'on ne peut pas empêcher par simple désactivation.

| Garde-fou | Traitement |
|---|---|
| Somme des niveaux ≠ N | **Empêché par construction** : chaque `+` de `ClassLevelRow` se désactive dès qu'incrémenter dépasserait N (section 2). Jamais de somme > N possible à l'écran. Badge « X / N » (section 2) reste le seul indicateur d'un total encore incomplet, sans couleur d'alerte. |
| Aucune classe de départ désignée | **Rendu impossible par construction** : le radio est toujours exactement coché sur une ligne (présélection automatique, jamais de désélection sans sélection d'une autre ligne en même temps) — aucun état à gérer. |
| Prérequis de multiclassage non rempli pour une classe | Message inline sous la ligne concernée (texte `accent.brick`, section 2), jamais de blocage de la saisie des autres champs ; seul « Suivant » de l'étape est désactivé tant que le prérequis n'est pas rempli. |
| Classe sans aucun niveau (ligne à 0) | **Impossible par construction** : le bouton « - » de `StepperCounter` se désactive à 1, jamais de descente à 0 ; seule la corbeille retire une ligne entièrement. |

## 8. Parcours mono-classe : aucune complexité imposée

Récapitulatif explicite de ce qui NE change PAS pour un personnage à une seule classe (cas majoritaire) :
- Étape « Classe » : strictement identique à aujourd'hui (liste à choix unique).
- Étape « Sous-classe »/« Choix nommé niveau 1 » : strictement identiques (une seule itération, aucun badge de progression affiché).
- Nouvelle étape « Niveau » : UN écran, UN stepper, aucune section « Répartition par classe » affichée tant que N reste à 1 — le joueur qui veut juste « un Guerrier niveau 5 » ne voit jamais la notion de multiclassage.
- Étape « Dons & augmentations » : apparaît (dès N ≥ 4 en pratique), mais reste une simple liste de cartes ASI sans aucune mention de classe multiple (le titre de carte mentionne la classe même en mono-classe, par cohérence, mais une seule classe existe donc aucune confusion possible).
- Étape « Sorts » : une seule itération, aucun badge de progression, comportement visuel identique à l'étape actuelle (seuls les onglets et quotas changent de source de données, pas de layout).
- Récapitulatif : la ligne « Classes » (section 9) n'affiche qu'une seule classe, format inchangé par rapport à un affichage actuel implicite.

## 9. Récapitulatif final (dernière étape, lecture seule + édition)

Extension de `SummaryStepScreen` existant (gabarit `_SummaryRow` inchangé : carte `parchment.card`, titre+valeur, icône crayon de retour à l'étape concernée) :

Nouvelles lignes, insérées juste après la ligne « Sous-classe » existante (ou en remplacement, voir note) :
- **« Classes »** (nouvelle, remplace l'absence actuelle de ligne « Classe ») : valeur « Guerrier 3 / Roublard 2 » (format `{Classe} {niveau}` joints par ` / `, classe de départ listée en premier) → renvoie à l'étape « Niveau ». *Note : aujourd'hui aucune ligne « Classe » n'existe (la classe n'apparaît que dans l'en-tête) — à N > 1, elle devient nécessaire car l'en-tête ne peut pas lister plusieurs classes proprement ; à garder aussi pour N == 1 par cohérence (sinon la ligne apparaît/disparaît selon le niveau, ce qui serait déroutant).*
- **« Niveau total »** : valeur « Niveau {N} » → renvoie à l'étape « Niveau ».
- **« Bonus de maîtrise »** : valeur « +{X} » (lecture seule, pas d'icône crayon — calculé, pas édité).
- **« Points de vie max »** : valeur « {total} PV » (lecture seule).
- **« Dés de vie »** : valeur « 3d10 + 2d8 » (format RAW doc section 7, un terme par classe, lecture seule).
- **« Dons & augmentations »** : valeur « {N} augmentation(s) » si le total > 0, ligne absente sinon → renvoie à l'étape « Dons & augmentations ».
- Lignes « Sorts mineurs »/« Sorts niveau 1 » existantes : généralisées en autant de lignes que de classes lanceuses du build (« Sorts — Clerc », « Sorts — Occultiste »...) si plus d'une, sinon inchangées.

En-tête de carte (`_HeaderCard`, portrait + nom + sous-titre) : le sous-titre `_formatHeaderSubtitle` (aujourd'hui « {Race} · {Classe}(Sous-classe) · Niveau 1 ») passe à « {Race} · {Classe principale} · Niveau {N} » — ne tente pas de lister toutes les classes dans ce sous-titre court (déjà détaillé dans la nouvelle ligne « Classes » ci-dessus).

## 10. États secondaires

- **Chargement** : chaque nouvel écran suit le gabarit `_MinimalHeader` + `CircularProgressIndicator(color: AppColors.woodMedium)` déjà utilisé partout dans ce module — aucune nouveauté.
- **Erreur réseau** (catalogue de classes/dons/sorts indisponible) : `_ErrorState` existant (icône `error_outline` 48px `accent.brick`, message, `SecondaryButton` « Réessayer ») — réutilisation stricte, aucune nouveauté.
- **Hors ligne** : aucun impact différent du reste de l'assistant (déjà géré en amont par les providers de catalogue, pas spécifique à cette fonctionnalité) — à vérifier par `qa-testeur` comme pour toute étape existante, pas de nouveau composant.
- **Vide** : étape « Dons & augmentations » absente si total = 0 (section 4) ; itérations « Sous-classe »/« Choix nommé »/« Sorts » absentes si aucune classe concernée (comportement déjà existant, juste étendu à une boucle) — pas de nouvel « état vide » visuel à créer, ce sont des sauts d'étape silencieux, cohérents avec le reste de l'assistant.

## 11. Accessibilité

- Tous les textes des nouvelles lignes/cartes en `font.body` ≥ 12px (badges) / ≥ 13-14px (contenu courant) — au-dessus du plancher 11px.
- Toutes les nouvelles zones interactives (`ClassLevelRow` : stepper, radio, corbeille) respectent les 44×44px déjà garantis par `StepperButton`/boutons radio existants — aucune nouvelle zone de tap à vérifier manuellement, uniquement de la composition de composants déjà conformes.
- Contraste : aucune nouvelle combinaison de couleur (tout en `textPrimary`/`textSecondary`/`accentBrick` sur `parchment.card`/`parchment.bg`, déjà validés ailleurs dans ce module).
- Grande police (D192) : `ClassLevelRow` doit suivre le même pattern que `_SummaryRow` (bascule en colonne avec `AppTypography.isLargeText(context)`) si nom de classe + stepper + radio ne tiennent pas sur une ligne à 200% — point d'implémentation à vérifier par `dev-flutter`, comportement à dériver de `_SummaryRow` existant.

## 12. Composants réutilisés tels quels (aucune modification)

`CreationStepBody`/`CreationStatusBody`, `StepProgressBar`, `SelectableOptionTile`, `CheckableOptionTile`, `AccentIconBadge`, `StepperCounter`/`StepperButton`, `SegmentedToggle`, `SpellLevelTabSelector`, `_SectionHeader`/`_QuotaBadge` (motif dupliqué par écran, convention déjà en place dans ce module), `InfoBanner`, `AlertBanner`, `_SummaryRow` (gabarit), `_HeaderCard` (gabarit), `PrimaryButton`, `SecondaryButton`, `DraftAutosaveFooter`, bouton radio du design système, bouton « Bouton radio (choix exclusif) », `FeatTagBadge`, `showFeatInfoPanel`.

## 13. Nouveaux composants (tranchés — section 15)

Aucun nouveau token de couleur/espacement/rayon. Trois compositions nouvelles, toutes construites à partir de tokens/composants déjà spécifiés :

1. **`ClassLevelRow`** (section 2) : carte `parchment.card`/`border.card` composant nom de classe + `StepperCounter` + bouton radio + icône corbeille + message d'erreur inline conditionnel. Nouveau *widget*, pas un nouveau token.
2. **`ClassProgressBadge`** (section 3/5-6) : même apparence que `_QuotaBadge` existant (fond `parchment.card-alt`, bordure `wood.light`, `font.body` 12/700 `textSecondary`), juste un contenu textuel différent (« Classe X sur Y — Nom »).
3. **Tuile « Niveau total »** (section 1) : taille de valeur **18px** (`font.body` 800) — borne haute déjà documentée dans `10-design-system.md` section 2, pas d'extension de token (voir décision section 15, point 3 : repli retenu plutôt que l'extension à 28px proposée initialement).

## 14. Clés `.arb` — reportées (voir décision section 15, point 5)

Pas d'implémentation de clés `.arb` pour cette fonctionnalité : les nouveaux écrans gardent des chaînes françaises codées en dur, cohérentes avec le reste du module `character_creation` (aucun écran de ce module n'utilise `AppLocalizations` aujourd'hui). Liste conservée ci-dessous pour une future migration i18n complète du module (voir dette D281) :

| Clé proposée | FR |
|---|---|
| `characterCreationLevelStepTitle` | Niveau |
| `characterCreationLevelStepInstruction` | À quel niveau crées-tu ce personnage ? |
| `characterCreationLevelStepTotalLabel` | Niveau total |
| `characterCreationLevelStepBreakdownSectionTitle` | Répartition par classe |
| `characterCreationLevelStepLevelsAllocatedBadge` | {allocated} / {total} niveaux répartis |
| `characterCreationLevelStepStartingClassLabel` | Classe de départ |
| `characterCreationLevelStepAddClassButton` | + Ajouter une classe |
| `characterCreationLevelStepMulticlassPrerequisiteError` | Préfère {requirement} pour multiclasser en {className}. |
| `characterCreationAddClassStepTitle` | Ajouter une classe |
| `characterCreationClassProgressBadge` | Classe {index} sur {total} — {className} (niveau {classLevel}) |
| `characterCreationAsiStepTitle` | Dons & augmentations |
| `characterCreationAsiCardTitle` | Augmentation n°{index} — {className} (niveau {classLevel}) |
| `characterCreationSpellsPreparableSectionTitle` | Sorts {levelLabel} préparables |
| `characterCreationSummaryClassesRowTitle` | Classes |
| `characterCreationSummaryTotalLevelRowTitle` | Niveau total |
| `characterCreationSummaryProficiencyBonusRowTitle` | Bonus de maîtrise |
| `characterCreationSummaryMaxHpRowTitle` | Points de vie max |
| `characterCreationSummaryHitDiceRowTitle` | Dés de vie |
| `characterCreationSummaryAsiRowTitle` | Dons & augmentations |
| `characterCreationSummaryAsiRowValue` | {count} augmentation(s) |

## 15. Décisions du chef de projet sur les points soumis par direction-artistique (04/12/2026)

1. **Position de l'étape « Niveau »** : adoptée telle que recommandée section 1 (après Classe/Sous-classe/Choix nommé, avant Historique).
2. **Magicien** : adopté — grimoire seul à la création (pas de concept de « préparés/jour » à inventer), `dev-flutter` réplique le mécanisme déjà utilisé pour un Magicien de niveau 1 aujourd'hui.
3. **Taille de la tuile « Niveau total »** : repli sur 18px (borne haute déjà documentée), pas d'extension de token.
4. **Faveur de robustesse épique / confiance Artificier** : déjà hors périmètre, consigné en dette (D280), pas bloquant pour cette fonctionnalité.
5. **Clés `.arb`** : reportées, chaînes en dur cohérentes avec le reste du module (voir section 14) ; consigné en dette (D281) pour une future migration i18n complète du module `character_creation`.
