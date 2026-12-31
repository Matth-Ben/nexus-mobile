import 'dart:math';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/checkable_option_tile.dart';
import '../../../../core/widgets/display_text.dart';
import '../../../../core/widgets/magic_bonus_badge.dart';
import '../../../../core/widgets/not_proficient_badge.dart';
import '../../../../core/widgets/pixel_icon.dart';
import '../../../../core/widgets/pixel_icons/die_result_pixel_icons.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/secondary_button.dart';
import '../../../../core/widgets/sheet_action_divider.dart';
import '../../../../core/widgets/sheet_header_bar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/dice_roller.dart';
import '../../domain/signed_modifier_formatter.dart';
import '../../domain/weapon_attack_calculator.dart';
import '../../domain/weapon_attack_situation.dart';
import 'damage_roll_sheet.dart';
import 'dice/d20_roll_sheet_state.dart';
import 'dice/d20_roll_widgets.dart';
import 'dice/dice_haptics.dart';
import 'dice/die_shader_cache.dart';
import 'dice/die_skin.dart';
import 'dice/die_static_face.dart';

/// Ouvre la feuille de jet d'attaque d'une arme équipée (ticket Project #7
/// #378, chantier « Fiche V3 ») — même coquille que [showDiceRollSheet]
/// (fond parchemin, `SheetHeaderBar`, d20 animé en plein écran, 62 % de la
/// hauteur au plus), avec un pied fixe.
///
/// Règles (spec `regles-dnd` du 23/12/2026) :
/// - d20 + [WeaponAttackStats.attackBonus], tiré à l'ouverture en mode
///   Normal ; Avantage/Désavantage saisi par le joueur, jamais déduit (P2) ;
///   changer de mode ne relance pas, « Relancer » l'applique.
/// - 20 naturel (dé gardé) : « COUP CRITIQUE », bascule Critique cochée
///   d'office (décochable, remise à l'état automatique à chaque relance) ;
///   1 naturel : « ÉCHEC AUTOMATIQUE », bloc et bouton de dégâts masqués.
///   Sinon « À comparer à la CA de la cible » : jamais « touché »/« raté ».
/// - Dégâts : [WeaponAttackCalculator.damageFormula] (à deux mains, main
///   secondaire, critique) ; le jet lui-même est délégué à
///   [showDamageRollSheet], empilée par-dessus (le d20 posé est masqué
///   pendant ce temps, jamais deux jeux de dés à l'écran), plancher à 0.
/// - Filet : attaque seule ; dégâts fixes (Sarbacane) : total affiché, rien
///   à lancer, jamais doublé.
///
/// [situation] : bouclier équipé (bascule « À deux mains » désactivée),
/// armure non maîtrisée et états actifs (rappels de désavantage en texte).
/// [infusionName] : infusion posée sur l'arme (pastille), même si elle
/// n'apporte aucun bonus.
///
/// Jamais bridée par un `readOnly` : disponible aussi en vue partagée (comme
/// `RollDamageLink` et les jets de d20) ; rien n'est écrit.
Future<void> showWeaponAttackSheet(
  BuildContext context, {
  required String weaponName,
  required WeaponAttackStats stats,
  WeaponAttackSituation situation = WeaponAttackSituation.none,
  String? infusionName,
  @visibleForTesting Random? random,
  @visibleForTesting DiceRollAnnouncer announcer = defaultDiceRollAnnouncer,
  @visibleForTesting DieSkin skin = DieSkin.defaultSkin,
  @visibleForTesting DieShaderCache? shaderCache,
  @visibleForTesting VoidCallback? paintProbe,
  @visibleForTesting Random? flightRandom,
  @visibleForTesting DiceFlightTrackBuilder? trackBuilder,
  @visibleForTesting DiceHapticPlayer? haptics,
  @visibleForTesting WeaponDamageSheetOpener openDamageSheet = _openDamageSheet,
}) {
  (shaderCache ?? DieShaderCache.shared).preload(skin.shaderId);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    constraints: BoxConstraints(
      maxWidth: 640,
      maxHeight: MediaQuery.sizeOf(context).height * 0.62,
    ),
    builder: (sheetContext) => _WeaponAttackSheetContent(
      weaponName: weaponName,
      stats: stats,
      situation: situation,
      infusionName: infusionName,
      random: random,
      announcer: announcer,
      skin: skin,
      shaderCache: shaderCache,
      paintProbe: paintProbe,
      flightRandom: flightRandom,
      trackBuilder: trackBuilder,
      haptics: haptics,
      openDamageSheet: openDamageSheet,
    ),
  );
}

