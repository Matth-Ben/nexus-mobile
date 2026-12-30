// Tests de widget de `PillFilterChips`, composant « puce de filtre pilule »
// (ticket Project #7 #377, spec `direction-artistique` #366 §8).

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/core/theme/app_typography.dart';
import 'package:personnages/core/widgets/pill_filter_chips.dart';
import 'package:personnages/core/widgets/tap_target_extender.dart';

enum _Option { one, two, three, four, five, six, seven, eight }

Finder _chip(_Option option) => find.byKey(ValueKey('chip-${option.name}'));

PillFilterChipsState<_Option> _state(WidgetTester tester) =>
    tester.state<PillFilterChipsState<_Option>>(
      find.byType(PillFilterChips<_Option>),
    );

/// Puce dont l'état est piloté par le parent, comme dans l'onglet Sac.
class _Host extends StatefulWidget {
  const _Host({required this.options, this.onChanged});

  final List<_Option> options;
  final ValueChanged<_Option>? onChanged;

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  _Option _value = _Option.one;

  @override
  Widget build(BuildContext context) {
    return PillFilterChips<_Option>(
      options: [
        for (final option in widget.options)
          PillFilterChipOption(
            key: ValueKey('chip-${option.name}'),
            value: option,
            label: 'Option ${option.name}',
          ),
      ],
      value: _value,
      onChanged: (value) {
        widget.onChanged?.call(value);
        setState(() => _value = value);
      },
    );
  }
}

