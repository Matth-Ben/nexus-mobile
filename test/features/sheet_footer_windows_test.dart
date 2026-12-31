// Pieds V3 de toutes les fenêtres basses et de tous les dialogues centrés
// (ticket Project #7 #417, critères 13 à 18 et 20 de la spec) : ordre des
// boutons, largeur, marge de 14, empilement, grande police. Vraies polices.
//
// PV, Repos et États sont dans
// `characters/presentation/widgets/fiche_v3_controls_test.dart`, les fenêtres de
// l'import XML dans `xml_import/presentation/xml_import_review_screen_test.dart`,
// les cotes des composants dans `test/core/widgets/`.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/cache/sync_alert_store.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/core/sync/sync_alerts_panel_providers.dart';
import 'package:personnages/core/sync/sync_clock_provider.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_spacing.dart';
import 'package:personnages/core/theme/app_theme.dart';
import 'package:personnages/core/widgets/sheet_button.dart';
import 'package:personnages/core/widgets/sheet_footer.dart';
import 'package:personnages/core/widgets/sheet_segmented_control.dart';
import 'package:personnages/core/widgets/sheet_window.dart';
import 'package:personnages/core/widgets/sync_alerts_sheet.dart';
import 'package:personnages/features/auth/presentation/widgets/forgot_password_dialog.dart';
import 'package:personnages/features/character_creation/presentation/widgets/abandon_creation_flow.dart';
import 'package:personnages/features/characters/domain/character_class_feature.dart';
import 'package:personnages/features/characters/domain/character_detail.dart';
import 'package:personnages/features/characters/domain/character_detail_class_row.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:personnages/features/characters/domain/character_inventory_item.dart';
import 'package:personnages/features/characters/domain/character_racial_trait.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/currency_kind.dart';
import 'package:personnages/features/characters/domain/inventory_catalog_item.dart';
import 'package:personnages/features/characters/domain/spell_list_filter.dart';
import 'package:personnages/features/characters/domain/spell_school.dart';
import 'package:personnages/features/characters/presentation/providers/character_providers.dart';
import 'package:personnages/features/characters/presentation/widgets/add_item_flow.dart';
import 'package:personnages/features/characters/presentation/widgets/add_reward_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/armor_class_bonus_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/cast_innate_spell_confirmation_dialog.dart';
import 'package:personnages/features/characters/presentation/widgets/character_adventures_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_classes_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/character_death_confirmation_dialog.dart';
import 'package:personnages/features/characters/presentation/widgets/character_delete_confirmation.dart';
import 'package:personnages/features/characters/presentation/widgets/character_journal_card.dart';
import 'package:personnages/features/characters/presentation/widgets/character_journal_entry_edit_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/character_list_filter_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/character_story_edit_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/class_feature_info_panel.dart';
import 'package:personnages/features/characters/presentation/widgets/currency_adjustment_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/currency_conversion_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/custom_item_form_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/feat_info_panel.dart';
import 'package:personnages/features/characters/presentation/widgets/gallery_photo_upload_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/gallery_photo_viewer_screen.dart';
import 'package:personnages/features/characters/presentation/widgets/item_action_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/item_info_panel.dart';
import 'package:personnages/features/characters/presentation/widgets/item_price_override_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/portrait_upload_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/racial_spellcasting_ability_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/racial_trait_info_panel.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_action_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_filter_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_info_panel.dart';
import 'package:personnages/features/characters/presentation/widgets/spell_slot_correction_sheet.dart';
import 'package:personnages/features/characters/presentation/widgets/sync_exit_dialog.dart';
import 'package:personnages/features/combat/presentation/widgets/add_monster_sheet.dart';
import 'package:personnages/features/combat/presentation/widgets/initiative_sheet.dart';
import 'package:personnages/features/groups/domain/group_treasure.dart';
import 'package:personnages/features/groups/domain/group_treasure_item.dart';
import 'package:personnages/features/groups/presentation/widgets/claim_group_treasure_currency_sheet.dart';
import 'package:personnages/features/groups/presentation/widgets/group_confirmation_dialog.dart';
import 'package:personnages/features/groups/presentation/widgets/group_dissolve_sheet.dart';
import 'package:personnages/features/groups/presentation/widgets/group_notes_tab_body.dart';
import 'package:personnages/features/groups/presentation/widgets/group_treasure_item_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/avatar_edit_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/change_email_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/change_password_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/device_permissions_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/edit_display_name_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/export_data_sheet.dart';
import 'package:personnages/features/profile/presentation/widgets/report_bug_sheet.dart';
import 'package:personnages/features/xml_export/presentation/character_xml_export_action.dart';
import 'package:personnages/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/widgets/display_scale_helpers.dart';
import '../support/fake_connectivity_checker.dart';
import '../support/fake_current_user.dart';
import '../support/fake_slot_repository.dart';
import '../support/phone_window_checks.dart';

