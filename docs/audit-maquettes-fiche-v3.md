# Audit Fiche V3 contre les maquettes Claude Design (28/12/2026)

Ticket #413. Audit réalisé par `direction-artistique` à partir des 32 planches `V3*.dc.html` de la page
« Fiche — refonte complète », extraites dans `D:\Projets\Labo\nexus-jdr-app-mobile\docs\cahier-des-charges\maquettes-claude-design\`
(voir son `README.md`). L'app a été comparée sur l'émulateur (build dev de `main`, base distante, personnage Magnus)
et dans le code. Les cotes de capture sont approximatives (en dp) ; les cotes de planche sont exactes (en px de
planche, à reprendre telles quelles en dp).

Cause de l'écart : les planches n'étaient pas accessibles aux sous-agents, qui ont travaillé à partir des descriptions
des tickets (voir `CLAUDE.md`, décision du 28/12/2026).

## Décisions de Matthias (28/12/2026)

| # | Question | Décision |
|---|---|---|
| Q1 | Tailles sous le plancher de 11 px (libellés 8-10 px, pixel 6,5-8,5 px) | **La planche fait foi** : on reproduit les tailles des planches ; le plancher de 11 px du §7 de `10-design-system.md` et le test `display_usage_guard_test.dart` sont revus en conséquence |
| Q2 | Éléments plus petits que 44×44 | **Zone de tap invisible étendue** à 44×44 ; le dessin respecte la planche |
| Q12 | Portée du modèle unique de fenêtre | **Toute l'app** (les 47 usages de `SheetHeaderBar` et les fenêtres maison) |
| Q7 | Compagnons (V3Compagnon, V3Compagnons, V3Creature) | **Plus tard**, chantier séparé (modèle de données DeepCore d'abord) |
| Q3 | « ACCESSOIRE » contre « HARMONISÉ » (cercles de l'onglet Équip.) | **On garde « ACCESSOIRE »** (décision du 21/12) ; c'est la planche qui n'est pas à jour |
| Q13 | Extras hors planche | **On garde** : option « Supprimer le portrait », aide « max » des PV, dés de vie et méthodes de la fenêtre Repos, pastilles de classes sous le portrait (Q11) — restylés au modèle V3 |
| Q4 | Recherche et filtre dans l'onglet Sorts | **Planche** : on retire le champ et le bouton de filtre de la page (loupe de l'en-tête seulement) ; « Corriger » devient le crayon |
| Q5 | Fiches de détail objet / sort / aptitude | **Planche** : une fenêtre unique (tuiles sur 3 colonnes), au lieu de fenêtre d'action + panneau « Infos » |
| Q8 | En-tête du Sac | **Planche** : titre « SAC », icônes loupe et « + » |
| Q9 | Bouclier dans « Armes équipées » | **Planche** : la ligne « Bouclier · Main secondaire · +2 CA » apparaît |
| Q10 | Sorts non préparés grisés | **Planche** : pas de grisage, le statut est porté par la pastille pointillée |
| Q6 | Traits raciaux à utilisations limitées en cartes « Utiliser » | À valider avec `regles-dnd` dans le ticket Apt. Aptitudes (donnée et règle) |
| Q14 | Boutons des dialogues centrés (confirmations), ajoutée le 30/12/2026 (#417) | **Boutons V3** (T8) partout, le reste du dialogue (fond, titre, texte) ne change pas ; aucune planche V3 ne montre ce type de fenêtre |

## Gravité par écran

A = structure ou parcours différent ; B = composant ou style visiblement différent ; C = détail de valeur.

| Écran | Planches | Note |
|---|---|---|
| Perso | V3Perso, V3PersoSuite | B |
| Apt. Compétences | V3Apt, V3AptSuite | B (Maîtrises et Langues : A) |
| Apt. Aptitudes | V3AptAptitudes, V3AptAptitudesSuite | A |
| Sorts | V3Sorts | A |
| Équip. | V3Equip | B |
| Sac | V3Sac | A |
| Histoire | V3Histoire, V3SheetHistoire | B |
| Fenêtres PV, Repos, États, Portrait, Classes, Aide | V3Sheet* | B (modèle) |
| Menu ⋮ | V3Menu | B |
| Fenêtres de détail | V3SheetObjet, V3SheetSort, V3SheetAptitude | A |
| Lancers de dé | V3DeAvant, V3DeResultat, V3DeAvantage, V3DeCritique, V3DeEchec | A (plein écran attendu, fenêtre basse trouvée) |
| Lancer libre | V3DeLibre, V3DeLibreResultat, V3DeLibreMulti | A |
| Compagnons | V3Compagnon, V3Compagnons, V3Creature | A (absent, reporté) |
| Barre d'onglets | toutes | B |

## Écarts transverses (à traiter en premier)

- **T1. Modèle unique de fenêtre** : voile `rgba(20,12,6,.55)` ; feuille `#fbf3e0`, bordure haute 3 `#8a5a34`, ombres
  `0 -1px 0 #3e2415` et `0 -12px 30px rgba(0,0,0,.35)`, coins de 18 en haut, padding 8/18/24 ; poignée 40×4 `#c9b28a`,
  marge basse 12 ; titre pixel 10 `#2b1a10` ; croix ronde 28 (fond `#eadfc3`, bordure 1.5 `#8a5a34`, icône 12) ;
  sous-titre optionnel 11,5 `#8a5a34` ; pied : boutons 46 de haut, rayon 6, bordure 2, pixel 8,5, secondaire `#eadfc3`
  à gauche, principal doré à droite (ombre `0 3px 0 #7a4d1f`). Remplace `SheetHeaderBar` (47 fichiers) et les fenêtres
  maison (`hp_adjustment_sheet`, `rest_sheet`, `portrait_upload_sheet`), dans toute l'app (Q12).
