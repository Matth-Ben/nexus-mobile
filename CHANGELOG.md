# Changelog — Nexus JDR (app mobile)

Toutes les évolutions notables de l'application, version par version.
Format inspiré de [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/),
versions au format `X.Y.Z+N` de `pubspec.yaml` (`N` = numéro de build Android,
à incrémenter à chaque envoi sur Google Play).

Chaque version comporte un bloc **Notes de version (stores)** prêt à coller
dans la Play Console (« Notes de version », 500 caractères max, balise
`<fr-FR>`), rédigé pour les joueurs — le détail technique est en dessous.

## Publier une nouvelle version

1. Déplacer le contenu de « Non publié » dans une nouvelle section
   `[X.Y.Z] — AAAA-MM-JJ` et rédiger ses notes de version (stores).
2. Monter `version:` dans `pubspec.yaml` (`X.Y.Z+N`, `N` toujours supérieur
   au précédent) via une PR `chore: version X.Y.Z+N`.
3. Une fois la PR mergée, poser le tag annoté `vX.Y.Z` sur le commit de merge
   et le pousser : `release-android.yml` construit l'App Bundle signé et le
   joint à la Release GitHub.
4. Téléverser `app-prod-release.aab` dans la Play Console (piste de test ou
   production) et coller les notes de version.
5. Une fois la version installable depuis le store, passer
   `app_versions.latest_version` à `X.Y.Z` pour la plateforme concernée
   dans Supabase (`update public.app_versions set latest_version = 'X.Y.Z'
   where platform = 'android';`). C'est ce changement, et lui seul, qui
   envoie la notification push « Nouvelle version disponible » et affiche
   la bannière de mise à jour dans l'app.

---

## [Non publié]

### Ajouté

- Onglet "Personnage" : nouvelle carte "SORTS PRÊTS" pour les personnages lanceurs de
  sorts, listant les sorts actuellement prêts à être lancés triés par niveau, avec le
  DD de sauvegarde et le bonus d'attaque de sorts de chaque classe qui lance (un lanceur
  multiclassé, ex. Magicien/Occultiste, voit ses 2 DD/bonus d'attaque distincts, jamais un
  total fusionné) et un lien "Gérer ›" vers l'onglet "Sorts" — carte masquée pour un
  personnage non lanceur, sauf Tieffelin 2024 (voir ticket #403 plus bas) (ticket #369,
  chantier "Fiche V3").
- Carte "ARMES ÉQUIPÉES" : le personnage a désormais un set d'armes "actif" unique parmi
  son set principal/secondaire, visible via un badge "EN MAIN" ; un lien "Prendre en main"
  permet de basculer le set inactif en set actif, sans déséquiper l'autre set (ticket #369).
