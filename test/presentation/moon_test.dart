import 'package:eepy_moon/core/theme/app_palette.dart';
import 'package:eepy_moon/presentation/widgets/moon_painter.dart';
import 'package:eepy_moon/presentation/widgets/moon_rating.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

void main() {
  setUpAll(useTestFonts);

  group('moonLitPath', () {
    // Lua de raio 10 no centro (0,0); a parte iluminada fica à direita.
    Rect bounds(double f) => moonLitPath(Offset.zero, 10, f).getBounds();

    test('crescente: só o lado direito', () {
      final b = bounds(0.1);
      expect(b.left, closeTo(0, 0.5));
      expect(b.right, closeTo(10, 0.5));
    });

    test('meia lua: metade direita', () {
      final b = bounds(0.5);
      expect(b.left, closeTo(0, 0.5));
      expect(b.right, closeTo(10, 0.5));
    });

    test('gibosa passa do meio para a esquerda', () {
      expect(bounds(0.75).left, closeTo(-5, 0.5));
    });

    test('cheia ocupa o círculo todo', () {
      final b = bounds(1.0);
      expect(b.left, closeTo(-10, 0.5));
      expect(b.right, closeTo(10, 0.5));
    });

    test('quanto maior a nota, mais ilumina', () {
      final lefts = kMoonPhases.map((f) => bounds(f).left).toList();
      for (var i = 1; i < lefts.length; i++) {
        expect(lefts[i], lessThanOrEqualTo(lefts[i - 1] + 0.01));
      }
    });
  });

  group('MoonRating', () {
    Future<void> pumpRating(
      WidgetTester tester,
      int? Function() get,
      void Function(int?) set,
    ) async {
      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) => MaterialApp(
            theme: ThemeData(
              brightness: Brightness.dark,
              extensions: const [AppPalette.midnight],
            ),
            home: Scaffold(
              body: Center(
                child: MoonRating(
                  value: get(),
                  onChanged: (v) => setState(() => set(v)),
                ),
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('sem resposta mostra a pergunta', (tester) async {
      await pumpRating(tester, () => null, (_) {});
      expect(find.text('Como foi a noite?'), findsOneWidget);
    });

    testWidgets('tocar numa lua escolhe a nota e mostra o rótulo',
        (tester) async {
      int? value;
      await pumpRating(tester, () => value, (v) => value = v);

      await tester.tap(find.byKey(const ValueKey('moon-5')));
      await tester.pumpAndSettle();
      expect(value, 5);
      expect(find.text('Ótima'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('moon-2')));
      await tester.pumpAndSettle();
      expect(value, 2);
      expect(find.text('Ruim'), findsOneWidget);
    });

    testWidgets('tocar na nota escolhida limpa a resposta', (tester) async {
      int? value = 4;
      await pumpRating(tester, () => value, (v) => value = v);
      expect(find.text('Boa'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('moon-4')));
      await tester.pumpAndSettle();
      expect(value, isNull);
      expect(find.text('Como foi a noite?'), findsOneWidget);
    });

    testWidgets('cada lua tem rótulo falado', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpRating(tester, () => null, (_) {});
      expect(
        find.bySemanticsLabel('Qualidade 4 de 5: Boa'),
        findsOneWidget,
      );
      handle.dispose();
    });
  });
}