- **T2. Carte** : fond `#fbf3e0`, bordure 2 `#8a5a34`, rayon 8, padding 9/12/4 ; titre Work Sans 10/800 `#6b4226`,
  interlettrage 0.3 ; méta ou lien à droite 10/700 `#8a5a34` ; marge basse de l'en-tête 6.
- **T3. Ligne de liste** : icône en tuile 30 rayon 6 (ou rond 22/26) ; titre 12,5/700 ; sous-titre 10 `#8a5a34`,
  interligne 1.3, ellipse ; padding vertical 4-5 ; séparateur 1 px `#e6d9b6`.
- **T4. Pastilles et badges** : rayon 4, padding 2×6, 10/800, jamais en police pixel ; variantes contour `#c9b28a` /
  `#8a5a34`, crème `#fbf3e0`, rempli `#eadfc3`, doré, teal (EN MAIN), violet (HARMONISÉ, C).
- **T5. Tuile de stat** : 44 de haut, rayon 8, libellé en haut 8/700, valeur dessous 15/800 (13 pour du texte),
  partagée par Perso, Sorts, Équip. et Sac.
- **T6. Sélecteur segmenté** : fond `#eadfc3`, bordure 2, rayon 8, padding 3, écart 3 ; segments 30 (34 sur fond
  sombre), rayon 5 ; actif doré, ombre `0 2px 0 #7a4d1f` ; libellé pixel 7,5 (6,5 si long).
- **T7. Pastilles de filtre** : 10,5/700, padding 3/10, rayon 12, bordure 1.5 `#c9b28a`, texte `#6b4226` ; actif
  doré, bordure `#8a5a34`, texte `#3e2415` (Sac et Sorts).
- **T8. Boutons de pied** : 46 de haut, rayon 6, bordure 2, pixel 8,5 ; destructif en contour `#a13d2b`.
- **T9. Gabarit de page** : padding 12 en haut, 16 sur les côtés, 10 entre blocs.
- **T10. Typographie** : police pixel réservée au titre d'en-tête, aux titres de fenêtre, aux segments, boutons,
  onglets, et aux chiffres et titres du lancer de dé ; jamais pour les titres de carte ni les badges.
