import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/domain/backup/backup_file.dart';
import 'package:eepy_moon/domain/backup/backup_file_gateway.dart';
import 'package:eepy_moon/domain/entities/app_settings.dart';
import 'package:eepy_moon/presentation/backup/backup_card.dart';
import 'package:eepy_moon/presentation/configuracoes/configuracoes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/backup_fixtures.dart';
import '../support/fixtures.dart';
import '../support/test_app.dart';

class FakeBackupGateway implements BackupFileGateway {
  final shared = <({String fileName, String content})>[];
  bool shareCompletes = true;
  String? toPick;
  Object? pickError;

  @override
  Future<bool> share({required String fileName, required String content}) async {
    if (!shareCompletes) return false;
    shared.add((fileName: fileName, content: content));
    return true;
  }

  @override
  Future<String?> pick() async {
    if (pickError != null) throw pickError!;
    return toPick;
  }
}

class _Rig {
  _Rig(this.sleep, this.settings, this.gateway);

  final InMemorySleepRepository sleep;
  final InMemorySettingsRepository settings;
  final FakeBackupGateway gateway;
}

Future<_Rig> _pump(
  WidgetTester tester, {
  AppSettings? initialSettings,
}) async {
  tester.view.physicalSize = const Size(1080, 8000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final sleep = InMemorySleepRepository();
  final settings = InMemorySettingsRepository();
  if (initialSettings != null) await settings.save(initialSettings);
  final gateway = FakeBackupGateway();
  await tester.pumpWidget(
    testApp(
      overrides: [
        sleepRepositoryProvider.overrideWithValue(sleep),
        settingsRepositoryProvider.overrideWithValue(settings),
        backupGatewayProvider.overrideWithValue(gateway),
        clockProvider.overrideWithValue(testClock),
      ],
      home: const ConfiguracoesScreen(),
    ),
  );
  await tester.pumpAndSettle();
  return _Rig(sleep, settings, gateway);
}

String _backupOf({bool withSettings = true, int nights = 2}) =>
    BackupCodec.encode(
      BackupFile(
        exportedAt: DateTime.utc(2026, 12, 20, 14, 32),
        appVersion: '1.0.0',
        tags: [tagOf('cafe', 'café')],
        nights: [
          for (var i = 1; i <= nights; i++)
            night(i, '23:00', '07:00', tags: i == 1 ? ['cafe'] : const []),
        ],
        naps: const [],
        settings:
            withSettings ? AppSettings(sleepGoalMinutes: 480, themePreset: 'amethyst') : null,
      ),
    );

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(ValueKey(key)));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(useTestFonts);

  test('lastBackupLabel', () {
    final now = DateTime.utc(2026, 12, 25, 12);
    expect(lastBackupLabel(null, now), 'Último backup: nunca.');
    expect(lastBackupLabel(now.subtract(const Duration(hours: 3)), now),
        'Último backup: hoje.');
    expect(lastBackupLabel(now.subtract(const Duration(days: 1)), now),
        'Último backup: ontem.');
    expect(lastBackupLabel(now.subtract(const Duration(days: 12)), now),
        'Último backup: há 12 dias.');
  });

  group('exportar', () {
    testWidgets('compartilha o arquivo e anota a data', (tester) async {
      final rig = await _pump(tester);
      await rig.sleep.saveNight(night(10, '23:00', '07:00'));

      await _tap(tester, 'backup-export');

      expect(rig.gateway.shared, hasLength(1));
      expect(rig.gateway.shared.single.fileName, 'eepy-moon-backup-2026-10-12.json');
      final decoded = BackupCodec.decode(rig.gateway.shared.single.content);
      expect(decoded.nights.map((n) => n.id), ['n10']);

      expect((await rig.settings.load()).lastBackupAt, testClock.now());
      expect(find.text('Último backup: hoje.'), findsOneWidget);
      expect(find.textContaining('Backup exportado'), findsOneWidget);
    });

    testWidgets('fechar o compartilhar sem destino não conta como backup',
        (tester) async {
      final rig = await _pump(tester);
      rig.gateway.shareCompletes = false;

      await _tap(tester, 'backup-export');

      expect((await rig.settings.load()).lastBackupAt, isNull);
      expect(find.text('Último backup: nunca.'), findsOneWidget);
      expect(find.textContaining('Backup exportado'), findsNothing);
    });
  });

  group('importar', () {
    testWidgets('mostra o que vai acontecer e só grava depois de confirmar',
        (tester) async {
      final rig = await _pump(tester);
      rig.gateway.toPick = _backupOf();

      await _tap(tester, 'backup-import');

      expect(find.text('Importar este backup?'), findsOneWidget);
      expect(find.text('Noites: 2 novas.'), findsOneWidget);
      expect(find.text('Sonecas: nenhuma no arquivo.'), findsOneWidget);
      expect(find.text('Etiquetas: 1 nova.'), findsOneWidget);
      expect(find.textContaining('Nada que está no aparelho é apagado'), findsOneWidget);
      // ainda não gravou
      expect(await rig.sleep.nights(), isEmpty);

      await _tap(tester, 'import-confirm');

      expect((await rig.sleep.nights()).map((n) => n.id), ['n1', 'n2']);
      expect((await rig.sleep.nights()).first.tagIds, ['cafe']);
      expect(find.textContaining('Importação concluída: 2 noites, 1 etiqueta.'), findsOneWidget);
    });

    testWidgets('cancelar não grava nada', (tester) async {
      final rig = await _pump(tester);
      rig.gateway.toPick = _backupOf();

      await _tap(tester, 'backup-import');
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(await rig.sleep.nights(), isEmpty);
      expect(await rig.sleep.tags(), isEmpty);
    });

    testWidgets('escolher e fechar o seletor sem arquivo não faz nada',
        (tester) async {
      final rig = await _pump(tester);
      rig.gateway.toPick = null;

      await _tap(tester, 'backup-import');

      expect(find.text('Importar este backup?'), findsNothing);
      expect(await rig.sleep.nights(), isEmpty);
    });

    testWidgets('arquivo que não é backup: explica e não grava', (tester) async {
      final rig = await _pump(tester);
      rig.gateway.toPick = 'qualquer coisa';

      await _tap(tester, 'backup-import');

      expect(find.text('Não foi possível importar'), findsOneWidget);
      expect(find.text('Esse arquivo não é um backup do Eepy Moon.'), findsOneWidget);
      await tester.tap(find.text('Ok'));
      await tester.pumpAndSettle();
      expect(await rig.sleep.nights(), isEmpty);
    });

    testWidgets('erro ao abrir o arquivo vira aviso', (tester) async {
      final rig = await _pump(tester);
      rig.gateway.pickError = StateError('sem permissão');

      await _tap(tester, 'backup-import');

      expect(find.text('Não foi possível abrir o arquivo.'), findsOneWidget);
    });

    testWidgets('tudo já no aparelho (sem configurações): "nada para importar"',
        (tester) async {
      final rig = await _pump(tester);
      rig.gateway.toPick = _backupOf(withSettings: false);
      await _tap(tester, 'backup-import');
      await _tap(tester, 'import-confirm');
      expect(await rig.sleep.nights(), hasLength(2));

      await _tap(tester, 'backup-import');

      expect(find.text('Nada para importar'), findsOneWidget);
    });

    testWidgets('configurações só mudam se a pessoa ligar a opção', (tester) async {
      final rig = await _pump(tester);
      rig.gateway.toPick = _backupOf();

      await _tap(tester, 'backup-import');
      await _tap(tester, 'import-confirm');
      expect((await rig.settings.load()).sleepGoalMinutes, AppSettings.defaultGoalMinutes);
      expect((await rig.settings.load()).themePreset, 'midnight');

      // de novo, agora com a opção ligada
      await _tap(tester, 'backup-import');
      await _tap(tester, 'import-restore-settings');
      await _tap(tester, 'import-confirm');
      final s = await rig.settings.load();
      expect(s.sleepGoalMinutes, 480);
      expect(s.themePreset, 'amethyst');
    });

    testWidgets('noite já existente e mais nova no aparelho é mantida', (tester) async {
      final rig = await _pump(tester);
      await rig.sleep.saveTag(tagOf('cafe', 'café'));
      await rig.sleep.saveNight(stamped(night(1, '22:00', '06:00'), newer));
      rig.gateway.toPick = _backupOf(nights: 2, withSettings: false);

      await _tap(tester, 'backup-import');

      expect(
        find.textContaining('1 mantida como está (a versão do aparelho é mais recente)'),
        findsOneWidget,
      );
    });
  });
}
