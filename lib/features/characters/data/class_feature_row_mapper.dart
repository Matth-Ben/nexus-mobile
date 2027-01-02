import '../domain/character_class_feature.dart';
import '../domain/class_feature_use_rules.dart';
import '../domain/superiority_dice_progression.dart';

/// Fonctions de mapping pures entre les lignes brutes renvoyées par
/// PostgREST (`class_features`, `character_feature_uses`, `translations`) et
/// [CharacterClassFeature], pour la carte "APTITUDES DE CLASSE" de l'onglet
/// Compétences.
///
/// Voir le commentaire de classe de `CharacterSkillRowMapper` pour le
/// rationale de duplication avec les mappers de `character_creation/data/`,
/// et la documentation de classe de [CharacterClassFeature] pour la portée
/// désormais étendue aux aptitudes de sous-classe (bug architectural corrigé,
/// voir [filterAttained]).
abstract final class ClassFeatureRowMapper {
  /// Identifiants (`id`) à résoudre via `translations`, normalisés en
  /// `String`.
  static Set<String> collectIds(List<Map<String, dynamic>> rows) {
    final ids = <String>{};
    for (final row in rows) {
      final id = row['id'];
      if (id != null) {
        ids.add(id.toString());
      }
    }
    return ids;
  }

  /// Identifiants (`class_features.innate_spell_id`) à résoudre via
  /// `translations` (`entity_type = 'spell'`) pour le badge violet "Sort :
  /// {nom}" (ticket Project #7 #371) — une ligne sans `innate_spell_id`
  /// (immense majorité) n'y contribue pas.
  static Set<String> collectInnateSpellIds(List<Map<String, dynamic>> rows) {
    final ids = <String>{};
    for (final row in rows) {
      final innateSpellId = row['innate_spell_id'];
      if (innateSpellId != null) {
        ids.add(innateSpellId.toString());
      }
    }
    return ids;
  }

  /// Ne garde que les lignes `class_features` dont le niveau est atteint —
  /// par la classe correspondante pour une ligne de classe de base
  /// (`row['class_id']` non nul, [classLevels] associe un `class_id`
  /// normalisé en `String` au niveau de cette classe pour le personnage,
  /// `character_classes.level`), ou par la classe QUI PORTE la sous-classe
  /// pour une ligne de sous-classe (`row['subclass_id']` non nul,
  /// [subclassLevels] associe de même un `subclass_id` normalisé en
  /// `String` au niveau de la classe `character_classes` dont c'est la
  /// sous-classe choisie — jamais un niveau de sous-classe séparé, qui
  /// n'existe pas en base : une sous-classe progresse au même rythme que sa
  /// classe).
  ///
  /// **Bug architectural corrigé** (trouvé par l'agent `regles-dnd` en
  /// investiguant le Guerrier Maître de guerre, périmètre élargi à toutes
  /// les sous-classes) : avant ce correctif, toute ligne sans `class_id`
  /// (donc toute aptitude de sous-classe, `class_id`/`subclass_id` étant
  /// mutuellement exclusifs en base) était ignorée sans condition — la carte
  /// "APTITUDES DE CLASSE" n'affichait alors jamais aucune aptitude de
  /// sous-classe, pour aucune sous-classe du jeu. Ce comportement datait
  /// d'avant l'ajout du choix de sous-classe à la montée de niveau (voir
  /// l'historique de ce fichier) ; [subclassLevels] est vide par défaut pour
  /// ne pas casser un appelant qui ne l'a pas encore mis à jour (même
  /// comportement qu'avant ce correctif dans ce cas).
  ///
  /// Une ligne sans `class_id` NI `subclass_id` exploitable (ne devrait pas
  /// arriver), ou dont la classe/sous-classe correspondante n'est pas
  /// présente dans [classLevels]/[subclassLevels] (ne devrait pas arriver
  /// non plus, les requêtes amont filtrent déjà sur les classes/sous-classes
  /// du personnage), est ignorée par prudence plutôt que de crasher.
  ///
  /// Ne filtre jamais sur `choice_type` : une aptitude de sous-classe qui
  /// représente un choix du joueur (ex. "Supériorité martiale" du Maître de
  /// guerre, qui ouvre le choix de manœuvres) apparaît malgré tout sur cette
  /// carte comme texte informatif — même précédent déjà en place pour les
  /// aptitudes de classe de base portant un `choice_type`
  /// (`style_combat`/`ennemi_jure`/`pacte`...), dont la valeur réellement
  /// choisie par le joueur est résolue séparément sur la carte "CHOIX DE
  /// CLASSE" (`domain/character_class_choice.dart`) sans que cela fasse
  /// doublon.
  ///
  /// Exclut aussi toute ligne dont `class_features.edition` est renseigné
  /// (`'2014'`/`'2024'`) et diffère de [characterEdition] — chantier "choix
  /// d'édition 2014/2024 par personnage" (voir `CharacterDetail.edition`) :
  /// une mécanique dont le contenu diffère entre éditions (ex. Métamagie de
  /// l'Ensorceleur, Expertise du Barde) peut désormais avoir 2 jeux de
  /// lignes `class_features` sous le MÊME nom et, potentiellement, le même
  /// niveau atteint — sans ce filtre, un personnage verrait cette aptitude
  /// affichée EN DOUBLE sur la carte "APTITUDES DE CLASSE" (même bug que
  /// celui déjà corrigé pour les doublons multiclasse, voir le registre de
  /// dette technique D94/D110, mais pour la dimension édition). Une ligne
  /// `edition IS NULL` (contenu inchangé entre les deux éditions) n'est
  /// jamais exclue par ce filtre, quelle que soit [characterEdition] — voir
  /// [EditionContentResolver] pour la même convention DB appliquée ailleurs
  /// (par regroupement plutôt que par exclusion simple, nécessaire quand
  /// plusieurs lignes DISTINCTES peuvent légitimement partager la même clé
  /// de regroupement ; inutile ici, `filterAttained` ne regroupe jamais ses
  /// lignes).
  static List<Map<String, dynamic>> filterAttained(
    List<Map<String, dynamic>> rows, {
    required Map<String, int> classLevels,
    required String characterEdition,
    Map<String, int> subclassLevels = const {},
  }) {
    final result = <Map<String, dynamic>>[];
    for (final row in rows) {
      final classId = row['class_id'];
      final subclassId = row['subclass_id'];
      final int? ownerLevel;
      if (classId != null) {
        ownerLevel = classLevels[classId.toString()];
      } else if (subclassId != null) {
        ownerLevel = subclassLevels[subclassId.toString()];
      } else {
        continue;
      }
      if (ownerLevel == null) continue;
      final featureLevel = (row['level'] as num?)?.toInt() ?? 0;
      if (featureLevel > ownerLevel) continue;
      final rowEdition = row['edition'];
      if (rowEdition != null && rowEdition != characterEdition) continue;
      result.add(row);
    }
    return result;
  }

