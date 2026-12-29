import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/display_text.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/alert_banner.dart';
import '../../../core/widgets/primary_button.dart';
import '../../../core/widgets/secondary_button.dart';
import '../../../core/widgets/selectable_option_tile.dart';
import '../../../core/widgets/sheet_header_bar.dart';
import '../../character_creation/domain/ability_score_definitions.dart';
import '../../character_creation/domain/character_creation_failure.dart';
import '../../character_creation/domain/class_option.dart';
import '../../character_creation/domain/race_option.dart';
import '../../character_creation/domain/racial_bonus_choice.dart';
import '../../character_creation/domain/spell_option.dart';
import '../../character_creation/presentation/widgets/racial_bonus_choice_card.dart';
import '../../characters/presentation/providers/character_providers.dart';
import '../domain/aidedd_reference_tables.dart';
import '../domain/xml_character_import_resolved.dart';
import '../domain/xml_field_resolution.dart';
import '../domain/xml_import_alert_summary.dart';
import '../domain/xml_import_save_data_resolver.dart';
import '../domain/xml_race_resolver.dart';
import 'providers/xml_import_providers.dart';
import '../../character_creation/presentation/character_creation_failure_l10n.dart';

/// Écran de vérification/récapitulatif de l'import XML aidedd.org
/// (`docs/cahier-des-charges/03-import-xml-aidedd.md`, points 5/6 du
/// "Comportement attendu de l'import" — spec visuelle produite par l'agent
/// `direction-artistique`, voir la consigne d'origine de la tâche).
///
/// Niveau scène "Parchemin" : `Scaffold` classique avec un bandeau bois plein
/// posé manuellement au sommet (`_Header`/`_MinimalHeader`), même patron que
/// les écrans de l'assistant de création (`race_step_screen.dart` et
/// consorts) — pas `SceneScaffold`.
///
/// Toute la mécanique de résolution (parsing + catalogues + résolution
/// aidedd) vit dans `presentation/providers/xml_import_providers.dart`
/// (`xmlImportReviewControllerProvider`) : cet écran ne fait qu'afficher son
/// état et déléguer les corrections manuelles au contrôleur.
class XmlImportReviewScreen extends ConsumerStatefulWidget {
  const XmlImportReviewScreen({
    required this.fileName,
    required this.xmlSource,
    super.key,
  });

  final String fileName;
  final String xmlSource;

  @override
  ConsumerState<XmlImportReviewScreen> createState() =>
      _XmlImportReviewScreenState();
}

class _XmlImportReviewScreenState extends ConsumerState<XmlImportReviewScreen> {
  bool _isSaving = false;
  String? _saveErrorMessage;

  /// Garde de ré-entrance pour "Garder comme élément personnalisé"
  /// (Race/Historique/Sorts innés/Sorts connus, voir [_keepAsPlaceholder]) —
  /// un identifiant par champ (`'race'`/`'background'`/`'innateSpells'`/
  /// `'knownSpells'`) présent dans cet ensemble tant que son appel réseau
  /// (`keepXxxAsPlaceholder`) n'est pas résolu. Un seul identifiant pour tout
  /// le champ "Sorts innés"/"Sorts connus" (pas un par sort) : ces deux
  /// champs consolident déjà toutes leurs entrées non reconnues dans une
  /// seule [_AlertCard] (voir [_addSpellField]), donc c'est la granularité
  /// visuellement disponible pour indiquer "en cours" — tant qu'un sort de ce
  /// champ est en cours d'enregistrement en tant que placeholder, toute la
  /// carte (pas seulement l'entrée concernée) devient non tappable, plutôt
  /// que de laisser l'utilisateur relancer un second appel concurrent avec
  /// le même nom brut (voir `xml_import_placeholder_catalog_repository.dart`
  /// : le dédoublonnage par `ilike` ne voit que ce qui est déjà *committé*
  /// en base, deux appels concurrents peuvent chacun ne rien trouver et
  /// créer deux entrées dupliquées dans le catalogue partagé).
  final Set<String> _pendingPlaceholderFields = {};

  /// Type inféré depuis l'expression (pas d'annotation explicite) : évite de
  /// dépendre du nom exact de la classe générée par `riverpod_generator` pour
  /// un provider `family` (`XmlImportReviewControllerProvider`, connue
  /// seulement après `build_runner`) — un simple champ `late final` suffit,
  /// aucun des appelants ci-dessous n'a besoin d'écrire ce type au clavier.
  late final _provider = xmlImportReviewControllerProvider(
    fileName: widget.fileName,
    xmlSource: widget.xmlSource,
  );

