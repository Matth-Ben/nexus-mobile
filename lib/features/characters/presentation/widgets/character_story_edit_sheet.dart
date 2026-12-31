import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/reveal_error_banner.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/character_detail.dart';
import '../../domain/character_failure.dart';
import '../../domain/write_outcome.dart';
import '../providers/character_detail_provider.dart';
import '../providers/character_providers.dart';
import '../character_failure_l10n.dart';

/// Ouvre la sheet "Modifier l'histoire" (icône crayon du bandeau bois de
/// l'onglet "Histoire", et bouton de son état vide — voir
/// `character_detail_screen.dart` et `character_story_tab_body.dart`).
///
/// Contrairement à `showAddRewardSheet` (ferme immédiatement, écriture
/// déléguée à l'appelant via un callback), cette sheet est **autoportante** :
/// elle effectue elle-même l'appel réseau et n'appelle `Navigator.pop`
/// qu'une fois celui-ci résolu (voir la documentation de classe de
/// [_CharacterStoryEditSheetContent]) — pattern calqué sur
/// `portrait_upload_sheet.dart::_PortraitUrlDialog`, approuvé par le chef de
/// projet pour cet écran précisément (perte potentielle de plusieurs
/// paragraphes de texte libre en cas de fermeture aveugle sur échec, coût
/// sans commune mesure avec un montant de monnaie ou un objet à réajouter en
/// un tap).
///
/// Cette fonction ouvrante affiche le `SnackBar` de confirmation une fois la
/// sheet refermée avec succès (`pop(true)`) — split de responsabilité
/// identique à `portrait_upload_sheet.dart::_confirmAndRemove` : la sheet
/// gère son propre cycle de vie (état de sauvegarde, bandeau d'erreur
/// inline), la fonction appelante gère le feedback post-fermeture, sur le
/// [BuildContext] de l'écran appelant plutôt que celui — éphémère — de la
/// sheet une fois refermée.
Future<void> showCharacterStoryEditSheet(
  BuildContext context, {
  required String characterId,
  required CharacterDetail detail,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final saved = await showSheetWindow<bool>(
    context,
    // Ni voile ni glissement : une fermeture involontaire perdrait plusieurs
    // paragraphes, et le glissement ignore `closeEnabled` pendant l'appel
    // réseau.
    isDismissible: false,
    enableDrag: false,
    builder: (sheetContext) => _CharacterStoryEditSheetContent(
      characterId: characterId,
      detail: detail,
    ),
  );
  if (saved != true || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(l10n.characterStoryEditSheetUpdatedMessage)),
  );
}

/// Libellé + placeholder d'un des 9 champs — copie exacte de
/// `appearance_and_backstory_step_screen.dart::_TextFieldSpec`/
/// `_fieldSpecs` (seul précédent de saisie de ces 9 champs). Duplication
/// assumée plutôt que factorisation prématurée (2e usage seulement) — voir
/// la spec direction-artistique de la tâche qui a introduit ce fichier.
class _StoryFieldSpec {
  const _StoryFieldSpec({required this.label, required this.hint});

  final String label;
  final String hint;
}