  /// `{class_feature_id: uses_remaining}` depuis les lignes brutes
  /// `character_feature_uses` embarquées sous `characters`. Une ligne sans
  /// `class_feature_id`/`uses_remaining` exploitable est ignorée.
  static Map<String, int> parseUsesRemaining(List<Map<String, dynamic>> rows) {
    final result = <String, int>{};
    for (final row in rows) {
      final classFeatureId = row['class_feature_id'];
      final usesRemaining = row['uses_remaining'];
      if (classFeatureId != null && usesRemaining is num) {
        result[classFeatureId.toString()] = usesRemaining.toInt();
      }
    }
    return result;
  }

  /// Niveau du "propriétaire" (classe de base OU sous-classe) d'une ligne
  /// `class_features` — même règle de résolution que [filterAttained]
  /// (`class_id` -> [classLevels], `subclass_id` -> [subclassLevels],
  /// mutuellement exclusifs en base), exposée séparément pour
  /// [effectiveUsesMax] : contrairement à [filterAttained] (qui ne garde que
  /// les lignes déjà atteintes), celle-ci est appelée sur des lignes DÉJÀ
  /// filtrées, uniquement pour connaître le niveau courant du personnage
  /// dans cette classe/sous-classe. `null` si ni l'un ni l'autre n'est
  /// résolu (ne devrait pas arriver sur une ligne déjà filtrée par
  /// [filterAttained]).
  static int? ownerLevelOf(
    Map<String, dynamic> row, {
    required Map<String, int> classLevels,
    required Map<String, int> subclassLevels,
  }) {
    final classId = row['class_id'];
    if (classId != null) return classLevels[classId.toString()];
    final subclassId = row['subclass_id'];
    if (subclassId != null) return subclassLevels[subclassId.toString()];
    return null;
  }

  /// Nom (français) de la classe qui porte [row], sous-classe comprise — même
  /// résolution que [ownerLevelOf]. [classNames] : `{class_id: nom}` ;
  /// [subclassClassNames] : `{subclass_id: nom de LA CLASSE qui la porte}`.
  static String? ownerClassNameOf(
    Map<String, dynamic> row, {
    required Map<String, String> classNames,
    required Map<String, String> subclassClassNames,
  }) {
    final classId = row['class_id'];
    if (classId != null) return classNames[classId.toString()];
    final subclassId = row['subclass_id'];
    if (subclassId != null) return subclassClassNames[subclassId.toString()];
    return null;
  }