/// Un pied attendu : libellés affichés à gauche (`null` : bouton seul) et à
/// droite.
typedef _Footer = ({String? left, String right});

class _Window {
  const _Window(
    this.name,
    this.open,
    this.footers, {
    this.reach,
    this.isDialog = false,
  });

  final String name;
  final void Function(BuildContext context, WidgetRef ref) open;

  /// De haut en bas.
  final List<_Footer> footers;

  /// Gestes à faire dans la fenêtre avant de vérifier ses pieds.
  final Future<void> Function(WidgetTester tester)? reach;

  final bool isDialog;

  _Window withoutReach() => _Window(name, open, footers);
}

class _Repository extends FakeSlotRepository {
  _Repository({this.catalogAvailable = true}) : super(wizardDetail());

  final bool catalogAvailable;

  @override
  Future<List<InventoryCatalogItem>> fetchInventoryCatalog() async {
    if (!catalogAvailable) {
      throw const CharacterFailure('', code: CharacterErrorCode.network);
    }
    return const [
      InventoryCatalogItem(
        id: 1,
        name: 'Dague',
        category: 'arme',
        costAmount: 2,
      ),
    ];
  }
}

const _armor = CharacterInventoryItem(
  id: 'inv-armor',
  itemId: 1,
  name: 'Cotte de mailles',
  category: 'armure',
  quantity: 1,
  equipped: false,
);

const _classRow = CharacterDetailClassRow(
  classId: 1,
  hitDie: 6,
  className: 'Magicien',
  level: 5,
  isPrimary: true,
  savingThrowProficiencies: [],
);

const _multiclassed = CharacterDetail(
  id: '1',
  name: 'Test',
  classes: [
    _classRow,
    CharacterDetailClassRow(
      classId: 2,
      hitDie: 8,
      className: 'Clerc',
      level: 1,
      isPrimary: false,
      savingThrowProficiencies: [],
    ),
  ],
  currentHp: 10,
  maxHp: 10,
  temporaryHp: 0,
  abilityScores: {},
);

const _innateSpell = CharacterSpellEntry(
  id: 40,
  name: 'Thaumaturgie',
  level: 2,
  school: 'Évocation',
  status: SpellStatus.prepared,
  hasInnateRoute: true,
);

