import 'package:eepy_moon/core/theme/app_palette.dart';
import 'package:eepy_moon/core/theme/app_theme.dart';
import 'package:eepy_moon/presentation/widgets/moon_rating.dart';
import 'package:eepy_moon/presentation/widgets/pickers.dart';
import 'package:eepy_moon/presentation/widgets/segmented_tabs.dart';
import 'package:eepy_moon/presentation/widgets/tag_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: buildTheme(AppPalette.defaultPreset),
      home: Scaffold(body: Center(child: child)),
    );

/// Nó de semântica do primeiro `Semantics` dentro de [of].
SemanticsData _firstSemantics(WidgetTester tester, Finder of) {
  final f = find
      .descendant(of: of, matching: find.byType(Semantics))
      .first;
  return tester.getSemantics(f).getSemanticsData();
}

void main() {
  setUpAll(useTestFonts);

  // Controles que escondem a semântica dos filhos (excludeSemantics) precisam
  // declarar o toque no próprio nó, senão o leitor de tela (TalkBack) lê o
  // rótulo mas não consegue ativar o controle.
  group('leitor de tela consegue ativar', () {
    testWidgets('abas segmentadas', (tester) async {
      final handle = tester.ensureSemantics();
      var chosen = -1;
      await tester.pumpWidget(_wrap(SegmentedTabs(
        labels: const ['14', '28'],
        selectedIndex: 0,
        onChanged: (i) => chosen = i,
      )));
      final data = _firstSemantics(tester, find.byType(SegmentedTabs));
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expect(data.hasFlag(SemanticsFlag.isButton), isTrue);
      handle.dispose();
      expect(chosen, -1);
    });

    testWidgets('etiqueta', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_wrap(TagChip(
        label: 'Café',
        selected: false,
        onTap: () {},
      )));
      final data = _firstSemantics(tester, find.byType(TagChip));
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      handle.dispose();
    });

    testWidgets('campo de hora', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_wrap(TimeField(
        label: 'Hora que acordou',
        minutes: 7 * 60,
        onChanged: (_) {},
      )));
      final data = _firstSemantics(tester, find.byType(TimeField));
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expect(data.label, contains('07:00'));
      handle.dispose();
    });

    testWidgets('luas de qualidade', (tester) async {
      final handle = tester.ensureSemantics();
      int? value;
      await tester.pumpWidget(_wrap(MoonRating(
        value: null,
        onChanged: (v) => value = v,
      )));
      final data = _firstSemantics(tester, find.byKey(const ValueKey('moon-3')));
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expect(data.label, contains('3 de 5'));
      handle.dispose();
      expect(value, isNull);
    });
  });

  testWidgets('alvos de toque e rótulos (Material) nos controles',
      (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SegmentedTabs(
          labels: const ['14', '28'],
          selectedIndex: 0,
          onChanged: (_) {},
        ),
        TagChip(label: 'Café', selected: true, onTap: () {}),
        TimeField(label: 'Hora', minutes: 60, onChanged: (_) {}),
      ],
    )));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });
}
