import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/alert_banner.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/system_bars.dart';
import '../../../../core/widgets/wood_back_header.dart';
import '../../../../core/widgets/wood_header_icon_button.dart';
import '../../../../core/widgets/wood_header_surface.dart';
import '../../domain/group_failure.dart';
import '../../domain/group_note_entry.dart';
import '../providers/group_providers.dart';
import '../group_failure_l10n.dart';

/// Ouvre l'écran plein page "Ajouter une note"/"Modifier la note" de
/// l'onglet "Notes" de l'écran "Groupe" (`group_notes_tab_body.dart`) —
/// [entry] `null` pour un ajout, non nul pour une modification (préremplit
/// les champs, appelle `updateGroupNoteEntry` plutôt que `addGroupNoteEntry`
/// à l'enregistrement).
///
/// Remplace l'ancienne sheet à 70% (`group_note_entry_edit_sheet.dart`,
/// supprimée) — ticket Project #7 "Notes de groupe, drag-and-drop +
/// redesign plein écran" (11/12/2026) : poussé via `MaterialPageRoute`
/// (jamais une route nommée de `app_router.dart`), même patron que
/// `features/characters/presentation/widgets/portrait_crop_screen.dart`.
/// Toujours autoportante (appel réseau géré ici, pas de file d'attente
/// hors-ligne — `GroupRepository` n'en a pas, voir sa doc de classe).
Future<void> showGroupNoteEntryEditScreen(
  BuildContext context, {
  required String groupId,
  GroupNoteEntry? entry,
}) async {
  final saved = await Navigator.of(context).push<bool>(
    MaterialPageRoute(
      builder: (_) => GroupNoteEntryEditScreen(groupId: groupId, entry: entry),
    ),
  );
  if (saved != true || !context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(entry == null ? 'Note ajoutée.' : 'Note modifiée.')),
  );
}

/// Écran plein page d'édition d'une note de groupe — voir
/// [showGroupNoteEntryEditScreen]. Retour arrière (`WoodBackHeader`) =
/// annulation pure, aucune sauvegarde automatique ; seul le bouton "check"
/// du bandeau enregistre.
class GroupNoteEntryEditScreen extends ConsumerStatefulWidget {
  const GroupNoteEntryEditScreen({
    required this.groupId,
    required this.entry,
    super.key,
  });

  final String groupId;
  final GroupNoteEntry? entry;

  @override
  ConsumerState<GroupNoteEntryEditScreen> createState() =>
      _GroupNoteEntryEditScreenState();
}