const _slots = [
  CharacterSpellSlot(level: 2, total: 3, used: 0),
  CharacterSpellSlot(level: 3, total: 2, used: 0),
];

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Fenêtres basses du § 4.3.
final _sheets = <_Window>[
  _Window(
    'Modifier l’histoire',
    (context, _) => showCharacterStoryEditSheet(
      context,
      characterId: '1',
      detail: _multiclassed,
    ),
    const [(left: 'ANNULER', right: 'ENREGISTRER')],
  ),
  _Window(
    'Note du journal',
    (context, _) => showJournalEntryEditSheet(context, characterId: '1'),
    const [(left: 'ANNULER', right: 'ENREGISTRER')],
  ),
  _Window(
    'Classes',
    (context, _) => showCharacterClassesSheet(
      context,
      detail: _multiclassed,
      onTapLevelUp: () {},
    ),
    const [(left: null, right: 'MONTER DE NIVEAU')],
  ),
  _Window(
    'Infos d’un objet',
    (context, _) => showItemInfoPanel(
      context,
      item: _armor,
      onUseItem: (_) {},
      onToggleEquipped: (_) {},
    ),
    const [(left: null, right: 'ÉQUIPER')],
  ),
  _Window(
    'Infos d’une aptitude de classe',
    (context, _) => showClassFeatureInfoPanel(
      context,
      feature: const CharacterClassFeature(
        id: 2,
        name: 'Rage',
        level: 1,
        usesMax: 2,
        usesRemaining: 1,
        restType: 'repos_long',
        description: 'Entrez dans une rage destructrice.',
      ),
      onUseFeature: (_) {},
    ),
    const [(left: null, right: 'UTILISER')],
  ),
  _Window(
    'Infos d’un don',
    (context, _) => showFeatInfoPanel(
      context,
      name: 'Chanceux',
      description: 'Relancez un dé.',
      usesMax: 3,
      usesRemaining: 3,
      restType: 'repos_long',
      onUseFeat: () {},
    ),
    const [(left: null, right: 'UTILISER')],
  ),
  _Window(
    'Infos d’un trait racial',
    (context, _) => showRacialTraitInfoPanel(
      context,
      trait: const CharacterRacialTrait(
        name: 'Mains guérisseuses',
        description: 'Vous pouvez soigner.',
        id: 1,
        usesMax: 1,
        usesRemaining: 1,
        restType: 'repos_long',
      ),
      isUsable: true,
      onUseTrait: () {},
    ),
    const [(left: null, right: 'UTILISER')],
  ),
  _Window(
    'Infos d’un sort à double route',
    (context, _) => showSpellInfoPanel(
      context,
      spell: _innateSpell,
      spellSlots: _slots,
      onCastSpell: (_, _) {},
      onTogglePrepared: (_) {},
    ),
    const [
      (left: null, right: 'LANCER'),
      (left: null, right: 'LANCER (SORT INNÉ)'),
    ],
  ),
  _Window(
    'Choix de l’emplacement',
    (context, _) => castSpellFlow(
      context,
      spell: const CharacterSpellEntry(
        id: 41,
        name: 'Image miroir',
        level: 2,
        school: 'Illusion',
        status: SpellStatus.prepared,
      ),
      spellSlots: _slots,
      onCastSpell: (_, _) {},
    ),
    const [(left: 'ANNULER', right: 'LANCER')],
  ),
  _Window(
    'Filtres des sorts',
    (context, _) => showSpellFilterSheet(
      context,
      current: SpellListFilter.none,
      levels: const [0, 1, 2],
      schools: const [SpellSchool.abjuration, SpellSchool.evocation],
    ),
    const [(left: 'RÉINITIALISER', right: 'APPLIQUER')],
  ),
  _Window(
    'Correction des emplacements',
    (context, _) => showSpellSlotCorrectionSheet(
      context,
      characterId: '1',
      effectiveOf: (detail) => detail,
      isBusy: () => false,
      onSetUsed: (_, _) {},
    ),
    const [(left: null, right: 'TERMINER')],
  ),
  _Window(
    'Caractéristique d’incantation raciale',
    (context, _) => showRacialSpellcastingAbilitySheet(
      context,
      options: const ['int', 'wis', 'cha'],
    ),
    const [(left: 'ANNULER', right: 'VALIDER')],
  ),
  _Window(
    'Catalogue, choix multiple',
    (context, _) => showItemCatalogMultiPickerSheet(context),
    const [(left: null, right: 'AJOUTER (1)')],
    reach: (tester) => _tapVisible(tester, find.text('Dague')),
  ),
  _Window(
    'Quantité',
    (context, _) => showItemQuantitySheet(
      context,
      title: 'Ajouter Dague',
      buttonLabel: 'Ajouter',
    ),
    const [(left: null, right: 'AJOUTER')],
  ),
  _Window(
    'Objet personnalisé, ancienne saisie',
    (context, _) => showCustomItemPickerSheet(context),
    const [(left: 'ANNULER', right: 'AJOUTER')],
  ),
  _Window(
    'Objet personnalisé, choix du type',
    (context, _) => showCustomItemFormSheet(context),
    const [(left: null, right: 'ANNULER')],
  ),
  _Window(
    'Objet personnalisé, arme',
    (context, _) => showCustomItemFormSheet(context),
    const [(left: 'ANNULER', right: 'AJOUTER')],
    reach: (tester) =>
        _tapVisible(tester, find.byKey(const Key('customItemKindWeapon'))),
  ),
  _Window(
    'Récompense',
    (context, _) => showAddRewardSheet(context, onApply: (_, _) {}),
    const [(left: 'ANNULER', right: 'AJOUTER LA RÉCOMPENSE')],
  ),
  _Window(
    'Bonus de CA',
    (context, _) =>
        showArmorClassBonusSheet(context, currentBonus: 1, onApply: (_) {}),
    const [(left: 'EFFACER', right: 'VALIDER')],
  ),
  _Window(
    'Change de monnaie',
    (context, _) => showCurrencyConversionSheet(
      context,
      balances: const {CurrencyKind.gold: 12, CurrencyKind.silver: 30},
      onApply: (_) {},
    ),
    const [(left: 'ANNULER', right: 'CHANGER')],
  ),
  _Window(
    'Prix d’un objet',
    (context, _) => showItemPriceOverrideSheet(
      context,
      itemName: 'Dague',
      officialPriceAmount: 2,
    ),
    const [(left: 'ANNULER', right: 'ENREGISTRER')],
  ),
  _Window(
    'Filtres de la liste des personnages',
    (context, _) => showCharacterListFilterSheet(
      context,
      availableClassNames: const ['Clerc', 'Magicien'],
      selectedClassNames: const {},
      selectedStatuses: const {},
    ),
    const [(left: 'RÉINITIALISER', right: 'APPLIQUER')],
  ),
  _Window(
    'Ajustement de monnaie',
    (context, _) => showCurrencyAdjustmentSheet(
      context,
      currency: CurrencyKind.gold,
      currentAmount: 12,
      onApply: (_) {},
      balances: const {CurrencyKind.gold: 12, CurrencyKind.silver: 30},
      onConvert: (_) {},
    ),
    const [
      (left: 'ANNULER', right: 'APPLIQUER'),
      (left: null, right: 'CHANGER'),
    ],
  ),
  _Window(
    'Initiative',
    (context, _) => showInitiativeSheet(
      context,
      participantName: 'Brun',
      rollModifier: 2,
      showDexHelp: true,
    ),
    const [(left: 'ANNULER', right: 'ENREGISTRER')],
  ),
  _Window(
    'Ajouter un monstre',
    (context, _) => showAddMonsterSheet(
      context,
      onSubmit: ({required name, required initiative, required count}) async =>
          null,
      existingNames: () => const [],
    ),
    const [(left: 'AJOUTER ET CONTINUER', right: 'AJOUTER')],
  ),
  _Window(
    'S’attribuer de la monnaie',
    (context, _) => showClaimGroupTreasureCurrencySheet(
      context,
      treasure: const GroupTreasure(groupId: 'g', currencyGp: 100),
      onApply: (_) {},
    ),
    const [(left: 'ANNULER', right: "S'ATTRIBUER")],
  ),
  _Window(
    'Dissoudre le groupe, avertissement',
    (context, _) =>
        showGroupDissolveSheet(context, groupId: 'g', groupName: 'Les Lames'),
    const [(left: 'ANNULER', right: 'CONTINUER')],
  ),
  _Window(
    'Dissoudre le groupe, confirmation',
    (context, _) =>
        showGroupDissolveSheet(context, groupId: 'g', groupName: 'Les Lames'),
    const [(left: 'ANNULER', right: 'DISSOUDRE DÉFINITIVEMENT')],
    reach: (tester) => _tapVisible(tester, find.text('CONTINUER')),
  ),
  _Window(
    'Objet du butin',
    (context, _) => showGroupTreasureItemSheet(
      context,
      item: const GroupTreasureItem(
        entryId: 'e',
        itemId: 7,
        displayName: 'Potion',
        quantity: 3,
      ),
      canClaim: false,
      isBusy: false,
    ),
    const [
      (left: null, right: "S'ATTRIBUER"),
      (left: 'MODIFIER', right: 'RETIRER DU BUTIN'),
    ],
  ),
  _Window(
    'Adresse email',
    (context, _) => showChangeEmailSheet(context, currentEmail: 'a@b.fr'),
    const [(left: 'ANNULER', right: 'ENREGISTRER')],
  ),
  _Window(
    'Mot de passe',
    (context, _) => showChangePasswordSheet(context),
    const [(left: 'ANNULER', right: 'ENREGISTRER')],
  ),
  _Window(
    'Nom affiché',
    (context, _) => showEditDisplayNameSheet(context),
    const [(left: 'ANNULER', right: 'ENREGISTRER')],
  ),
  _Window(
    'Export des données',
    (context, _) => showExportDataSheet(context),
    const [(left: 'ANNULER', right: "GÉNÉRER L'EXPORT")],
  ),
  _Window(
    'Signaler un bug',
    (context, _) => showReportBugSheet(context),
    const [(left: 'ANNULER', right: 'ENVOYER')],
  ),
  _Window(
    'Autorisations de l’appareil',
    (context, _) => showDevicePermissionsSheet(context),
    const [(left: null, right: 'OUVRIR LES RÉGLAGES')],
  ),
];

