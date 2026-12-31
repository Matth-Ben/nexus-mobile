// Garde-fou du ticket Project #7 #417 (critère 28 de la spec) : les fenêtres de
// la Fiche V3 ne reviennent ni aux anciens boutons, ni à l'ancien sélecteur, ni
// à une rangée de boutons recomposée à la main (tout pied passe par
// `SheetFooter`), ni à un dialogue centré recomposé à la main.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _characters = 'lib/features/characters/presentation/widgets';
const _combat = 'lib/features/combat/presentation/widgets';
const _groups = 'lib/features/groups/presentation/widgets';
const _profile = 'lib/features/profile/presentation/widgets';

/// Fenêtres basses (§ 4.1 et 4.3) et dialogues centrés (§ 4.6).
const _files = [
  '$_characters/add_item_flow.dart',
  '$_characters/add_reward_sheet.dart',
  '$_characters/armor_class_bonus_sheet.dart',
  '$_characters/cast_innate_spell_confirmation_dialog.dart',
  '$_characters/character_adventures_card.dart',
  '$_characters/character_classes_sheet.dart',
  '$_characters/character_death_confirmation_dialog.dart',
  '$_characters/character_delete_confirmation.dart',
  '$_characters/character_journal_card.dart',
  '$_characters/character_journal_entry_edit_sheet.dart',
  '$_characters/character_list_filter_sheet.dart',
  '$_characters/character_story_edit_sheet.dart',
  '$_characters/class_feature_info_panel.dart',
  '$_characters/conditions_sheet.dart',
  '$_characters/currency_adjustment_sheet.dart',
  '$_characters/currency_conversion_sheet.dart',
  '$_characters/custom_item_form_sheet.dart',
  '$_characters/feat_info_panel.dart',
  '$_characters/gallery_photo_upload_sheet.dart',
  '$_characters/gallery_photo_viewer_screen.dart',
  '$_characters/hp_adjustment_sheet.dart',
  '$_characters/item_action_sheet.dart',
  '$_characters/item_info_panel.dart',
  '$_characters/item_price_override_sheet.dart',
  '$_characters/portrait_upload_sheet.dart',
  '$_characters/racial_spellcasting_ability_sheet.dart',
  '$_characters/racial_trait_info_panel.dart',
  '$_characters/rest_sheet.dart',
  '$_characters/spell_action_sheet.dart',
  '$_characters/spell_filter_sheet.dart',
  '$_characters/spell_info_panel.dart',
  '$_characters/spell_slot_correction_sheet.dart',
  '$_characters/sync_exit_dialog.dart',
  '$_combat/add_monster_sheet.dart',
  '$_combat/initiative_roll_block.dart',
  '$_combat/initiative_sheet.dart',
  '$_groups/claim_group_treasure_currency_sheet.dart',
  '$_groups/group_confirmation_dialog.dart',
  '$_groups/group_dissolve_sheet.dart',
  '$_groups/group_notes_tab_body.dart',
  '$_groups/group_treasure_item_sheet.dart',
  '$_profile/avatar_edit_sheet.dart',
  '$_profile/change_email_sheet.dart',
  '$_profile/change_password_sheet.dart',
  '$_profile/device_permissions_sheet.dart',
  '$_profile/edit_display_name_sheet.dart',
  '$_profile/export_data_sheet.dart',
  '$_profile/report_bug_sheet.dart',
  'lib/core/widgets/sync_alerts_sheet.dart',
  'lib/features/auth/presentation/widgets/forgot_password_dialog.dart',
  'lib/features/character_creation/presentation/widgets/abandon_creation_flow.dart',
  'lib/features/xml_export/presentation/character_xml_export_action.dart',
  'lib/features/xml_import/presentation/xml_import_review_screen.dart',
];

/// Anciens boutons admis : ceux d'une page, pas d'une fenêtre (§ 4.4 et 4.5).
const _pageButtons = {
  // Bandeau de l'onglet Sorts.
  '$_characters/racial_spellcasting_ability_sheet.dart': ['SecondaryButton'],
  // Visionneuse plein écran.
  '$_characters/gallery_photo_viewer_screen.dart': ['DestructiveButton'],
  // Page de vérification et ses états d'erreur.
  'lib/features/xml_import/presentation/xml_import_review_screen.dart': [
    'PrimaryButton',
    'PrimaryButton',
    'SecondaryButton',
  ],
};

/// Nombre de `SheetButton` admis hors d'un argument `left:` ou `right:`.
const _looseButtons = {
  // État hors ligne du catalogue : deux boutons de contenu.
  '$_characters/add_item_flow.dart': 2,
  // ANNULER, partagé par les pieds des deux étapes.
  '$_characters/custom_item_form_sheet.dart': 1,
  // LANCER UN D20.
  '$_combat/initiative_roll_block.dart': 1,
  // Bouton de droite selon l'étape (`right: switch`).
  '$_groups/group_dissolve_sheet.dart': 2,
  // « Tout écarter », dans la liste.
  'lib/core/widgets/sync_alerts_sheet.dart': 1,
  // « Garder comme élément personnalisé », choix avec coche.
  'lib/features/xml_import/presentation/xml_import_review_screen.dart': 1,
};

final _oldControl = RegExp(
  r'\b(PrimaryButton|SecondaryButton|DestructiveButton|SegmentedToggle)'
  r'(?:<[^(]*>)?\(',
);
final _looseButton = RegExp(r'(?<!(?:left|right):\s*)\bSheetButton\(');

String _codeOf(String path) =>
    File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

/// `Dialog(` écrit à la main, sans confondre avec `SheetDialog(`.
final _rawDialog = RegExp(r'\bDialog\(');

void main() {
  test('un dialogue à pied V3 passe par `SheetDialog`', () {
    final offenders = [
      for (final file in Directory('lib').listSync(recursive: true))
        if (file is File && file.path.endsWith('.dart'))
          if (file.path.replaceAll(r'\', '/') case final path
              when path != 'lib/core/widgets/sheet_dialog.dart')
            if (_codeOf(path) case final code
                when code.contains('SheetFooter(') && _rawDialog.hasMatch(code))
              path,
    ];
    expect(offenders, isEmpty);
  });

  for (final path in _files) {
    test(path.split('/').last, () {
      final code = _codeOf(path);

      expect(
        [for (final match in _oldControl.allMatches(code)) match.group(1)],
        _pageButtons[path] ?? isEmpty,
        reason:
            'fenêtre V3 : `SheetFooter`, `SheetButton` ou '
            '`SheetSegmentedControl`',
      );
      expect(
        _looseButton.allMatches(code),
        hasLength(_looseButtons[path] ?? 0),
        reason: 'un pied de fenêtre passe par `SheetFooter(left:, right:)`',
      );
    });
  }
}
