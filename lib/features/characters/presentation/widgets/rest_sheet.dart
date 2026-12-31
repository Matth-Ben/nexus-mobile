import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/sheet_button.dart';
import '../../../../core/widgets/sheet_card.dart';
import '../../../../core/widgets/sheet_footer.dart';
import '../../../../core/widgets/sheet_glyph.dart';
import '../../../../core/widgets/sheet_info_tile.dart';
import '../../../../core/widgets/sheet_segmented_control.dart';
import '../../../../core/widgets/sheet_window.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/attunement_rules.dart';
import '../../domain/hit_dice_pool.dart';
import '../../domain/hit_dice_recovery_calculator.dart';
import '../../domain/hit_dice_spend_calculator.dart';
import '../../domain/hit_die_method.dart';
import '../../domain/rest_type.dart';
import 'rest_sheet_attunement.dart';
import 'rest_sheet_hit_dice.dart';

/// Résultat transmis à [showRestSheet]'s `onApply` au tap "Appliquer".
///
/// [hitDiceSpentByClassId]/[appliedGain] valent toujours vides/0 pour
/// [RestType.long] (le repos long ne propose aucune dépense de dé de vie
/// côté UI, il restaure déjà les PV au maximum), et
/// [hitDiceRecoveredByClassId] vaut toujours vide pour [RestType.short] —
/// voir `_RestSheetContentState._apply`, qui applique cette règle quel que
/// soit l'état résiduel des sections concernées (laissées affichées avant
/// un changement de segment, par exemple).
class RestSheetResult {
  const RestSheetResult({
    required this.type,
    this.hitDiceSpentByClassId = const {},
    this.appliedGain = 0,
    this.hitDiceRecoveredByClassId = const {},
    this.changePreparedSpells = false,
    this.attuneInventoryId,
  });

  final RestType type;

  /// `character_inventory.id` de l'objet auquel le personnage s'harmonise
  /// pendant ce repos (court ou long, un seul objet par repos — ticket Nexus
  /// #379, décision 1), `null` : « Aucun objet ». L'appelant écrit
  /// `is_attuned = true` une fois le repos appliqué.
  final String? attuneInventoryId;

  /// `true` si le joueur a choisi "Changer mes sorts" plutôt que "Garder ma
  /// liste" (repos long uniquement, et seulement si la feuille a été ouverte
  /// avec `canChangePreparedSpells`) : l'appelant ouvre alors la sheet
  /// "Préparer mes sorts" une fois le repos appliqué — demande utilisateur
  /// du 06/10/2026. Toujours `false` pour un repos court.
  final bool changePreparedSpells;

  /// Dés de vie dépensés à ce repos COURT, par `class_id` (chaîne — voir
  /// [HitDicePool.classId]) : une entrée par classe dont le joueur a
  /// dépensé au moins un dé — décision chef de projet du 10/10/2026 (suivi
  /// par classe, pas seulement la classe primaire). Voir
  /// `CharacterRepository.applyRest`.
  final Map<String, int> hitDiceSpentByClassId;

  /// Delta de PV réellement appliqué (déjà plafonné à `maxHp`, voir
  /// `HitDiceSpendCalculator.appliedGain`) — jamais la somme brute des dés +
  /// modificateur. Un seul total, même si plusieurs classes ont chacune
  /// dépensé des dés (le gain de PV ne distingue pas leur origine).
  final int appliedGain;

  /// Dés de vie récupérés à ce repos LONG, par `class_id` — même convention
  /// que [hitDiceSpentByClassId]. Déjà entièrement calculé (répartition
  /// automatique ou choix du joueur, voir
  /// `domain/hit_dice_recovery_calculator.dart`) : `CharacterRepository
  /// .applyRest` ne fait qu'écrire ce résultat.
  final Map<String, int> hitDiceRecoveredByClassId;