/// Dialogues centrés du § 4.6.
final _dialogs = <_Window>[
  _Window(
    'Mot de passe oublié',
    (context, ref) =>
        showForgotPasswordDialog(context, ref: ref, initialEmail: 'a@b.fr'),
    const [(left: 'ANNULER', right: 'ENVOYER LE LIEN')],
    isDialog: true,
  ),
  _Window(
    'Abandonner la création',
    (context, _) => showAbandonCreationConfirmationDialog(context),
    const [(left: 'CONTINUER', right: 'ABANDONNER')],
    isDialog: true,
  ),
  _Window(
    'Annuler les modifications',
    (context, _) =>
        showAbandonCreationConfirmationDialog(context, editing: true),
    const [(left: 'CONTINUER', right: 'ABANDONNER')],
    isDialog: true,
  ),
  _Window(
    'Lancer un sort inné',
    (context, _) =>
        showCastInnateSpellConfirmationDialog(context, spell: _innateSpell),
    const [(left: 'ANNULER', right: 'LANCER')],
    isDialog: true,
  ),
  _Window(
    'Quitter l’aventure',
    (context, _) => showLeaveAdventureConfirmationDialog(
      context,
      storyTitle: 'La Malédiction du Nord',
    ),
    const [(left: 'ANNULER', right: 'QUITTER')],
    isDialog: true,
  ),
  _Window(
    'Marquer comme mort',
    (context, _) => showCharacterDeathConfirmationDialog(
      context,
      characterName: 'Brun',
      attunedCount: 2,
    ),
    const [(left: 'ANNULER', right: 'MARQUER COMME MORT')],
    isDialog: true,
  ),
  _Window(
    'Supprimer un personnage',
    (context, _) =>
        showDeleteCharacterConfirmationDialog(context, characterName: 'Brun'),
    const [(left: 'ANNULER', right: 'SUPPRIMER')],
    isDialog: true,
  ),
  _Window(
    'Supprimer plusieurs personnages',
    (context, _) => showDeleteCharactersConfirmationDialog(context, count: 3),
    const [(left: 'ANNULER', right: 'SUPPRIMER (3)')],
    isDialog: true,
  ),
  _Window(
    'Supprimer une note du journal',
    (context, _) => showRemoveJournalEntryConfirmationDialog(context),
    const [(left: 'ANNULER', right: 'SUPPRIMER')],
    isDialog: true,
  ),
  _Window(
    'Photo par URL',
    (context, _) => showGalleryPhotoUrlDialog(context),
    const [(left: 'ANNULER', right: 'SUIVANT')],
    isDialog: true,
  ),
  _Window(
    'Retirer une photo',
    (context, _) => showRemoveGalleryPhotoConfirmationDialog(context),
    const [(left: 'ANNULER', right: 'RETIRER')],
    isDialog: true,
  ),
  _Window(
    'Retirer un objet',
    (context, _) =>
        showRemoveInventoryItemConfirmationDialog(context, itemName: 'Dague'),
    const [(left: 'ANNULER', right: 'RETIRER')],
    isDialog: true,
  ),
  _Window(
    'Portrait par URL',
    (context, _) => showPortraitUrlDialog(context),
    const [(left: 'ANNULER', right: 'SUIVANT')],
    isDialog: true,
  ),
  _Window(
    'Retirer le portrait',
    (context, _) => showRemovePortraitConfirmationDialog(context),
    const [(left: 'ANNULER', right: 'RETIRER')],
    isDialog: true,
  ),
  _Window(
    'Quitter avec des modifications en attente',
    (context, _) => showSyncExitDialog(context, pendingCount: 2),
    const [(left: 'QUITTER QUAND MÊME', right: 'RESTER')],
    isDialog: true,
  ),
  _Window(
    'Exclure un membre du groupe',
    (context, _) => showGroupConfirmationDialog(
      context,
      title: 'Exclure Borgan du groupe ?',
      message: 'Borgan perdra l’accès au butin et aux notes du groupe.',
      confirmLabel: 'Exclure',
    ),
    const [(left: 'ANNULER', right: 'EXCLURE')],
    isDialog: true,
  ),
  _Window(
    'Supprimer une note du groupe',
    (context, _) => showRemoveGroupNoteEntryConfirmationDialog(context),
    const [(left: 'ANNULER', right: 'SUPPRIMER')],
    isDialog: true,
  ),
  _Window(
    'Retirer l’avatar',
    (context, _) => showRemoveAvatarConfirmationDialog(context),
    const [(left: 'ANNULER', right: 'RETIRER')],
    isDialog: true,
  ),
  _Window(
    'Export XML d’un multiclassé',
    (context, _) => exportCharacterAsXml(context, _multiclassed),
    const [(left: 'ANNULER', right: 'EXPORTER QUAND MÊME')],
    isDialog: true,
  ),
];