  /// Utilisations de [row] au niveau [ownerLevel], `max` nul pour une
  /// aptitude passive ou illimitée. Le nombre en base
  /// (`uses_per_rest->>'amount'`) est fixe : deux corrections le remplacent.
  ///
  /// 1. "Supériorité martiale" (Guerrier Maître de guerre,
  ///    `class_features.choice_type == 'manoeuvre'`, globalement unique) :
  ///    table `SuperiorityDiceProgression.diceCountAt`, voir la documentation
  ///    de classe de `domain/superiority_dice_progression.dart`.
  /// 2. `ClassFeatureUseRules.usesAt` (Rage, Source de magie, Présage, Forme
  ///    sauvage au niveau 20, ticket Nexus #444), par classe ([ownerClassName])
  ///    et nom exact ([name]). Présage n'a pas encore de compteur en base : sa
  ///    règle est sans effet d'ici là (#445).
  ///
  /// Le niveau est toujours celui de la classe qui porte l'aptitude
  /// ([ownerLevel], voir [ownerLevelOf]), jamais le niveau total.
  ///
  /// Partagé par [toCharacterClassFeature] (affichage de la carte "APTITUDES DE
  /// CLASSE") et `SupabaseCharacterRepository._rechargedAmount` (recharge au
  /// repos) — les deux chemins doivent impérativement s'accorder, sans quoi un
  /// repos rechargerait la réserve à un total différent de celui affiché.
  ///
  /// Retombe sur la valeur statique de la base dans tous les autres cas, et
  /// quand [ownerLevel], [ownerClassName] ou [name] ne sont pas résolus
  /// (défensif).
  static ClassFeatureUses effectiveUses(
    Map<String, dynamic> row, {
    required int? ownerLevel,
    String? ownerClassName,
    String? name,
  }) {
    final usesPerRest = row['uses_per_rest'] as Map<String, dynamic>?;
    // Une aptitude sans `uses_per_rest` du tout reste passive quoi qu'il
    // arrive (défensif : `choice_type == 'manoeuvre'` sans `uses_per_rest`
    // ne devrait jamais se produire en pratique, voir id747 en base, mais
    // cet override ne doit jamais, par lui-même, transformer une aptitude
    // passive en aptitude à usage limité).
    if (usesPerRest == null) return (max: null, unlimited: false);
    final staticAmount = (usesPerRest['amount'] as num?)?.toInt();
    if (ownerLevel == null) return (max: staticAmount, unlimited: false);
    if (row['choice_type'] == SuperiorityDiceProgression.choiceType) {
      return (
        max: SuperiorityDiceProgression.diceCountAt(ownerLevel),
        unlimited: false,
      );
    }
    return ClassFeatureUseRules.usesAt(
      className: ownerClassName,
      name: name,
      level: ownerLevel,
      staticMax: staticAmount,
    );
  }

  /// Raccourci de [effectiveUses] quand seul le total compte.
  static int? effectiveUsesMax(
    Map<String, dynamic> row, {
    required int? ownerLevel,
    String? ownerClassName,
    String? name,
  }) => effectiveUses(
    row,
    ownerLevel: ownerLevel,
    ownerClassName: ownerClassName,
    name: name,
  ).max;

