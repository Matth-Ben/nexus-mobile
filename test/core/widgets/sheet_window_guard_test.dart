// Garde-fou du ticket Project #7 #418 (§ 1.9 de la spec) : toute fenêtre basse
// passe par `showSheetWindow` et `SheetWindow`.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _characters = 'lib/features/characters/presentation/widgets';
const _combat = 'lib/features/combat/presentation/widgets';
const _groups = 'lib/features/groups/presentation';
const _profile = 'lib/features/profile/presentation/widgets';

/// Appels à `showModalBottomSheet` admis pour de bon.
const _permanent = {
  // Le cadre lui-même.
  'lib/core/widgets/sheet_window.dart': 1,
  // Fenêtres de dé, refaites par #429 et #430.
  '$_characters/damage_roll_sheet.dart': 1,
  '$_characters/dice_roll_sheet.dart': 1,
  '$_characters/free_dice_roll_sheet.dart': 1,
  '$_characters/weapon_attack_sheet.dart': 1,
};

/// Fenêtres pas encore au modèle. Chaque lot de #418 en retire ; en ajouter une
/// est une erreur.
const _toConvert = {
  // Lot 2.
  '$_characters/add_item_flow.dart': 3,
  '$_characters/add_reward_sheet.dart': 1,
  '$_characters/armor_class_bonus_sheet.dart': 1,
  '$_characters/character_journal_entry_edit_sheet.dart': 1,
  '$_characters/character_list_filter_sheet.dart': 1,
  '$_characters/character_story_edit_sheet.dart': 1,
  '$_characters/conditions_sheet.dart': 1,
  '$_characters/currency_adjustment_sheet.dart': 1,
  '$_characters/currency_conversion_sheet.dart': 1,
  '$_characters/custom_item_form_sheet.dart': 1,
  '$_characters/item_price_override_sheet.dart': 1,
  '$_characters/pact_weapon_picker_sheet.dart': 1,
  '$_characters/prepare_spells_sheet.dart': 1,
  '$_characters/racial_spellcasting_ability_sheet.dart': 1,
  '$_characters/spell_action_sheet.dart': 1,
  '$_characters/spell_filter_sheet.dart': 1,
  '$_characters/spell_slot_correction_sheet.dart': 1,
  // Lot 3.
  '$_characters/character_classes_sheet.dart': 1,
  '$_characters/class_feature_info_panel.dart': 1,
  '$_characters/feat_info_panel.dart': 1,
  '$_characters/item_info_panel.dart': 1,
  '$_characters/proficiency_detail_panel.dart': 1,
  '$_characters/racial_trait_info_panel.dart': 1,
  '$_characters/spell_info_panel.dart': 1,
  '$_characters/spell_preparation_card.dart': 1,
  '$_groups/widgets/group_treasure_item_sheet.dart': 1,
  '$_groups/widgets/member_conditions_sheet.dart': 1,
  'lib/features/character_creation/presentation/widgets/spell_option_info_sheet.dart':
      1,
  'lib/features/character_creation/presentation/widgets/step_help_sheet.dart':
      1,
  // Lot 4.
  '$_combat/add_monster_sheet.dart': 1,
  '$_combat/initiative_sheet.dart': 1,
  '$_groups/group_create_screen.dart': 1,
  '$_groups/group_join_screen.dart': 1,
  '$_groups/widgets/claim_group_treasure_currency_sheet.dart': 1,
  '$_groups/widgets/group_dissolve_sheet.dart': 1,
  '$_profile/change_email_sheet.dart': 1,
  '$_profile/change_password_sheet.dart': 1,
  '$_profile/device_permissions_sheet.dart': 1,
  '$_profile/edit_display_name_sheet.dart': 1,
  '$_profile/export_data_sheet.dart': 1,
  '$_profile/report_bug_sheet.dart': 1,
  'lib/core/widgets/sync_alerts_sheet.dart': 1,
  'lib/features/xml_import/presentation/xml_import_review_screen.dart': 2,
};

/// L'appel, ou la fonction passée telle quelle.
final _call = RegExp(r'\bshowModalBottomSheet\b');

/// Appels par fichier de `lib/`, commentaires exclus.
Map<String, int> _calls() => {
  for (final file in Directory('lib').listSync(recursive: true))
    if (file is File && file.path.endsWith('.dart'))
      if (_countIn(file) case final count when count > 0)
        file.path.replaceAll(r'\', '/'): count,
};

int _countIn(File file) => file
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .expand(_call.allMatches)
    .length;

void main() {
  test('`showModalBottomSheet` : le cadre, les dés, et les fenêtres restant à '
      'convertir', () {
    expect(
      _calls(),
      {..._permanent, ..._toConvert},
      reason:
          'fenêtre basse : `showSheetWindow` et `SheetWindow`. Fenêtre '
          'convertie : la retirer de `_toConvert`.',
    );
  });
}