_Window _sheet(String name) =>
    _sheets.singleWhere((window) => window.name == name);

final _alerts = [
  for (final id in [1, 2])
    SyncAlert(
      id: id,
      ownerId: 'user-1',
      kind: SyncAlertKind.abandon,
      characterId: '$id',
      characterName: 'Perso $id',
      dataKind: 'spell_slot',
      serverValue: null,
      createdAt: DateTime(2026, 12, 30, 12),
    ),
];

Future<void> _open(
  WidgetTester tester,
  _Window window, {
  double width = 390,
  double height = 844,
  double scale = 1,
  _Repository? repository,
  bool connected = true,
  bool phoneMargins = false,
}) async {
  // Repart d'une app neuve, fenêtre précédente fermée.
  await tester.pumpWidget(const SizedBox.shrink());
  await useScaledView(tester, scale: scale, width: width, height: height);
  if (phoneMargins) usePhoneMargins(tester);
  final overrides = <Override>[
    characterRepositoryProvider.overrideWithValue(repository ?? _Repository()),
    connectivityCheckerProvider.overrideWithValue(
      FakeConnectivityChecker(connected: connected),
    ),
    currentUserFromTestOverride,
    sortedSyncAlertsProvider.overrideWith((_) => Stream.value(_alerts)),
    syncClockProvider.overrideWithValue(() => DateTime(2026, 12, 30, 13)),
  ];
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('fr'),
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(
              onPressed: () => window.open(context, ref),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('go'));
  await tester.pumpAndSettle();
  await window.reach?.call(tester);
}

/// Alertes de synchronisation : un bouton dans la liste, aucun pied.
final _syncAlerts = _Window(
  'Alertes de synchronisation',
  (context, _) => showSyncAlertsSheet(context),
  const [],
);

/// Bouton V3 au libellé [label], dans le pied [footer] ou dans toute la fenêtre.
Finder _button(String label, [Finder? footer]) {
  final button = find.ancestor(
    of: find.text(label),
    matching: find.byType(SheetButton),
  );
  return footer == null
      ? button
      : find.descendant(of: footer, matching: button);
}

