// Valeur renvoyée par chaque bouton des dialogues de confirmation (ticket
// Project #7 #417, § 2.2 et 4.6 de la spec) : une inversion entre l'action et
// l'annulation, ou un changement de rôle, échoue ici. La place et la taille des
// boutons sont vérifiées par `sheet_footer_windows_test.dart`.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/features/character_creation/presentation/widgets/abandon_creation_flow.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/presentation/widgets/cast_innate_spell_confirmation_dialog.dart';
import 'package:personnages/features/characters/presentation/widgets/character_adventures_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_death_confirmation_dialog.dart';
import 'package:personnages/features/characters/presentation/widgets/character_delete_confirmation.dart';
import 'package:personnages/features/characters/presentation/widgets/character_journal_card.dart';
import 'package:personnages/features/characters/presentation/widgets/gallery_photo_viewer_screen.dart';
import 'package:personnages/features/characters/presentation/widgets/item_action_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/portrait_upload_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/sync_exit_dialog.dart';
import 'package:personnages/features/groups/presentation/widgets/group_confirmation_dialog.dart';
import 'package:personnages/features/groups/presentation/widgets/group_notes_tab_body.dart';
import 'package:personnages/features/profile/presentation/widgets/avatar_edit_sheet.dart';
import 'package:personnages/l10n/app_localizations.dart';

import '../support/sheet_button_finders.dart';

const _innateSpell = CharacterSpellEntry(
  id: 40,
  name: 'Thaumaturgie',
  level: 2,
  school: 'Évocation',
  status: SpellStatus.prepared,
  hasInnateRoute: true,
);

typedef _Case = (
  String name,
  Future<bool?> Function(BuildContext context) open,
  Finder confirm,
  Finder cancel,
);

final _cancel = secondarySheetButton('ANNULER');

final _cases = <_Case>[
  (
    'Abandonner la création',
    showAbandonCreationConfirmationDialog,
    destructiveSheetButton('ABANDONNER'),
    secondarySheetButton('CONTINUER'),
  ),
  (
    'Abandonner la modification',
    (context) => showAbandonCreationConfirmationDialog(context, editing: true),
    destructiveSheetButton('ABANDONNER'),
    secondarySheetButton('CONTINUER'),
  ),
  (
    'Lancer un sort inné',
    (context) =>
        showCastInnateSpellConfirmationDialog(context, spell: _innateSpell),
    primarySheetButton('LANCER'),
    _cancel,
  ),
  (
    'Quitter l’aventure',
    (context) => showLeaveAdventureConfirmationDialog(
      context,
      storyTitle: 'La Malédiction du Nord',
    ),
    destructiveSheetButton('QUITTER'),
    _cancel,
  ),
  (
    'Marquer comme mort',
    (context) => showCharacterDeathConfirmationDialog(
      context,
      characterName: 'Brun',
      attunedCount: 2,
    ),
    destructiveSheetButton('MARQUER COMME MORT'),
    _cancel,
  ),
  (
    'Supprimer un personnage',
    (context) =>
        showDeleteCharacterConfirmationDialog(context, characterName: 'Brun'),
    destructiveSheetButton('SUPPRIMER'),
    _cancel,
  ),
  (
    'Supprimer plusieurs personnages',
    (context) => showDeleteCharactersConfirmationDialog(context, count: 3),
    destructiveSheetButton('SUPPRIMER (3)'),
    _cancel,
  ),
  (
    'Supprimer une note du journal',
    showRemoveJournalEntryConfirmationDialog,
    destructiveSheetButton('SUPPRIMER'),
    _cancel,
  ),
  (
    'Retirer une photo',
    showRemoveGalleryPhotoConfirmationDialog,
    destructiveSheetButton('RETIRER'),
    _cancel,
  ),
  (
    'Retirer un objet',
    (context) =>
        showRemoveInventoryItemConfirmationDialog(context, itemName: 'Dague'),
    destructiveSheetButton('RETIRER'),
    _cancel,
  ),
  (
    'Retirer le portrait',
    showRemovePortraitConfirmationDialog,
    destructiveSheetButton('RETIRER'),
    _cancel,
  ),
  (
    'Retirer l’avatar',
    showRemoveAvatarConfirmationDialog,
    destructiveSheetButton('RETIRER'),
    _cancel,
  ),
  (
    'Supprimer une note du groupe',
    showRemoveGroupNoteEntryConfirmationDialog,
    destructiveSheetButton('SUPPRIMER'),
    _cancel,
  ),
  (
    'Exclure un membre du groupe',
    (context) => showGroupConfirmationDialog(
      context,
      title: 'Exclure Borgan du groupe ?',
      message: 'Borgan perdra l’accès au butin.',
      confirmLabel: 'Exclure',
    ),
    destructiveSheetButton('EXCLURE'),
    _cancel,
  ),
  // Seul dialogue où l'action mise en avant est de ne rien faire.
  (
    'Quitter avec des modifications en attente',
    (context) => showSyncExitDialog(context, pendingCount: 2),
    secondarySheetButton('QUITTER QUAND MÊME'),
    primarySheetButton('RESTER'),
  ),
];

void main() {
  for (final (name, open, confirm, cancel) in _cases) {
    testWidgets('$name : l’action renvoie true, l’autre bouton false', (
      tester,
    ) async {
      final results = <bool?>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('fr'),
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => results.add(await open(context)),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      );
      for (final button in [confirm, cancel]) {
        await tester.tap(find.text('go'));
        await tester.pumpAndSettle();
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(button, findsNothing);
      }
      expect(results, [true, false]);
    });
  }
}
