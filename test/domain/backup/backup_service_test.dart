import 'package:eepy_moon/data/memory/in_memory_repositories.dart';
import 'package:eepy_moon/domain/backup/backup_file.dart';
import 'package:eepy_moon/domain/backup/backup_service.dart';
import 'package:eepy_moon/domain/entities/app_settings.dart';
import 'package:eepy_moon/domain/entities/tag.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/backup_fixtures.dart';
import '../../support/fixtures.dart';

final _now = DateTime.utc(2026, 12, 25, 12);

class _Device {
  _Device() : sleep = InMemorySleepRepository(), settings = InMemorySettingsRepository() {
    service = BackupService(sleep, settings);
  }

  final InMemorySleepRepository sleep;
  final InMemorySettingsRepository settings;
  late final BackupService service;
}

Future<_Device> _populated() async {
  final d = _Device();
  await d.sleep.saveTag(tagOf('cafe', 'café', position: 0));
  await d.sleep.saveTag(tagOf('barulho', 'barulho', kind: TagKind.duringNight));
  await d.sleep.saveNight(night(10, '23:30', '07:00', quality: 4, tags: ['cafe']));
  await d.sleep.saveNight(night(11, '00:20', '06:45', tags: ['barulho']));
  await d.sleep.saveNap(nap(10, '14:00', '14:30'));
  await d.settings.save(AppSettings(sleepGoalMinutes: 480, themePreset: 'amethyst'));
  return d;
}

void main() {
  test('nome do arquivo leva a data', () {
    expect(
      BackupService.fileNameFor(DateTime.utc(2026, 3, 7)),
      'eepy-moon-backup-2026-03-07.json',
    );
  });

  test('aparelho novo restaura tudo o que foi exportado', () async {
    final old = await _populated();
    final raw = BackupCodec.encode(
      await old.service.export(now: _now, appVersion: '1.0.0'),
    );

    final fresh = _Device();
    final plan = await fresh.service.plan(BackupCodec.decode(raw));
    await fresh.service.apply(plan, now: _now, restoreSettings: true);

    final nights = await fresh.sleep.nights();
    expect(nights.map((n) => n.id), ['n10', 'n11']);
    expect(nights.first.qualityRating, 4);
    expect(nights.first.tagIds, ['cafe']);
    expect(nights.last.tagIds, ['barulho']);
    expect((await fresh.sleep.naps()).single.id, 'p10');
    expect((await fresh.sleep.tags()).map((t) => t.name).toSet(), {'café', 'barulho'});
    final s = await fresh.settings.load();
    expect(s.sleepGoalMinutes, 480);
    expect(s.themePreset, 'amethyst');
  });

  test('sem restoreSettings as configurações do aparelho ficam como estão', () async {
    final old = await _populated();
    final raw = BackupCodec.encode(
      await old.service.export(now: _now, appVersion: '1.0.0'),
    );
    final fresh = _Device();
    await fresh.settings.save(AppSettings(sleepGoalMinutes: 360));

    final plan = await fresh.service.plan(BackupCodec.decode(raw));
    await fresh.service.apply(plan, now: _now);

    expect((await fresh.settings.load()).sleepGoalMinutes, 360);
    expect(await fresh.sleep.nights(), hasLength(2));
  });

  test('restaurar configurações preserva a data do último backup do aparelho', () async {
    final old = await _populated();
    final raw = BackupCodec.encode(
      await old.service.export(now: _now, appVersion: '1.0.0'),
    );
    final fresh = _Device();
    await fresh.settings.save(AppSettings(lastBackupAt: DateTime.utc(2026, 12, 1)));

    final plan = await fresh.service.plan(BackupCodec.decode(raw));
    await fresh.service.apply(plan, now: _now, restoreSettings: true);

    final s = await fresh.settings.load();
    expect(s.sleepGoalMinutes, 480);
    expect(s.lastBackupAt, DateTime.utc(2026, 12, 1));
  });

  test('importar o mesmo arquivo duas vezes não duplica nem muda nada', () async {
    final old = await _populated();
    final raw = BackupCodec.encode(
      await old.service.export(now: _now, appVersion: '1.0.0'),
    );
    final fresh = _Device();
    await fresh.service.apply(
      await fresh.service.plan(BackupCodec.decode(raw)),
      now: _now,
    );

    final again = await fresh.service.plan(BackupCodec.decode(raw));
    expect(again.isEmpty, isTrue);
    await fresh.service.apply(again, now: _now);
    expect(await fresh.sleep.nights(), hasLength(2));
    expect(await fresh.sleep.tags(), hasLength(2));
  });

  test('mesclar: junta o que há no aparelho com o do arquivo', () async {
    final old = await _populated();
    final raw = BackupCodec.encode(
      await old.service.export(now: _now, appVersion: '1.0.0'),
    );

    final device = _Device();
    await device.sleep.saveTag(tagOf('minha', 'café')); // mesmo nome, outro id
    await device.sleep.saveNight(night(20, '23:00', '07:00')); // só aqui
    await device.sleep.saveNight(
      stamped(night(10, '22:00', '06:00', id: 'outra-do-dia-10'), newer),
    ); // mesmo dia do arquivo, mais nova aqui

    final plan = await device.service.plan(BackupCodec.decode(raw));
    await device.service.apply(plan, now: _now);

    final nights = await device.sleep.nights();
    expect(nights.map((n) => n.id).toSet(), {'n11', 'n20', 'outra-do-dia-10'});
    // 'café' do arquivo se fundiu com a do aparelho; a noite do arquivo que
    // usava café perdeu o dia 10 para a mais nova daqui, a de 11 entrou.
    expect((await device.sleep.tags()).where((t) => t.name == 'café'), hasLength(1));
  });

  test('exportar traz só o que está ativo', () async {
    final d = await _populated();
    await d.sleep.deleteNight('n11', _now);
    final file = await d.service.export(now: _now, appVersion: '1');
    expect(file.nights.map((n) => n.id), ['n10']);
  });

  test('markExported grava a data e mantém o resto das configurações', () async {
    final d = _Device();
    await d.settings.save(AppSettings(sleepGoalMinutes: 450));
    await d.service.markExported(_now);
    final s = await d.settings.load();
    expect(s.lastBackupAt, _now);
    expect(s.sleepGoalMinutes, 450);
  });
}