- **T11. Glyphes de Press Start 2P** : « É » rend « é », « Î » rend « ± » (« MA±TRISES ») : vérifier la couverture
  Latin-1 de `assets/fonts/PressStart2P-Regular.ttf` ou prévoir un repli.
- **T12. Lancer de dé plein écran** : un seul composant (cadre, tuiles de bonus, états avant / résultat / avantage /
  critique / échec) pour les jets de fiche, d'attaque, de dégâts et le lancer libre.
- **T13. Zone de tap qui agrandit le visuel** : `character_name_tag_chip.dart:97-99` et
  `character_equipment_circle.dart:195-205` ; la zone de tap doit s'étendre sans agrandir le dessin (Q2).
- **T14. Nouveaux jetons** : rayons 8 (carte), 6 (tuile), 4 (badge), 18 (fenêtre), 5 (puce), 7 (sous-carte) ;
  couleurs `#e6d9b6` (séparateur), `#a08862` (placeholder), `#33526e`, et pour le dé plein écran `#24150a`,
  `#170c05`, `#3a2212`, `#c9a25a`, `#f6d77a`, `#fff1b8`, `#b98725`, `#8a6a45`, `#b08c5e`, `#e0705a`.

## Écarts par écran (principaux)

### Perso (V3Perso, V3PersoSuite)
- Marges 22 au lieu de 12/16 ; vide de 42 au lieu de 15 au-dessus du portrait ; 41 au lieu de 28 sous la pastille PV.
- Tuiles Vitesse/CA/Initiative/Inspiration : 57 de haut au lieu de 44, rayon 5 au lieu de 8, écart 10 au lieu de 8,
  bordure d'inspiration 3 au lieu de 2.
- Anneau : contours 3 au lieu de 2,5 (piste) et 2 (cadre) ; bulle de niveau à −98 au lieu de −94.
- Repos / Histoire : boutons de largeur fixe 74 au lieu de largeur au contenu, écart 4 au lieu de 6.
- Jets de sauvegarde : carte de 104 au lieu de 58 ; cases de 44 au lieu de 31, rayon 4 au lieu de 6 ; libellés
  « FOR, DEX… » en majuscules.
- Armes équipées : lien « Équipement › » 10/700 ; « SET PRINCIPAL » 9/800 avec badge EN MAIN à droite ; ligne
  d'arme sur une seule ligne (« Corps à corps · contondant ») avec pastilles « +7 » et « 1d8+4 » ; ligne du bouclier
  (Q9).
- Sorts prêts : points d'emplacements « NIV. 1 ●●●○ », pastille de niveau ronde 22, pastille de dégâts, bouton
  rond doré 26 « lancer » ; lignes de 30 au lieu de 44.

### Apt. Compétences (V3Apt, V3AptSuite)
- Sélecteur 30 de haut au lieu de 52, pixel 7,5 au lieu de 11 ; recherche 34 au lieu de 47.
- « LES 18 COMPÉTENCES » en Work Sans 10/800 sur une ligne ; lignes de 28 avec séparateur ; nom 12,5 (700 si
  maîtrisée) ; caractéristique « DEX » 9/700 avec icône ; bouton de jet 32×22 avec icône d20.
- Maîtrises : une seule carte avec lignes Armures / Armes / Outils (colonne de libellé de 66), puces 10,5/700
  rayon 5 ; casse « Légère, Intermédiaire… ».
- Langues : carte « LANGUES CONNUES » avec ligne libellée « Parlées ».

### Apt. Aptitudes (V3AptAptitudes, V3AptAptitudesSuite)
- Titres « CLASSE » avec « Clerc · Domaine de la vie » à droite, « RACE · Orc », « DONS ».
- Aptitudes à utilisations limitées en tête de groupe, en sous-carte : tuile d'icône 28, points, bouton doré
  « Utiliser » / « Gérer » ou pastille « Utilisée ».