Future<void> _pump(
  WidgetTester tester, {
  List<_Option> options = const [_Option.one, _Option.two],
  ValueChanged<_Option>? onChanged,
  double width = 800,
  double textScale = 1,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            // Les écarts voisins, où la zone de tap s'étend : fournis par
            // l'écran, comme dans l'onglet Sac.
            child: TapTargetHost(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: SizedBox(
                  width: width,
                  child: _Host(options: options, onChanged: onChanged),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

BoxDecoration _decorationOf(WidgetTester tester, _Option option) {
  final container = tester.widget<Container>(
    find.descendant(of: _chip(option), matching: find.byType(Container)),
  );
  return container.decoration! as BoxDecoration;
}

void main() {
  testWidgets('taper une autre puce la sélectionne (sélection unique)', (
    tester,
  ) async {
    final calls = <_Option>[];
    await _pump(tester, onChanged: calls.add);

    await tester.tap(_chip(_Option.two));
    await tester.pumpAndSettle();

    expect(calls, [_Option.two]);
    expect(
      tester.getSemantics(_chip(_Option.two)),
      isSemantics(
        isButton: true,
        isSelected: true,
        isInMutuallyExclusiveGroup: true,
      ),
    );
    expect(
      tester.getSemantics(_chip(_Option.one)),
      isSemantics(isButton: true, isSelected: false),
    );
  });

  testWidgets('taper la puce active ne fait rien', (tester) async {
    final calls = <_Option>[];
    await _pump(tester, onChanged: calls.add);

    await tester.tap(_chip(_Option.one));
    await tester.pumpAndSettle();

    expect(calls, isEmpty);
  });

  testWidgets('zone de tap de 44 de haut sans agrandir la rangée (T7)', (
    tester,
  ) async {
    final calls = <_Option>[];
    await _pump(tester, onChanged: calls.add);

    final row = tester.getRect(find.byType(PillFilterChips<_Option>));
    final two = tester.getRect(_chip(_Option.two));
    expect(row.height, two.height);
    expect(two.height, lessThan(30));
    expect(two.width, greaterThanOrEqualTo(44));
    expect(two.left - tester.getRect(_chip(_Option.one)).right, 6);

    await tester.tapAt(two.center - const Offset(0, 21.5));
    await tester.pumpAndSettle();
    await tester.tapAt(
      tester.getCenter(_chip(_Option.one)) + const Offset(0, 21.5),
    );
    await tester.pumpAndSettle();
    expect(calls, [_Option.two, _Option.one]);
  });

  testWidgets('texte agrandi x2 : la puce grandit en hauteur sans couper', (
    tester,
  ) async {
    await _pump(tester);
    final before = tester.getSize(_chip(_Option.one)).height;
    await _pump(tester, textScale: 2);

    expect(tester.takeException(), isNull);
    expect(tester.getSize(_chip(_Option.one)).height, greaterThan(before + 10));
  });

  testWidgets('couleurs et bordures des deux états (T7, V3Sac.dc.html:55-65)', (
    tester,
  ) async {
    await _pump(tester);

    final selected = _decorationOf(tester, _Option.one);
    expect(selected.gradient, AppColors.primaryButtonGradient);
    expect(selected.border, Border.all(color: AppColors.woodLight, width: 1.5));
    expect(selected.borderRadius, BorderRadius.circular(12));

    final unselected = _decorationOf(tester, _Option.two);
    expect(unselected.color, isNull);
    expect(unselected.gradient, isNull);
    expect(
      unselected.border,
      Border.all(color: AppColors.dividerMuted, width: 1.5),
    );

    final selectedText = tester.widget<Text>(
      find.descendant(of: _chip(_Option.one), matching: find.byType(Text)),
    );
    expect(
      selectedText.style,
      AppTypography.filterChip.copyWith(color: AppColors.woodDark),
    );
    expect(selectedText.maxLines, 1);
    final unselectedText = tester.widget<Text>(
      find.descendant(of: _chip(_Option.two), matching: find.byType(Text)),
    );
    expect(unselectedText.style, AppTypography.filterChip);
  });

  testWidgets('aucun fondu de bord quand toutes les puces tiennent', (
    tester,
  ) async {
    await _pump(tester);

    expect(_state(tester).showsStartFade, isFalse);
    expect(_state(tester).showsEndFade, isFalse);
  });

  testWidgets(
    'puces masquées : fondu à droite au départ, à gauche une fois défilé, '
    'et la puce choisie est centrée dans la rangée',
    (tester) async {
      await _pump(tester, options: _Option.values, width: 300);

      expect(_state(tester).showsStartFade, isFalse);
      expect(_state(tester).showsEndFade, isTrue);

      // Puce partiellement visible vers le milieu : sa sélection recentre la
      // rangée et fait apparaître le fondu gauche.
      final target = _chip(_Option.two);
      await tester.tap(target);
      await tester.pumpAndSettle();

      expect(_state(tester).showsStartFade, isTrue);
      final rowCenter = 300 / 2;
      final chipCenter = tester.getCenter(target).dx;
      expect((chipCenter - rowCenter).abs(), lessThan(1));

      // Défilement jusqu'au bout : plus de fondu à droite.
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(-2000, 0),
      );
      await tester.pumpAndSettle();
      expect(_state(tester).showsStartFade, isTrue);
      expect(_state(tester).showsEndFade, isFalse);
    },
  );

  testWidgets(
    'la sélection ne fait défiler que la rangée, pas la liste verticale '
    'parente',
    (tester) async {
      final vertical = ScrollController();
      addTearDown(vertical.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 300,
              child: ListView(
                controller: vertical,
                children: [
                  const SizedBox(height: 400),
                  const _Host(options: _Option.values),
                  const SizedBox(height: 2000),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(_chip(_Option.two));
      await tester.pumpAndSettle();

      expect(vertical.offset, 0);
    },
  );

  group('contrat de value (assert)', () {
    Widget chips(List<_Option> options, _Option value) => MaterialApp(
      home: Scaffold(
        body: PillFilterChips<_Option>(
          options: [
            for (final option in options)
              PillFilterChipOption(value: option, label: option.name),
          ],
          value: value,
          onChanged: (_) {},
        ),
      ),
    );

    testWidgets('value absente des options : AssertionError', (tester) async {
      await tester.pumpWidget(chips(const [_Option.one], _Option.two));
      expect(tester.takeException(), isA<AssertionError>());
    });

    testWidgets('value présente deux fois : AssertionError', (tester) async {
      await tester.pumpWidget(
        chips(const [_Option.one, _Option.one], _Option.one),
      );
      expect(tester.takeException(), isA<AssertionError>());
    });
  });
}