/// Ouvre la feuille de dégâts empilée (remplaçable dans les tests, qui y
/// injectent leurs propres dés) — [title] déjà localisé.
typedef WeaponDamageSheetOpener = Future<void> Function(
  BuildContext context,
  String title,
  DamageRollSpec spec,
);

Future<void> _openDamageSheet(
  BuildContext context,
  String title,
  DamageRollSpec spec,
) => showDamageRollSheet(
  context,
  label: title,
  rolls: [spec],
  floorTotalAtZero: true,
);

/// Dés que [showDamageRollSheet] sait lancer pour une arme
/// ([StandardDieSides.weapon]) : une donnée exotique (« 1d3 ») garde sa
/// formule, sans bouton.
const Set<int> _rollableSides = StandardDieSides.weapon;

class _WeaponAttackSheetContent extends StatefulWidget {
  const _WeaponAttackSheetContent({
    required this.weaponName,
    required this.stats,
    required this.situation,
    required this.announcer,
    required this.skin,
    required this.openDamageSheet,
    this.infusionName,
    this.random,
    this.shaderCache,
    this.paintProbe,
    this.flightRandom,
    this.trackBuilder,
    this.haptics,
  });

  final String weaponName;
  final WeaponAttackStats stats;
  final WeaponAttackSituation situation;
  final String? infusionName;
  final DiceRollAnnouncer announcer;
  final Random? random;
  final DieSkin skin;
  final DieShaderCache? shaderCache;
  final VoidCallback? paintProbe;
  final Random? flightRandom;
  final DiceFlightTrackBuilder? trackBuilder;
  final DiceHapticPlayer? haptics;
  final WeaponDamageSheetOpener openDamageSheet;

  @override
  State<_WeaponAttackSheetContent> createState() =>
      _WeaponAttackSheetContentState();
}