  /// Retour au sélecteur de fichier — rien n'est encore sauvegardé, aucune
  /// confirmation nécessaire (voir la spec visuelle). Ce dépôt n'a pas
  /// d'écran de sélecteur de fichier dédié (sélection via le dialogue natif
  /// `file_picker` depuis `CharacterListScreen`, voir sa documentation) :
  /// `pop()` revient donc simplement à la liste des personnages, d'où un
  /// nouvel import peut être relancé.
  void _goBack() {
    if (_isSaving) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final dataAsync = ref.watch(_provider);

    return Scaffold(
      body: Stack(
        children: [
          dataAsync.when(
            data: (data) => Column(
              children: [
                _Header(
                  title: 'VÉRIFICATION IMPORT',
                  subtitle: '${widget.fileName} importé depuis aidedd.org',
                  onBack: _goBack,
                ),
                Expanded(child: _buildContent(context, data)),
              ],
            ),
            loading: () => Column(
              children: [
                _Header(
                  title: 'VÉRIFICATION IMPORT',
                  subtitle: 'Analyse de ${widget.fileName} en cours...',
                  onBack: _goBack,
                ),
                const Expanded(
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.woodMedium,
                    ),
                  ),
                ),
              ],
            ),
            error: (error, stackTrace) => _buildError(context, error),
          ),
          if (_isSaving) const _SavingOverlay(),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, Object error) {
    if (error is XmlImportInvalidFileFailure) {
      return Column(
        children: [
          _Header(title: 'IMPORT XML', subtitle: null, onBack: _goBack),
          Expanded(
            child: _InvalidFileErrorState(
              fileName: widget.fileName,
              message: error.message,
              onPickAnother: _goBack,
              onCancel: _goBack,
            ),
          ),
        ],
      );
    }

    // Erreur réseau (chargement des catalogues) — pas de rendu dédié dans la
    // spec visuelle pour ce cas (seul "XML invalide" y est décrit) : repli
    // sur le patron générique déjà utilisé par le reste de l'app
    // (message + bouton "Réessayer"), signalé ici plutôt qu'improvisé
    // silencieusement.
    return Column(
      children: [
        _Header(
          title: 'VÉRIFICATION IMPORT',
          subtitle: '${widget.fileName} importé depuis aidedd.org',
          onBack: _goBack,
        ),
        Expanded(
          child: _NetworkErrorState(
            message: error is CharacterCreationFailure
                ? error.localized(context)
                : 'Impossible de charger les données de référence. '
                      'Réessayez.',
            onRetry: () => ref.invalidate(_provider),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, XmlImportReviewData data) {
    final unresolvedCount = XmlImportAlertSummary.countUnresolved(
      data.resolved,
    );

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.md,
            ),
            children: _buildRows(context, data),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            0,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            children: [
              if (unresolvedCount == 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(
                    'Tous les champs ont été reconnus automatiquement.',
                    textAlign: TextAlign.center,
                    style: AppTypography.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentTeal,
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(
                    unresolvedCount == 1
                        ? '1 champ nécessite une correction manuelle avant '
                              'validation'
                        : '$unresolvedCount champs nécessitent une '
                              'correction manuelle avant validation',
                    textAlign: TextAlign.center,
                    style: AppTypography.body(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.accentBrick,
                    ),
                  ),
                ),
              if (_saveErrorMessage != null) ...[
                AlertBanner(message: _saveErrorMessage!),
                const SizedBox(height: AppSpacing.sm),
              ],
              PrimaryButton(
                label: 'Valider le personnage',
                isLoading: _isSaving,
                onPressed: _isSaving
                    ? null
                    : () => _handleValidate(context, data, unresolvedCount),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Décision produit (revue `qa-testeur`/`code-reviewer`) : contrairement à
  /// tous les autres champs (jamais bloquants, voir la spec visuelle
  /// d'origine), la race et la classe restent les deux SEULS champs qui
  /// bloquent réellement "Valider le personnage" tant qu'ils sont
  /// [XmlFieldResolution.unrecognized] — un personnage sans classe résolue
  /// serait structurellement invalide partout ailleurs dans l'app (bonus de
  /// maîtrise, emplacements de sorts, dés de vie), exactement comme
  /// l'assistant de création manuel ne permet déjà pas de créer un
  /// personnage sans classe choisie dans un catalogue réel. Pas de dialogue
  /// de confirmation pour ce cas : un blocage direct (message réutilisant
  /// [AlertBanner], même widget que l'échec de sauvegarde) invitant à
  /// corriger, la sauvegarde n'est même pas tentée.
  Future<void> _handleValidate(
    BuildContext context,
    XmlImportReviewData data,
    int unresolvedCount,
  ) async {
    setState(() => _saveErrorMessage = null);

    final raceBlocked = data.resolved.race.isUnrecognized;
    final classBlocked = data.resolved.characterClass.isUnrecognized;
    final racialChoiceSpec = _racialChoiceSpecOf(data.resolved);
    final racialChoicesBlocked =
        racialChoiceSpec != null &&
        !racialChoiceSpec.isComplete(data.resolved.racialBonusChoices);
    if (raceBlocked || classBlocked || racialChoicesBlocked) {
      final missingFields = [
        if (raceBlocked) 'la race',
        if (classBlocked) 'la classe',
        if (racialChoicesBlocked) 'les bonus raciaux au choix',
      ].join(' et ');
      setState(() {
        _saveErrorMessage =
            'Corrigez d\'abord $missingFields avant d\'enregistrer ce '
            'personnage.';
      });
      return;
    }

    if (unresolvedCount > 0) {
      final shouldContinue = await _showUnresolvedFieldsDialog(context);
      if (shouldContinue != true) return;
      if (!context.mounted) return;
    }
    await _save(data);
  }

  /// Bonus raciaux à répartir pour la race/sous-race reconnues, `null` si
  /// aucun choix n'est attendu — ou si les scores du fichier incluent déjà
  /// les bonus raciaux (export de l'app, voir
  /// `XmlCharacterImportResolved.scoresIncludeRacialBonuses`).
  static RacialBonusChoiceSpec? _racialChoiceSpecOf(
    XmlCharacterImportResolved resolved,
  ) {
    if (resolved.scoresIncludeRacialBonuses) return null;
    final race = switch (resolved.race) {
      XmlFieldResolutionRecognized<RaceOption>(:final value) => value,
      _ => null,
    };
    if (race == null) return null;
    return RacialBonusChoiceSpec.from(
      raceBonuses: race.abilityBonuses,
      subraceBonuses: resolved.subrace?.raceId == race.id
          ? resolved.subrace?.abilityBonuses
          : null,
    );
  }

  Future<bool?> _showUnresolvedFieldsDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: AppColors.parchmentCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: const BorderSide(
            color: AppColors.woodLight,
            width: AppBorders.card,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DisplayText(
                'CHAMPS NON RÉSOLUS',
                style: AppTypography.display(fontSize: 12),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Certains éléments importés n\'ont pas pu être reconnus '
                'automatiquement. Ils seront enregistrés comme non '
                'catalogués et resteront corrigibles plus tard depuis la '
                'fiche du personnage.',
                style: AppTypography.body(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              // Côte à côte quand chaque demi-largeur peut contenir le mot le
              // plus long de son libellé à taille de base (mesuré, plus la
              // marge interne des boutons) ; sinon empilés, pour ne jamais
              // couper « CONTINUER » en plein mot.
              LayoutBuilder(
                builder: (context, constraints) {
                  final back = SecondaryButton(
                    label: 'Retourner corriger',
                    surface: SecondaryButtonSurface.parchment,
                    onPressed: () => Navigator.of(context).pop(false),
                  );
                  final next = PrimaryButton(
                    label: 'Continuer',
                    onPressed: () => Navigator.of(context).pop(true),
                  );
                  final halfWidth = (constraints.maxWidth - AppSpacing.sm) / 2;
                  final needed =
                      [
                        for (final w in ['RETOURNER', 'CONTINUER'])
                          _displayWordWidth(w),
                      ].reduce((a, b) => a > b ? a : b) +
                      2 * AppSpacing.sm +
                      // Bordure et filet intérieurs des boutons.
                      8;
                  if (halfWidth < needed) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        back,
                        const SizedBox(height: AppSpacing.sm),
                        next,
                      ],
                    );
                  }
                  return Row(
                    children: [
                      Expanded(child: back),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(child: next),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _save(XmlImportReviewData data) async {
    setState(() {
      _isSaving = true;
      _saveErrorMessage = null;
    });

    try {
      final saveData = XmlImportSaveDataResolver.resolve(
        resolved: data.resolved,
        itemCatalog: data.itemCatalog,
        skillCatalog: data.skillCatalog,
        alignmentCatalog: data.alignmentCatalog,
      );
      final name = data.resolved.name.trim().isEmpty
          ? 'Personnage importé'
          : data.resolved.name.trim();

      await ref
          .read(xmlImportRepositoryProvider)
          .saveImportedCharacter(data: saveData, characterName: name);

      ref.invalidate(charactersProvider);
      if (!mounted) return;
      // `/characters` (liste des personnages), pas `/` : depuis l'inversion
      // accueil Groupes/Personnages (ticket Project #7 du 08/12/2026), `/`
      // est désormais `GroupListScreen` — voir `core/router/app_router.dart`.
      context.go('/characters');
    } on CharacterCreationFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _saveErrorMessage = failure.localized(context);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _saveErrorMessage = 'Une erreur est survenue. Réessayez.';
      });
    }
  }

  /// Construit la liste de cartes, dans l'ordre du tableau champ-par-champ de
  /// `docs/cahier-des-charges/03-import-xml-aidedd.md` — voir la spec
  /// visuelle : "pas de regroupement des alertes en tête de liste, garder le
  /// repère où dans mon personnage se trouve le problème".
  ///
  /// Périmètre volontairement réduit par rapport au tableau complet du
  /// cahier des charges : `styleCombat1`/`styleCombat2`/`favoredEnemy0`/
  /// `favoredEnemy6`/`favoredEnemy14`/`pack`/`knownInvocation` ne sont ni
  /// affichés ni corrigibles ici — aucune table de correspondance fiable ni
  /// aucun catalogue Supabase encore précédent dans ce dépôt pour ces champs
  /// (`class_features`/`invocations`) — les afficher comme "corrigibles"
  /// aurait été trompeur (aucune correction n'aurait jamais rien changé à la
  /// sauvegarde). Décision de périmètre signalée au chef de projet plutôt
  /// qu'appliquée silencieusement.
  ///
  /// `classPath` (sous-classe) n'est en revanche plus dans ce lot exclu
  /// depuis que la table `subclasses` est peuplée : affiché et corrigible
  /// comme Race/Classe/Historique, voir le bloc "Sous-classe" ci-dessous et
  /// `SubclassCatalog`/[XmlImportReviewController.correctSubclass].
  List<Widget> _buildRows(BuildContext context, XmlImportReviewData data) {
    final resolved = data.resolved;
    final widgets = <Widget>[];

    void addSpacer() {
      if (widgets.isNotEmpty) {
        widgets.add(const SizedBox(height: AppSpacing.sm));
      }
    }

    void addSummary(String title, String value, {String? badgeText}) {
      addSpacer();
      widgets.add(
        _SummaryCard(title: title, value: value, badgeText: badgeText),
      );
    }

    void addAlert(
      String title,
      String message,
      VoidCallback onTap, {
      bool isPending = false,
    }) {
      addSpacer();
      widgets.add(
        _AlertCard(
          title: title,
          message: message,
          onTap: onTap,
          isPending: isPending,
        ),
      );
    }

    // Nom.
    addSummary('Nom', resolved.name.isEmpty ? 'Sans nom' : resolved.name);

    // Race (et sous-race identifiée dans `<race>`, voir `XmlRaceResolver`).
    _addSingleCatalogField(
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Race',
      resolution: resolved.race,
      valueOf: (race) => XmlRaceResolver.labelOf(race, resolved.subrace),
      candidates: [
        for (final race in data.raceCatalog.races) ...[
          race.name,
          for (final subrace in data.raceCatalog.subraces)
            if (subrace.raceId == race.id)
              XmlRaceResolver.labelOf(race, subrace),
        ],
      ],
      onCorrect: (label) => _controller().correctRace(label),
      onKeepAsPlaceholder: (rawValue) =>
          _controller().keepRaceAsPlaceholder(rawValue),
      isIncompleteOf: (race) => race.isIncomplete,
      placeholderFieldKey: 'race',
    );

    // Bonus raciaux au choix : un export aidedd.org ne dit pas comment ils
    // ont été répartis (Demi-elfe, races à bonus flexibles).
    final racialChoiceSpec = _racialChoiceSpecOf(resolved);
    if (racialChoiceSpec != null) {
      addSpacer();
      widgets.add(
        RacialBonusChoiceCard(
          spec: racialChoiceSpec,
          choices: resolved.racialBonusChoices,
          onChanged: (choices) => _controller().setRacialBonusChoices(choices),
        ),
      );
    }

    // Classe.
    _addSingleCatalogField(
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Classe',
      resolution: resolved.characterClass,
      valueOf: (classOption) => classOption.name,
      candidates: [
        for (final classOption in data.classCatalog.classes) classOption.name,
      ],
      onCorrect: (label) => _controller().correctClass(label),
    );

    // Sous-classe (`classPath`) : affichée uniquement si présente dans le
    // fichier source (`resolved.subclass == null` signifie "personnage
    // n'ayant pas encore choisi de sous-classe", voir la documentation de
    // `XmlCharacterImportResolved.subclass` — jamais une alerte dans ce cas).
    // Contrairement aux autres champs à catalogue unique (Race/Classe/Historique), les
    // candidats de correction sont filtrés sur la classe ACTUELLEMENT
    // résolue (`resolved.characterClass`, qui peut avoir déjà été corrigée
    // ci-dessus) : deux sous-classes de classes différentes peuvent
    // légitimement porter le même nom traduit, voir
    // `XmlImportReviewController._subclassCandidatesFor`.
    final subclassResolution = resolved.subclass;
    if (subclassResolution != null) {
      final classIdForSubclass = switch (resolved.characterClass) {
        XmlFieldResolutionRecognized<ClassOption>(:final value) => value.id,
        _ => null,
      };
      _addSingleCatalogField(
        addSummary: addSummary,
        addAlert: addAlert,
        title: 'Sous-classe',
        resolution: subclassResolution,
        valueOf: (subclass) => subclass.name,
        candidates: [
          for (final subclass in data.subclassCatalog.subclasses)
            if (subclass.classId == classIdForSubclass) subclass.name,
        ],
        onCorrect: (label) => _controller().correctSubclass(label),
      );
    }

    // Niveau.
    addSummary('Niveau', '${resolved.level}');

    // Historique.
    _addSingleCatalogField(
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Historique',
      resolution: resolved.background,
      valueOf: (background) => background.name,
      candidates: [
        for (final background in data.backgroundCatalog.backgrounds)
          background.name,
      ],
      onCorrect: (label) => _controller().correctBackground(label),
      onKeepAsPlaceholder: (rawValue) =>
          _controller().keepBackgroundAsPlaceholder(rawValue),
      isIncompleteOf: (background) => background.isIncomplete,
      placeholderFieldKey: 'background',
    );

    // Caractéristiques.
    addSummary(
      'Caractéristiques',
      _formatAbilityScores(resolved.abilityScores),
    );

    // Points de vie.
    final constitutionModifier = _abilityModifier(
      resolved.abilityScores['con'] ?? 10,
    );
    addSummary(
      'Points de vie',
      '${_XmlImportHitPointsPreview.compute(resolved, constitutionModifier)} PV',
    );

    // Compétences (4 groupes consolidés).
    _addGroupedField(
      context: context,
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Compétences',
      groups: resolved.skillProficiencies,
      candidates: AideddReferenceTables.skills.values.toList(),
      confirmFor: (groupId, index) =>
          (label) => _controller().correctSkill(
            groupId: groupId,
            index: index,
            label: label,
          ),
    );

    // Outils (maîtrises).
    _addToolOrLanguageField(
      context: context,
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Outils',
      groups: resolved.toolProficiencies,
      nameOf: (tool) => tool.name,
      candidates: [for (final tool in data.toolCatalog.tools) tool.name],
      confirmFor: (groupId, index) =>
          (label) => _controller().correctToolProficiency(
            groupId: groupId,
            index: index,
            name: label,
          ),
    );

    // Langues.
    _addToolOrLanguageField(
      context: context,
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Langues',
      groups: resolved.languages,
      nameOf: (language) => language.name,
      candidates: [
        for (final language in data.languageCatalog.languages) language.name,
      ],
      confirmFor: (groupId, index) =>
          (label) => _controller().correctLanguage(
            groupId: groupId,
            index: index,
            name: label,
          ),
    );

    // Sorts innés.
    _addSpellField(
      context: context,
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Sorts innés',
      entries: resolved.innateSpells,
      candidates: [for (final spell in data.spellCatalog.spells) spell.name],
      onCorrect: (index) =>
          (label) => _controller().correctInnateSpell(index, label),
      onKeepAsPlaceholder: (index, rawValue) =>
          _controller().keepInnateSpellAsPlaceholder(index, rawValue),
      placeholderFieldKey: 'innateSpells',
    );

    // Sorts connus.
    _addSpellField(
      context: context,
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Sorts connus',
      entries: resolved.knownSpells,
      candidates: [for (final spell in data.spellCatalog.spells) spell.name],
      onCorrect: (index) =>
          (label) => _controller().correctKnownSpell(index, label),
      onKeepAsPlaceholder: (index, rawValue) =>
          _controller().keepKnownSpellAsPlaceholder(index, rawValue),
      placeholderFieldKey: 'knownSpells',
    );

    // Argent.
    addSummary('Argent', _formatCurrency(resolved));

    // Armure.
    _addCodedField(
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Armure',
      resolution: resolved.armor,
      candidates: AideddReferenceTables.armor.values.toList(),
      fieldId: 'armor',
    );

    // Bouclier.
    _addCodedField(
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Bouclier',
      resolution: resolved.shield,
      candidates: AideddReferenceTables.shield.values.toList(),
      fieldId: 'shield',
    );

    // Armes.
    _addQuantifiedField(
      context: context,
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Armes',
      entries: resolved.weapons,
      candidates: AideddReferenceTables.weapons.values
          .where((label) => label != AideddReferenceTables.weapons[0])
          .toList(),
      onCorrect: (index) =>
          (label) => _controller().correctWeapon(index, label),
    );

    // Outils physiques.
    _addQuantifiedField(
      context: context,
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Outils physiques',
      entries: resolved.toolEquipment,
      candidates: AideddReferenceTables.toolsEquipment.values
          .where((label) => label != AideddReferenceTables.toolsEquipment[0])
          .toList(),
      onCorrect: (index) =>
          (label) => _controller().correctToolEquipment(index, label),
    );

    // Objets.
    _addQuantifiedField(
      context: context,
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Objets',
      entries: resolved.items,
      candidates: AideddReferenceTables.items.values
          .where((label) => label != AideddReferenceTables.items[0])
          .toList(),
      onCorrect: (index) =>
          (label) => _controller().correctItem(index, label),
    );

    // Objets personnalisés (toujours `custom`, jamais un problème).
    if (resolved.customItems.isNotEmpty) {
      final texts = [
        for (final resolution in resolved.customItems)
          if (resolution case XmlFieldResolutionCustom<String>(:final text))
            text,
      ];
      if (texts.isNotEmpty) {
        addSummary(
          'Objets personnalisés',
          texts.join(', '),
          badgeText: 'Personnalisé',
        );
      }
    }

    // Paquetage de départ (pack) — traçabilité/validation croisée
    // uniquement, jamais exploité pour reconstruire l'inventaire (voir
    // `AideddReferenceTables.packs`) : toujours une carte lecture seule,
    // jamais une alerte, pas de bottom sheet de correction — même un
    // libellé non reconnu reste affiché tel quel (jeton brut), jamais perdu
    // silencieusement, mais sans jamais compter dans
    // `XmlImportAlertSummary.countUnresolved`.
    final pack = resolved.pack;
    if (pack != null) {
      final packLabel = switch (pack) {
        XmlFieldResolutionRecognized<String>(:final value) => value,
        XmlFieldResolutionUnrecognized<String>(:final rawValue) =>
          'Non reconnu (traçabilité uniquement) : $rawValue',
        XmlFieldResolutionCustom<String>() => '',
      };
      if (packLabel.isNotEmpty) {
        addSummary('Paquetage de départ', packLabel);
      }
    }

    // Alignement.
    _addCodedField(
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Alignement',
      resolution: resolved.alignment,
      candidates: AideddReferenceTables.alignments.values.toList(),
      fieldId: 'alignment',
    );

    // Sexe.
    _addCodedField(
      addSummary: addSummary,
      addAlert: addAlert,
      title: 'Sexe',
      resolution: resolved.sexe,
      candidates: AideddReferenceTables.sexes.values.toList(),
      fieldId: 'sexe',
    );

    // Apparence (physique).
    final hasAppearance =
        resolved.age != null ||
        resolved.height != null ||
        resolved.weight != null ||
        resolved.eyes != null ||
        resolved.skin != null ||
        resolved.hair != null ||
        resolved.appearanceText.isNotEmpty;
    addSummary('Apparence', hasAppearance ? 'Renseignée' : 'Non renseignée');

    // Histoire.
    final hasHistory =
        resolved.traitsText.isNotEmpty ||
        resolved.idealsText.isNotEmpty ||
        resolved.bondsText.isNotEmpty ||
        resolved.flawsText.isNotEmpty ||
        resolved.backstoryText.isNotEmpty ||
        resolved.alliesText.isNotEmpty ||
        resolved.featuresText.isNotEmpty ||
        resolved.treasureText.isNotEmpty;
    addSummary('Histoire', hasHistory ? 'Renseignée' : 'Non renseignée');

    // Carte informative neutre listant les champs du fichier source pour
    // lesquels aucune correction n'est proposée — ni alerte rouge (rien à
    // "corriger" faute de catalogue existant, y compris côté assistant de
    // création manuel pour sous-classe/invocation), ni disparition
    // silencieuse (voir la doc de classe de [XmlImportAlertSummary
    // .countUnresolved] : ces champs n'y sont volontairement pas comptés).
    // Seuls les champs réellement présents dans CE fichier sont listés (pas
    // une liste statique des 5 champs possibles) — voir [_buildUnhandledInfo
    // Message].
    final infoMessage = _buildUnhandledInfoMessage(resolved);
    if (infoMessage != null) {
      addSpacer();
      widgets.add(_InfoCard(message: infoMessage));
    }

    return widgets;
  }

  /// Construit le message de la carte informative neutre listant les champs
  /// réellement présents dans [resolved] mais non importés automatiquement
  /// (`styleCombat1`/`styleCombat2` -> "Style de combat", `favoredEnemy0`/
  /// `favoredEnemy6`/`favoredEnemy14` -> "Ennemi juré", `knownInvocations` ->
  /// "Invocation connue") ainsi que les augmentations de caractéristiques
  /// (`aug_carac0/1/2`, voir `docs/xml-import-reference-mapping.md` section
  /// "aug_caracN (ASI) — correction" : hypothèse de mapping initiale
  /// invalidée, aucune persistance construite dessus pour ne pas fausser
  /// silencieusement les caractéristiques d'un personnage importé). `null`
  /// si aucun de ces champs n'est présent dans ce fichier précis.
  ///
  /// `subclass` n'y figure plus (voir la doc de [_buildRows]) : affiché et
  /// corrigible comme un champ normal désormais, plus "non importé".
  String? _buildUnhandledInfoMessage(XmlCharacterImportResolved resolved) {
    final unhandledFields = [
      if (resolved.styleCombat1 != null || resolved.styleCombat2 != null)
        'Style de combat',
      if (resolved.knownInvocations.isNotEmpty) 'Invocation connue',
      if (resolved.favoredEnemy0 != null ||
          resolved.favoredEnemy6 != null ||
          resolved.favoredEnemy14 != null)
        'Ennemi juré',
    ];
    final hasAsiData = resolved.levels.any(
      (level) => level.abilityIncreases.any((increase) => increase != -1),
    );

    if (unhandledFields.isEmpty && !hasAsiData) return null;

    final sentences = <String>[
      if (unhandledFields.isNotEmpty)
        'Non importé automatiquement dans cette version : '
            '${unhandledFields.join(', ')}.',
      if (hasAsiData)
        'Augmentations de caractéristiques : présentes dans le fichier '
            'mais non interprétées automatiquement.',
    ];
    return sentences.join('\n\n');
  }

  XmlImportReviewController _controller() => ref.read(_provider.notifier);

  /// Exécute [action] (un des `keepXxxAsPlaceholder` de
  /// [XmlImportReviewController]) pour le champ [fieldKey]
  /// (`'race'`/`'background'`/`'innateSpells'`/`'knownSpells'`, voir la doc
  /// de [_pendingPlaceholderFields]) et affiche un message d'erreur simple
  /// (`SnackBar`) en cas d'échec (réseau, RLS...) — le champ concerné reste
  /// alors non résolu, [action] n'ayant modifié aucun état avant de lancer
  /// son exception (voir sa documentation).
  ///
  /// Garde de ré-entrance : si [fieldKey] est déjà dans
  /// [_pendingPlaceholderFields] (un appel précédent pour ce même champ n'a
  /// pas encore résolu), cette méthode ne fait rien — un second appel
  /// concurrent avec le même nom brut créerait sinon une seconde entrée
  /// dupliquée dans le catalogue partagé (voir sa documentation). Pendant
  /// l'appel, [fieldKey] reste dans l'ensemble pour que la carte d'alerte
  /// correspondante s'affiche "en cours" et cesse d'être tappable (voir
  /// [_AlertCard.isPending]) — pas de [_SavingOverlay] plein écran, cette
  /// opération est locale à une seule carte, pas à tout l'écran.
  Future<void> _keepAsPlaceholder(
    String fieldKey,
    Future<void> Function() action,
  ) async {
    if (_pendingPlaceholderFields.contains(fieldKey)) return;
    setState(() => _pendingPlaceholderFields.add(fieldKey));
    try {
      await action();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Impossible d'enregistrer cet élément. Réessayez."),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _pendingPlaceholderFields.remove(fieldKey));
      } else {
        _pendingPlaceholderFields.remove(fieldKey);
      }
    }
  }

  void _addSingleCatalogField<T>({
    required void Function(String title, String value, {String? badgeText})
    addSummary,
    required void Function(
      String title,
      String message,
      VoidCallback onTap, {
      bool isPending,
    })
    addAlert,
    required String title,
    required XmlFieldResolution<T> resolution,
    required String Function(T value) valueOf,
    required List<String> candidates,
    required void Function(String label) onCorrect,

    /// `null` (défaut) = comportement inchangé, "Garder comme élément
    /// personnalisé" reste un no-op — utilisé par Classe (hors périmètre de
    /// la tâche placeholder). Non `null` (Race/Historique) : appelé à la
    /// place du no-op quand l'utilisateur choisit "Garder comme élément
    /// personnalisé", crée une vraie entrée placeholder — voir
    /// `XmlImportReviewController.keepRaceAsPlaceholder`/
    /// `keepBackgroundAsPlaceholder`. Doit toujours être fourni avec
    /// [placeholderFieldKey] (voir sa doc).
    Future<void> Function(String rawValue)? onKeepAsPlaceholder,

    /// `null` (défaut) = jamais de badge "Donnée incomplète" — utilisé par
    /// Classe. Non `null` (Race/Historique) : lu sur la valeur reconnue pour
    /// afficher ce badge quand elle a été créée comme placeholder
    /// (`isIncomplete == true`).
    bool Function(T value)? isIncompleteOf,

    /// Identifiant de champ passé à [_keepAsPlaceholder] (voir la doc de
    /// [_pendingPlaceholderFields]) — requis dès que [onKeepAsPlaceholder]
    /// est fourni (Race : `'race'`, Historique : `'background'`), `null`
    /// sinon (Classe).
    String? placeholderFieldKey,
  }) {
    switch (resolution) {
      case XmlFieldResolutionRecognized<T>(:final value):
        addSummary(
          title,
          valueOf(value),
          badgeText: (isIncompleteOf?.call(value) ?? false)
              ? 'Donnée incomplète'
              : null,
        );
      case XmlFieldResolutionUnrecognized<T>(:final rawValue):
        final isPending =
            placeholderFieldKey != null &&
            _pendingPlaceholderFields.contains(placeholderFieldKey);
        addAlert(
          title,
          '$title non reconnu(e) : "$rawValue"',
          () => _openCorrectionFlow(
            cardTitle: title,
            entries: [
              _CorrectableEntry(
                rawValue: rawValue,
                sheetTitle: 'CORRIGER : ${title.toUpperCase()}',
                candidates: candidates,
                onConfirm: (label) {
                  if (label != null) {
                    onCorrect(label);
                  } else if (onKeepAsPlaceholder != null &&
                      placeholderFieldKey != null) {
                    _keepAsPlaceholder(
                      placeholderFieldKey,
                      () => onKeepAsPlaceholder(rawValue),
                    );
                  }
                },
              ),
            ],
          ),
          isPending: isPending,
        );
      case XmlFieldResolutionCustom<T>():
        // Ne s'applique à aucun des champs consommés par cette méthode.
        break;
    }
  }

  void _addCodedField({
    required void Function(String title, String value, {String? badgeText})
    addSummary,
    required void Function(String title, String message, VoidCallback onTap)
    addAlert,
    required String title,
    required XmlFieldResolution<String> resolution,
    required List<String> candidates,
    required String fieldId,
  }) {
    switch (resolution) {
      case XmlFieldResolutionRecognized<String>(:final value):
        addSummary(title, value);
      case XmlFieldResolutionUnrecognized<String>(:final rawValue):
        addAlert(
          title,
          '$title non reconnu(e) : "$rawValue"',
          () => _openCorrectionFlow(
            cardTitle: title,
            entries: [
              _CorrectableEntry(
                rawValue: rawValue,
                sheetTitle: 'CORRIGER : ${title.toUpperCase()}',
                candidates: candidates,
                onConfirm: (label) {
                  if (label != null) {
                    _controller().correctCodedField(fieldId, label);
                  }
                },
              ),
            ],
          ),
        );
      case XmlFieldResolutionCustom<String>():
        break;
    }
  }

  void _addGroupedField({
    required BuildContext context,
    required void Function(String title, String value, {String? badgeText})
    addSummary,
    required void Function(String title, String message, VoidCallback onTap)
    addAlert,
    required String title,
    required Map<int, List<XmlFieldResolution<String>>> groups,
    required List<String> candidates,
    required void Function(String label) Function(int groupId, int index)
    confirmFor,
  }) {
    final recognizedLabels = <String>[];
    final entries = <_CorrectableEntry>[];
    for (var groupId = 0; groupId <= 3; groupId++) {
      final list = groups[groupId] ?? const [];
      for (var index = 0; index < list.length; index++) {
        final resolution = list[index];
        switch (resolution) {
          case XmlFieldResolutionRecognized<String>(:final value):
            recognizedLabels.add(value);
          case XmlFieldResolutionUnrecognized<String>(:final rawValue):
            entries.add(
              _CorrectableEntry(
                rawValue: rawValue,
                sheetTitle: 'CORRIGER : ${title.toUpperCase()}',
                candidates: candidates,
                onConfirm: (label) {
                  if (label != null) confirmFor(groupId, index)(label);
                },
              ),
            );
          case XmlFieldResolutionCustom<String>():
            break;
        }
      }
    }

    if (recognizedLabels.isNotEmpty) {
      addSummary(title, recognizedLabels.join(', '));
    }
    if (entries.isNotEmpty) {
      addAlert(
        title,
        entries.length == 1
            ? '1 élément non catalogué — à corriger manuellement.'
            : '${entries.length} éléments non catalogués — à corriger '
                  'manuellement.',
        () => _openCorrectionFlow(cardTitle: title, entries: entries),
      );
    }
  }

  void _addToolOrLanguageField<T>({
    required BuildContext context,
    required void Function(String title, String value, {String? badgeText})
    addSummary,
    required void Function(String title, String message, VoidCallback onTap)
    addAlert,
    required String title,
    required Map<int, List<XmlFieldResolution<T>>> groups,
    required String Function(T value) nameOf,
    required List<String> candidates,
    required void Function(String label) Function(int groupId, int index)
    confirmFor,
  }) {
    final recognizedLabels = <String>[];
    final entries = <_CorrectableEntry>[];
    for (var groupId = 0; groupId <= 3; groupId++) {
      final list = groups[groupId] ?? const [];
      for (var index = 0; index < list.length; index++) {
        final resolution = list[index];
        switch (resolution) {
          case XmlFieldResolutionRecognized<T>(:final value):
            recognizedLabels.add(nameOf(value));
          case XmlFieldResolutionUnrecognized<T>(:final rawValue):
            entries.add(
              _CorrectableEntry(
                rawValue: rawValue,
                sheetTitle: 'CORRIGER : ${title.toUpperCase()}',
                candidates: candidates,
                onConfirm: (label) {
                  if (label != null) confirmFor(groupId, index)(label);
                },
              ),
            );
          case XmlFieldResolutionCustom<T>():
            break;
        }
      }
    }

    if (recognizedLabels.isEmpty && entries.isEmpty) return;
    if (recognizedLabels.isNotEmpty) {
      addSummary(title, recognizedLabels.join(', '));
    }
    if (entries.isNotEmpty) {
      addAlert(
        title,
        entries.length == 1
            ? '1 élément non catalogué — à corriger manuellement.'
            : '${entries.length} éléments non catalogués — à corriger '
                  'manuellement.',
        () => _openCorrectionFlow(cardTitle: title, entries: entries),
      );
    }
  }

  void _addSpellField({
    required BuildContext context,
    required void Function(String title, String value, {String? badgeText})
    addSummary,
    required void Function(
      String title,
      String message,
      VoidCallback onTap, {
      bool isPending,
    })
    addAlert,
    required String title,
    required List<XmlSpellResolution> entries,
    required List<String> candidates,
    required void Function(String label) Function(int index) onCorrect,

    /// `null` = comportement inchangé (no-op) ; non `null` (Sorts innés/
    /// connus) : appelé avec l'index de l'entrée et le nom brut à la place du
    /// no-op — voir la doc de [_addSingleCatalogField.onKeepAsPlaceholder]
    /// pour le même principe. Doit toujours être fourni avec
    /// [placeholderFieldKey] (voir sa doc).
    Future<void> Function(int index, String rawValue)? onKeepAsPlaceholder,

    /// Identifiant de champ passé à [_keepAsPlaceholder] (voir la doc de
    /// [_pendingPlaceholderFields]) — requis dès que [onKeepAsPlaceholder]
    /// est fourni (`'innateSpells'`/`'knownSpells'`). Un seul identifiant
    /// pour tout le champ, pas un par sort : voir la doc de
    /// [_pendingPlaceholderFields] pour la rationale (une seule
    /// [_AlertCard] consolidée pour tout le champ).
    String? placeholderFieldKey,
  }) {
    if (entries.isEmpty) return;
    final recognizedLabels = <String>[];
    // Un seul badge pour toute la ligne consolidée (voir `_SummaryCard`, qui
    // ne porte qu'un badge par carte) : dès qu'un sort reconnu de ce champ
    // est un placeholder incomplet, toute la ligne "Sorts innés"/"Sorts
    // connus" l'affiche — perte de granularité assumée (impossible de savoir
    // lequel des sorts joints par ", " est concerné rien qu'à la lecture de
    // la carte), même compromis que le reste de ce champ consolidé (déjà
    // sans distinction individuelle dans son affichage `recognizedLabels`).
    var hasIncompleteEntry = false;
    final alertEntries = <_CorrectableEntry>[];
    for (var index = 0; index < entries.length; index++) {
      final XmlFieldResolution<SpellOption> resolution =
          entries[index].resolution;
      switch (resolution) {
        case XmlFieldResolutionRecognized<SpellOption>(:final value):
          recognizedLabels.add(value.name);
          if (value.isIncomplete) hasIncompleteEntry = true;
        case XmlFieldResolutionUnrecognized<SpellOption>(:final rawValue):
          alertEntries.add(
            _CorrectableEntry(
              rawValue: rawValue,
              sheetTitle: 'CORRIGER : ${title.toUpperCase()}',
              candidates: candidates,
              onConfirm: (label) {
                if (label != null) {
                  onCorrect(index)(label);
                } else if (onKeepAsPlaceholder != null &&
                    placeholderFieldKey != null) {
                  _keepAsPlaceholder(
                    placeholderFieldKey,
                    () => onKeepAsPlaceholder(index, rawValue),
                  );
                }
              },
            ),
          );
        case XmlFieldResolutionCustom<SpellOption>():
          break;
      }
    }

    if (recognizedLabels.isNotEmpty) {
      addSummary(
        title,
        recognizedLabels.join(', '),
        badgeText: hasIncompleteEntry ? 'Donnée incomplète' : null,
      );
    }
    if (alertEntries.isNotEmpty) {
      final isPending =
          placeholderFieldKey != null &&
          _pendingPlaceholderFields.contains(placeholderFieldKey);
      addAlert(
        title,
        alertEntries.length == 1
            ? '1 sort non catalogué — à corriger manuellement.'
            : '${alertEntries.length} sorts non catalogués — à corriger '
                  'manuellement.',
        () => _openCorrectionFlow(cardTitle: title, entries: alertEntries),
        isPending: isPending,
      );
    }
  }

  void _addQuantifiedField({
    required BuildContext context,
    required void Function(String title, String value, {String? badgeText})
    addSummary,
    required void Function(String title, String message, VoidCallback onTap)
    addAlert,
    required String title,
    required List<XmlQuantifiedResolution> entries,
    required List<String> candidates,
    required void Function(String label) Function(int index) onCorrect,
  }) {
    if (entries.isEmpty) return;
    final recognizedLabels = <String>[];
    final alertEntries = <_CorrectableEntry>[];
    for (var index = 0; index < entries.length; index++) {
      final entry = entries[index];
      switch (entry.resolution) {
        case XmlFieldResolutionRecognized<String>(:final value):
          recognizedLabels.add('$value ×${entry.quantity}');
        case XmlFieldResolutionUnrecognized<String>(:final rawValue):
          alertEntries.add(
            _CorrectableEntry(
              rawValue: rawValue,
              sheetTitle: 'CORRIGER : ${title.toUpperCase()}',
              candidates: candidates,
              onConfirm: (label) {
                if (label != null) onCorrect(index)(label);
              },
            ),
          );
        case XmlFieldResolutionCustom<String>():
          break;
      }
    }

    if (recognizedLabels.isNotEmpty) {
      addSummary(title, recognizedLabels.join(', '));
    }
    if (alertEntries.isNotEmpty) {
      addAlert(
        title,
        alertEntries.length == 1
            ? '1 élément non catalogué — à corriger manuellement.'
            : '${alertEntries.length} éléments non catalogués — à corriger '
                  'manuellement.',
        () => _openCorrectionFlow(cardTitle: title, entries: alertEntries),
      );
    }
  }

  Future<void> _openCorrectionFlow({
    required String cardTitle,
    required List<_CorrectableEntry> entries,
  }) async {
    if (entries.length == 1) {
      await _openSingleSheet(entries.single);
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.woodDark.withValues(alpha: 0.55),
      builder: (sheetContext) => _GroupCorrectionSheet(
        title: cardTitle,
        entries: entries,
        onCorrectEntry: (entry) {
          Navigator.of(sheetContext).pop();
          _openSingleSheet(entry);
        },
      ),
    );
  }

  Future<void> _openSingleSheet(_CorrectableEntry entry) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: AppColors.woodDark.withValues(alpha: 0.55),
      builder: (sheetContext) => _CorrectionBottomSheet(
        title: entry.sheetTitle,
        candidates: entry.candidates,
        onConfirm: entry.onConfirm,
      ),
    );
  }
}

/// Modificateur D&D 5e standard (`floor((score - 10) / 2)`) — dupliqué depuis
/// `AbilityScoreRules.abilityModifier` plutôt que réutilisé directement à cet
/// unique point d'affichage : évite d'importer toute la classe pour une seule
/// formule à un chiffre, même rationale que le reste de ce module (voir la
/// documentation de classe de `RaceRowMapper` dans `character_creation`).
int _abilityModifier(int score) => ((score - 10) / 2).floor();

/// Petit alias local pour ne pas importer directement
/// `XmlImportHitPointsCalculator` juste pour un affichage — regroupe le
/// calcul pour rester lisible au point d'appel.
abstract final class _XmlImportHitPointsPreview {
  static int compute(
    XmlCharacterImportResolved resolved,
    int constitutionModifier,
  ) {
    var total = 0;
    for (final entry in resolved.levels) {
      if (entry.hpBrut > 0) total += entry.hpBrut + constitutionModifier;
    }
    return total < 1 ? 1 : total;
  }
}

const Map<String, String> _abilityAbbreviations = {
  'str': 'For',
  'dex': 'Dex',
  'con': 'Con',
  'int': 'Int',
  'wis': 'Sag',
  'cha': 'Cha',
};

String _formatAbilityScores(Map<String, int> scores) {
  final parts = <String>[
    for (final definition in abilityScoreDefinitions)
      if (scores.containsKey(definition.key))
        '${_abilityAbbreviations[definition.key]} ${scores[definition.key]}',
  ];
  return parts.join(' · ');
}

String _formatCurrency(XmlCharacterImportResolved resolved) {
  final parts = <String>[
    if (resolved.gp > 0) '${resolved.gp} po',
    if (resolved.pp > 0) '${resolved.pp} pp',
    if (resolved.ep > 0) '${resolved.ep} pe',
    if (resolved.sp > 0) '${resolved.sp} pa',
    if (resolved.cp > 0) '${resolved.cp} pc',
  ];
  return parts.isEmpty ? 'Aucune' : parts.join(' · ');
}

/// Une entrée corrigible individuelle (un champ singulier, ou un sous-élément
/// d'un champ consolidé) — porte tout ce dont la bottom sheet de correction a
/// besoin : le texte brut affiché, le titre de la bottom sheet, les
/// candidats proposés à la recherche, et le callback de confirmation
/// (`null` = "garder tel quel", voir [_CorrectionBottomSheet]).
class _CorrectableEntry {
  const _CorrectableEntry({
    required this.rawValue,
    required this.sheetTitle,
    required this.candidates,
    required this.onConfirm,
  });

  final String rawValue;
  final String sheetTitle;
  final List<String> candidates;
  final ValueChanged<String?> onConfirm;
}

/// Bandeau bois plein en tête d'écran, avec titre + sous-titre optionnel —
/// pas de barre de progression contrairement à `_Header` de l'assistant de
/// création (cet écran n'est pas une étape numérotée). Le sous-titre reprend
/// le token déjà défini pour les icônes inactives de la barre d'onglets
/// (`AppColors.textOnWoodMuted`, voir `core/widgets/bottom_tab_bar.dart
/// ::BottomTabBar`) plutôt qu'une nouvelle valeur d'opacité — voir la spec
/// visuelle de la tâche.
///
/// [subtitle] `null` = titre seul (recettage `direction-artistique` du
/// 13/09, état "Erreur — Import XML invalide" : la maquette ne montre que le
/// bandeau "IMPORT XML" sans sous-titre, le nom du fichier étant déplacé
/// dans l'encart dédié du corps de l'écran, voir [_InvalidFileErrorState]).
class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.subtitle,
    required this.onBack,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.woodMedium,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 44,
                height: 44,
                child: IconButton(
                  onPressed: onBack,
                  icon: const Icon(
                    Icons.arrow_back_ios_new,
                    color: AppColors.textOnWood,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DisplayText(
                        title,
                        style: AppTypography.display(
                          fontSize: 13,
                          color: AppColors.textOnWood,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          subtitle!,
                          style: AppTypography.body(
                            fontSize: 12,
                            color: AppColors.textOnWoodMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
            ],
          ),
        ),
      ),
    );
  }
}

/// Carte de résumé en lecture seule (composant nouveau, voir la spec
/// visuelle) : jamais tappable, jamais `font.display` pour une valeur
/// importée. [badgeText], quand non `null`, affiche un petit texte discret
/// (`textMuted`) sous la valeur — généralisé (`String?` plutôt qu'un `bool`
/// figé sur un seul libellé) pour servir deux usages désormais : "Personnalisé"
/// pour "Objets personnalisés" (toujours `XmlFieldResolution.custom`, jamais
/// un problème, voir sa documentation de classe), et "Donnée incomplète" pour
/// une race/un historique/un sort `recognized` mais créé comme placeholder
/// (`isIncomplete == true`, voir `XmlImportPlaceholderCatalogRepository`).
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    this.badgeText,
  });

  final String title;
  final String value;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // `Flexible` : à grande taille de police, le titre passe à la ligne
          // au lieu de déborder de la carte.
          Flexible(
            child: Text(
              title,
              style: AppTypography.body(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  textAlign: TextAlign.right,
                  style: AppTypography.body(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (badgeText != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    badgeText!,
                    style: AppTypography.body(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Carte informative neutre — ni un bandeau d'alerte (pas de bordure/icône
/// rouge, rien à corriger faute de catalogue existant), ni une carte de
/// résumé (pas de couple titre/valeur, un simple paragraphe) : nouveau
/// composant, non tappable, `parchment.card-alt` (déjà utilisé ailleurs pour
/// une surface secondaire discrète, ex. `SecondaryButtonSurface.parchment`)
/// plutôt que `parchment.card` pour se distinguer visuellement des cartes
/// "normales" — voir [_XmlImportReviewScreenState._buildUnhandledInfoMessage].
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.parchmentCardAlt,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.woodLight, width: AppBorders.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.textMuted, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTypography.body(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bandeau d'alerte inline tappable (design système section 4, "utilisé pour
/// signaler un champ d'import XML non reconnu") — réutilisation directe des
/// tokens visuels déjà appliqués par `AlertBanner`
/// (`core/widgets/alert_banner.dart`), avec en plus un tap (ouvre la bottom
/// sheet de correction). Icône d'avertissement seule, à droite du contenu —
/// pas de chevron (corrigé lors du recettage `direction-artistique` du
/// 13/09, conformément à la maquette qui ne montre pas d'affordance
/// chevron).
///
/// [isPending] (relecture `code-reviewer` — garde de ré-entrance de "Garder
/// comme élément personnalisé", voir la doc de
/// `_XmlImportReviewScreenState._pendingPlaceholderFields`) : `true` tant
/// qu'un appel `keepXxxAsPlaceholder` est en cours pour le champ que cette
/// carte représente — [onTap] devient sans effet (pas de second appel
/// concurrent possible) et le message est remplacé par "Enregistrement en
/// cours..." avec un petit indicateur de chargement à la place de l'icône
/// d'avertissement, à la place de l'icône seule habituelle. Pas de spinner
/// plein écran (contrairement à `_SavingOverlay`) : l'état "en cours" reste
/// local à cette seule carte.
class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.title,
    required this.message,
    required this.onTap,
    this.isPending = false,
  });

  final String title;
  final String message;
  final VoidCallback onTap;
  final bool isPending;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isPending ? null : onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.alertBannerBackground,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.accentBrick,
              width: AppBorders.card,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.body(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      isPending ? 'Enregistrement en cours...' : message,
                      style: AppTypography.body(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (isPending)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accentBrick,
                  ),
                )
              else
                const Icon(
                  Icons.warning_amber_rounded,
                  color: AppColors.accentBrick,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet "mode liste" pour un champ consolidé (plusieurs sous-éléments
/// non reconnus simultanément, ex. plusieurs objets d'inventaire) — voir la
/// spec visuelle : "une ligne par item, action 'Corriger' par ligne + 'Tout
/// garder en objets personnalisés' en bas". Libellé du bouton bas généralisé
/// à "Tout garder comme éléments personnalisés" pour tous les champs
/// consolidés (pas seulement les objets) — l'exemple de la spec porte
/// spécifiquement sur les objets, généralisé ici à toute liste, signalé
/// plutôt qu'appliqué silencieusement.
class _GroupCorrectionSheet extends StatelessWidget {
  const _GroupCorrectionSheet({
    required this.title,
    required this.entries,
    required this.onCorrectEntry,
  });

  final String title;
  final List<_CorrectableEntry> entries;
  final ValueChanged<_CorrectableEntry> onCorrectEntry;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(color: AppColors.parchmentBg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeaderBar(title: 'CORRIGER : ${title.toUpperCase()}'),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: entries.length,
                separatorBuilder: (context, index) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.parchmentCard,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: AppColors.woodLight,
                        width: AppBorders.card,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.rawValue,
                            style: AppTypography.body(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => onCorrectEntry(entry),
                          child: Text(
                            'Corriger',
                            style: AppTypography.body(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accentBrick,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: SecondaryButton(
                label: 'Tout garder comme éléments personnalisés',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet de correction manuelle d'un champ unique — champ de
/// recherche, liste de résultats avec bouton radio
/// ([SelectableOptionTile], "case à cocher/élément de liste sélectionnable"
/// du design système), fallback "Garder comme élément personnalisé" (bouton
/// secondaire, sélectionnable au même titre qu'un candidat de la liste),
/// bouton primaire "CONFIRMER" désactivé tant qu'aucun choix n'est fait —
/// voir la spec visuelle de la tâche pour le détail complet.
class _CorrectionBottomSheet extends StatefulWidget {
  const _CorrectionBottomSheet({
    required this.title,
    required this.candidates,
    required this.onConfirm,
  });

  final String title;
  final List<String> candidates;

  /// `null` = "garder tel quel" (le champ reste non résolu, voir la
  /// documentation de classe de [XmlImportReviewController]).
  final ValueChanged<String?> onConfirm;

  @override
  State<_CorrectionBottomSheet> createState() => _CorrectionBottomSheetState();
}

class _CorrectionBottomSheetState extends State<_CorrectionBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedCandidate;
  bool _keepAsIs = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return widget.candidates;
    return widget.candidates
        .where((candidate) => candidate.toLowerCase().contains(query))
        .toList();
  }

  void _selectCandidate(String candidate) {
    setState(() {
      _selectedCandidate = candidate;
      _keepAsIs = false;
    });
  }

  void _selectKeepAsIs() {
    setState(() {
      _keepAsIs = true;
      _selectedCandidate = null;
    });
  }

  void _confirm() {
    if (_selectedCandidate == null && !_keepAsIs) return;
    Navigator.of(context).pop();
    widget.onConfirm(_selectedCandidate);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final canConfirm = _selectedCandidate != null || _keepAsIs;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(color: AppColors.parchmentBg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SheetHeaderBar(title: widget.title),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: _searchController,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          hintText: 'Rechercher...',
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (filtered.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.md,
                          ),
                          child: Text(
                            'Aucune correspondance trouvée.',
                            style: AppTypography.body(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        )
                      else
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 260),
                          child: ListView.separated(
                            shrinkWrap: true,
                            itemCount: filtered.length,
                            separatorBuilder: (context, index) =>
                                const SizedBox(height: AppSpacing.xs),
                            itemBuilder: (context, index) {
                              final candidate = filtered[index];
                              return SelectableOptionTile(
                                title: candidate,
                                selected: _selectedCandidate == candidate,
                                onTap: () => _selectCandidate(candidate),
                              );
                            },
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: SecondaryButton(
                              label: 'Garder comme élément personnalisé',
                              onPressed: _selectKeepAsIs,
                            ),
                          ),
                          if (_keepAsIs) ...[
                            const SizedBox(width: AppSpacing.sm),
                            const Icon(
                              Icons.check_circle,
                              color: AppColors.accentTeal,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      PrimaryButton(
                        label: 'Confirmer',
                        onPressed: canConfirm ? _confirm : null,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Overlay de sauvegarde en cours — scrim `wood.dark` 60% par-dessus l'écran,
/// carte `parchment.card` centrée avec spinner foncé — voir la spec visuelle.
class _SavingOverlay extends StatelessWidget {
  const _SavingOverlay();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.woodDark.withValues(alpha: 0.6),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.parchmentCard,
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(
              color: AppColors.woodLight,
              width: AppBorders.cardEmphasis,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppColors.woodMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Enregistrement du personnage...',
                style: AppTypography.body(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// État d'erreur "XML invalide/structure non reconnue" — recettage
/// `direction-artistique` du 13/09 : médaillon cerclé (icône document
/// illisible), titre court "Fichier illisible", texte explicatif, encart
/// bordé nommant le fichier concerné, bouton primaire doré "CHOISIR UN AUTRE
/// FICHIER" puis lien texte "Annuler" séparé en dessous — pas de liste de
/// cartes.
///
/// [onPickAnother] et [onCancel] pointent tous les deux vers
/// [_XmlImportReviewScreenState._goBack] au point d'appel : ce dépôt n'a pas
/// d'écran de sélecteur de fichier dédié (le dialogue natif `file_picker`
/// vit dans `CharacterListScreen`, voir sa documentation), donc "choisir un
/// autre fichier" ne peut aujourd'hui que revenir à la liste des
/// personnages, exactement comme "Annuler" — aucune des deux actions ne peut
/// relancer directement une sélection de fichier depuis cet écran. Les deux
/// callbacks restent distincts dans l'API du widget (plutôt qu'un seul
/// `onBack` partagé) pour ne pas figer cette contrainte de navigation
/// actuelle dans la signature du composant, si un sélecteur dédié à cet
/// écran est introduit plus tard. Comportement identique signalé au chef de
/// projet plutôt qu'une distinction fabriquée artificiellement.
class _InvalidFileErrorState extends StatelessWidget {
  const _InvalidFileErrorState({
    required this.fileName,
    required this.message,
    required this.onPickAnother,
    required this.onCancel,
  });

  final String fileName;
  final String message;
  final VoidCallback onPickAnother;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                border: Border.fromBorderSide(
                  BorderSide(color: AppColors.accentBrick, width: 2),
                ),
              ),
              child: const Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.description_outlined,
                      size: 40,
                      color: AppColors.accentBrick,
                    ),
                    Icon(Icons.close, size: 20, color: AppColors.accentBrick),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Fichier illisible',
              textAlign: TextAlign.center,
              style: AppTypography.body(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Ce fichier ne semble pas être un export aidedd.org valide.',
              textAlign: TextAlign.center,
              style: AppTypography.body(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.parchmentCard,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(
                  color: AppColors.woodLight,
                  width: AppBorders.card,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.insert_drive_file_outlined,
                    size: 18,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      fileName,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: PrimaryButton(
                label: 'Choisir un autre fichier',
                onPressed: onPickAnother,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: onCancel,
              child: Text(
                'Annuler',
                style: AppTypography.body(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// État d'erreur réseau (chargement des catalogues) — patron générique
/// message + "Réessayer", déjà utilisé par le reste de l'app.
class _NetworkErrorState extends StatelessWidget {
  const _NetworkErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
              color: AppColors.accentBrick,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.body(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.md),
            SecondaryButton(
              label: 'Réessayer',
              surface: SecondaryButtonSurface.parchment,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

/// Largeur du mot [word] en police pixel à la taille de base des libellés de
/// [PrimaryButton]/[SecondaryButton] ([PrimaryButton.labelFontSize], x1,0).
/// Elle ne suit plus [AppTypography.minDisplayFontSize], abaissé à 6,5 par
/// la décision Q1 du 28/12/2026 (ticket Project #7 #415) : la mesure doit
/// rester celle des boutons réellement affichés.
double _displayWordWidth(String word) {
  final painter = TextPainter(
    text: TextSpan(
      text: word,
      style: AppTypography.display(fontSize: PrimaryButton.labelFontSize),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}