  /// Total de dés de vie dépensés, toutes classes confondues — pratique
  /// pour le message de confirmation du repos (`character_detail_screen
  /// .dart`), qui n'a pas besoin de connaître la répartition par classe.
  int get diceSpent =>
      hitDiceSpentByClassId.values.fold(0, (sum, count) => sum + count);
}

/// Ouvre la fenêtre « Repos » (`V3SheetRepos.dc.html`, ticket Project #7
/// #417). Le repos court n'a pas de planche : même gabarit que le repos long.
///
/// [onApply] reçoit le [RestSheetResult] choisi par le joueur (un segment
/// est toujours sélectionné, "Repos long" par défaut) : l'appelant
/// (`character_detail_screen.dart`) est responsable d'écrire l'effet en
/// base (`CharacterRepository.applyRest`), de rafraîchir la fiche et
/// d'afficher la confirmation/erreur. La feuille se ferme immédiatement au
/// tap "Appliquer" (fire-and-forget, même patron que `showHpAdjustmentSheet`)
/// — écart volontaire par rapport à la feuille sœur :
/// l'appelant affiche ensuite un `SnackBar` de confirmation, nécessaire ici
/// car l'effet d'un repos n'est pas toujours visible sur la fiche (repos
/// court sans dé de vie dépensé, notamment).
///
/// [hitDicePools] : un pool par classe du personnage dont le dé de vie a pu
/// être résolu (`domain/hit_dice_pool.dart::HitDicePools.fromClasses`),
/// vide masque entièrement la section « DÉS DE VIE » du repos court (cas
/// défensif rare). Un personnage multiclassé avec plusieurs pools choisit, dé
/// par dé, quelle classe dépenser/récupérer (décision chef de projet du
/// 10/10/2026). [totalLevel] : niveau total du personnage (toutes classes),
/// utilisé pour le nombre de dés récupérés au repos long (RAW 5e) — jamais
/// la seule classe primaire. [constitutionModifier] : modificateur de
/// Constitution du personnage, ajouté à chaque dé dépensé (voir
/// `HitDiceSpendCalculator`).
///
/// [canChangePreparedSpells] : `true` si le personnage a au moins un sort
/// qui se prépare — le repos long demande alors s'il faut garder la liste de
/// sorts préparés ou la changer (voir [RestSheetResult
/// .changePreparedSpells]).
///
/// [hasPactMagic] : `true` si le personnage a des niveaux d'Occultiste — l'aide
/// du repos court précise alors que les emplacements de magie de pacte sont
/// aussi rechargés (ticket Project #7 #378 ; `applyRestOnline` recharge bien
/// la magie de pacte au repos court comme au long).
///
/// [temporaryHp] et [hasSpellSlots] (emplacements de sorts, pacte compris) :
/// affichage seulement, pour ne montrer au repos long que ce que le personnage
/// a vraiment. Le premier ajoute la tuile « PV TEMPORAIRES », le second la
/// tuile « EMPLACEMENTS » et la mention des emplacements dans l'aide.
///
/// [attunement] : section « HARMONISATION » (ticket Nexus #379, spec A),
/// `null` ou vide la masque. [initialAttunementItemId] présélectionne un
/// objet (raccourci « S'harmoniser pendant un repos » de la feuille d'objet,
/// qui ouvre aussi la feuille sur [RestType.short]) — ignoré s'il n'est pas
/// éligible.
Future<void> showRestSheet(
  BuildContext context, {
  required int currentHp,
  required int maxHp,
  List<HitDicePool> hitDicePools = const [],
  int totalLevel = 0,
  int constitutionModifier = 0,
  RestType initialType = RestType.long,
  bool canChangePreparedSpells = false,
  bool hasPactMagic = false,
  int temporaryHp = 0,
  bool hasSpellSlots = false,
  RestAttunementOptions? attunement,
  String? initialAttunementItemId,
  required ValueChanged<RestSheetResult> onApply,
}) {
  return showSheetWindow<void>(
    context,
    builder: (context) => _RestSheetContent(
      currentHp: currentHp,
      maxHp: maxHp,
      hitDicePools: hitDicePools,
      totalLevel: totalLevel,
      constitutionModifier: constitutionModifier,
      initialType: initialType,
      canChangePreparedSpells: canChangePreparedSpells,
      hasPactMagic: hasPactMagic,
      temporaryHp: temporaryHp,
      hasSpellSlots: hasSpellSlots,
      attunement: attunement,
      initialAttunementItemId: initialAttunementItemId,
      onApply: onApply,
    ),
  );
}

