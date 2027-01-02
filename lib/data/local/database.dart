import 'package:drift/drift.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [SleepEntries, NapEntries, Tags, SleepEntryTags, AppSettingsTable],
)
class AppDatabase extends _$AppDatabase {
  /// [seedDefaultTags]: na criação do banco, insere as etiquetas iniciais.
  /// Só o app liga isto; os testes de repositório começam com o banco vazio.
  AppDatabase(super.executor, {this.seedDefaultTags = false});

  final bool seedDefaultTags;

  /// (id, nome, família). As da noite também entram na migração v1 → v2, para
  /// quem já tinha o app.
  static const List<(String, String, String)> defaultTags = [
    ('tag-cafeina', 'Cafeína', 'before'),
    ('tag-alcool', 'Álcool', 'before'),
    ('tag-tela', 'Tela antes de dormir', 'before'),
    ('tag-exercicio', 'Exercício físico', 'before'),
    ('tag-estresse', 'Estresse', 'before'),
    ('tag-relaxamento', 'Relaxamento', 'before'),
    ('tag-preocupacoes', 'Preocupações', 'before'),
    ('tag-barulho', 'Barulho', 'during'),
    ('tag-calor', 'Calor', 'during'),
    ('tag-frio', 'Frio', 'during'),
    ('tag-acordar', 'Acordar no meio', 'during'),
  ];

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // Regra do MVP no próprio banco: no máximo uma noite ativa por dia
          // de acordar. Índice parcial, então noites apagadas não bloqueiam.
          await customStatement(
            'CREATE UNIQUE INDEX uq_sleep_entries_active_log_date '
            'ON sleep_entries (log_date) WHERE is_deleted = 0',
          );
          await customStatement(
            'CREATE INDEX ix_nap_entries_log_date ON nap_entries (log_date)',
          );
          if (seedDefaultTags) {
            final now = DateTime.now().toUtc();
            final next = <String, int>{};
            for (final (id, name, kind) in defaultTags) {
              final pos = next[kind] = (next[kind] ?? -1) + 1;
              await into(tags).insert(
                TagsCompanion.insert(
                  id: id,
                  name: name,
                  updatedAt: now,
                  kind: Value(kind),
                  position: Value(pos),
                ),
              );
            }
          }
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            // v2: famílias de etiqueta. As existentes ficam em "antes de
            // dormir" (valor padrão da coluna).
            await m.addColumn(tags, tags.kind);
            if (seedDefaultTags) {
              final now = DateTime.now().toUtc();
              for (final (id, name, kind) in defaultTags.where(
                (t) => t.$3 == 'during',
              )) {
                await into(tags).insert(
                  TagsCompanion.insert(
                    id: id,
                    name: name,
                    updatedAt: now,
                    kind: Value(kind),
                  ),
                  mode: InsertMode.insertOrIgnore,
                );
              }
            }
          }
          if (from < 3) {
            // v3: ordem manual. Quem já tinha etiquetas começa na ordem
            // alfabética (a que a lista mostrava até aqui), por família.
            await m.addColumn(tags, tags.position);
            await customStatement(
              'UPDATE tags SET position = ('
              'SELECT COUNT(*) FROM tags t2 WHERE t2.kind = tags.kind AND '
              '(t2.name < tags.name OR (t2.name = tags.name AND t2.id < tags.id)))',
            );
          }
          if (from < 4) {
            // v4: data do último backup exportado (anula = nunca).
            await m.addColumn(appSettingsTable, appSettingsTable.lastBackupAt);
          }
        },
      );
}
