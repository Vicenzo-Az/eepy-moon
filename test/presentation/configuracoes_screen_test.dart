import 'package:eepy_moon/app/providers.dart';
import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/data/memory/fake_reminder_scheduler.dart';
import 'package:eepy_moon/domain/entities/app_settings.dart';
import 'package:eepy_moon/domain/reminders/reminder_scheduler.dart';
import 'package:eepy_moon/presentation/configuracoes/configuracoes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_app.dart';

Future<InMemorySettingsRepository> pumpConfig(
  WidgetTester tester, {
  AppSettings? initial,
  ReminderScheduler? scheduler,
}) async {
  tester.view.physicalSize = const Size(1080, 6000);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  final repo = InMemorySettingsRepository();
  if (initial != null) await repo.save(initial);
  await tester.pumpWidget(
    testApp(
      overrides: [
        sleepRepositoryProvider.overrideWithValue(InMemorySleepRepository()),
        settingsRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(testClock),
        if (scheduler != null)
          reminderSchedulerProvider.overrideWithValue(scheduler),
      ],
      home: const ConfiguracoesScreen(),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  setUpAll(useTestFonts);

  testWidgets('mostra os valores padrão', (tester) async {
    await pumpConfig(tester);
    expect(find.text('7h 00min'), findsOneWidget);
    expect(find.text('Meia-noite'), findsOneWidget);
    expect(find.text('14 dias'), findsOneWidget);
    expect(find.text('Exportar backup'), findsOneWidget);
    expect(find.text('Importar backup'), findsOneWidget);
    expect(find.text('Último backup: nunca.'), findsOneWidget);
    // lembretes desligados: sem campo de horário
    expect(find.byIcon(Icons.schedule), findsNothing);
  });

  testWidgets('escolher um tema salva na hora', (tester) async {
    final repo = await pumpConfig(tester);
    await tester.tap(find.text('Ametista'));
    await tester.pumpAndSettle();
    expect((await repo.load()).themePreset, 'amethyst');
  });

  testWidgets('meta sobe e desce de 15 em 15 minutos', (tester) async {
    final repo = await pumpConfig(tester);
    await tester.tap(find.byTooltip('Aumentar meta'));
    await tester.pumpAndSettle();
    expect(find.text('7h 15min'), findsOneWidget);
    expect((await repo.load()).sleepGoalMinutes, 435);

    // Um toque por vez: a tela precisa reconstruir com o valor salvo.
    await tester.tap(find.byTooltip('Diminuir meta'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Diminuir meta'));
    await tester.pumpAndSettle();
    expect((await repo.load()).sleepGoalMinutes, 405);
  });

  testWidgets('meta trava nos limites de 4h e 12h', (tester) async {
    await pumpConfig(tester, initial: AppSettings(sleepGoalMinutes: 240));
    IconButton btn(String tip) =>
        tester.widget<IconButton>(find.widgetWithIcon(
            IconButton, tip == 'down' ? Icons.remove_rounded : Icons.add_rounded));
    expect(btn('down').onPressed, isNull);
    expect(btn('up').onPressed, isNotNull);
  });

  testWidgets('trocar a janela do SRI para 28 dias', (tester) async {
    final repo = await pumpConfig(tester);
    await tester.tap(find.text('28 dias'));
    await tester.pumpAndSettle();
    expect((await repo.load()).sriWindowDays, 28);
  });

  testWidgets('ligar um lembrete salva e mostra o horário', (tester) async {
    final repo = await pumpConfig(tester);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    final s = await repo.load();
    expect(s.bedtimeReminderEnabled, isTrue);
    expect(s.logReminderEnabled, isFalse);
    expect(find.text('22:00'), findsOneWidget);
  });

  testWidgets('cada mudança preserva as outras configurações', (tester) async {
    final repo = await pumpConfig(
      tester,
      initial: AppSettings(sleepGoalMinutes: 480, sriWindowDays: 28),
    );
    await tester.tap(find.text('Eclipse'));
    await tester.pumpAndSettle();
    final s = await repo.load();
    expect(s.themePreset, 'eclipse');
    expect(s.sleepGoalMinutes, 480);
    expect(s.sriWindowDays, 28);
  });

  testWidgets('ligar lembrete pede permissão e salva quando concedida',
      (tester) async {
    final scheduler = FakeReminderScheduler();
    final repo = await pumpConfig(tester, scheduler: scheduler);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(scheduler.permissionRequests, 1);
    expect((await repo.load()).bedtimeReminderEnabled, isTrue);
  });

  testWidgets('permissão negada: lembrete continua desligado e avisa',
      (tester) async {
    final scheduler = FakeReminderScheduler(permissionGranted: false);
    final repo = await pumpConfig(tester, scheduler: scheduler);
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect((await repo.load()).bedtimeReminderEnabled, isFalse);
    expect(find.textContaining('Sem permissão'), findsOneWidget);
  });
}