/// Ordre canonique 1..9 (`CharacterStoryFieldsResolver`), mono-colonne —
/// contrairement à la vue lecture de l'onglet (`character_story_tab_body.dart`),
/// qui regroupe Idéaux/Défauts sur une même ligne à 2 colonnes pour coller à
/// la maquette. Écart assumé entre vue lecture et vue édition (spec
/// direction-artistique) : la vue lecture suit la maquette, la vue édition
/// calque l'étape 8/9 de l'assistant de création (seul précédent de saisie),
/// qui est mono-colonne.
///
/// Fonction plutôt que `const List` (chantier "traduction de l'app" Phase B) :
/// chaque libellé/placeholder vient désormais d'[AppLocalizations], qui n'est
/// disponible qu'avec un [BuildContext] — reconstruite à chaque `build`, coût
/// négligeable (9 éléments).
List<_StoryFieldSpec> _fieldSpecsFor(AppLocalizations l10n) => [
  _StoryFieldSpec(
    label: l10n.characterStoryEditSheetAppearanceLabel,
    hint: l10n.characterStoryEditSheetAppearanceHint,
  ),
  _StoryFieldSpec(
    label: l10n.characterStoryEditSheetTraitsLabel,
    hint: l10n.characterStoryEditSheetTraitsHint,
  ),
  _StoryFieldSpec(
    label: l10n.characterStoryEditSheetIdealsLabel,
    hint: l10n.characterStoryEditSheetIdealsHint,
  ),
  _StoryFieldSpec(
    label: l10n.characterStoryEditSheetBondsLabel,
    hint: l10n.characterStoryEditSheetBondsHint,
  ),
  _StoryFieldSpec(
    label: l10n.characterStoryEditSheetFlawsLabel,
    hint: l10n.characterStoryEditSheetFlawsHint,
  ),
  _StoryFieldSpec(
    label: l10n.characterStoryEditSheetBackstoryLabel,
    hint: l10n.characterStoryEditSheetBackstoryHint,
  ),
  _StoryFieldSpec(
    label: l10n.characterStoryEditSheetAlliesLabel,
    hint: l10n.characterStoryEditSheetAlliesHint,
  ),
  _StoryFieldSpec(
    label: l10n.characterStoryEditSheetFeaturesLabel,
    hint: l10n.characterStoryEditSheetFeaturesHint,
  ),
  _StoryFieldSpec(
    label: l10n.characterStoryEditSheetTreasureLabel,
    hint: l10n.characterStoryEditSheetTreasureHint,
  ),
];

/// [SheetWindow] autoportante à hauteur maximale (`V3SheetHistoire.dc.html`) :
/// 9 champs mono-colonne dans l'ordre canonique, pied "Annuler"/"Enregistrer".
///
/// `ConsumerStatefulWidget` — appelle elle-même
/// `ref.read(characterRepositoryProvider).updateStoryFields(...)` au tap
/// "Enregistrer" et **attend le résultat avant de se fermer** (ne `pop` pas
/// immédiatement, contrairement à `add_reward_sheet.dart`) : en cas d'échec,
/// le texte saisi dans les 9 champs reste intact et un bandeau d'alerte
/// inline (jamais un `SnackBar`, la sheet reste ouverte) explique l'échec,
/// pour que le joueur puisse retenter "Enregistrer" sans retaper — voir la
/// documentation de [showCharacterStoryEditSheet] pour le rationale complet
/// de ce pattern (approuvé par le chef de projet spécifiquement pour cet
/// écran).
class _CharacterStoryEditSheetContent extends ConsumerStatefulWidget {
  const _CharacterStoryEditSheetContent({
    required this.characterId,
    required this.detail,
  });

  final String characterId;
  final CharacterDetail detail;

  @override
  ConsumerState<_CharacterStoryEditSheetContent> createState() =>
      _CharacterStoryEditSheetContentState();
}