class _RestSheetContent extends StatefulWidget {
  const _RestSheetContent({
    required this.currentHp,
    required this.maxHp,
    required this.hitDicePools,
    required this.totalLevel,
    required this.constitutionModifier,
    required this.initialType,
    required this.canChangePreparedSpells,
    required this.hasPactMagic,
    required this.temporaryHp,
    required this.hasSpellSlots,
    required this.onApply,
    this.attunement,
    this.initialAttunementItemId,
  });

  final int currentHp;
  final int maxHp;
  final List<HitDicePool> hitDicePools;
  final int totalLevel;
  final int constitutionModifier;

  /// Segment présélectionné à l'ouverture — "Repos long" par défaut (spec
  /// visuelle direction-artistique d'origine). `character_vitals_card.dart`
  /// n'a plus qu'un seul bouton "Repos" (demande utilisateur du 15/09,
  /// remplace les deux boutons "Repos court"/"Repos long" du recettage
  /// direction-artistique du 13/09) et ne fournit donc plus jamais de valeur
  /// différente du défaut : le joueur choisit désormais uniquement via cette
  /// bascule segmentée, après ouverture.
  final RestType initialType;
  final bool canChangePreparedSpells;
  final bool hasPactMagic;
  final int temporaryHp;
  final bool hasSpellSlots;
  final ValueChanged<RestSheetResult> onApply;
  final RestAttunementOptions? attunement;
  final String? initialAttunementItemId;

  @override
  State<_RestSheetContent> createState() => _RestSheetContentState();
}

class _RestSheetContentState extends State<_RestSheetContent> {
  late RestType _type = widget.initialType;

  /// Dés à dépenser (repos court), par `classId` du pool — absence = 0 dé.
  /// Même état pour la quasi-totalité des personnages (mono-classe, un seul
  /// pool) que l'ancien champ scalaire qu'il remplace.
  final Map<Object, int> _diceToSpend = {};
  HitDieMethod _method = HitDieMethod.roll;

  /// Un jet/une valeur moyenne par dé de [_diceToSpend], par `classId` —
  /// recalculé entièrement (voir [_rerollPool]) à chaque changement de
  /// dé à dépenser ou de [_method] — "jet auto-résolu", aucun bouton
  /// "Lancer" séparé à taper avant de voir un résultat (spec visuelle
  /// direction-artistique).
  final Map<Object, List<int>> _rolledValuesByPool = {};

  /// Objet choisi dans la section « HARMONISATION » (`null` : « Aucun
  /// objet »), conservé au changement de segment — voir
  /// [RestSheetResult.attuneInventoryId].
  late String? _attuneInventoryId = _initialAttuneInventoryId();

  String? _initialAttuneInventoryId() {
    final options = widget.attunement;
    final id = widget.initialAttunementItemId;
    if (options == null || id == null || options.atCap) return null;
    return options.eligible.any((entry) => entry.item.id == id) ? id : null;
  }

  /// Choix "Garder ma liste" (`false`, défaut)/"Changer mes sorts" (`true`)
  /// du repos long — voir [RestSheetResult.changePreparedSpells].
  bool _changePreparedSpells = false;

  /// Nombre de dés de vie récupérés à ce repos long (RAW 5e : moitié du
  /// niveau total, au moins 1) — fixe pour toute la durée d'ouverture de la
  /// feuille (ne dépend que de [widget.totalLevel], jamais d'un état local).
  late final int _recoveredCount = HitDiceRecoveryCalculator.recoveredCount(
    totalLevel: widget.totalLevel,
  );

