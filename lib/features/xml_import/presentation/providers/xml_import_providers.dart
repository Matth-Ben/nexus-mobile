import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/network/supabase_client_provider.dart';
import '../../../character_creation/domain/alignment_catalog.dart';
import '../../../character_creation/domain/background_catalog.dart';
import '../../../character_creation/domain/background_option.dart';
import '../../../character_creation/domain/class_catalog.dart';
import '../../../character_creation/domain/class_option.dart';
import '../../../character_creation/domain/item_catalog.dart';
import '../../../character_creation/domain/language_catalog.dart';
import '../../../character_creation/domain/race_catalog.dart';
import '../../../character_creation/domain/race_option.dart';
import '../../../character_creation/domain/skill_catalog.dart';
import '../../../character_creation/domain/spell_catalog.dart';
import '../../../character_creation/domain/spell_option.dart';
import '../../../character_creation/domain/subclass_catalog.dart';
import '../../../character_creation/domain/tool_catalog.dart';
import '../../../character_creation/presentation/providers/character_creation_providers.dart';
import '../../../characters/domain/item_edition_filter.dart';
import '../../data/xml_character_import_parser.dart';
import '../../data/xml_import_placeholder_catalog_repository.dart';
import '../../data/xml_import_repository.dart';
import '../../domain/xml_character_import_resolved.dart';
import '../../domain/xml_character_import_resolver.dart';
import '../../domain/xml_field_resolution.dart';
import '../../domain/xml_import_parse_result.dart';
import '../../domain/xml_name_resolver.dart';
import '../../domain/xml_named_option.dart';
import '../../domain/xml_race_resolver.dart';

part 'xml_import_providers.g.dart';

