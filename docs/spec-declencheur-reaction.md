# Spec : déclencheur des sorts de réaction (Bouclier, Chute de plumes, Contresort, Représailles infernales)

Rédigée par `direction-artistique`. Ticket Project #7 « Sorts de réaction : afficher le déclencheur ».

## Constat de lecture de code
- `casting_time` (`spells`, `02-modele-donnees.md:142`) est un texte simple, jamais parsé ailleurs que pour l'affichage brut (`spell_info_panel.dart:179`, `spell_option_info_sheet.dart:44`, `data_export_repository.dart:251`, `shared_character_mapper.dart:425`) — aucune logique métier n'en dépend, zéro risque de casser un parsing existant quel que soit le choix de stockage.
- Le badge « R » des listes (`character_spells_section.dart:660-680`, `_RitualMarker`) marque le **rituel**, pas la réaction — contrairement à l'hypothèse du ticket, il n'y a aucun marqueur de réaction à récupérer, et il ne faut surtout pas réutiliser la lettre « R » (déjà prise, collision de sens).
- Les listes (`character_spells_section.dart`, `prepare_spells_sheet.dart`) n'affichent déjà pas `castingTime` en texte : seuls des badges courts (C, R, octroi, inné, préparation) y figurent. Le déclencheur d'un sort de réaction est une phrase (ex. « que vous prenez quand vous êtes touché par une attaque ») : aucun badge court ne peut le porter sans le tronquer illisiblement.
- Les deux seuls endroits qui affichent `castingTime` en clair sont des panneaux "Infos" niveau **parchemin** déjà classés : `spell_info_panel.dart` (fiche personnage, via `showSpellInfoPanel`) et `spell_option_info_sheet.dart` (étape 6/9 de création). Aucun changement de niveau scène/parchemin.

## 1. Où afficher le déclencheur
Dans les deux panneaux "Infos" uniquement, **jamais dans les listes** (conforme à la consigne « sans allonger les listes » — de toute façon elles ne portent pas `castingTime`).

Nouvelle ligne conditionnelle **« Déclencheur »**, affichée uniquement quand le sort a un déclencheur connu, juste **après** la ligne « Temps d'incantation » (adjacence logique : le déclencheur complète le temps d'incantation) et **avant** « Portée » :
- `spell_info_panel.dart` : nouvelle entrée dans `infoRows` (ligne ~181), même composant `_SpellInfoRow` que les lignes voisines (label 110px, valeur `Expanded` qui wrap déjà — aucun changement de layout nécessaire).
- `spell_option_info_sheet.dart` : nouvelle entrée dans la liste `rows` (ligne ~44), même composant `_InfoRow`.

Même traitement que la ligne « Rituel » existante (`spell_info_panel.dart:197-204`) : ligne séparée et conditionnelle, jamais fondue dans la valeur de « Temps d'incantation ». Pas de nouveau composant, pas de nouveau token — réutilisation stricte de `_SpellInfoRow`/`_InfoRow`.

Pas de pastille dans les listes : aucune proposition d'ajout de badge (un badge « ⚡ » ou similaire porterait une information trop longue pour un badge, et risquerait la confusion avec « R » = rituel déjà pris).

## 2. Où stocker la donnée
**Nouveau champ dédié** : `spells.reaction_trigger` (text, nullable), séparé de `casting_time`.

Justification :
- `casting_time` reste court et homogène (« 1 réaction », « 1 action », etc.) pour tout usage futur qui voudrait le classer par type (aucun aujourd'hui, mais rien ne garantit que ça ne vienne jamais) ; y coller une phrase longue dégraderait ce champ pour tous les sorts qui n'ont pas besoin d'afficher un déclencheur ailleurs qu'ici.
- Permet un affichage conditionnel propre (`if (spell.reactionTrigger != null && spell.reactionTrigger!.isNotEmpty)`) sans aucune détection de motif texte sur `casting_time` (ex. deviner qu'un texte contient « réaction » serait fragile et hors sujet : l'app ne doit jamais reparser une valeur éditoriale pour en déduire un comportement).
- Précédent direct déjà dans le code : le rituel est un `bool spells.ritual` + une valeur d'affichage fixe côté app (`+10 min`), jamais fondu dans `casting_time`. Un champ dédié pour le déclencheur suit exactement le même principe déjà validé.
- Champ nullable : seuls les ~4 sorts/aptitudes concernés (Bouclier, Chute de plumes, Contresort, Représailles infernales, et tout autre sort à réaction qui en a un dans le SRD) sont à peupler ; aucune migration de données pour les ~470 autres sorts.

**Décision actée (03/12/2026, chef de projet)** : `spells.reaction_trigger`, choix retenu, pas de question produit à soumettre à Matthias — c'est une question d'architecture de schéma, tranchée avec `dev-backend-supabase`/`dev-sql-api` à l'implémentation.

## 3. États
- **Sort sans déclencheur connu (y compris réaction sans trigger documenté, ou sort non-réaction)** : ligne absente, pas de « Non renseigné » — cohérent avec le traitement de la ligne « Rituel » qui n'apparaît pas non plus quand `spell.ritual` est faux. Pas d'état vide à afficher, pas d'état de chargement/erreur spécifique (donnée statique du catalogue, déjà chargée avec le reste du sort).
- **Hors ligne** : aucun impact, donnée en lecture seule du catalogue déjà mise en cache comme le reste de `CharacterSpellEntry`/`SpellOption`.

## 4. Accessibilité
- Texte du déclencheur : `body` 13px (`_SpellInfoRow`) / 13px (`_InfoRow`), au-dessus du plancher 11px — aucun changement nécessaire, wrap déjà géré par `Expanded`+`Text` sans `maxLines`, donc pas de troncature d'une phrase longue.
- Contraste : `textPrimary` sur `parchmentBg`, déjà validé AA ailleurs dans ces mêmes panneaux — aucune nouvelle combinaison de couleur.
- Pas de nouvelle zone de tap (ligne purement informative, comme « Rituel »).

## 5. Textes (.arb) — module personnages, vouvoiement
| Clé | FR |
|---|---|
| `spellInfoPanelReactionTriggerLabel` | Déclencheur |
| `spellOptionInfoSheetReactionTriggerLabel` | Déclencheur *(ou réutiliser la même clé si `spell_option_info_sheet.dart` est unifié avec `spell_info_panel.dart` un jour — pas de fusion dans ce ticket)* |

EN : `Trigger` pour les deux. Pas de clé de valeur : la phrase du déclencheur est une donnée du catalogue (texte SRD), pas un libellé fixe de l'app — comme `spell.castingTime`/`spell.range`/`spell.duration` déjà affichés sans clé `.arb` dédiée à leur valeur.

## 6. Composants réutilisés tels quels
`_SpellInfoRow` (`spell_info_panel.dart`), `_InfoRow` (`spell_option_info_sheet.dart`). Aucun nouveau composant, aucun nouveau token de couleur/espacement/rayon.

## 7. Décisions actées
1. Affichage : ligne « Déclencheur », panneaux Infos seulement, gabarit de la ligne « Rituel » — retenu.
2. Stockage : `spells.reaction_trigger`, texte nullable, dédié — retenu (voir §2).