  /// `true` si [_recoveredCount] ne suffit pas à tout récupérer ET qu'il
  /// existe réellement plus d'un pool parmi lesquels choisir (voir
  /// `HitDiceRecoveryCalculator.needsPlayerChoice`) — dans ce seul cas, le
  /// joueur répartit lui-même [_recoveredCount] dés entre ses classes via
  /// [_recoveryAllocation].
  late final bool _needsRecoveryChoice =
      HitDiceRecoveryCalculator.needsPlayerChoice(
        pools: widget.hitDicePools,
        recovered: _recoveredCount,
      );

  /// Répartition choisie par le joueur quand [_needsRecoveryChoice] est
  /// vrai — initialisée à une répartition par défaut (ordre des pools,
  /// même ordre que `CharacterDetail.classes` donc classe primaire
  /// d'abord), que le joueur peut ensuite réaffecter d'un pool à l'autre.
  late final Map<Object, int> _recoveryAllocation = _needsRecoveryChoice
      ? _defaultRecoveryAllocation()
      : const {};

  Map<Object, int> _defaultRecoveryAllocation() {
    var remaining = _recoveredCount;
    final allocation = <Object, int>{};
    for (final pool in HitDiceRecoveryCalculator.spentPools(
      widget.hitDicePools,
    )) {
      if (remaining <= 0) break;
      final take = math.min(pool.spent, remaining);
      allocation[pool.classId] = take;
      remaining -= take;
    }
    return allocation;
  }

  bool get _asksAboutPreparedSpells =>
      widget.canChangePreparedSpells && _type == RestType.long;

  int _diceToSpendFor(HitDicePool pool) => _diceToSpend[pool.classId] ?? 0;

  List<int> _rolledValuesFor(HitDicePool pool) =>
      _rolledValuesByPool[pool.classId] ?? const [];

  void _rerollPool(HitDicePool pool) {
    final count = _diceToSpendFor(pool);
    _rolledValuesByPool[pool.classId] = count == 0
        ? const []
        : HitDiceSpendCalculator.rollDice(
            hitDie: pool.hitDie,
            diceCount: count,
            method: _method,
          );
  }

  void _rerollAllPools() {
    for (final pool in widget.hitDicePools) {
      _rerollPool(pool);
    }
  }

  void _setDiceToSpend(HitDicePool pool, int value) {
    setState(() {
      _diceToSpend[pool.classId] = value;
      _rerollPool(pool);
    });
  }

  void _setMethod(HitDieMethod method) {
    setState(() {
      _method = method;
      _rerollAllPools();
    });
  }

  int get _rawGain {
    final allValues = <int>[
      for (final pool in widget.hitDicePools) ..._rolledValuesFor(pool),
    ];
    return HitDiceSpendCalculator.rawGain(
      rolledOrAverageValues: allValues,
      constitutionModifier: widget.constitutionModifier,
    );
  }

  int get _appliedGain => HitDiceSpendCalculator.appliedGain(
    currentHp: widget.currentHp,
    maxHp: widget.maxHp,
    rawGain: _rawGain,
  );

  /// Nombre déjà alloué de [_recoveryAllocation] — pour afficher ce qu'il
  /// reste à répartir et plafonner les steppers.
  int get _recoveryAllocated =>
      _recoveryAllocation.values.fold(0, (sum, count) => sum + count);

  void _setRecoveryAllocation(HitDicePool pool, int value) {
    setState(() => _recoveryAllocation[pool.classId] = value);
  }

  Map<String, int> _hitDiceSpentByClassIdForApply() => {
    for (final pool in widget.hitDicePools)
      if (_diceToSpendFor(pool) > 0)
        pool.classId.toString(): _diceToSpendFor(pool),
  };