/// Levée par [XmlImportReviewController] quand
/// `XmlCharacterImportParser.parse` échoue (XML illisible, structure
/// `<builder><character>` non reconnue) — un type dédié plutôt que
/// `CharacterCreationFailure` (erreurs réseau des catalogues) pour que
/// `presentation/xml_import_review_screen.dart` distingue les deux états
/// d'erreur (spec visuelle de la tâche : "Erreur (XML invalide/structure non
/// reconnue)" a un rendu dédié, sans bouton "Réessayer", contrairement à un
/// échec réseau).
///
/// Nommée différemment de `XmlImportParseFailure` (la variante générée par
/// freezed pour `XmlImportParseResult.failure`, voir
/// `domain/xml_import_parse_result.dart`) pour éviter toute collision de nom
/// entre les deux classes, bien réelles toutes les deux dans ce module.
class XmlImportInvalidFileFailure implements Exception {
  const XmlImportInvalidFileFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

@Riverpod(keepAlive: true)
XmlImportRepository xmlImportRepository(Ref ref) {
  return SupabaseXmlImportRepository(ref.watch(supabaseClientProvider));
}

/// Passerelle "Garder comme élément personnalisé" pour Race/Historique/
/// Sorts (voir la doc de classe de [XmlImportPlaceholderCatalogRepository])
/// — même patron que [xmlImportRepositoryProvider] ci-dessus.
@Riverpod(keepAlive: true)
XmlImportPlaceholderCatalogRepository xmlImportPlaceholderCatalogRepository(
  Ref ref,
) {
  return SupabaseXmlImportPlaceholderCatalogRepository(
    ref.watch(supabaseClientProvider),
  );
}

/// Données complètement chargées et résolues pour l'écran de vérification de
/// l'import XML aidedd.org : le [resolved] affiché/corrigible, plus tous les
/// catalogues déjà chargés dont [XmlImportReviewController] a besoin pour
/// résoudre une correction manuelle par nom (bottom sheet) ou la sauvegarde
/// finale (`domain/xml_import_save_data_resolver.dart`, appelé directement
/// par l'écran au moment de "VALIDER LE PERSONNAGE" avec [itemCatalog]/
/// [skillCatalog]/[alignmentCatalog]).
typedef XmlImportReviewData = ({
  String fileName,
  XmlCharacterImportResolved resolved,
  RaceCatalog raceCatalog,
  ClassCatalog classCatalog,
  BackgroundCatalog backgroundCatalog,
  ToolCatalog toolCatalog,
  LanguageCatalog languageCatalog,
  SpellCatalog spellCatalog,
  ItemCatalog itemCatalog,
  SkillCatalog skillCatalog,
  AlignmentCatalog alignmentCatalog,

  /// Catalogue complet des sous-classes (`subclasses`), toutes classes
  /// confondues — voir `SubclassCatalog` pour le rationale. [_buildRows] de
  /// `presentation/xml_import_review_screen.dart` en filtre les candidats
  /// sur `resolved.characterClass` pour la bottom sheet de correction.
  SubclassCatalog subclassCatalog,
});

/// Charge, parse et résout un export XML aidedd.org [xmlSource] (contenu
/// déjà lu par le sélecteur de fichier natif, voir
/// `features/characters/presentation/character_list_screen.dart::
/// _startXmlImport`), puis porte les corrections manuelles faites par
/// l'utilisateur sur l'écran de vérification (bottom sheet de correction).
///
/// `family` par ([fileName], [xmlSource]) plutôt qu'un provider simple : un
/// écran de vérification par fichier importé, jamais partagé entre deux
/// imports différents dans la même session — `autoDispose` (comportement par
/// défaut du générateur) laisse la mémoire se libérer dès que l'écran est
/// quitté (retour arrière avant validation, ou après sauvegarde réussie).
///
/// Toutes les corrections passent par [_updateResolved] plutôt que de
/// réimplémenter la même reconstruction d'enregistrement 11 champs à chaque
/// méthode — chaque méthode publique ne fait que calculer le nouveau
/// [XmlFieldResolution] à injecter dans [XmlCharacterImportResolved.copyWith].
@riverpod
class XmlImportReviewController extends _$XmlImportReviewController {
  @override
  Future<XmlImportReviewData> build({
    required String fileName,
    required String xmlSource,
  }) async {
    final parseResult = XmlCharacterImportParser.parse(xmlSource);
    final raw = switch (parseResult) {
      XmlImportParseSuccess(:final character) => character,
      XmlImportParseFailure(:final message) =>
        throw XmlImportInvalidFileFailure(message),
    };

    final repository = ref.watch(characterCreationRepositoryProvider);

    final raceCatalog = await repository.fetchRaceCatalog();
    final classCatalog = await repository.fetchClassCatalog();
    final backgroundCatalog = await repository.fetchBackgroundCatalog();
    final toolCatalog = await repository.fetchToolCatalog();
    final languageCatalog = await repository.fetchLanguageCatalog();
    // Édition toujours '2014' : un export XML aidedd.org ne connaît que les
    // règles 2014 (voir `docs/cahier-des-charges/03-import-xml-aidedd.md`),
    // jamais le choix d'édition de l'assistant de création. Filtre les
    // armes/armures/boucliers du catalogue par `ItemEditionFilter` pour ne
    // jamais résoudre un nom d'équipement d'historique vers un futur
    // homonyme 2024 (voir `characters/domain/item_edition_filter.dart`).
    final rawItemCatalog = await repository.fetchItemCatalog();
    final itemCatalog = ItemCatalog(
      items: [
        for (final item in rawItemCatalog.items)
          if (ItemEditionFilter.keep(
            category: item.category,
            itemEdition: item.edition,
            characterEdition: '2014',
          ))
            item,
      ],
    );
    final skillCatalog = await repository.fetchSkillCatalog();
    final alignmentCatalog = await repository.fetchAlignmentCatalog();
    final subclassCatalog = await repository.fetchSubclassCatalog();

    // La classe doit être devinée par nom *avant* de pouvoir charger le
    // catalogue de sorts (paramétré par `classId`, voir
    // `CharacterCreationRepository.fetchSpellCatalog`) — même mécanique en
    // deux temps que `SummaryStepData`/`SpellsStepData`
    // (`character_creation_providers.dart`), ici appliquée à un nom brut
    // plutôt qu'à un `classId` déjà choisi par un joueur.
    final guessedClass = XmlNameResolver.resolveByName<ClassOption>(
      rawName: raw.characterClass,
      candidates: classCatalog.classes,
      nameOf: (classOption) => classOption.name,
    );
    final spellCatalog = switch (guessedClass) {
      XmlFieldResolutionRecognized<ClassOption>(:final value) =>
        await repository.fetchSpellCatalog(classId: value.id),
      _ => const SpellCatalog(spells: []),
    };

    final resolved = XmlCharacterImportResolver.resolve(
      raw: raw,
      raceCatalog: raceCatalog,
      classCatalog: classCatalog,
      backgroundCatalog: backgroundCatalog,
      toolCatalog: toolCatalog,
      languageCatalog: languageCatalog,
      spellCatalog: spellCatalog,
      subclassCandidates: _subclassCandidatesFor(
        guessedClass: guessedClass,
        subclassCatalog: subclassCatalog,
      ),
    );

    return (
      fileName: fileName,
      resolved: resolved,
      raceCatalog: raceCatalog,
      classCatalog: classCatalog,
      backgroundCatalog: backgroundCatalog,
      toolCatalog: toolCatalog,
      languageCatalog: languageCatalog,
      spellCatalog: spellCatalog,
      itemCatalog: itemCatalog,
      skillCatalog: skillCatalog,
      alignmentCatalog: alignmentCatalog,
      subclassCatalog: subclassCatalog,
    );
  }