- Autres lignes : 30 de haut, nom sur une ligne, pastille « Niv. N » calée à droite puis chevron.
- Traits raciaux : plus de libellé « Passive » ; cas des traits à utilisations limitées (Q6).

### Sorts (V3Sorts)
- Trois tuiles ATTAQUE / DD DE SAUVEGARDE / CARACTÉRISTIQUE en tête ; pas de recherche ni de filtre dans la page (Q4).
- Emplacements : carte compacte sur une ligne avec crayon.
- Sorts préparés : « 4 / 6 · encore 2 à choisir », jauge 7, pastilles de filtre Tous / Préparés / Non préparés.
- Liste : une carte par groupe (« SORTS MINEURS · toujours prêts », « NIVEAU 1 · 4 emplacements ») ; pastille ronde
  de statut 26 à gauche (doré signet, teal cadenas, pointillé) ; sous-titre « École · action · portée » ; pas de
  grisage (Q10).

### Équip. (V3Equip)
- Tuiles comme T5 ; pastilles sous les cercles à largeur de contenu (T13) ; « ACCESSOIRE » conservé (Q3).
- Équipement porté : ordre armes, armure, bouclier, harmonisés ; icône du bouclier bleue `#5a7fa1`.

### Sac (V3Sac)
- En-tête « SAC » avec loupe et « + » (Q8).
- Tuiles de pièces : libellé en haut, valeur 15/800 dessous, PO en or `#c9962c`, 44 de haut.
- Charge dans une carte, sur une ligne, jauge flexible de 8.
- Une carte par groupe (« ÉQUIPÉ · 6 objets », « DANS LE SAC · 6 objets ») avec lignes séparées, au lieu d'une carte
  par objet ; ligne « Arme · 1 kg » avec pastille d'état à droite (ÉQUIPÉ, SET 2, HARMONISÉ).

### Histoire (V3Histoire, V3SheetHistoire)
- En-tête pixel « HISTOIRE » avec crayon ; bloc d'identité (portrait 48, nom 15/800, ligne race · classe · historique
  · alignement) ; titres de carte en Work Sans 10/800 avec crayon ; galerie en vignettes 64.

### Fenêtres et menu
- Toutes au modèle T1. PV : sélecteur à 3 segments, compteur rond 40 et valeur 96×56, 5 montants rapides en largeur
  égale. Repos : sous-titre « PV actuels », tuiles récapitulatives ; dés de vie conservés (Q13). États : case 22
  violette, pied en rangée. Portrait : 3 lignes à pastille ronde, option « Supprimer » conservée (Q13). Classes : tuile
  d'icône 36, « NIV. » au-dessus de la valeur 19/800, tuile pointillée « Ajouter une classe ». Aide : lignes à
  2 colonnes. Menu ⋮ : 226 de large, icône 16 + libellé 13/700 par ligne, « Supprimer » en brique.
- Détail objet / sort / aptitude : fenêtre unique (Q5) avec pastilles sous le titre, propriétés en tuiles sur
  3 colonnes, description, pied Fermer / Lancer (objet : « RETIRER DU SAC » brique, « DÉSÉQUIPER » doré).

### Lancers de dé (V3De*)
- Plein écran sur fond radial sombre, croix ronde 32, sur-titre et nom, cadre 342×452 à coins crantés et losanges
  dorés, valeur en pixel 34, halo et d20, tuiles de bonus 104×66, sélecteur Normal / Avantage / Désavantage puis
  « FERMER » / « RELANCER ». Variantes avantage (deux dés), critique (doré, rayons) et échec (brique `#a13d2b`).
- Lancer libre : mêmes cadre et fond, 7 tuiles de type de dé, compteurs « NOMBRE DE DÉS » et « MODIFICATEUR »,
  « LANCER », puis « CHANGER » / « RELANCER » ; grille de dés. Bouton flottant 50 avec icône d20.

### Barre d'onglets
- Libellés pixel 6,5 (Q1) ; pastille active 36×22 rayon 11 ; hauteur 51 ; icône Équip. en bouclier plein.