int _lineCount(WidgetTester tester, String label) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: find.text(label), matching: find.byType(RichText)),
  );
  return paragraph
      .getBoxesForSelection(
        TextSelection(baseOffset: 0, extentOffset: label.length),
      )
      .map((box) => box.top)
      .toSet()
      .length;
}

/// Aucun libellé de bouton coupé, ni en plein mot ni par des points de
/// suspension.
void _expectButtonsReadable(WidgetTester tester) {
  final labels = find.descendant(
    of: find.byType(SheetButton),
    matching: find.byType(RichText),
  );
  for (final element in labels.evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    expect(paragraph.didExceedMaxLines, isFalse, reason: '$paragraph');
    expectNoSplitWord(paragraph);
  }
}

/// Écart entre le contenu et le bouton de droite du pied [index], contenu
/// défilé jusqu'en bas.
Future<double> _gapAbove(WidgetTester tester, _Window window, int index) async {
  for (final state in tester.stateList<ScrollableState>(
    find.byType(Scrollable),
  )) {
    final position = state.position;
    if (position.hasContentDimensions) {
      position.jumpTo(position.maxScrollExtent);
    }
  }
  await tester.pumpAndSettle();
  final top = tester
      .getRect(
        _button(
          window.footers[index].right,
          find.byType(SheetFooter).at(index),
        ),
      )
      .top;
  final painted = find.byWidgetPredicate(
    (widget) =>
        widget is RichText || widget is DecoratedBox || widget is CustomPaint,
  );
  var bottom = 0.0;
  for (final element in painted.evaluate()) {
    if (!(ModalRoute.of(element)?.isCurrent ?? false)) continue;
    final box = element.renderObject! as RenderBox;
    final candidate = (box.localToGlobal(Offset.zero) & box.size).bottom;
    if (candidate <= top + 0.5 && candidate > bottom) bottom = candidate;
  }
  return top - bottom;
}

/// Marge latérale de la fenêtre ouverte : celle du cadre V3, ou l'ancienne tant
/// que la fenêtre n'est pas convertie (ticket Project #7 #418).
double _sideMargin(WidgetTester tester) =>
    tester.any(find.byType(SheetWindow)) ? AppSpacing.sheetSide : AppSpacing.lg;

/// Critères 13 à 15 : boutons attendus, l'action à droite ou au-dessus, mêmes
/// largeurs, écart de 10, 46 au moins, toute la largeur du contenu.
void _expectFooters(WidgetTester tester, _Window window, {double? width}) {
  final all = find.byType(SheetFooter);
  expect(all, findsNWidgets(window.footers.length));
  for (final (index, expected) in window.footers.indexed) {
    final footer = all.at(index);
    final frame = tester.getRect(footer);
    if (width != null) {
      final side = _sideMargin(tester);
      expect(frame.left, side);
      expect(frame.width, width - 2 * side);
    }
    final right = tester.getRect(_button(expected.right, footer));
    expect(right.right, frame.right);
    expect(right.height, greaterThanOrEqualTo(46));
    final leftLabel = expected.left;
    if (leftLabel == null) {
      expect(
        find.descendant(of: footer, matching: find.byType(SheetButton)),
        findsOneWidget,
      );
      expect(right.width, frame.width);
      continue;
    }
    final left = tester.getRect(_button(leftLabel, footer));
    expect(left.left, frame.left);
    if (left.top == right.top) {
      expect(right.left - left.right, moreOrLessEquals(10));
      expect(left.width, moreOrLessEquals(right.width));
      expect(left.height, right.height);
    } else {
      expect(left.top - right.bottom, moreOrLessEquals(10));
      expect(left.width, frame.width);
      expect(right.width, frame.width);
      expect(left.height, greaterThanOrEqualTo(46));
    }
  }
}