class _WeaponAttackSheetContentState extends State<_WeaponAttackSheetContent>
    with
        SingleTickerProviderStateMixin,
        WidgetsBindingObserver,
        D20RollSheetMixin<_WeaponAttackSheetContent> {
  @override
  int get rollModifier => widget.stats.attackBonus;

  @override
  Random? get rollRandom => widget.random;

  @override
  DieSkin get rollSkin => widget.skin;

  @override
  DieShaderCache? get rollShaderCache => widget.shaderCache;

  @override
  VoidCallback? get rollPaintProbe => widget.paintProbe;

  @override
  Random? get rollFlightRandom => widget.flightRandom;

  @override
  DiceFlightTrackBuilder? get rollTrackBuilder => widget.trackBuilder;

  @override
  DiceHapticPlayer? get rollHapticPlayer => widget.haptics;

  @override
  DiceRollAnnouncer get rollAnnouncer => widget.announcer;

  @override
  String rollAnnouncement(AppLocalizations l10n, RollResult result) =>
      _attackSemantics(l10n, result);

  /// Bascule « À deux mains » (polyvalente), décochée par défaut.
  bool _twoHanded = false;

  /// Bascule « Attaque bonus (main secondaire) ».
  bool _offHand = false;

  /// Choix explicite du joueur sur la bascule Critique ; `null` = état
  /// automatique (cochée sur un 20 naturel). Remis à `null` à chaque relance.
  bool? _criticalOverride;

  WeaponAttackStats get _stats => widget.stats;

  bool get _naturalTwenty => rollSettled && rollResult.isNaturalTwenty;

  bool get _naturalOne => rollSettled && rollResult.isNaturalOne;

  bool get _critical => _criticalOverride ?? _naturalTwenty;

  bool get _shieldEquipped => widget.situation.shieldEquipped;

  WeaponDamageFormula? get _formula => WeaponAttackCalculator.damageFormula(
    _stats,
    twoHanded: _twoHanded && !_shieldEquipped,
    offHand: _offHand && !_shieldEquipped,
    critical: _critical,
  );

  void _reroll() {
    if (isRolling) return;
    _criticalOverride = null;
    reroll();
  }

  Future<void> _rollDamage(DamageRollSpec spec) async {
    final l10n = AppLocalizations.of(context)!;
    final critical = _critical;
    // Jamais deux jeux de dés à l'écran : le d20 posé est masqué tant que la
    // feuille de dégâts est empilée, puis réaffiché tel quel.
    setDiceOverlayHidden(true);
    try {
      await widget.openDamageSheet(
        context,
        critical
            ? l10n.weaponAttackSheetCriticalDamageSheetTitle(widget.weaponName)
            : l10n.weaponAttackSheetDamageSheetTitle(widget.weaponName),
        spec,
      );
    } finally {
      if (mounted) setDiceOverlayHidden(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final result = rollResult;
    final formula = _formula;
    final spec = formula?.rollSpec;
    final showDamageButton =
        !_naturalOne && spec != null && _rollableSides.contains(spec.sides);

    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(color: AppColors.parchmentBg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SheetHeaderBar(title: widget.weaponName.toUpperCase()),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _AttackBonusBlock(
                      stats: _stats,
                      infusionName: widget.infusionName,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    RollModeSelector(
                      mode: rollMode,
                      // Changer de mode ne relance pas : seul « Relancer »
                      // applique le nouveau mode.
                      onChanged: (mode) => setState(() => rollMode = mode),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DiceResultLiveRegion(
                      key: resultKey,
                      settled: rollSettled,
                      label: _attackSemantics(l10n, result),
                      child: _AttackResult(
                        result: result,
                        overlayFailed: rollOverlayFailed,
                        controller: rollController,
                        durationSeconds: rollDurationSeconds,
                      ),
                    ),
                    // B après D (décision du chef de projet du 23/12/2026) :
                    // le résultat du d20 reste visible sans défilement,
                    // même avec plusieurs rappels.
                    ..._reminders(l10n),
                    if (!_naturalOne) ..._damageBlock(l10n, formula),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Column(
                key: const Key('weaponAttackFooter'),
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showDamageButton) ...[
                    PrimaryButton(
                      key: const Key('weaponAttackDamageButton'),
                      label: _critical
                          ? l10n.weaponAttackSheetCriticalDamageButton
                          : l10n.rollDamageLinkLabel,
                      onPressed: isRolling ? null : () => _rollDamage(spec),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  Wrap(
                    alignment: WrapAlignment.center,
                    children: [
                      SecondaryButton(
                        key: const Key('weaponAttackRerollButton'),
                        label: l10n.diceRollSheetRerollButton,
                        surface: SecondaryButtonSurface.parchment,
                        onPressed: isRolling ? null : _reroll,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// B. Rappels de désavantage (simple texte, jamais de mode présélectionné),
  /// affichés sous le résultat du d20 (D) et avant le bloc dégâts (E).
  List<Widget> _reminders(AppLocalizations l10n) {
    final reminders = widget.situation.remindersFor(_stats);
    if (reminders.isEmpty) return const [];
    final style = AppTypography.body(
      fontSize: 12,
      color: AppColors.textSecondary,
    );
    return [
      const SizedBox(height: AppSpacing.md),
      Text(
        l10n.weaponAttackSheetRemindersTitle,
        style: AppTypography.body(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
        ),
      ),
      for (final reminder in reminders)
        Padding(
          padding: const EdgeInsets.only(top: AppSpacing.xs),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: ExcludeSemantics(
                  child: Icon(
                    Icons.info_outline,
                    size: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(_reminderText(l10n, reminder), style: style),
              ),
            ],
          ),
        ),
    ];
  }

  /// E. Bloc dégâts (absent sur un 1 naturel, remplacé par un texte pour le
  /// Filet).
  List<Widget> _damageBlock(
    AppLocalizations l10n,
    WeaponDamageFormula? formula,
  ) {
    final header = [
      const SizedBox(height: AppSpacing.md),
      const SheetActionDivider(),
      const SizedBox(height: AppSpacing.md),
    ];
    // Le texte du Filet ne vaut que pour une attaque seule ; toute autre arme
    // sans formule (cas défensif) n'affiche simplement aucun bloc dégâts.
    if (_stats.isAttackOnly) {
      return [
        ...header,
        Text(
          l10n.weaponAttackSheetNetNote,
          style: AppTypography.body(
            fontSize: 13,
            color: AppColors.textSecondary,
          ),
        ),
      ];
    }
    if (formula == null) return const [];

    final versatile = _stats.versatileDice;
    final base = _stats.damageDice;
    final critical = _critical;
    final noteStyle = AppTypography.body(
      fontSize: 12,
      color: AppColors.textMuted,
    );

    final shieldReason = Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: Text(
        l10n.weaponAttackSheetTwoHandedShield,
        style: AppTypography.body(fontSize: 12, color: AppColors.textSecondary),
      ),
    );

    return [
      ...header,
      Text(
        l10n.weaponAttackSheetDamageTitle,
        style: AppTypography.body(fontSize: 14, fontWeight: FontWeight.w700),
      ),
      if (versatile != null && base != null) ...[
        const SizedBox(height: AppSpacing.sm),
        CheckableOptionTile(
          key: const Key('weaponAttackTwoHandedToggle'),
          title: l10n.weaponAttackSheetTwoHandedTitle,
          subtitle: l10n.weaponAttackSheetTwoHandedSubtitle(
            '${versatile.count}d${versatile.sides}',
            '${base.count}d${base.sides}',
          ),
          checked: _twoHanded && !_shieldEquipped,
          // Inactive pendant le vol du dé, comme « Relancer ».
          enabled: rollSettled && !_shieldEquipped,
          onTap: rollSettled
              ? () => setState(() => _twoHanded = !_twoHanded)
              : null,
        ),
        if (_shieldEquipped) shieldReason,
      ],
      if (_stats.offHandEligible) ...[
        const SizedBox(height: AppSpacing.sm),
        CheckableOptionTile(
          key: const Key('weaponAttackOffHandToggle'),
          title: l10n.weaponAttackSheetOffHandTitle,
          subtitle: _stats.hasTwoWeaponFighting
              ? l10n.weaponAttackSheetOffHandTwoWeaponSubtitle
              : l10n.weaponAttackSheetOffHandSubtitle,
          // Main secondaire impossible avec un bouclier (une main tient le
          // bouclier) : même patron que « À deux mains ».
          checked: _offHand && !_shieldEquipped,
          enabled: rollSettled && !_shieldEquipped,
          onTap: rollSettled
              ? () => setState(() => _offHand = !_offHand)
              : null,
        ),
        if (_shieldEquipped) shieldReason,
      ],
      if (!formula.isFixed) ...[
        const SizedBox(height: AppSpacing.sm),
        CheckableOptionTile(
          key: const Key('weaponAttackCriticalToggle'),
          title: l10n.weaponAttackSheetCriticalToggleTitle,
          subtitle: _naturalTwenty
              ? l10n.weaponAttackSheetCriticalToggleAuto
              : l10n.weaponAttackSheetCriticalToggleManual,
          checked: critical,
          enabled: rollSettled,
          onTap: rollSettled
              ? () => setState(() => _criticalOverride = !critical)
              : null,
        ),
      ],
      const SizedBox(height: AppSpacing.md),
      Text(
        _formulaText(l10n, formula),
        key: const Key('weaponAttackDamageFormula'),
        style: AppTypography.body(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
      if (formula.isFixed && _naturalTwenty) ...[
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.weaponAttackSheetFixedNotDoubled,
          style: AppTypography.body(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
      const SizedBox(height: AppSpacing.xs),
      Text(
        critical || (formula.isFixed && _naturalTwenty)
            ? '${l10n.weaponAttackSheetExtraBonusNote} '
                  '${l10n.weaponAttackSheetExtraBonusCriticalNote}'
            : l10n.weaponAttackSheetExtraBonusNote,
        style: noteStyle,
      ),
    ];
  }
}

/// « 1d8 + 3 tranchant », « 2d8 + 3 tranchant (dés doublés) », « 1d4
/// perforant », « 3 perforant (fixes, aucun dé à lancer) ».
String _formulaText(AppLocalizations l10n, WeaponDamageFormula formula) {
  String withType(String text) {
    final type = formula.damageType;
    return type == null || type.isEmpty ? text : '$text $type';
  }

  if (formula.isFixed) {
    return l10n.weaponAttackSheetFixedDamage(withType('${formula.fixedTotal}'));
  }
  final modifier = formula.modifier;
  final dice = modifier == 0
      ? formula.notation!
      : '${formula.notation} ${spacedSignedModifier(modifier)}';
  final text = withType(dice);
  return formula.diceDoubled ? l10n.weaponAttackSheetDiceDoubled(text) : text;
}

String _reminderText(
  AppLocalizations l10n,
  WeaponAttackReminder reminder,
) => switch (reminder) {
  WeaponAttackReminder.heavyWeaponSmall => l10n.weaponAttackSheetReminderHeavy,
  WeaponAttackReminder.heavyWeaponLowStrength =>
    l10n.weaponAttackSheetReminderHeavyLowStrength,
  WeaponAttackReminder.heavyWeaponLowDexterity =>
    l10n.weaponAttackSheetReminderHeavyLowDexterity,
  WeaponAttackReminder.nonProficientArmor =>
    l10n.weaponAttackSheetReminderNonProficientArmor,
  WeaponAttackReminder.nonProficientShield =>
    l10n.weaponAttackSheetReminderNonProficientShield,
  WeaponAttackReminder.poisoned => l10n.weaponAttackSheetReminderPoisoned,
  WeaponAttackReminder.prone => l10n.weaponAttackSheetReminderProne,
  WeaponAttackReminder.blinded => l10n.weaponAttackSheetReminderBlinded,
  WeaponAttackReminder.restrained => l10n.weaponAttackSheetReminderRestrained,
  WeaponAttackReminder.frightened => l10n.weaponAttackSheetReminderFrightened,
  WeaponAttackReminder.beyondNormalRange =>
    l10n.weaponAttackSheetReminderBeyondRange,
  WeaponAttackReminder.enemyWithinFiveFeet =>
    l10n.weaponAttackSheetReminderEnemyNearby,
};

/// « Attaque : d20 14, plus 6, total 20, à comparer à la CA de la cible »,
/// avec le segment des deux d20 en avantage/désavantage, ou la fin « coup
/// critique, touche automatiquement » / « échec automatique ».
String _attackSemantics(AppLocalizations l10n, RollResult result) {
  final dice = rollDiceSemantics(l10n, result);
  return [
    l10n.weaponAttackSheetSemanticsResult(
      result.kept,
      rollModifierSemantics(l10n, result.modifier),
      result.total,
    ),
    ?dice,
    if (result.isNaturalTwenty)
      l10n.weaponAttackSheetSemanticsCritical
    else if (result.isNaturalOne)
      l10n.weaponAttackSheetSemanticsFumble
    else
      l10n.weaponAttackSheetSemanticsCompare,
  ].join(', ');
}

/// A. Bonus d'attaque, son détail et ses pastilles.
class _AttackBonusBlock extends StatelessWidget {
  const _AttackBonusBlock({required this.stats, this.infusionName});

  final WeaponAttackStats stats;
  final String? infusionName;

  List<String> _segments(AppLocalizations l10n) {
    String signed(int value) => SignedModifierFormatter.format(value);
    final ability = signed(stats.abilityModifier);
    return [
      switch ((stats.ability, stats.abilityReason)) {
        (WeaponAttackAbility.strength, _) =>
          l10n.weaponAttackSheetDetailStrength(ability),
        (WeaponAttackAbility.dexterity, WeaponAbilityReason.finesse) =>
          l10n.weaponAttackSheetDetailDexterityFinesse(ability),
        (WeaponAttackAbility.dexterity, WeaponAbilityReason.martialArts) =>
          l10n.weaponAttackSheetDetailDexterityMartialArts(ability),
        (WeaponAttackAbility.dexterity, WeaponAbilityReason.none) =>
          l10n.weaponAttackSheetDetailDexterity(ability),
      },
      if (stats.proficiencyBonusApplied != 0)
        l10n.weaponAttackSheetDetailProficiency(
          signed(stats.proficiencyBonusApplied),
        ),
      if (stats.magicBonus != 0)
        l10n.weaponAttackSheetDetailMagic(signed(stats.magicBonus)),
      if (stats.infusionName != null && stats.infusionBonus != 0)
        l10n.weaponAttackSheetDetailInfusion(
          stats.infusionName!,
          signed(stats.infusionBonus),
        ),
      if (stats.archeryBonus != 0)
        l10n.weaponAttackSheetDetailArchery(signed(stats.archeryBonus)),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final infusion = infusionName ?? stats.infusionName;
    final notProficient =
        stats.proficiency == WeaponProficiencyStatus.notProficient;
    final hasBadges = notProficient || stats.magicBonus > 0 || infusion != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        MergeSemantics(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  l10n.weaponAttackSheetAttackBonusLabel,
                  style: AppTypography.body(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                SignedModifierFormatter.format(stats.attackBonus),
                key: const Key('weaponAttackBonusValue'),
                style: AppTypography.body(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          _segments(l10n).join(' · '),
          key: const Key('weaponAttackBonusDetail'),
          style: AppTypography.body(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        if (hasBadges) ...[
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (notProficient)
                Semantics(
                  label: l10n.characterInventoryItemCardNotProficientBadge,
                  child: const NotProficientBadge(),
                ),
              if (stats.magicBonus > 0)
                MagicBonusBadge(bonus: stats.magicBonus),
              if (infusion != null)
                Text(
                  l10n.characterInventoryItemCardInfusedLabel(infusion),
                  style: AppTypography.body(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentVioletDark,
                  ),
                ),
            ],
          ),
        ],
        if (stats.proficiency == WeaponProficiencyStatus.unknown) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.characterEquippedWeaponsCardProficiencyUnknown,
            style: AppTypography.body(fontSize: 11, color: AppColors.textMuted),
          ),
        ],
        if (stats.magicBonusSuspended) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.weaponAttackSheetMagicSuspended(
              SignedModifierFormatter.format(stats.suspendedMagicBonus),
            ),
            style: AppTypography.body(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ],
    );
  }
}

/// D. Résultat du d20 (dans la région live) : formule en fondu de fin, mode,
/// puis bandeau critique/échec ou rappel « à comparer à la CA ».
class _AttackResult extends StatelessWidget {
  const _AttackResult({
    required this.result,
    required this.overlayFailed,
    required this.controller,
    required this.durationSeconds,
  });

  final RollResult result;
  final bool overlayFailed;
  final AnimationController controller;
  final double durationSeconds;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isTwenty = result.isNaturalTwenty;
    final isOne = result.isNaturalOne;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Repli : si la couche plein écran échoue, le dé statique reprend sa
        // place dans la feuille.
        if (overlayFailed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Center(
              child: DieStaticFace(
                value: result.kept,
                emphasis: isTwenty
                    ? DieStaticFaceEmphasis.naturalTwenty
                    : isOne
                    ? DieStaticFaceEmphasis.naturalOne
                    : DieStaticFaceEmphasis.none,
              ),
            ),
          ),
        FadeTransition(
          opacity: controller.drive(
            CurveTween(curve: DiceEndFadeCurve(durationSeconds)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              RollResultDetail(result: result),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.diceRollResultMode(rollModeName(l10n, result.mode)),
                textAlign: TextAlign.center,
                style: AppTypography.body(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (isTwenty)
                const _NaturalAttackBanner(critical: true)
              else if (isOne)
                const _NaturalAttackBanner(critical: false)
              else
                Text(
                  l10n.weaponAttackSheetCompareAc,
                  textAlign: TextAlign.center,
                  style: AppTypography.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Bandeau « COUP CRITIQUE » (plein, `goldEnd`) ou « ÉCHEC AUTOMATIQUE »
/// (contour `accentBrick`) : icône pixel + titre + phrase, jamais la couleur
/// seule.
class _NaturalAttackBanner extends StatelessWidget {
  const _NaturalAttackBanner({required this.critical});

  final bool critical;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final iconColor = critical ? AppColors.woodDark : AppColors.accentBrick;
    final textColor = critical ? AppColors.woodDark : AppColors.textPrimary;
    return Container(
      key: Key(critical ? 'weaponAttackCriticalBanner' : 'weaponAttackFumble'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: critical ? AppColors.goldEnd : AppColors.parchmentCard,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: critical ? AppColors.woodDark : AppColors.accentBrick,
          width: AppBorders.card,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: AppSpacing.xs,
            children: [
              PixelIcon(
                matrix:
                    kDieResultPixelMatrices[critical
                        ? kDieStarKey
                        : kDieSkullKey]!,
                size: 16,
                color: iconColor,
              ),
              DisplayText(
                critical
                    ? l10n.weaponAttackSheetCriticalTitle
                    : l10n.weaponAttackSheetFumbleTitle,
                textAlign: TextAlign.center,
                style: AppTypography.display(fontSize: 11, color: textColor),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            critical
                ? l10n.weaponAttackSheetCriticalBody
                : l10n.weaponAttackSheetFumbleBody,
            textAlign: TextAlign.center,
            style: AppTypography.body(
              fontSize: 13,
              fontWeight: critical ? FontWeight.w700 : FontWeight.w400,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