  void _updateResolved(XmlCharacterImportResolved resolved) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData((
      fileName: current.fileName,
      resolved: resolved,
      raceCatalog: current.raceCatalog,
      classCatalog: current.classCatalog,
      backgroundCatalog: current.backgroundCatalog,
      toolCatalog: current.toolCatalog,
      languageCatalog: current.languageCatalog,
      spellCatalog: current.spellCatalog,
      itemCatalog: current.itemCatalog,
      skillCatalog: current.skillCatalog,
      alignmentCatalog: current.alignmentCatalog,
      subclassCatalog: current.subclassCatalog,
    ));
  }

  /// Candidats [XmlNamedOption] de `subclasses` pour la classe déjà résolue
  /// [guessedClass] (`characterClass`), seul filtre pertinent : deux
  /// sous-classes de classes différentes peuvent légitimement porter le même
  /// nom traduit (rare, mais pas garanti impossible), ne jamais proposer de
  /// candidat d'une autre classe évite une résolution par nom ambiguë. Liste
  /// vide si [guessedClass] n'est pas [XmlFieldResolutionRecognized] (classe
  /// elle-même non reconnue) — `classPath` retombe alors systématiquement
  /// sur [XmlFieldResolution.unrecognized], comportement sûr (voir la
  /// documentation de classe de [XmlNamedOption]).
  static List<XmlNamedOption> _subclassCandidatesFor({
    required XmlFieldResolution<ClassOption> guessedClass,
    required SubclassCatalog subclassCatalog,
  }) {
    return switch (guessedClass) {
      XmlFieldResolutionRecognized<ClassOption>(:final value) => [
        for (final subclass in subclassCatalog.subclasses)
          if (subclass.classId == value.id)
            XmlNamedOption(id: subclass.id, name: subclass.name),
      ],
      _ => const [],
    };
  }

  /// Corrige la race vers l'entrée [name] de [RaceCatalog.races] (candidats
  /// affichés par la bottom sheet de correction) — sans effet si l'état n'est
  /// pas encore chargé.
  void correctRace(String name) {
    final current = state.value;
    if (current == null) return;
    // [name] peut désigner une sous-race (« Elfe — Haut-elfe », voir
    // `XmlRaceResolver.labelOf`) : race et sous-race sont résolues ensemble,
    // et les bonus raciaux au choix de l'ancienne race sont oubliés.
    final match = XmlRaceResolver.resolve(
      rawName: name,
      catalog: current.raceCatalog,
    );
    _updateResolved(
      current.resolved.copyWith(
        race: match.race,
        subrace: match.subrace,
        racialBonusChoices: const {},
      ),
    );
  }

  /// Bonus raciaux au choix répartis par l'utilisateur (carte « Bonus racial
  /// au choix » de l'écran de vérification, voir `racial_bonus_choice.dart`).
  void setRacialBonusChoices(Map<String, int> choices) {
    final current = state.value;
    if (current == null) return;
    _updateResolved(current.resolved.copyWith(racialBonusChoices: choices));
  }

  void correctClass(String name) {
    final current = state.value;
    if (current == null) return;
    final match = XmlNameResolver.resolveByName(
      rawName: name,
      candidates: current.classCatalog.classes,
      nameOf: (classOption) => classOption.name,
    );
    // La sous-classe déjà résolue (`classPath`) l'était contre les candidats
    // de l'ancienne classe (voir [_subclassCandidatesFor]) : changer de
    // classe invalide ce choix, même discipline que `race`/`subrace` dans
    // [correctRace].
    _updateResolved(
      current.resolved.copyWith(characterClass: match, subclass: null),
    );
  }

  void correctBackground(String name) {
    final current = state.value;
    if (current == null) return;
    final match = XmlNameResolver.resolveByName(
      rawName: name,
      candidates: current.backgroundCatalog.backgrounds,
      nameOf: (background) => background.name,
    );
    _updateResolved(current.resolved.copyWith(background: match));
  }