void main() {
  setUpAll(loadAppFonts);
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('critères 14, 15 et 20', () {
    for (final window in [..._sheets, ..._dialogs]) {
      for (final width in [390.0, 320.0]) {
        testWidgets(
          '${window.isDialog ? 'dialogue' : 'fenêtre'} « ${window.name} », écran '
          '${width.toInt()}, de ×1 à ×3',
          (tester) async {
            for (final scale in [1.0, 1.3, 2.0, 3.0]) {
              await _open(tester, window, width: width, scale: scale);
              expect(tester.takeException(), isNull, reason: '×$scale');
              _expectFooters(
                tester,
                window,
                width: window.isDialog ? null : width,
              );
              _expectButtonsReadable(tester);
            }
            await tester.pumpWidget(const SizedBox.shrink());
          },
        );
      }
    }
    for (final width in [390.0, 320.0]) {
      testWidgets(
        'fenêtre « ${_syncAlerts.name} », écran ${width.toInt()}, de ×1 à ×3 : '
        'TOUT ÉCARTER sur toute la largeur',
        (tester) async {
          for (final scale in [1.0, 1.3, 2.0, 3.0]) {
            await _open(tester, _syncAlerts, width: width, scale: scale);
            expect(tester.takeException(), isNull, reason: '×$scale');
            final button = tester.getRect(_button('TOUT ÉCARTER'));
            // La fenêtre réduit ses marges à ×3,0.
            final margin = scale == 3 ? AppSpacing.xs : AppSpacing.md;
            expect(button.width, width - 2 * margin);
            _expectButtonsReadable(tester);
          }
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );

      testWidgets(
        'catalogue hors ligne, écran ${width.toInt()}, de ×1 à ×3 : deux '
        'boutons pleine largeur, écart 10, le principal au-dessus',
        (tester) async {
          for (final scale in [1.0, 1.3, 2.0, 3.0]) {
            await _open(
              tester,
              _sheet('Catalogue, choix multiple').withoutReach(),
              width: width,
              scale: scale,
              repository: _Repository(catalogAvailable: false),
              connected: false,
            );
            expect(tester.takeException(), isNull, reason: '×$scale');
            final custom = _button('AJOUTER UN OBJET PERSONNALISÉ');
            final retry = _button('RÉESSAYER');
            expect(
              tester.widget<SheetButton>(custom).role,
              SheetButtonRole.primary,
            );
            expect(
              tester.widget<SheetButton>(retry).role,
              SheetButtonRole.secondary,
            );
            final top = tester.getRect(custom);
            final bottom = tester.getRect(retry);
            expect(bottom.top - top.bottom, moreOrLessEquals(10));
            expect(top.width, width - 2 * AppSpacing.sheetSide);
            expect(bottom.width, top.width);
            _expectButtonsReadable(tester);
          }
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  });

  // Fenêtres dont le contenu ne défilait pas : un bouton sortait de l'écran en
  // grande police ou clavier ouvert.
  group('téléphones réels, de ×1 à ×3 : tout est lisible et chaque bouton du '
      'pied répond', () {
    for (final window in [
      ..._dialogs,
      _sheet('Nom affiché'),
      _sheet('Choix de l’emplacement'),
      _sheet('Objet du butin'),
    ]) {
      testWidgets(window.name, (tester) async {
        for (final size in phoneSizes) {
          for (final scale in [1.0, 1.5, 2.0, 3.0]) {
            final reason = '${size.width}x${size.height}, ×$scale';
            await _open(
              tester,
              window,
              width: size.width,
              height: size.height,
              scale: scale,
              phoneMargins: true,
            );
            expect(tester.takeException(), isNull, reason: reason);
            final buttons = [
              for (final (index, footer) in window.footers.indexed)
                for (final label in [?footer.left, footer.right])
                  _button(label, find.byType(SheetFooter).at(index)),
            ];
            final pinned = await expectFooterReachable(
              tester,
              buttons,
              reason: reason,
            );
            if (window.isDialog) {
              expect(pinned, isTrue, reason: 'pied fixe sans clavier, $reason');
            }

            if (find.byType(TextField).evaluate().isEmpty) continue;
            await openKeyboardAndExpectField(tester, reason: reason);
            await expectFooterReachable(
              tester,
              buttons,
              reason: '$reason, clavier ouvert',
            );
          }
        }
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  });

  group('critère 13 : 14 sous le contenu', () {
    // Fenêtres dont le contenu touche le pied. Les autres ont une hauteur fixe
    // et de la place libre au-dessus.
    for (final window in [
      for (final name in [
        'Modifier l’histoire',
        'Classes',
        'Choix de l’emplacement',
        'Filtres des sorts',
        'Caractéristique d’incantation raciale',
        'Filtres de la liste des personnages',
        'Ajustement de monnaie',
        'Initiative',
        'Adresse email',
        'Mot de passe',
        'Nom affiché',
        'Export des données',
        'Signaler un bug',
        'Autorisations de l’appareil',
      ])
        _sheet(name),
      ..._dialogs,
    ]) {
      testWidgets(window.name, (tester) async {
        await _open(tester, window);
        expect(
          await _gapAbove(tester, window, 0),
          moreOrLessEquals(14, epsilon: 0.5),
        );
      });
    }

    for (final name in [
      'Infos d’un sort à double route',
      'Ajustement de monnaie',
      'Objet du butin',
    ]) {
      testWidgets('$name : 10 au-dessus du deuxième pied', (tester) async {
        final window = _sheet(name);
        await _open(tester, window);
        expect(
          await _gapAbove(tester, window, 1),
          moreOrLessEquals(10, epsilon: 0.5),
        );
      });
    }
  });

  testWidgets('critère 16 : ANNULER / AJOUTER LA RÉCOMPENSE en rangée, deux '
      'lignes à droite, 46', (tester) async {
    await _open(tester, _sheet('Récompense'));

    final cancel = tester.getRect(_button('ANNULER'));
    final add = tester.getRect(_button('AJOUTER LA RÉCOMPENSE'));
    expect(add.top, cancel.top);
    expect(add.size, const Size(172, 46));
    expect(cancel.size, add.size);
    expect(_lineCount(tester, 'AJOUTER LA RÉCOMPENSE'), 2);
  });

  group('critère 17 : ANNULER / ENREGISTRER', () {
    for (final window in _sheets) {
      if (window.footers.first != (left: 'ANNULER', right: 'ENREGISTRER')) {
        continue;
      }
      testWidgets('${window.name} : en rangée sur 390 à ×2,0, empilé sur 320 à '
          '×1,3 ou ×1,5', (tester) async {
        void expectRow() => expect(
          tester.getRect(_button('ANNULER')).top,
          tester.getRect(_button('ENREGISTRER')).top,
        );
        await _open(tester, window, scale: 2);
        expectRow();

        // Marges de 18 du cadre V3 : 137 par bouton au lieu de 133 sur 320, de
        // quoi tenir encore en rangée à ×1,3.
        await _open(tester, window, width: 320, scale: 1.3);
        if (tester.any(find.byType(SheetWindow))) {
          expectRow();
          await _open(tester, window, width: 320, scale: 1.5);
        }
        final save = tester.getRect(_button('ENREGISTRER'));
        final cancel = tester.getRect(_button('ANNULER'));
        expect(cancel.top - save.bottom, moreOrLessEquals(10));
        expect(save.width, 320 - 2 * _sideMargin(tester));
        expect(cancel.width, save.width);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  });

  group('critère 18 : RÉINITIALISER / APPLIQUER', () {
    for (final name in [
      'Filtres des sorts',
      'Filtres de la liste des personnages',
    ]) {
      testWidgets('$name : en rangée à ×1, empilé à ×1,5 sur 390, aucun mot '
          'coupé', (tester) async {
        await _open(tester, _sheet(name));
        expect(
          tester.getRect(_button('RÉINITIALISER')).top,
          tester.getRect(_button('APPLIQUER')).top,
        );

        await _open(tester, _sheet(name), scale: 1.5);
        final apply = tester.getRect(_button('APPLIQUER'));
        final reset = tester.getRect(_button('RÉINITIALISER'));
        expect(reset.top - apply.bottom, moreOrLessEquals(10));
        _expectButtonsReadable(tester);
        await tester.pumpWidget(const SizedBox.shrink());
      });
    }
  });

  testWidgets('dissolution : ANNULER / DISSOUDRE DÉFINITIVEMENT en rangée sur '
      'deux lignes à ×1, empilé à ×1,5 (§ 2.4)', (tester) async {
    final window = _sheet('Dissoudre le groupe, confirmation');
    const dissolve = 'DISSOUDRE DÉFINITIVEMENT';
    await _open(tester, window);
    expect(
      tester.getRect(_button(dissolve)).top,
      tester.getRect(_button('ANNULER')).top,
    );
    expect(_lineCount(tester, dissolve), 2);

    await _open(tester, window, scale: 1.5);
    expect(
      tester.getRect(_button('ANNULER')).top -
          tester.getRect(_button(dissolve)).bottom,
      moreOrLessEquals(10),
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  group(
    'sélecteurs des fenêtres du § 4.1 : piste de 40, un appui à 1 au-dessus '
    'ou au-dessous sélectionne',
    () {
      for (final (name, first, last) in [
        ('Bonus de CA', 'BONUS', 'MALUS'),
        ('Ajustement de monnaie', 'AJOUTER', 'RETIRER'),
        ('Objet personnalisé, ancienne saisie', 'OBJET SIMPLE', 'ARME'),
        ('Objet personnalisé, arme', 'COURANTE', 'DE GUERRE'),
      ]) {
        testWidgets(name, (tester) async {
          await _open(tester, _sheet(name));
          final control = find.ancestor(
            of: find.text(first),
            matching: find.byWidgetPredicate(
              (widget) => widget is SheetSegmentedControl,
            ),
          );
          await tester.ensureVisible(control);
          await tester.pumpAndSettle();
          expect(tester.getSize(control).height, 40);

          Future<void> tapAndExpect(String label, {required bool above}) async {
            final track = tester.getRect(control);
            await tester.tapAt(
              Offset(
                tester.getCenter(find.text(label)).dx,
                above ? track.top - 1 : track.bottom + 1,
              ),
            );
            await tester.pumpAndSettle();
            expect(
              tester.widget<Text>(find.text(label)).style!.color,
              AppColors.woodDark,
              reason: '$label, ${above ? 'au-dessus' : 'au-dessous'}',
            );
          }

          await tapAndExpect(last, above: true);
          await tapAndExpect(first, above: false);
          await tapAndExpect(last, above: false);
          await tapAndExpect(first, above: true);
        });
      }
    },
  );
}