class _GroupNoteEntryEditScreenState
    extends ConsumerState<GroupNoteEntryEditScreen> {
  late final TextEditingController _titleController = TextEditingController(
    text: widget.entry?.title ?? '',
  );
  late final TextEditingController _bodyController = TextEditingController(
    text: widget.entry?.body ?? '',
  );
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _handleDictationError(String message) {
    setState(() => _errorMessage = message);
  }

  void _cancel() {
    if (_isSaving) return;
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    final body = _bodyController.text.trim();
    if (body.isEmpty || _isSaving) return;
    final rawTitle = _titleController.text.trim();
    final title = rawTitle.isEmpty ? null : rawTitle;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final entry = widget.entry;
      final repository = ref.read(groupRepositoryProvider);
      if (entry == null) {
        await repository.addGroupNoteEntry(
          groupId: widget.groupId,
          title: title,
          body: body,
        );
      } else {
        await repository.updateGroupNoteEntry(
          entryId: entry.id,
          title: title,
          body: body,
        );
      }

      // `mounted` vérifié avant `ref.invalidate`, même précaution que
      // l'ancienne sheet (`group_note_entry_edit_sheet.dart::_submit`).
      if (!mounted) return;
      ref.invalidate(groupNoteEntriesProvider(widget.groupId));
      Navigator.of(context).pop(true);
    } on GroupFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = failure.localized(context);
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _errorMessage = 'Impossible d\'enregistrer cette note. Réessayez.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.entry != null;
    return PopScope(
      canPop: !_isSaving,
      child: Scaffold(
        body: WoodHeaderColumn(
          children: [
            WoodBackHeader(
              title: isEditing ? 'MODIFIER LA NOTE' : 'AJOUTER UNE NOTE',
              onBack: _cancel,
              trailing: _isSaving
                  ? Container(
                      width: WoodHeaderIconButton.tapWidth,
                      padding: WoodHeaderIconButton.paddingFor(),
                      alignment: Alignment.centerRight,
                      child: const SizedBox.square(
                        dimension: WoodHeaderIconButton.iconSize,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.textOnWood,
                        ),
                      ),
                    )
                  : WoodHeaderIconButton(
                      glyph: SheetGlyph.check,
                      onPressed: _submit,
                    ),
            ),
            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  0,
                ),
                child: AlertBanner(message: _errorMessage!),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: TextField(
                controller: _titleController,
                autofocus: !isEditing,
                style: AppTypography.body(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
                decoration: const InputDecoration(
                  isCollapsed: true,
                  filled: false,
                  border: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                  hintText: 'Titre de la note (optionnel)',
                ),
              ),
            ),
            const Divider(height: 1, thickness: 1, color: AppColors.gaugeTrack),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg)
                    .aboveNavigationBar(context),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _DictationButton(
                          controller: _bodyController,
                          onTextChanged: () => setState(() {}),
                          onError: _handleDictationError,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Expanded(
                      child: TextField(
                        controller: _bodyController,
                        expands: true,
                        minLines: null,
                        maxLines: null,
                        textAlignVertical: TextAlignVertical.top,
                        decoration: const InputDecoration(
                          hintText: 'Événements, indices, rebondissements…',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bouton micro : dictée vocale via `speech_to_text` — déplacé tel quel
/// depuis l'ancienne sheet (`group_note_entry_edit_sheet.dart`, supprimée
/// par ce chantier), voir sa documentation de classe d'origine pour le
/// rationale complet (dictée ponctuelle, pas de transcription continue).
/// Toujours lié au controller du corps de la note, jamais à celui du titre.
class _DictationButton extends StatefulWidget {
  const _DictationButton({
    required this.controller,
    required this.onTextChanged,
    required this.onError,
  });

  final TextEditingController controller;
  final VoidCallback onTextChanged;
  final ValueChanged<String> onError;

  @override
  State<_DictationButton> createState() => _DictationButtonState();
}

class _DictationButtonState extends State<_DictationButton> {
  final SpeechToText _speech = SpeechToText();
  bool _isListening = false;
  bool _isBusy = false;
  String _baseText = '';

  @override
  void dispose() {
    if (_isListening) unawaited(_speech.stop());
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_isBusy) return;
    if (_isListening) {
      await _speech.stop();
      if (mounted) setState(() => _isListening = false);
      return;
    }

    setState(() => _isBusy = true);
    final available = await _speech.initialize(
      onError: (error) => _handleError(error),
      onStatus: (status) {
        if ((status == 'done' || status == 'notListening') && mounted) {
          setState(() => _isListening = false);
        }
      },
    );
    if (!mounted) return;
    if (!available) {
      setState(() => _isBusy = false);
      widget.onError(
        'Reconnaissance vocale indisponible sur cet appareil ou accès '
        'micro refusé.',
      );
      return;
    }

    _baseText = widget.controller.text;
    setState(() {
      _isBusy = false;
      _isListening = true;
    });
    await _speech.listen(onResult: _handleResult);
  }

  void _handleError(SpeechRecognitionError error) {
    if (mounted) setState(() => _isListening = false);
    widget.onError('Erreur de reconnaissance vocale : ${error.errorMsg}');
  }

  void _handleResult(SpeechRecognitionResult result) {
    final needsSeparator =
        _baseText.isNotEmpty &&
        !_baseText.endsWith('\n') &&
        !_baseText.endsWith(' ');
    final newText =
        '$_baseText${needsSeparator ? ' ' : ''}${result.recognizedWords}';
    widget.controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
    widget.onTextChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _isListening ? AppColors.accentBrick : AppColors.parchmentCard,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: _isBusy ? null : _toggle,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            _isListening ? Icons.mic : Icons.mic_none,
            color: _isListening
                ? AppColors.parchmentBg
                : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