  /// Corrige la sous-classe (`classPath`) vers l'entrée [name] parmi les
  /// candidates de la classe ACTUELLEMENT résolue (`current.resolved
  /// .characterClass`, pas la classe devinée au chargement initial — une
  /// correction de classe précédente via [correctClass] change le jeu de
  /// candidats pertinent) — voir [_subclassCandidatesFor].
  void correctSubclass(String name) {
    final current = state.value;
    if (current == null) return;
    final match = XmlNameResolver.resolveByName(
      rawName: name,
      candidates: _subclassCandidatesFor(
        guessedClass: current.resolved.characterClass,
        subclassCatalog: current.subclassCatalog,
      ),
      nameOf: (subclass) => subclass.name,
    );
    _updateResolved(current.resolved.copyWith(subclass: match));
  }

  /// Corrige une entrée de `toolProficiencies[groupId][index]` vers l'outil
  /// [name] de [ToolCatalog.tools] — [groupId] est la source aidedd (`0`
  /// race, `1` classe, `2` historique, `3` autres, voir
  /// `AideddReferenceTables.proficiencySources`).
  void correctToolProficiency({
    required int groupId,
    required int index,
    required String name,
  }) {
    final current = state.value;
    if (current == null) return;
    final match = XmlNameResolver.resolveByName(
      rawName: name,
      candidates: current.toolCatalog.tools,
      nameOf: (tool) => tool.name,
    );
    final group = [...?current.resolved.toolProficiencies[groupId]];
    if (index < 0 || index >= group.length) return;
    group[index] = match;
    _updateResolved(
      current.resolved.copyWith(
        toolProficiencies: {
          ...current.resolved.toolProficiencies,
          groupId: group,
        },
      ),
    );
  }

  void correctLanguage({
    required int groupId,
    required int index,
    required String name,
  }) {
    final current = state.value;
    if (current == null) return;
    final match = XmlNameResolver.resolveByName(
      rawName: name,
      candidates: current.languageCatalog.languages,
      nameOf: (language) => language.name,
    );
    final group = [...?current.resolved.languages[groupId]];
    if (index < 0 || index >= group.length) return;
    group[index] = match;
    _updateResolved(
      current.resolved.copyWith(
        languages: {...current.resolved.languages, groupId: group},
      ),
    );
  }

  /// Corrige une entrée de `skillProficiencies[groupId][index]` vers le
  /// libellé aidedd [label] (candidats : `AideddReferenceTables.skills`, voir
  /// la spec de la bottom sheet — pas un `SkillOption` réel, la résolution
  /// vers un `skill_id` réel n'a lieu qu'à la sauvegarde, voir
  /// `domain/xml_import_save_data_resolver.dart`).
  void correctSkill({
    required int groupId,
    required int index,
    required String label,
  }) {
    final current = state.value;
    if (current == null) return;
    final group = [...?current.resolved.skillProficiencies[groupId]];
    if (index < 0 || index >= group.length) return;
    group[index] = XmlFieldResolution<String>.recognized(label);
    _updateResolved(
      current.resolved.copyWith(
        skillProficiencies: {
          ...current.resolved.skillProficiencies,
          groupId: group,
        },
      ),
    );
  }

  void correctInnateSpell(int index, String name) {
    final current = state.value;
    if (current == null) return;
    final match = XmlNameResolver.resolveByName(
      rawName: name,
      candidates: current.spellCatalog.spells,
      nameOf: (spell) => spell.name,
    );
    final list = [...current.resolved.innateSpells];
    if (index < 0 || index >= list.length) return;
    list[index] = (level: list[index].level, resolution: match);
    _updateResolved(current.resolved.copyWith(innateSpells: list));
  }

  void correctKnownSpell(int index, String name) {
    final current = state.value;
    if (current == null) return;
    final match = XmlNameResolver.resolveByName(
      rawName: name,
      candidates: current.spellCatalog.spells,
      nameOf: (spell) => spell.name,
    );
    final list = [...current.resolved.knownSpells];
    if (index < 0 || index >= list.length) return;
    list[index] = (level: list[index].level, resolution: match);
    _updateResolved(current.resolved.copyWith(knownSpells: list));
  }

  /// Crée (ou retrouve) une race placeholder pour [rawName] — voir la doc de
  /// classe de [XmlImportPlaceholderCatalogRepository] — et résout `race`
  /// vers cette nouvelle entrée [XmlFieldResolution.recognized] plutôt que de
  /// laisser le champ [XmlFieldResolution.unrecognized] (comportement de
  /// "Garder comme élément personnalisé" avant cette méthode). Propage
  /// l'exception d'origine en cas d'échec (réseau, RLS...) — à l'appelant
  /// (l'écran) de l'attraper pour afficher un message d'erreur, le champ
  /// reste alors non résolu (aucun état modifié ici avant la fin de l'appel
  /// réseau).
  Future<void> keepRaceAsPlaceholder(String rawName) async {
    final repository = ref.read(xmlImportPlaceholderCatalogRepositoryProvider);
    final option = await repository.findOrCreateRace(rawName);
    final current = state.value;
    if (current == null) return;
    _updateResolved(
      current.resolved.copyWith(
        race: XmlFieldResolution<RaceOption>.recognized(option),
        subrace: null,
        racialBonusChoices: const {},
      ),
    );
  }