- Onglet "Équip." : contenu réel (poupée d'équipement radiale centrée sur le portrait, même
  bloc central que l'onglet "Personnage") — 3 emplacements fixes Arme principale/Armure/
  Bouclier et 3 emplacements accessoire génériques acceptant n'importe quel objet porté
  (nouvelle colonne `items.is_wearable_accessory`, catalogue non encore repeuplé : ces 3
  cercles restent vides pour l'instant) ; tuile de résumé CA/Discrétion agrégée (nouveau,
  OR logique sur tous les objets équipés)/Charge/Harmonisés ; rangée du set d'armes inactif
  avec action "Échanger" (même écriture que "Prendre en main" du ticket #369) ; carte
  "ÉQUIPEMENT PORTÉ" (poids par objet, lien "Voir le sac ›") (ticket #370).
- Onglet "Apt." : scindé en 2 segments "Compétences"/"Aptitudes" (segmented control) — les
  18 compétences, maîtrises armures/armes/outils et langues connues restent dans
  "Compétences" (sélectionné par défaut) ; aptitudes de classe, choix de race, traits
  raciaux, dons et invocations connues passent dans "Aptitudes". Matrice d'états des
  cartes d'aptitude (classe/dons/traits raciaux) : passive sans badge, passive avec badge
  "Niv. {N}", passive avec badge violet "Sort : {nom}"/"Sorts : {nom1}, {nom2}…" pour une
  aptitude liée à un sort inné (ex. "Mille formes"), à usage limité disponible (pastilles de
  charges) ou épuisée (badge "Épuisée") — le bouton "Utiliser" existant n'est pas retouché.
  Le badge "Sort(s) : …" des traits raciaux (ex. Tieffelin "Legs infernal" → Thaumaturgie,
  Génasi — 4 sous-races — et Elfe noir/Drow) repose sur une table de correspondance codée
  en dur, dont le contenu a été vérifié directement en base plutôt que deviné ; la donnée
  Tieffelin a été complétée par le ticket #384 (voir plus bas) et les lignées elfiques
  2024 ne sont pas codées, inatteignables par un personnage
  réel à ce jour (voir `docs/dette-technique.md`). Le panneau "Infos" d'une aptitude de
  classe et d'un don affiche désormais son activation (Action/Action bonus/Réaction/Passif),
  son déclencheur de réaction et sa portée quand renseignés (ticket #371).
- Suivi d'usage limité par repos étendu aux dons (carte "DONS" de l'onglet "Apt.", ticket
  #372) : un don comme Chanceux (3/repos long) affiche désormais ses pastilles de charges
  et un badge "Épuisée", avec un bouton "Utiliser" dans son panneau "Infos" — même matrice
  d'états et même mécanique de recharge au repos (court/long) que les aptitudes de classe
  du ticket #371. Nécessite la migration DeepCore de contenu
  `20261222150000_feats_uses_per_rest_seed.sql` (peuplement de `feats.uses_per_rest` pour
  Chanceux/Initié à la magie/Adepte martial), appliquée séparément par Matthias.
- Suivi d'usage limité par repos étendu aux traits raciaux (carte "TRAITS RACIAUX" de
  l'onglet "Apt.", ticket #373) : "Mains guérisseuses" et "Révélation céleste" de l'Aasimar
  (2024) affichent désormais leurs pastilles de charges et un badge "Épuisée", avec un
  bouton "Utiliser" dans leur panneau "Infos" — même matrice d'états et même mécanique de
  recharge au repos (court/long) que les dons/aptitudes de classe des tickets #371/#372.
  "Révélation céleste", utilisable seulement à partir du niveau 3 (RAW), reste affichée
  EXACTEMENT comme un trait passif ("Passive", aucun compteur, aucun bouton) tant que ce
  niveau n'est pas atteint. Tout autre trait racial continue d'afficher "Passive" sans
  changement (table de « promotion » minimale `race_trait_limited_uses`, pas une
  extraction complète de `races.traits`/`traits_2024`). Nécessite les migrations DeepCore
  `20261222160000_race_trait_limited_uses.sql`/`20261222170000_apply_rest_race_trait_uses.sql`/
  `20261222180000_race_trait_limited_uses_seed.sql`, appliquées séparément par Matthias.
- "Bricolage magique" (aptitude Artificier, carte "APTITUDES DE CLASSE" de l'onglet "Apt.",
  ticket #374) : affiche désormais un compteur "X/Y" (objets actuellement actifs / plafond)
  et un bouton "Utiliser" — contrairement aux dons/traits/autres aptitudes à usage limité
  des tickets #371/#372/#373, Y suit dynamiquement le modificateur d'Intelligence courant du
  personnage (jamais une valeur figée, recalculé à chaque affichage) et ce n'est jamais une
  recharge par repos (plafond de concurrence pur, RAW) : investir un nouvel objet au-delà du
  plafond éteint automatiquement le plus ancien effet actif. "Utiliser" ouvre un sélecteur
  des objets d'inventaire non magiques du personnage. Nécessite la migration DeepCore
  (PR #91, appliquée en production par le chef de projet) qui classe cette aptitude en
  `counter_kind = 'plafond_concurrence'`.
- "Infusion d'objets" (aptitude Artificier, carte "APTITUDES DE CLASSE" de l'onglet "Apt.",
  ticket #375, lève D93) : la ligne porte désormais un bouton "Gérer" ouvrant une nouvelle
  sheet "Gérer mes infusions" qui assigne chaque infusion connue à un objet précis de
  l'inventaire (n'importe quel objet non magique possédé, équipé ou non, RAW) — affichée
  ensuite sur Perso/Apt./Sac. Plafond RAW d'objets infusés simultanément par niveau
  d'Artificier (2/3/4/5/6 aux niveaux 2/6/10/14/18) affiché en tête ("X/Y objets infusés"),
  avec un rappel textuel de la fenêtre RAW "fin de repos long uniquement" (non bloquant côté
  client, décision produit — seul le plafond réel refuse réellement une action, erreur
  serveur). Nécessite les migrations DeepCore `20261222210000_character_class_options_stable_fk.sql`/
  `20261222220000_character_infused_items.sql` (PR DeepCore #92, appliquées en production).
- Onglet "Sorts" (ticket #376, chantier "Fiche V3") : chaque ligne de sort affiche désormais
  son école de magie (libellé localisé et normalisé FR/EN, jamais le texte brut stocké en
  base). Le panneau "Infos" d'un sort affiche en plus un champ "Sauvegarde : [Carac] · DD [X]"
  par classe lanceuse du personnage déduite pour ce sort (absent pour un sort purement inné
  ou d'origine inconnue sur un multiclassé) — même calcul DD que la carte "Sorts prêts" de
  l'onglet "Personnage" (ticket #369), mutualisé via `SpellcastingStatsCalculator.statsForSpell`,
  jamais recalculé. Un sort partagé entre plusieurs classes lanceuses (RAW confirmé par
  `regles-dnd`, Sage Advice Compendium : pas de DD canonique unique, le joueur choisit la
  caractéristique à chaque lancer) affiche alors plusieurs lignes, chacune précisant sa classe.
- Harmonisation des objets magiques selon les règles (ticket #379, chantier "Fiche V3") :
  on s'harmonise à un objet pendant un repos court ou long (un seul objet par repos, section
  "Harmonisation" de la feuille de repos) ; rompre une harmonisation est instantané, avec
  annulation. Prérequis d'objet vérifiés (classe, espèce, lanceur de sorts…) avec avertissement
  « à vérifier avec votre MJ » quand l'app ne peut pas trancher, harmonisation « invalide »
  (bonus suspendus) si un prérequis n'est plus rempli, pas deux exemplaires du même objet,
  plafond de l'Artificier (4/5/6 aux niveaux 10/14/18). La mort, la fin ou le déplacement
  d'une infusion rompent l'harmonisation. Le +1 de Tir répété et d'Arme radieuse ne
  s'applique qu'à une arme harmonisée ; case « Cette réplique requiert l'harmonisation » pour
  la Réplique d'objet magique. Migrations DeepCore PR #94 et #95, appliquées en production.
- Tieffelin (ticket #384) : en règles 2024, les sorts des niveaux 3 et 5 du Legs fiélon se
  lancent aussi avec un emplacement de sort (en plus de l'utilisation gratuite par repos
  long) ; la caractéristique d'incantation des sorts innés raciaux (Int/Sag/Cha au choix en
  2024, Charisme en 2014) est choisie à la création, demandée sur la fiche si elle manque, et
  sert au DD affiché ; Représailles infernales du Legs infernal 2014 indique « lancé comme un
  sort de niveau 2 » ; badge « Sort(s) inné(s) » complété (Legs infernal 2014, Présence
  d'outre-monde et Legs fiélon 2024). Nécessite la migration DeepCore PR #96.
- Carte "SORTS PRÊTS" : les sorts du Legs fiélon du Tieffelin 2024, toujours préparés, ont
  leur propre groupe avec le DD et le bonus d'attaque de la caractéristique raciale ; un sort
  aussi préparé par la classe reste dans le seul groupe de la classe. La carte s'affiche aussi
  pour un Tieffelin 2024 sans classe lanceuse (tickets #403 et #405, D382).

### Corrigé

- Modification d'un personnage : dans "Annuler les modifications ?", le bouton qui perd les
  modifications s'appelait "ANNULER". Il s'appelle maintenant "ABANDONNER", et la fenêtre est
  traduite en anglais (ticket #418).
- "Ajuster" et "Changer" des pièces : après un passage de "Ajouter" à "Retirer" ou un changement de
  pièce, le champ pouvait afficher un montant plus grand que celui qui était vraiment appliqué
  (ticket #418).
- Fenêtres à enregistrer (histoire, journal, e-mail, mot de passe, pseudo, export, dissolution d'un
  groupe) : si l'enregistrement échoue, le message d'erreur est ramené à l'écran. Il pouvait rester
  caché au-dessus ou sous le clavier (ticket #418).
- Petit téléphone, grande police et clavier ouvert : le titre de "Pseudo" passait sous la barre
  d'état et le champ du nom d'un objet personnalisé disparaissait (ticket #418).
- Fenêtres de confirmation : avec une grande police ou sur un petit téléphone, une partie des
  boutons sortait de l'écran. Le texte défile maintenant et les boutons restent atteignables, y
  compris clavier ouvert (ticket #417).
- Onglet "Sorts" d'un Occultiste : le bandeau "Magie de pacte" débordait de l'écran avec une
  grande police (ticket #417).
- Groupes et fiches personnage : l'ouverture d'un groupe ou d'une fiche échouait (« Could not embed because more than
  one relationship was found for 'characters' and 'character_inventory' ») depuis l'ajout du Bricolage magique côté
  base ; masqué tant que l'app affichait ses données en cache (ticket #411).
- Builds de test (dev et staging) : l'écran « mise à jour obligatoire » s'affichait à tort, le
  suffixe de version (`-dev`, `-staging`) faisant lire `1.0.0` ; la version publiée n'était pas
  concernée (ticket #409).
- Tieffelin en règles 2014 : il recevait à tort Trait de feu en sort inné (legs Infernal de
  2024) ; il a désormais son propre Legs infernal (Thaumaturgie, Représailles infernales au
  niveau 3, Ténèbres au niveau 5) et le texte du trait ne mentionne plus « Repli sinistre »
  (ticket #384).
- Un sort purement inné n'emprunte plus le DD de la classe du personnage (ticket #384).
- Un sort du Legs fiélon 2024 que la classe connaît sans l'avoir préparé se lance désormais
  avec un emplacement, au DD racial, et n'est plus grisé ni rangé parmi les sorts non préparés
  de l'onglet "Sorts" ; un Tieffelin 2014 portant encore le legs de 2024 ne peut plus lancer
  ces sorts innés avec un emplacement (ticket #403).
- Classe d'armure de l'Artificier : les infusions Défense améliorée (+1, +2 à partir du
  niveau 10 d'Artificier, sur l'armure ou le bouclier porté) et Bouclier de répulsion (+1,
  bouclier harmonisé) sont désormais comptées, sur la fiche, la liste des personnages,
  l'onglet Membres du groupe et côté MJ (Grimoire) ; la CA affichée était trop basse de 1
  à 3 (ticket #400, D371). Nécessite la migration DeepCore PR #97.
- Sorts : sur réseau lent, un second sort lancé depuis une fenêtre déjà ouverte pouvait ne pas dépenser
  d'emplacement. Même chose pour deux lancers de suite depuis "Préparer mes sorts" (ticket #420).
- Onglet "Perso" : toucher le modificateur sous une caractéristique (ex. "+3") lance le jet, comme le
  cercle (ticket #420).
- Nombre d'utilisations des aptitudes de classe, juste à chaque niveau (ticket #444) :
  - Forme sauvage, Conduit divin, Fougue guerrière et Inflexible n'ont plus qu'un compteur. Un
    Druide de niveau 4 à 7 avait 4 Formes sauvages au lieu de 2, un Clerc 6 avait 3 Conduits
    divins au lieu de 2. Une utilisation dépensée le reste après un passage de niveau.
  - Rage et points de sorcellerie augmentent avec le niveau ; ils restaient à 2. Après la mise à
    jour, le nouveau total se remplit au prochain repos long (ex. 2/5 jusque-là).
  - Rage et Forme sauvage sont "Illimité" au niveau 20.
  - Valeurs des règles 2014, aussi pour un personnage 2024 tant que les textes affichés sont
    ceux de 2014.
- Aasimar : Mains guérisseuses et Révélation céleste ont enfin leur compteur (ticket #444).
- Utiliser deux fois de suite une aptitude, un don ou un trait de race coûte toujours deux
  utilisations, même si la fiche est relue pendant que la fenêtre est ouverte (ticket #444).

### Modifié

- Fiche personnage, mise en conformité avec les maquettes (chantier "Fiche V3", ticket #416) :
  cartes, tuiles de statistiques (CA, vitesse, monnaies…), pastilles et puces ont partout les
  mêmes dimensions, et les titres de carte sont dans une police plus lisible. Les petites puces
  et les liens d'en-tête sont dessinés plus petits, mais réagissent au doigt sur une zone plus
  large que leur dessin.
- Onglet "Personnage", carte "ARMES ÉQUIPÉES" refaite d'après la maquette : une ligne par arme
  avec son bonus d'attaque et ses dégâts, et une ligne pour le bouclier avec la CA qu'il
  apporte. Toucher la ligne lance l'attaque, toucher l'icône ouvre le détail de l'arme
  (ticket #416).
- Onglet "Équip." : barre de l'arme secondaire refaite d'après la maquette (ticket #416).
- Onglet "Sac" refait d'après la maquette : une carte "ÉQUIPÉ" et une carte "DANS LE SAC" avec
  une ligne par objet, monnaies en toutes lettres, charge sur une seule ligne. La loupe de
  l'en-tête ouvre une recherche par nom, et le "+" remplace les deux boutons du bas de liste
  (objet du catalogue, objet personnalisé ou récompense). Le nombre d'objets harmonisés ne
  s'affiche plus que sur l'onglet "Équip." (ticket #416).
- Sélecteurs et boutons des fenêtres, d'après les maquettes (chantier "Fiche V3", ticket #417) :
  les sélecteurs à segments (Compétences / Aptitudes, Dégâts / Soins / PV temp., Repos court /
  long…) et les boutons du bas des fenêtres et des confirmations ont partout le même dessin,
  plus fin. L'action principale est toujours à droite. Avec une grande police, deux boutons qui
  ne tiennent plus côte à côte s'empilent au lieu de rétrécir.
- Toutes les fenêtres qui montent du bas de l'écran ont le même cadre, d'après les maquettes :
  coins arrondis, poignée, titre et croix ronde, à la place de la barre de bois. Elles prennent
  la hauteur de leur contenu. Dans "Ajouter un objet", "Préparer mes sorts" et les autres
  fenêtres à longue liste, la recherche reste en haut pendant que la liste défile. Les fenêtres
  de dé gardent leur habillage pour l'instant (ticket #418).
- Montants d'argent (prix, pièces, change) : mêmes boutons et même champ que dans "Ajuster les PV".
  Toucher le champ sélectionne le montant, la saisie le remplace. "Choisir ton rôle" a le même
  dessin à la création et à l'arrivée dans un groupe (ticket #418).
- Import depuis aidedd.org : "Garder comme élément personnalisé" est maintenant la première
  ligne de la liste, au lieu d'un bouton en bas (ticket #418).
- Barre d'onglets, bouton du dé et en-têtes refaits d'après les maquettes : icônes dessinées (un bouclier
  pour "Équip."), libellés plus petits, trait foncé sous l'en-tête et au-dessus des onglets. Le bouton du
  dé est un peu plus petit et cache moins la liste. Le même en-tête sert au profil, aux groupes, au partage
  et au combat (ticket #419).
- L'app occupe tout l'écran : plus de bande foncée derrière l'heure, ni de bande noire en bas à partir
  d'Android 10. L'heure et les boutons du système restent lisibles (ticket #419).
- Messages en bas d'écran ("Objet ajouté", "Annuler"...) : petit cadre brun détaché du bord, comme sur la
  maquette, au lieu d'une bande grise (ticket #419).
- "Connexion impossible" a maintenant une flèche de retour (ticket #419).
- Import depuis aidedd.org : "Valider le personnage" reste accessible sur un petit téléphone avec la police
  au maximum (ticket #419).
- Onglet "Perso" refait d'après la maquette : portrait et points de vie, icônes des six caractéristiques,
  Repos, Histoire et états sur une ligne, jets de sauvegarde, pastilles de classes. Avec une grande police,
  plus aucune valeur n'est coupée ni recouverte (ticket #420).
- "Sorts prêts" montre les emplacements restants, le niveau et les dés de chaque sort. Le bouton doré lance
  un sort sans passer par l'onglet "Sorts", avec le même message pour annuler. Si un lancer gratuit est
  encore disponible (Legs fiélon), il laisse choisir entre le gratuit et l'emplacement (ticket #420).
- Arme de pacte : toucher l'arme lance ses dégâts (ticket #420).
- Onglet "Sorts" refait d'après la maquette : bonus d'attaque, DD et caractéristique en trois
  tuiles, emplacements sur une ligne, décompte des sorts préparés avec sa jauge, puis une carte
  par niveau. Le rond à gauche d'un sort montre s'il est préparé, à préparer ou toujours prêt,
  et le toucher prépare le sort ou annule sa préparation. La recherche s'ouvre avec la loupe de
  l'en-tête, y compris dans la vue partagée. Les aptitudes à usage limité ne sont plus répétées
  dans cet onglet : elles restent dans "Apt.", "Aptitudes" (ticket #417).
- Onglet "Apt.", volet "Compétences" refait d'après la maquette : les 18 compétences dans une
  seule carte, avec leur caractéristique, leur bonus et un bouton de jet, puis une carte
  "MAÎTRISES" (armures, armes, outils) et une carte "LANGUES CONNUES" (ticket #417).
- Fenêtres "Ajuster les PV" et "Repos" refaites d'après les maquettes. Le clavier ne s'ouvre
  plus tout seul sur "Ajuster les PV" : toucher le montant l'affiche. "Repos" annonce les PV et
  les emplacements obtenus avant de valider (ticket #417).
- Réorganisation de la barre d'onglets de la fiche personnage : l'onglet "Histoire" est
  remplacé par un bouton dédié sur l'onglet "Personnage", et un nouvel onglet "Équipement"
  (contenu à venir) prend sa place dans la barre (Perso/Apt./Sorts/Équip./Sac) — première
  étape du chantier "Fiche V3" (ticket #368).

---

## [1.0.12] — 2026-12-17 (build 13)

### Notes de version (stores)

```
<fr-FR>
Nouveautés :
• Liste de groupe : les vrais portraits des joueurs remplacent les pastilles de couleur
Améliorations :
• Fiche personnage : portrait et barre de vie recentrés, caractéristiques et jets de sauvegarde retravaillés pour plus de lisibilité
• Les bottom sheets à champ de texte ne sont plus recouvertes par le clavier
</fr-FR>
```

### Ajouté
- Liste de groupe : les pastilles de couleur sous chaque groupe sont
  remplacées par les vrais portraits des joueurs (MJ exclu, borné à 6 avec
  un badge « +N » au-delà) et le texte « X membres » devient « X joueurs »
  (exclut désormais le MJ et la ligne en attente d'un personnage) (#331).

### Modifié
- Onglet Personnage (fiche radiale, ticket #340 et suite) : nombreux
  ajustements visuels issus de la comparaison directe avec le fichier
  source de la maquette plutôt que des captures d'écran — portrait et
  anneau de points de vie recentrés horizontalement, anneau reflétant
  désormais le ratio PV actuels/max (au lieu d'un cercle plein), pastille
  de bonus/malus et bulle de niveau redimensionnées, libellés complets
  (Vitesse/CA/Initiative/Inspiration), grille de jets de sauvegarde à 6
  cases avec indication de maîtrise, ligne Repos/États unifiée quel que
  soit le nombre d'états actifs (bouton d'ajout toujours collé aux états,
  indicateur de défilement affiché seulement en cas de débordement réel)
  (#345, #347, #349, #351, #353, #355, #357, #359).

### Corrigé
- Les bottom sheets à champ de texte (notes, histoire, objets, signalement
  de bug…) ne sont plus recouvertes par le clavier (#334).

---

## [1.0.11] — 2026-12-04 (build 12)

### Notes de version (stores)

```
<fr-FR>
Nouveautés :
• Objets : fixe ou modifie le prix de n'importe quel objet, dans l'inventaire et dans le butin de groupe
• Combat du MJ : bouton « Tour suivant » pour avancer, et mise en attente d'un participant sans le retirer du combat
</fr-FR>
```

### Ajouté
- Prix d'un objet modifiable partout (inventaire, butin de groupe,
  surcharge du coût officiel d'un objet du catalogue) ; pastille
  « Modifié » quand le prix d'un objet du catalogue a été changé (#316).
- Combat de groupe : bouton MJ « Tour suivant » (#317) et mise en attente
  ou remise active d'un participant, sans y retirer sa place dans le
  combat (#318).
- Catalogues d'objets préparés pour une future arrivée de contenu 2024
  (filtre par édition) et classement courante/martiale des armes aligné
  sur la donnée du catalogue plutôt que sur son nom, pour qu'un futur
  renommage ne puisse plus le faire perdre. Aucun effet aujourd'hui :
  aucun objet 2024 n'existe encore en base. Un défaut introduit par ce
  chantier (perte du bonus de maîtrise à l'attaque pour une arme
  renommée) a été trouvé et corrigé par `regles-dnd` en cours de
  développement, avant tout merge — jamais livré à un joueur (#319).

---

## [1.0.10] — 2026-11-26 (build 11)

### Notes de version (stores)

```
<fr-FR>
Butin de groupe :
• Touche un objet pour voir sa fiche, le modifier, te l'attribuer ou le retirer
• Ajout comme dans l'inventaire : catalogue, objets personnalisés avec arme ou armure
• Monnaie du butin modifiable : ajouter, retirer, convertir
Récompense :
• Même formulaire d'objet personnalisé que l'inventaire
</fr-FR>
```

### Ajouté
- Butin de groupe : toucher un objet ouvre sa fiche (provenance, quantité,
  détails et description), avec « S'attribuer », « Modifier » et
  « Retirer du butin » (avec confirmation). Tout membre du groupe peut
  modifier ou retirer un objet, MJ sans personnage compris (#314).
- Butin de groupe : la monnaie commune se modifie comme celle de
  l'inventaire (ajouter, retirer, convertir, en touchant une pièce ; les
  cinq pièces restent affichées, même à 0), en plus de « Répartir vers mon
  inventaire » (#314).

### Modifié
- Butin de groupe : l'ajout d'objets reprend celui de l'inventaire
  (catalogue avec sélection multiple, objet personnalisé en deux temps :
  arme, armure, bouclier ou autre) et les objets s'affichent comme dans
  l'inventaire ; le lien « S'attribuer » de chaque ligne laisse la place à
  la fiche (#314).
- Récompense de l'inventaire : l'objet personnalisé utilise le même
  formulaire en deux temps que l'inventaire (#314).
- Butin de groupe : un objet attribué arrive dans l'inventaire avec toutes
  ses caractéristiques (description, dégâts, CA, bonus, harmonisation)
  (#314).
- Butin de groupe : hors connexion, le butin reste consultable mais ne se
  modifie plus (message affiché) ; si un autre membre vient de modifier ou
  d'attribuer le même objet, rien n'est écrasé et le butin se recharge
  (#314).

### Côté serveur (DeepCore, visible dans l'app)
- Garde-fou du butin de groupe, appliqué en production : une ancienne
  version de l'app (1.0.9 ou avant) ne peut plus effacer ni écraser les
  objets ajoutés ou modifiés par la 1.0.10. Elle peut encore s'attribuer
  un objet (en partie ou en totalité) ou ajouter seulement de la monnaie,
  sans rien effacer ; tout le reste est refusé avec un message qui invite
  à mettre l'app à jour (DeepCore #69). La 1.0.10 sera la version minimale
  exigée une fois publiée (mise à jour forcée, décision 92).

---

## [1.0.9] — 2026-11-26 (build 10)

### Notes de version (stores)

```
<fr-FR>
Nouveautés :
• Combat en direct lancé par le MJ : initiative au d20, alerte « À toi de jouer »
• Sorts : textes officiels en français (319 sorts), dés de dégâts et infos corrigés, filtres, rituels
• Fiche : états (à terre, agrippé…), armes et armures personnalisées, avantage/désavantage
• Hors ligne : monnaies, états, journal et inventaire aussi enregistrés
• App disponible en anglais (Profil > Langue)
</fr-FR>
```

### Ajouté
- Combat de groupe : le MJ lance un combat depuis l'onglet Membres,
  ajoute des monstres et départage les égalités ; l'ordre d'initiative est
  partagé en direct ; le joueur saisit son initiative (jet de d20 intégré) ;
  bandeau de combat sur l'écran du groupe et sur la fiche (#299, #300,
  #301).
- Combat mené depuis Grimoire : suivi en direct de l'ordre d'initiative,
  envoi de l'initiative au MJ, « À toi de jouer », MJ hors ligne (#307) ;
  signal visible sur tous les écrans, suivi de tous les groupes,
  notifications de combat et interrupteur « Combat et révélations du MJ »
  dans Profil > Notifications (#308).
- Groupes : « Devenir MJ » dans les paramètres du groupe pour le
  propriétaire qui y joue un personnage (#303) ; carte « Campagne » (titre
  et résumé de l'histoire) et aperçu du groupe avant de le rejoindre
  (#304).
- Groupes : carnet de notes ouvert au MJ sans personnage (#226) et découpé
  en plusieurs entrées (#230) ; badge de statut (morts, PV bas) par groupe
  dans la liste (#227) ; option MJ sans personnage expliquée (#223) ;
  pastille « +N » des états d'un membre qui ouvre la liste complète (#285).
- Langue de l'app : français ou anglais, d'après le téléphone ou au choix
  dans Profil > Langue (#196) ; tous les textes de l'app traduits (#197,
  #198, #200 à #221, #284).
- États (conditions) informatifs sur la fiche, visibles du MJ (#252,
  #253, #280).
- Objets personnalisés : description et dégâts d'arme (#186) ; formulaire
  en deux temps, armes équipables avec attaque et dégâts calculés, armures
  et boucliers avec CA calculée, modification d'un objet existant (#293 à
  #297).
- Jets de dés : avantage et désavantage, jets de sauvegarde touchables
  (#275) ; dé 3D animé pour le d20 (#276).
- Sorts : annuler un lancer et corriger les emplacements à la main (#269) ;
  filtres par niveau, école et concentration (#272) ; avertissement de
  concentration (#273) ; pastille « R » des rituels et durée dans le
  panneau Infos (#302) ; filtre de préparation mémorisé (#187).
- Fiche : carte « Emplacements de sorts » par niveau, message dédié pour
  un personnage qui ne lance pas de sorts, signal « À 0 PV » (#241) ;
  saisie directe des PV et des monnaies, conversion de pièces (#242) ;
  avertissement d'armure ou de bouclier non maîtrisé (#274).
- Montée de niveau : bouton Info sur les choix (sorts, invocations,
  manœuvres...) (#191) ; dons étiquetés « Épopée » ou « Campagne » (#291).
- Liste des personnages : PV et CA sur chaque carte, tri, annulation d'un
  archivage (#279, #290).
- Hors ligne : liste des personnages en cache (#195) et fiches en jeu
  préchargées (#288) ; file d'attente étendue aux états, monnaies,
  réglages d'état, journal et inventaire (ajout, retrait, usage, catalogue,
  butin) (#258, #260 à #265) ; bandeau de synchronisation, dernière
  synchro dans le Profil (#254), alertes de conflit (#266) et panneau des
  alertes (#289).
- « Signaler un bug » : type « Contenu à corriger » et capture d'écran
  facultative (#185).
- Connexion avec Apple, sur iOS seulement (#192).

### Modifié
- Liste des personnages en un seul défilement (#286) ; bandeau « Nouvelle
  version » réduit à une ligne pendant une alerte de synchronisation
  (#298).
- Une seule armure et un seul bouclier équipés à la fois ; la CA retient la
  meilleure combinaison (#305).
- Police pixel plafonnée avec un texte agrandi, textes courants en police
  de corps (#247, #249, #250, #256, #257, #259).
- « Réussite/Échec critique » devient « 20 naturel/1 naturel » hors
  attaques (#275).
- Favoris de sorts retirés (#268) ; case « KG » de l'inventaire retirée,
  en double avec la jauge de charge (#188).
- Export des données plus complet (profil, groupes, notes de groupe),
  textes de confidentialité et de permission iOS précisés (#193, #194).
- Crédits & licences : mentions exactes du SRD 5.1 et du SRD 5.2 (#310).
- Démarrage à froid borné, même sans réseau (#271) ; FAQ mise à jour (#244,
  #270).

### Corrigé
- Pastille de dégâts des sorts : plus de soins, durées ni dégâts subis par
  le lanceur ; 7 sorts offensifs reçoivent la leur (#311).
- Création : races et sous-races sans contenu 2024 masquées, nom suggéré
  en race personnalisée (#189, #190).
- Montée de niveau : les sorts déjà au grimoire ne sont plus proposés comme
  nouveaux (#240) ; fiche à jour juste après (#231).
- Repos long après un repos court : dés de vie bien récupérés, et leur
  nombre affiché (#277).
- Maîtrise des armes et import XML alignés sur les noms du catalogue (#237,
  #239) ; vitesse affichée en mètres (#238).
- Groupes : arrivée et départ d'un membre en temps réel (#232, #234) ;
  onglet Membres en grand texte et textes de « Rejoindre un groupe »
  (#306).
- Partage d'un personnage : message d'activation et écran traduit (#246,
  #278).
- Hors ligne : écritures en attente plus fiables (#251, #267, #281), liste
  affichée tout de suite (#290), bouton « Récompense » utilisable (#271).
- Chevalier occulte et Escroc arcanique sans emplacements : message exact
  (#280).
- Compte : un nom, un avatar ou une langue changés ailleurs ne sont plus
  écrasés, et la suppression de l'avatar est effective (#309).
- Débordements avec un texte agrandi (#243, #283, #287).

### Côté serveur (DeepCore, visible dans l'app)
- Texte officiel du SRD 5.1 français pour les 319 sorts du SRD (DeepCore
  #63, #64) ; école, portée, temps ou durée corrigés pour 20 sorts
  (DeepCore #65).
- Objets 2014 : textes du SRD 5.1, 9 valeurs corrigées (DeepCore #60).
- Import XML : une ébauche (race, historique ou sort inconnu) n'est
  supprimable que par son auteur, vide pour les autres joueurs, et leur
  nombre est plafonné (DeepCore #62, #66).

### Interne
- Documentation, CI, tests (scénarios d'intégration, harnais de la file
  hors ligne, filet de la CA) et code généré : #183, #184, #222, #224,
  #225, #228, #229, #233, #235, #236, #245, #248, #255, #282, #292, #312.

---

## [1.0.8] — 2026-10-26 (build 9)

### Notes de version (stores)

```
<fr-FR>
Création :
• Règles 2014 ou 2024 au choix par personnage (races différenciées)
• Connexion Google, pseudo optionnel, écran de bienvenue
Personnages :
• Sélection multiple et suppression groupée
• Classe d'Armure ajustable
• Traits raciaux et dons dans Aptitudes
• Tir arcanique, Gravure runique, Infusions
Groupes :
• CA de chaque membre, MJ affiché en premier
Corrigé : montée de niveau du Moine, sous-classe à l'import XML, limite de sorts préparés
</fr-FR>
```

### Ajouté
- Choix de l'édition des règles (2014 ou 2024) par personnage à la
  création (#171), avec des règles raciales différenciées selon l'édition
  (#182).
- Connexion avec Google et pseudo optionnel à l'inscription (#147).
- Carrousel de bienvenue à la première connexion (#148).
- Liste des personnages : sélection multiple, suppression groupée et menu
  d'actions au clic long (#156).
- Ajustement manuel de la Classe d'Armure d'un personnage (#178).
- Onglet Aptitudes : carte des traits raciaux et des dons (#179).
- Tir arcanique, Gravure runique et Infusion d'objets câblés dans la
  progression de classe (#159).
- Groupes : Classe d'Armure de chaque membre affichée dans l'onglet
  Membres (#177).

### Modifié
- Groupes : le MJ est affiché en premier dans la liste des membres (#146).
- Les choix nommés de niveau 1 sont modifiables en édition de personnage
  (#173).
- Changer d'édition des règles pendant la création réinitialise la race
  choisie (#182).

### Corrigé
- Un groupe ne disparaît plus quand le personnage qui y était lié est
  supprimé (#146).
- Montée de niveau débloquée pour le Moine Voie des quatre éléments
  (#150), et résolution de ses disciplines élémentaires (#154).
- Maîtrises de multiclassage de l'Artificier ajoutées (#149).
- Aptitudes de sous-classe affichées sur la carte Compétences (#153).
- Limite de sorts préparés plafonnée au vrai modificateur de
  caractéristique (#155).
- Import XML : la sous-classe résolue est bien enregistrée (#181).
- Liste des personnages : message hors ligne dédoublonné, carte protégée
  pendant une suppression groupée (#157).

---

## [1.0.7] — 2026-10-15 (build 8)

### Notes de version (stores)

```
<fr-FR>
Personnages :
• Sorts innés et sorts de classe gérés séparément (plus de confusion)
• Dés de vie suivis par classe au repos (multiclasse)
• Limite de sorts préparés par classe (multiclasse)
• Artificier correctement un demi-lanceur
• Race verrouillée après création ; confirmation avant un sort inné à charge
Groupes :
• Rejoindre/créer un groupe comme MJ, sans personnage
• Sorts et objets des autres membres consultables en détail
Autres :
• Notification de nouvelle version disponible
• Texte agrandi (accessibilité) ne déborde plus
</fr-FR>
```

### Ajouté
- Choix de lignée pour Drakéide, Tieffelin et Goliath à la création.
- Choix de compétence/outil de race pour 10 races, nouvelle carte "Choix de
  race".
- Équipement automatique de l'arme naturelle raciale à la création (6
  races).
- Onglet Sorts : vue "préparés seulement" par défaut (Clerc/Druide/Paladin),
  filtre de préparation, explication sous le bouton "Lancer" quand un sort
  n'est pas lançable.
- Verrou portrait uniquement sur iOS et Android.
- Sorts innés : lancer gratuit sans emplacement, une fois par repos long —
  y compris pour un sort à la fois inné (racial) ET appris via la classe,
  les deux routes restant indépendantes.
- Dés de vie multiclassé : suivi, dépense et récupération par classe au
  repos court/long, avec choix de répartition si la récupération est
  insuffisante pour toutes les classes.
- Groupes : un joueur peut créer ou rejoindre un groupe en tant que MJ,
  sans personnage.
- Limite de sorts préparés appliquée par classe pour un lanceur
  multiclasse, avec message explicite si la limite d'une classe est
  dépassée.
- Vue "Groupe → Membres" : les sorts et objets d'inventaire d'un autre
  personnage s'ouvrent en détail (description complète), en lecture seule.
- Notification push et réglage dédié dans Profil > Notifications quand une
  nouvelle version de l'app est disponible.

### Modifié
- Langue Commune toujours accordée automatiquement, jamais un choix.
- Badge de dé et ligne d'attaque clarifiés sur les armes équipées.
- Pastille de filtre actif repositionnée, libellé d'accessibilité ajouté.
- Barre de tête des sheets s'agrandit avec son titre plutôt que de le
  rogner.
- Polices embarquées dans l'app (Press Start 2P, Work Sans) au lieu d'être
  téléchargées au premier lancement — plus fiable hors ligne.
- Race verrouillée après la création d'un personnage (non modifiable en
  édition) ; confirmation demandée avant de lancer un sort inné à charge
  limitée.
- Clé interne de classe stabilisée ; l'Artificier est maintenant traité
  comme un demi-lanceur qui prépare ses sorts (au lieu d'un lanceur à
  sorts connus).

### Corrigé
- L'amélioration de caractéristiques (ASI) ne bloque plus la montée de
  niveau.
- Recalcul correct des emplacements de sorts de toutes les classes au
  repos long pour un personnage multiclassé.
- Perte possible des PV/XP ajustés hors ligne.
- Les classes à sorts connus (pas préparés) peuvent de nouveau lancer
  leurs sorts sans action de préparation superflue.
- L'édition d'un personnage ne supprime plus ses sorts innés.
- Dédoublonnage fiable d'un sort en double statut, à la lecture comme à la
  création.
- Verrouillage des écritures PV/XP hors ligne pour éviter une perte après
  plusieurs échecs réseau.
- Synchronisation de la file hors ligne avant un repos ou une montée de
  niveau.
- Initialisation correcte des emplacements de sorts et des charges de
  pacte à la création et à l'import XML.
- Délai d'attente réseau global (15 s) pour éviter un blocage indéfini.
- Cache local purgé à la déconnexion et à la suppression de compte.
- File hors ligne étendue au lancer de sort, aux aptitudes de classe et au
  repos (pas seulement PV/XP).
- Correction d'une rare situation de double état lors de la préparation
  rapide d'un sort (taps successifs).
- Débordements de texte à grande échelle d'accessibilité (200 %) corrigés
  sur 5 fenêtres et plusieurs badges.

---

## [1.0.6] — 2026-10-04 (build 7)

### Notes de version (stores)

```
<fr-FR>
Fiche et création :
• Dé affiché sur chaque sort et arme des listes
• Races groupées par extension (base/extension) + recherche
• Armes de départ équipées par set (1 ou 2 mains)
• Sorts innés raciaux accordés automatiquement (Tieffelin, Génasi, Drow)
• Détail des maîtrises d'armes/armures (touche un chip)
• Listes triées par ordre alphabétique (races, classes, historiques...)
Groupes :
• Solde max mieux affiché dans « S'attribuer de la monnaie »
</fr-FR>
```

### Ajouté
- Onglets Sorts et Inventaire : une icône de dé (d4 à d20, repli en cercle
  pour tout nombre de faces non standard) à côté de chaque sort/arme,
  indiquant le dé de dégâts nécessaire.
- Onglet Compétences : chaque chip de maîtrise d'armes/armures ouvre un
  panneau listant le contenu concret du token (ex. « armes de guerre » liste
  les armes concernées, avec leurs dégâts/propriétés ; « armure
  intermédiaire » liste les armures correspondantes avec CA/bonus de Dex).
- Étape « Race » de la création : les races sont groupées en « RACES DE
  BASE » (Manuel des Joueurs) puis « RACES D'EXTENSION », avec un champ de
  recherche par nom.
- Création de personnage : les armes de départ sont équipées par set (set
  principal, 2 « mains »), en tenant compte du deux mains ou pas — deux
  armes à une main peuvent être équipées ensemble.
- Sorts innés raciaux (Tieffelin, Génasi, Drow) accordés automatiquement à
  la création et à chaque montée de niveau qui en débloque un nouveau — les
  races dont le sort dépend d'un choix de lignée/ascendance non encore
  proposé au joueur (Drakéide, variantes 2024 d'Elfe/Gnome/Tieffelin)
  restent pour un prochain chantier.

### Modifié
- Tri alphabétique français (accents ignorés) des catalogues de création et
  de montée de niveau : races/sous-races, classes, historiques, outils,
  langues, sous-classes, styles de combat, ennemis jurés — harmonisé avec les
  listes déjà triées (dons, invocations, sorts, catalogue d'objets).
- Fiche personnage : les aptitudes de classe sont triées par ordre
  alphabétique plutôt que par niveau d'acquisition.
- Groupes, « S'attribuer de la monnaie » : le solde maximum disponible
  s'affiche sous le champ de saisie plutôt qu'à côté, plus lisible une fois
  les champs compressés.

### Corrigé
- Création de personnage : l'arme de départ est désormais équipée d'office,
  comme l'armure — auparavant seule l'armure l'était.
- Onglet Compétences : les chips de maîtrise d'armes/armures restent côte à
  côte au lieu de s'empiler chacune sur sa propre ligne (régression
  introduite par le panneau de détail des maîtrises de cette version).

---

## [1.0.5] — 2026-10-01 (build 6)

### Notes de version (stores)

```
<fr-FR>
Groupes :
• Touche le code d'invitation pour le copier
• Touche un membre pour voir sa fiche complète (en lecture seule)
• Butin : sélectionne plusieurs objets du catalogue d'un coup avant de les ajouter
Fiche et création :
• CA corrigée (armure équipée d'office, Défense sans armure, objets magiques)
• Équipement de départ de classe, bonus raciaux au choix, demi-dons
• PV corrigés (Constitution, Nain des collines, don Robuste)
• Import XML : sous-race reconnue, bonus raciaux appliqués
</fr-FR>
```

### Ajouté
- Groupes : la fiche complète d'un autre membre s'ouvre en lecture seule en
  touchant sa carte (sa propre carte ouvre sa fiche modifiable). Nécessite la
  fonction Supabase `get_group_member_character` (migration
  `20260927100000_group_member_character_sheet.sql`, dépôt web) déployée.
- Butin du groupe : sélection multiple dans le catalogue d'objets, avec
  quantité par objet, puis « Ajouter (N) ».

### Modifié
- Groupes : le code d'invitation (onglet Membres et réglages) se copie d'un
  toucher, avec confirmation.
- Onglet Membres : le texte de confidentialité annonce que les membres
  voient la fiche complète des autres, en lecture seule.

### Corrigé
- Classe d'armure : la première armure et le premier bouclier de
  l'équipement de départ sont équipés à la création (sauf pour le Moine) —
  auparavant rien n'était équipé et la CA restait à 10 + Dex.
- Classe d'armure : prise en compte de la Défense sans armure du Barbare
  (10 + Dex + Con) et du Moine (10 + Dex + Sag, sans bouclier), de la
  Résilience draconique (13 + Dex) et du style de combat Défense (+1 en
  armure).
- Caractéristiques : les bonus raciaux au choix se répartissent à l'étape 4
  (Demi-elfe, Forgelier, et les 23 races à bonus flexibles +2/+1 ou
  +1/+1/+1 — Aasimar, Firbolg, Tabaxi, Conil...), qui n'en recevaient aucun.
- Points de vie : une Constitution augmentée à la montée de niveau ajoute
  ses PV rétroactivement ; bonus du Nain des collines (+1/niveau), du don
  Robuste (+2/niveau, rétroactif) et de la Résilience draconique (+1/niveau
  d'Ensorceleur).
- Équipement de départ : l'étape 7 propose l'équipement de classe (règles
  2024 : option A objets + or, option B or seul) en plus de celui de
  l'historique ; l'armure et le bouclier de classe sont équipés d'office et
  l'or de classe s'ajoute au budget d'achat.
- Demi-dons : le +1 à une caractéristique (Athlète, Observateur, Touché
  par les fées, faveurs épiques...) est appliqué à la montée de niveau, avec
  le choix de la caractéristique s'il y en a plusieurs ; don Tough
  (« Robuste physiquement ») et Faveur de robustesse (+40 PV) pris en compte.
- Classe d'armure : armures et boucliers magiques, Armure +N, anneau et
  cape de protection (harmonisés), bracelets de défense et robe de
  l'archimage ; ces objets magiques peuvent désormais être équipés.
- Import XML : la sous-race écrite dans la race (« Haut-elfe », « Nain des
  collines », « Elfe (haut-elfe) ») est reconnue et enregistrée ; les bonus
  raciaux sont ajoutés aux scores de base d'un export aidedd.org (bonus au
  choix à répartir sur l'écran de vérification) et les PV reçoivent leurs
  bonus. L'export XML écrit la sous-race et la sous-classe, et marque ses
  scores comme définitifs pour un réimport exact.

---

## [1.0.4] — 2026-09-26 (build 5)

### Notes de version (stores)

```
<fr-FR>
• Politique de confidentialité et mentions légales complétées dans l'app
• Suppression de l'identifiant publicitaire : l'app n'en utilise aucun
</fr-FR>
```

### Modifié
- Écran « Politique de confidentialité » aligné sur la page publique
  https://nexus-jdr.app/confidentialite (statistiques, notifications, dictée
  vocale, signalements de bug, sous-traitants, droits RGPD) ; éditeur
  renseigné dans les mentions légales.

### Supprimé
- Permissions `AD_ID` et `ACCESS_ADSERVICES_*` ajoutées par Firebase
  Analytics, et collecte de l'identifiant publicitaire désactivée.

---

## [1.0.3] — 2026-09-25 (build 4) — première version sur Google Play

### Notes de version (stores)

```
<fr-FR>
Première version de test : crée tes personnages de JDR 5e pas à pas, gère ta fiche complète (sorts, inventaire, montée de niveau), modifie-les à tout moment et joue avec ton groupe ou ton MJ.
</fr-FR>
```

### Modifié
- Nom de package Android : `com.nexus_jdr` (celui de la fiche Google Play),
  au lieu de `com.nexusjdr.personnages`. Une installation hors Play Store de
  l'ancienne version s'installe à côté comme une app distincte.

---

## [1.0.2] — 2026-09-25 (build 3) — non publiée sur les stores

Refusée par Google Play (ancien nom de package) ; son contenu est inclus
dans la 1.0.3.

### Ajouté
- « Modifier » (menu ⋮ de la fiche) : rouvre l'assistant de création
  pré-rempli ; classe modifiable au niveau 1 uniquement, caractéristiques en
  valeurs finales, équipement non modifié, PV recalculés.
- Clerc, Druide, Paladin : toute la liste de sorts de la classe disponible à
  la préparation ; Magicien : 2 sorts de grimoire par niveau ; sorts mineurs
  supplémentaires aux niveaux 4 et 10.
- Création : bouton ⓘ sur les choix (race, classe, historique, sous-classe,
  sorts), portrait, alignement, sexe/âge/taille/poids/yeux/peau/cheveux.
- Fiche : initiative, aide ⓘ, abréviations (FOR, DEX, CA, INIT., VIT.,
  INSP.), description des aptitudes de classe au toucher.
- Statistiques d'utilisation (Firebase Analytics, PostHog), désactivables
  dans Profil › Confidentialité et données.
- Nouvelle icône d'application ; nom affiché « Nexus JDR ».

### Corrigé
- Recadrage du portrait pendant la création : « Annuler » et retour ne
  fermaient pas l'écran.

---

## [1.0.1] — 2026-09-23 (build 2)

- Version technique (montée de version), non publiée sur les stores.

## [1.0.0] — 2026-09-23 (build 1)

- Première version : compte partagé avec l'app web « Histoires », assistant
  de création en 9 étapes, fiche personnage en 5 onglets, montée de niveau,
  import/export XML aidedd.org, rejoindre une histoire, groupes, profil,
  notifications. Non publiée sur les stores.