  Map<String, int> _hitDiceRecoveredByClassIdForApply() {
    final allocation = _needsRecoveryChoice
        ? _recoveryAllocation
        : HitDiceRecoveryCalculator.defaultRecovery(
            pools: widget.hitDicePools,
            recovered: _recoveredCount,
          );
    return {
      for (final entry in allocation.entries)
        if (entry.value > 0) entry.key.toString(): entry.value,
    };
  }

  void _apply() {
    widget.onApply(
      RestSheetResult(
        type: _type,
        // Toujours vide pour un repos long — voir la documentation de
        // [RestSheetResult].
        hitDiceSpentByClassId: _type == RestType.short
            ? _hitDiceSpentByClassIdForApply()
            : const {},
        appliedGain: _type == RestType.short ? _appliedGain : 0,
        hitDiceRecoveredByClassId: _type == RestType.long
            ? _hitDiceRecoveredByClassIdForApply()
            : const {},
        changePreparedSpells: _asksAboutPreparedSpells && _changePreparedSpells,
        attuneInventoryId: _attuneInventoryId,
      ),
    );
    Navigator.of(context).pop();
  }

  /// Entre deux sections, et au-dessus du pied (`V3SheetRepos.dc.html:308-309`).
  static const double _sectionGap = 14;
  static const double _helpGap = 12;
  static const double _tilesGap = 10;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final attunement = widget.attunement;
    final sections = [
      if (_type == RestType.short) ...[
        if (widget.hitDicePools.isNotEmpty)
          RestHitDiceSection(
            pools: widget.hitDicePools,
            diceToSpendOf: _diceToSpendFor,
            onDiceToSpendChanged: _setDiceToSpend,
            method: _method,
            onMethodChanged: _setMethod,
            rolledValuesOf: _rolledValuesFor,
            onReroll: () => setState(_rerollAllPools),
            isAtMaxHp: widget.currentHp >= widget.maxHp,
          ),
      ] else ...[
        if (_asksAboutPreparedSpells)
          _PreparedSpellsChoice(
            change: _changePreparedSpells,
            onChanged: (change) =>
                setState(() => _changePreparedSpells = change),
          ),
        if (_needsRecoveryChoice)
          RestHitDiceRecoverySection(
            pools: widget.hitDicePools,
            recoveredCount: _recoveredCount,
            allocated: _recoveryAllocated,
            allocationOf: (pool) => _recoveryAllocation[pool.classId] ?? 0,
            onAllocationChanged: _setRecoveryAllocation,
          ),
      ],
      if (attunement != null && !attunement.isEmpty)
        RestAttunementSection(
          options: attunement,
          selectedInventoryId: _attuneInventoryId,
          onChanged: (id) => setState(() => _attuneInventoryId = id),
        ),
    ];
    return SheetWindow(
      title: l10n.restSheetTitle,
      subtitle: l10n.restSheetCurrentHpLabel(widget.currentHp, widget.maxHp),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetSegmentedControl<RestType>(
            options: [
              SegmentedToggleOption(
                value: RestType.short,
                label: l10n.restSheetShortOption,
              ),
              SegmentedToggleOption(
                value: RestType.long,
                label: l10n.restSheetLongOption,
              ),
            ],
            value: _type,
            onChanged: (type) => setState(() => _type = type),
          ),
          const SizedBox(height: _helpGap),
          _buildHelp(l10n),
          const SizedBox(height: _tilesGap),
          SheetInfoTileGrid(
            tiles: _type == RestType.short
                ? _shortRestTiles(l10n)
                : _longRestTiles(l10n),
          ),
          for (final section in sections) ...[
            const SizedBox(height: _sectionGap),
            section,
          ],
        ],
      ),
      footer: SheetFooter(
        left: SheetButton(
          label: l10n.restSheetCancelButton,
          role: SheetButtonRole.secondary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        // Toujours activé : un segment est toujours sélectionné, aucune saisie
        // à valider.
        right: SheetButton(
          label: l10n.restSheetApplyButton,
          role: SheetButtonRole.primary,
          onPressed: _apply,
        ),
      ),
    );
  }

  Widget _buildHelp(AppLocalizations l10n) {
    if (_type == RestType.long) {
      return Text(
        widget.hasSpellSlots
            ? l10n.restSheetLongHelpText
            : l10n.restSheetLongHelpTextWithoutSpellSlots,
        style: AppTypography.sheetBody,
      );
    }
    // Sans dé de vie connu, la phrase sur leur dépense est retirée.
    final help = widget.hitDicePools.isEmpty
        ? l10n.restSheetShortHelpTextWithoutHitDice
        : l10n.restSheetShortHelpText;
    return Text(
      widget.hasPactMagic ? '$help ${l10n.restSheetShortHelpPactSuffix}' : help,
      key: const Key('restSheetShortHelp'),
      style: AppTypography.sheetBody,
    );
  }

  /// Toujours les deux, même sans dé dépensé : rien ne bouge sous le doigt au
  /// premier.
  List<SheetInfoTile> _shortRestTiles(AppLocalizations l10n) => [
    _afterRestHpTile(l10n, widget.currentHp + _appliedGain),
    SheetInfoTile(
      label: l10n.restSheetHpRestoredTileLabel,
      value: l10n.restSheetHpRestoredTileValue(_appliedGain),
    ),
  ];

  List<SheetInfoTile> _longRestTiles(AppLocalizations l10n) => [
    _afterRestHpTile(l10n, widget.maxHp),
    if (widget.hasSpellSlots)
      SheetInfoTile(
        label: l10n.restSheetSpellSlotsTileLabel,
        value: l10n.restSheetSpellSlotsTileValue,
      ),
    if (widget.hitDicePools.any((pool) => pool.spent > 0))
      SheetInfoTile(
        label: l10n.restSheetHitDiceSectionTitle,
        value: l10n.restSheetHitDiceTileValue(
          _hitDiceRecoveredByClassIdForApply().values.fold(
            0,
            (sum, count) => sum + count,
          ),
        ),
      ),
    if (widget.temporaryHp > 0)
      SheetInfoTile(
        label: l10n.restSheetTemporaryHpTileLabel,
        value: l10n.restSheetTemporaryHpTileValue,
      ),
  ];

  SheetInfoTile _afterRestHpTile(AppLocalizations l10n, int hp) =>
      SheetInfoTile(
        label: l10n.restSheetAfterRestHpTileLabel,
        value: '$hp / ${widget.maxHp}',
      );
}