## Compléments relevés par le #416 (29/12/2026)

Écarts absents de l'audit d'origine, vus par `direction-artistique` en comparant l'émulateur aux planches rendues en
image. À traiter par le ticket indiqué.

**Avancé dans le #416 (30/12/2026, demande de Matthias)** : onglet Sac entier (tout le #425, avec ses pastilles de filtre
T7), carte « Armes équipées » de Perso (part du #420, Q9), barre « Arme secondaire » d'Équip. (part du #424). Reste dans
ces tickets : #417 le sélecteur segmenté, les boutons de pied et les filtres de Sorts ; #420 tout sauf les armes ; #424 tout
sauf la barre secondaire.

**Fait par le #417 (30/12/2026)** : T6, T7 et T8 dans toutes les fenêtres basses et toutes les confirmations centrées
(Q14). Composants à réutiliser dans les tickets suivants : `SheetSegmentedControl`, `SheetButton`, `SheetFooter` (dans
`lib/core/widgets/`), plus `SheetDialog` (cadre de tous les dialogues centrés) et `FooterScrollView` (contenu défilant,
boutons fixes tant qu'il reste 96 dp au contenu, sinon tout défile). `test/core/widgets/sheet_footer_guard_test.dart`
échoue si une fenêtre reprend les anciens boutons ou si un dialogue est recomposé à la main. Les pages pleines gardent
le gabarit de leurs propres planches. Les sélecteurs et boutons sur fond sombre (dé, lancer libre) restent au #429 et au
#430 ; les composants ont déjà leur variante sombre.

Relevé pendant le #417, pour le #418 : dans « Filtrer les sorts », le contenu est centré et commence à 43 dp du bord
alors que les boutons sont à 22 (`spell_filter_sheet.dart:85`, colonne extérieure sans `CrossAxisAlignment.stretch`).
Clavier ouvert, la barre de titre de « Nom affiché » monte sous la barre d'état en 320×568 dès ×1,5, et en 360×640 à ×3.
En 320×568 : à ×3, le titre d'une confirmation est coupé au milieu des mots (« Abando / nner ») ; à partir de ×2, les
trois boutons de « Objet du butin » défilent avec le contenu sans que rien ne le signale.

**Nouvelle passe écran par écran (31/12/2026, demande de Matthias pendant le #417)** : toutes les planches V3 (hors
compagnons) rendues en image et comparées à l'app sur l'émulateur. Les contrôles T6, T7 et T8 sont aux cotes des planches ;
les écarts visibles viennent du reste des écrans. Ceux-ci n'étaient prévus nulle part :

- **#420** : pictogrammes des six caractéristiques (icônes Material dans l'app, tracés propres dans `V3Perso`, surtout INT,
  SAG et DEX) ; icône du bouton « Histoire » (livre ouvert au lieu d'une page).
- **#419, barres système** : sur les planches, le bois va jusqu'en haut de l'écran et le contenu jusqu'en bas. Dans l'app sur
  Android, la barre d'état est une bande plus foncée aux icônes noires presque illisibles, et une bande noire reste sous la
  barre d'onglets et sous les fenêtres (aucun `SystemUiOverlayStyle` dans `lib/`).
- **#419, bouton flottant du dé** : environ 55 dp de large au lieu de 50, il cache le bouton de jet de « Tromperie » à 390.
- **#418, fenêtres ouvertes depuis Sorts** encore dans l'ancien cadre : note du ⓘ (`spell_preparation_card.dart`), filtre
  (`spell_filter_sheet.dart`), correction des emplacements (`spell_slot_correction_sheet.dart`), « Infos » d'un sort
  (`spell_info_panel.dart`, avec le #427).
- **#424** : bouton ⓘ absent de l'en-tête d'Équip. ; pictogrammes des cercles « ARME PRINC. » et « ARMURE » différents de
  ceux du Sac, déjà refaits (`item_glyphs.dart`).
- **#428, États** : la planche montre un point de couleur, une description courte et un trait entre les lignes ; l'app montre
  un grand pictogramme, une description longue et une carte par état.
- **#428, Aide** : le texte parle d'une barre d'onglets « Aptitudes, Sorts, Sac et Histoire » et des tuiles « VIT. » et
  « INSP. », qui n'existent plus sous ces noms ; à réécrire d'après `V3SheetAide`.
- **#428, Repos** : la planche tutoie (« Tes sorts préparés »), l'app vouvoie (« Vos sorts préparés ») ; dépend de D136.

**Avancé dans le #417 (31/12/2026, demande de Matthias)** : volet Apt. › Compétences (tout le #421), onglet Sorts (tout le
#423, avec ses états vides et la loupe de la vue partagée), contenu des fenêtres « Ajuster les PV » et « Repos » (part du
#428). Le cadre de fenêtre T1 existe (`showSheetWindow` et `SheetWindow`, `lib/core/widgets/sheet_window.dart`), mais ne
sert qu'à ces deux fenêtres : le #418 l'applique au reste. Autres composants à réutiliser : `SheetRoundButton`,
`SheetInfoTile`, `SheetNote`, `SheetMessageCard`, `AbilityGlyph` (pictogrammes des caractéristiques, à reprendre dans le
#420), `D20Glyph`, `WoodHeaderIconButton`, `SheetSearchField`. Décisions de Matthias du 31/12/2026 : clavier fermé à
l'ouverture d'« Ajuster les PV » ; carte des aptitudes à usage limité retirée de Sorts ; toucher le rond d'un sort le
prépare ou annule sa préparation, sans passer par le détail.

**Fait par le #418 (31/12/2026)** : T1 et Q12, toutes les fenêtres basses de l'app dans le cadre `SheetWindow`
(`showSheetWindow`), sauf les quatre fenêtres de dé, qui gardent leur barre (`DiceSheetHeaderBar`) jusqu'au #429 et au
#430. `SheetWindow.search` garde la recherche au-dessus d'une liste ; `SheetMenu` et `SheetMenuRow` font les menus ;
`TileSurface.of(context)` donne le fond d'un bloc selon qu'il est dans une fenêtre ou sur une page.
`test/core/widgets/sheet_window_guard_test.dart` échoue si une fenêtre est ouverte autrement. Seul le cadre est fait : le
contenu d'Histoire reste au #426, celui des fiches objet, sort et aptitude au #427, celui d'États, Portrait, Classes et
Aide au #428. Les défauts relevés plus haut « pour le #418 » (filtre des sorts, « Nom affiché » clavier ouvert, boutons de
« Objet du butin ») sont traités ; le titre d'une confirmation coupé à ×3 ne l'est pas.

**Fait par le #419 (01/01/2027)** : barre d'onglets (`BottomTabBar`, aussi sur la vue partagée et le groupe), bouton du dé,
en-tête bois sur tous les écrans à bandeau (`WoodHeaderColumn`, `WoodBackHeader`, `WoodHeaderSurface`), barres système. Un
nouvel écran à bandeau utilise `WoodHeaderColumn` et non `Column`, sinon la page ne passe pas sous le trait de 3. Les 50 px
du haut de la planche valent la barre d'état (47) **plus 3**, et non la barre d'état seule. Deux écarts assumés : sur Perso, le
lien de partage a une zone de toucher de 32 de large (les trois icônes de la planche sont trop serrées pour 44) ; la roue
dentée du groupe garde l'icône Material, le tracé de `GroupeTableauDeBord.dc.html:26` étant illisible.

**Fait par le #420 (01/01/2027)** : onglet Perso entier. Le bloc portrait (`CharacterRadialVitalsHub`) est partagé avec
Équip. L'audit donnait 31 et 58 de haut pour une case et la carte des sauvegardes : la planche donne 35 et 75. Écarts assumés :
« JS Dex » et « +5 CA » (#441), dés des soins (#438) et sorts de race (#442) absents des sorts prêts ; à niveau égal, sorts par
ordre alphabétique ; bordure des classes secondaires en `#8a5a34`, comme les tuiles de la V3. Décisions de Matthias du
01/01/2027 : pastilles de classes au-dessus des tuiles (remplace « sous le portrait » de Q13) ; tant qu'un lancer gratuit reste
disponible, le bouton doré ouvre le détail du sort au lieu de dépenser un emplacement.

Décisions de Matthias du 30/12/2026 : le « + » du Sac regroupe objet et récompense ; sur Perso, l'icône d'une arme ouvre
son détail et la ligne lance l'attaque ; une infusion porte un mini-badge violet.

- **#419** : trait foncé de 3 absent sous l'en-tête bois et au-dessus de la barre d'onglets (`V3Perso.dc.html:20, 268`).
- **#420** : écart de 4 au lieu de 10 entre « Attaque » et « DD » (`:195`) ; bordure grisâtre au lieu de `#8a5a34` sur
  les pastilles de modificateur et les boutons Repos / Histoire (`:79, 120`) ; bordure de la pastille PV et couleur de
  « / 26 PV » (`:69-71`) ; 9 au lieu de 8 sous la dernière ligne de « Sorts prêts » (`:190, 256`), réglé par `SheetListRow`.
- **#422** : pastilles « Niv. N » et chevrons arrêtés au milieu de la carte au lieu d'être calés à droite
  (`V3AptAptitudes.dc.html:56-59`) ; `SheetListRow.compact` le corrige.
- **#424** : pastilles HARMONISÉ et INVALIDE d'« Équipement porté » encore codées à la main, alors que
  `SheetBadge` a les variantes `violet` et `brick` ; pas de trait de séparation entre les lignes
  (`V3Equip.dc.html:129, 137, 145, 153`), réglé par `SheetListRow` ; interlettrage de 0,25 hérité de Material sur ces
  lignes et sur les pastilles sous les cercles (`:91, 111` ; `character_equipment_circle.dart:216`, à passer à
  `AppTypography.modifierPill`).
- **#425** : traité par le #416. Non reproductible : libellés et icônes « Munitions », « Anneau » et « Objet merveilleux »,
  que la base ne distingue pas.

## Limites

- Largeur 390 (planche) contre 411 dp (Pixel 7 Pro) : reprendre les valeurs fixes telles quelles en dp et laisser
  les éléments flexibles absorber l'écart, sans mise à l'échelle globale.
- Barre d'état : les 50 px du haut de la planche sont la barre d'état (SafeArea, 47) plus 3, voir le #419.
- Interlignes CSS à reporter en `height:` explicites ; comparer les cotes, pas les pixels (rendu du texte différent).
- Les données de Magnus diffèrent de celles des planches : comparer la structure et le style.
- Le dé dessiné tient la place du modèle 3D : seuls le cadre, les textes et les tuiles sont au pixel.

## Découpage en tickets

1. Jetons, typographie et glyphes (T14, T9, T10, T11), révision du plancher de 11 px (Q1).
2. Composants de contenu : carte, ligne, pastilles, tuile de stat (T2-T5), zone de tap (T13, Q2).
3. Contrôles : sélecteur segmenté, pastilles de filtre, boutons de pied (T6-T8).
4. Modèle unique de fenêtre (T1) dans toute l'app (Q12).
5. Barre d'onglets, bouton flottant, icônes d'en-tête.
6. Perso. 7. Apt. Compétences. 8. Apt. Aptitudes (avec `regles-dnd`, Q6). 9. Sorts. 10. Équip. 11. Sac.
12. Histoire. 13. Fenêtres de détail (Q5). 14. Fenêtres PV, Repos, États, Portrait, Classes, Aide et menu ⋮.
15. Lancer de dé plein écran (T12). 16. Lancer libre plein écran.
17. Compagnons : reporté (Q7).

Les tickets 6 à 16 dépendent des tickets 1 à 4.