  /// Construit un [CharacterClassFeature] à partir d'une ligne brute
  /// `class_features` (déjà filtrée par [filterAttained]), des noms et
  /// descriptions déjà résolus (`names`/`descriptions`, voir [collectIds] —
  /// ni l'un ni l'autre n'est une colonne directe de `class_features`, les
  /// deux vivent dans `translations`) et des utilisations déjà résolues
  /// (`usesRemaining`, voir [parseUsesRemaining]). `uses_per_rest` absent ou
  /// de forme inattendue retombe sur une aptitude passive plutôt que de
  /// crasher.
  ///
  /// [ownerLevel] (voir [ownerLevelOf]) : `null` par défaut (comportement
  /// historique inchangé pour tout appelant qui ne le fournit pas encore,
  /// ex. `fetchLevelUpLevelData` — `'manoeuvre'` n'y apparaît de toute façon
  /// jamais, voir sa documentation) — transmis par
  /// `SupabaseCharacterRepository._mapCharacterDetailPayload` pour que la
  /// carte "APTITUDES DE CLASSE" affiche le total RAW exact au niveau courant
  /// (voir [effectiveUses]). [ownerClassName] : voir [ownerClassNameOf], même
  /// défaut.
  static CharacterClassFeature toCharacterClassFeature(
    Map<String, dynamic> row, {
    required Map<String, String> names,
    required Map<String, String> descriptions,
    required Map<String, int> usesRemaining,
    int? ownerLevel,
    String? ownerClassName,
    // Résolu via [collectInnateSpellIds] + `translations` (`entity_type =
    // 'spell'`) — vide par défaut, comportement historique inchangé pour
    // tout appelant qui ne le fournit pas encore (badge "Sort : {nom}"
    // simplement absent dans ce cas, jamais de crash, voir
    // `CharacterClassFeature.innateSpellName`).
    Map<String, String> innateSpellNames = const {},
  }) {
    final id = (row['id'] as num).toInt();
    final usesPerRest = row['uses_per_rest'] as Map<String, dynamic>?;
    final uses = effectiveUses(
      row,
      ownerLevel: ownerLevel,
      ownerClassName: ownerClassName,
      name: names[id.toString()],
    );
    final usesMax = uses.max;
    final storedRemaining = usesRemaining[id.toString()];
    final innateSpellId = row['innate_spell_id'];

    return CharacterClassFeature(
      id: id,
      name: names[id.toString()] ?? 'Aptitude #$id',
      level: (row['level'] as num?)?.toInt() ?? 0,
      usesMax: usesMax,
      usesRemaining: usesMax == null || storedRemaining == null
          ? null
          : CharacterClassFeature.clampRemaining(storedRemaining, usesMax),
      isUnlimited: uses.unlimited,
      restType: usesPerRest?['rest_type'] as String?,
      description: descriptions[id.toString()] ?? '',
      innateSpellName: innateSpellId == null
          ? null
          : innateSpellNames[innateSpellId.toString()],
      activation: row['activation'] as String? ?? 'passive',
      reactionTrigger: row['reaction_trigger'] as String?,
      range: row['range'] as String?,
      // Ticket Project #7 #374 : repère "Bricolage magique" (Artificier)
      // SANS dépendre d'un `id` câblé en dur — voir
      // `CharacterClassFeature.counterKind`/`.isConcurrencyCap`. `null` pour
      // toute ligne qui ne sélectionne pas cette colonne (ancien appelant,
      // ex. `fetchLevelUpLevelData`) ou un ancien cache hors-ligne écrit
      // avant son ajout, jamais de crash.
      counterKind: row['counter_kind'] as String?,
      // Ticket Project #7 #375 (lève D93) : repère "Infusion d'objets"
      // (Artificier) SANS dépendre d'un `id` câblé en dur — voir
      // `CharacterClassFeature.choiceType`/`.isInfusionManagement`. `null`
      // pour toute ligne qui ne sélectionne pas cette colonne ou un ancien
      // cache hors-ligne écrit avant son ajout, jamais de crash.
      choiceType: row['choice_type'] as String?,
    );
  }

  /// Aptitudes affichées pour les lignes [attainedRows] (sortie de
  /// [filterAttained]) : [toCharacterClassFeature] sur chacune, puis une seule
  /// aptitude par pouvoir (`ClassFeatureUseRules.collapseTiers`). Ordre non
  /// garanti, à trier par l'appelant.
  static List<CharacterClassFeature> toCharacterClassFeatures(
    List<Map<String, dynamic>> attainedRows, {
    required Map<String, String> names,
    required Map<String, String> descriptions,
    required Map<String, int> usesRemaining,
    required Map<String, int> classLevels,
    required Map<String, int> subclassLevels,
    required Map<String, String> classNames,
    required Map<String, String> subclassClassNames,
    Map<String, String> innateSpellNames = const {},
  }) => ClassFeatureUseRules.collapseTiers([
    for (final row in attainedRows)
      (
        // Aptitude de sous-classe : jamais un palier d'une autre.
        className: classNames[row['class_id']?.toString()],
        feature: toCharacterClassFeature(
          row,
          names: names,
          descriptions: descriptions,
          usesRemaining: usesRemaining,
          ownerLevel: ownerLevelOf(
            row,
            classLevels: classLevels,
            subclassLevels: subclassLevels,
          ),
          ownerClassName: ownerClassNameOf(
            row,
            classNames: classNames,
            subclassClassNames: subclassClassNames,
          ),
          innateSpellNames: innateSpellNames,
        ),
      ),
  ]);
}