  /// Même mécanique que [keepRaceAsPlaceholder], pour `background`.
  Future<void> keepBackgroundAsPlaceholder(String rawName) async {
    final repository = ref.read(xmlImportPlaceholderCatalogRepositoryProvider);
    final option = await repository.findOrCreateBackground(rawName);
    final current = state.value;
    if (current == null) return;
    _updateResolved(
      current.resolved.copyWith(
        background: XmlFieldResolution<BackgroundOption>.recognized(option),
      ),
    );
  }

  /// Même mécanique que [keepRaceAsPlaceholder], pour l'entrée [index] de
  /// `innateSpells`.
  Future<void> keepInnateSpellAsPlaceholder(int index, String rawName) async {
    final repository = ref.read(xmlImportPlaceholderCatalogRepositoryProvider);
    final option = await repository.findOrCreateSpell(rawName);
    final current = state.value;
    if (current == null) return;
    final list = [...current.resolved.innateSpells];
    if (index < 0 || index >= list.length) return;
    list[index] = (
      level: list[index].level,
      resolution: XmlFieldResolution<SpellOption>.recognized(option),
    );
    _updateResolved(current.resolved.copyWith(innateSpells: list));
  }

  /// Même mécanique que [keepRaceAsPlaceholder], pour l'entrée [index] de
  /// `knownSpells`.
  Future<void> keepKnownSpellAsPlaceholder(int index, String rawName) async {
    final repository = ref.read(xmlImportPlaceholderCatalogRepositoryProvider);
    final option = await repository.findOrCreateSpell(rawName);
    final current = state.value;
    if (current == null) return;
    final list = [...current.resolved.knownSpells];
    if (index < 0 || index >= list.length) return;
    list[index] = (
      level: list[index].level,
      resolution: XmlFieldResolution<SpellOption>.recognized(option),
    );
    _updateResolved(current.resolved.copyWith(knownSpells: list));
  }

  /// Corrige une entrée de `weapons[index]` vers le libellé aidedd [label]
  /// (candidats : `AideddReferenceTables.weapons`) — la quantité déjà
  /// résolue est préservée.
  void correctWeapon(int index, String label) {
    final current = state.value;
    if (current == null) return;
    final list = [...current.resolved.weapons];
    if (index < 0 || index >= list.length) return;
    list[index] = (
      resolution: XmlFieldResolution<String>.recognized(label),
      quantity: list[index].quantity,
    );
    _updateResolved(current.resolved.copyWith(weapons: list));
  }

  void correctToolEquipment(int index, String label) {
    final current = state.value;
    if (current == null) return;
    final list = [...current.resolved.toolEquipment];
    if (index < 0 || index >= list.length) return;
    list[index] = (
      resolution: XmlFieldResolution<String>.recognized(label),
      quantity: list[index].quantity,
    );
    _updateResolved(current.resolved.copyWith(toolEquipment: list));
  }

  void correctItem(int index, String label) {
    final current = state.value;
    if (current == null) return;
    final list = [...current.resolved.items];
    if (index < 0 || index >= list.length) return;
    list[index] = (
      resolution: XmlFieldResolution<String>.recognized(label),
      quantity: list[index].quantity,
    );
    _updateResolved(current.resolved.copyWith(items: list));
  }

  /// Corrige un champ singulier `XmlFieldResolution<String>` par simple
  /// remplacement de sa valeur (`armor`/`shield`/`alignment`/`sexe`, voir
  /// `presentation/xml_import_review_screen.dart` pour la liste des
  /// identifiants gérés) — un seul point d'entrée plutôt qu'une méthode par
  /// champ, ces 4 champs partageant exactement la même mécanique de
  /// correction (candidats `AideddReferenceTables.xxx`, aucun catalogue réel
  /// à interroger).
  void correctCodedField(String fieldId, String label) {
    final current = state.value;
    if (current == null) return;
    final value = XmlFieldResolution<String>.recognized(label);
    final updated = switch (fieldId) {
      'armor' => current.resolved.copyWith(armor: value),
      'shield' => current.resolved.copyWith(shield: value),
      'alignment' => current.resolved.copyWith(alignment: value),
      'sexe' => current.resolved.copyWith(sexe: value),
      _ => current.resolved,
    };
    _updateResolved(updated);
  }
}