/// Question « sorts préparés » du repos long (classes qui préparent leurs
/// sorts) : garder la liste actuelle ou la changer une fois le repos appliqué
/// (demande utilisateur du 06/10/2026), voir
/// [RestSheetResult.changePreparedSpells].
class _PreparedSpellsChoice extends StatelessWidget {
  const _PreparedSpellsChoice({required this.change, required this.onChanged});

  /// Écart entre le sélecteur et son texte d'aide
  /// (`V3SheetRepos.dc.html:314`).
  static const double _gap = 6;

  final bool change;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetCardHeader(
          title: l10n.restSheetPreparedSpellsTitle,
          leading: const SheetGlyphIcon(
            SheetGlyph.bookmark,
            color: AppColors.goldEnd,
            size: 12,
          ),
        ),
        SheetSegmentedControl<bool>(
          options: [
            SegmentedToggleOption(
              value: false,
              label: l10n.restSheetKeepListOption,
            ),
            SegmentedToggleOption(
              value: true,
              label: l10n.restSheetChangeSpellsOption,
            ),
          ],
          value: change,
          onChanged: onChanged,
        ),
        const SizedBox(height: _gap),
        Text(
          change
              ? l10n.restSheetChangeSpellsHelper
              : l10n.restSheetKeepListHelper,
          style: AppTypography.sheetHint,
        ),
      ],
    );
  }
}