class _CharacterStoryEditSheetContentState
    extends ConsumerState<_CharacterStoryEditSheetContent> {
  late final List<TextEditingController> _controllers;
  final GlobalKey _errorBannerKey = GlobalKey();
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Préremplissage synchrone depuis `widget.detail`, déjà en mémoire —
    // pas d'état de chargement à l'ouverture (spec de la tâche).
    final detail = widget.detail;
    final values = <String>[
      detail.appearanceText,
      detail.traitsText,
      detail.idealsText,
      detail.bondsText,
      detail.flawsText,
      detail.backstoryText,
      detail.alliesText,
      detail.featuresText,
      detail.treasureText,
    ];
    _controllers = [
      for (final value in values) TextEditingController(text: value),
    ];
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Un champ vidé (texte blanc après `trim`) devient `null` — voir la
  /// documentation de [CharacterRepository.updateStoryFields] pour ce que la
  /// méthode de repository en fait ensuite (coalescé vers `''` avant
  /// écriture, jamais un `null` littéral envoyé au serveur).
  String? _valueAt(int index) {
    final text = _controllers[index].text.trim();
    return text.isEmpty ? null : text;
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final outcome = await ref
          .read(characterRepositoryProvider)
          .updateStoryFields(
            characterId: widget.characterId,
            appearanceText: _valueAt(0),
            traitsText: _valueAt(1),
            idealsText: _valueAt(2),
            bondsText: _valueAt(3),
            flawsText: _valueAt(4),
            backstoryText: _valueAt(5),
            alliesText: _valueAt(6),
            featuresText: _valueAt(7),
            treasureText: _valueAt(8),
          );

      if (outcome == WriteOutcome.rejectedOffline) {
        if (!mounted) return;
        _fail(l10n.characterOfflineNotPersistedMessage);
        return;
      }

      // `mounted` vérifié AVANT `ref.invalidate` (et non après, comme le
      // reste de cette méthode) : `ref.invalidate` sur un `ConsumerState`
      // lève un `StateError` si le widget a été démonté entre-temps, ce qui
      // serait autrement rattrapé par le `catch` générique ci-dessous et
      // avalé silencieusement — laissant `characterDetailProvider` non
      // invalidé alors que l'écriture a bien réussi côté serveur.
      if (!mounted) return;
      ref.invalidate(characterDetailProvider(widget.characterId));
      Navigator.of(context).pop(true);
    } on CharacterFailure catch (failure) {
      if (!mounted) return;
      _fail(failure.localized(context));
    } catch (error) {
      debugPrint('CharacterStoryEditSheet._submit: erreur inattendue: $error');
      if (!mounted) return;
      _fail(l10n.characterStoryEditSheetGenericErrorMessage);
    }
  }

  /// Affiche l'échec. Son bandeau est en tête du contenu, le joueur peut être
  /// en bas des 9 champs.
  void _fail(String message) {
    setState(() {
      _isSaving = false;
      _errorMessage = message;
    });
    revealErrorBanner(_errorBannerKey);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final fieldSpecs = _fieldSpecsFor(l10n);
    return SheetWindow(
      title: l10n.characterStoryEditSheetTitle,
      closeEnabled: !_isSaving,
      expand: true,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_errorMessage != null) ...[
            AlertBanner(key: _errorBannerKey, message: _errorMessage!),
            const SizedBox(height: AppSpacing.md),
          ],
          for (var i = 0; i < fieldSpecs.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            _StoryTextFieldBlock(
              spec: fieldSpecs[i],
              controller: _controllers[i],
            ),
          ],
        ],
      ),
      footer: SheetFooter(
        left: SheetButton(
          label: l10n.characterStoryEditSheetCancelButton,
          role: SheetButtonRole.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        right: SheetButton(
          label: l10n.characterStoryEditSheetSaveButton,
          role: SheetButtonRole.primary,
          isLoading: _isSaving,
          onPressed: _submit,
        ),
      ),
    );
  }
}

/// Titre + `TextFormField` d'un des 9 champs — même agencement que
/// `appearance_and_backstory_step_screen.dart::_TextFieldBlock`
/// (`minLines: 1, maxLines: null`, `AppTheme.light.inputDecorationTheme` par
/// défaut, sans surcharge locale), sans les `FocusNode`/`onFieldSubmitted`
/// de navigation clavier séquentielle de cet écran-là (pas demandé par la
/// spec de cette sheet).
class _StoryTextFieldBlock extends StatelessWidget {
  const _StoryTextFieldBlock({required this.spec, required this.controller});

  final _StoryFieldSpec spec;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          spec.label,
          style: AppTypography.body(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          controller: controller,
          minLines: 1,
          maxLines: null,
          decoration: InputDecoration(hintText: spec.hint),
        ),
      ],
    );
  }
}
