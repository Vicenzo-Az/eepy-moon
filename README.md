# Eepy Moon

Tokens do design system, domínio (SRI, analytics, entidades), repositórios
abstratos, persistência local (Drift) e a tela de Registro. Etapa 5, passos 1–4a.

## Rodar
```
flutter create eepy_moon          # projeto limpo (android/ios)
# copie para dentro dele: lib/ test/ tools/ pubspec.yaml analysis_options.yaml
rm test/widget_test.dart
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # gera lib/data/local/database.g.dart
flutter test
```
Sem o `build_runner`, só `test/data/drift_repository_test.dart` não compila; o resto roda.
Os testes do Drift usam SQLite nativo na máquina (macOS: já tem; Linux: `libsqlite3-dev`;
Windows: `sqlite3.dll` no PATH).

## Estrutura
- `lib/app/`: raiz do app e providers (Riverpod). Repositórios, relógio e gerador de ids são injetados.
- `lib/presentation/`: `format.dart`, `widgets/` (MoonRating, TagChip, campos, abas) e `registro/`.
- Testes de widget usam `test/support/test_app.dart` (relógio fixo, repositórios em memória,
  fonte do sistema no lugar do google_fonts).

## Arquitetura (resumo)
- `domain/`: entidades, regras, `SriCalculator`, `SleepAnalytics` e as portas
  `SleepRepository` / `SettingsRepository`. Dart puro.
- `data/local/`: schema Drift. `data/repositories/`: implementações Drift.
  `data/memory/`: fakes em memória (testes de widget e pré-visualização).
- Um sync em nuvem futuro é outra implementação (ou decorador) das mesmas portas.

## Decisões da tela de Registro
- Fora do mockup: campo **"Dia em que acordou"** (necessário para registrar noite esquecida e para a
  regra de um registro por dia) e botão **"Nova"** etiqueta. Quem tenta registrar um dia já ocupado
  é levado a editar o registro existente.
- Latência vai até **180 min** (o mockup parava em 90; quem tem insônia passa disso).
- Horário de deitar/acordar: a data é inferida (deitar depois de acordar no relógio = véspera).
  Mais de 16h na cama pede para conferir os horários.
- Tocar na lua já escolhida limpa a qualidade (opcional).
- Etiquetas iniciais (cafeína, treino, tela antes de dormir, estresse) entram na criação do banco.

## Decisões do passo 3
- **Um registro de noite por dia de acordar** (MVP). Garantido em dois níveis:
  o repositório lança `DuplicateNightException` (a UI abre o registro existente)
  e o banco tem índice único parcial (`log_date` onde `is_deleted = 0`).
- **Hora flutuante:** horários são a hora de parede, gravada como UTC com os
  mesmos componentes (`domain/wall_clock.dart`). Viajar de fuso não reescreve o
  histórico. A UI deve criar DateTimes com `toWallClock`/`wallClockNow`.
  `updated_at` é a exceção: instante real, para o sync.
- Exclusão lógica; consultas nunca devolvem apagados. Sem chaves estrangeiras
  (o sync pode trazer linhas fora de ordem); órfãos são ignorados na leitura.
- Mesma suíte de contrato (`test/data/*_contract.dart`) roda contra o fake e o Drift.

## Validação do SRI
`python3 tools/sri_reference.py` — implementação independente com os mesmos cenários dos testes.

## Limitações conhecidas
- SRI original: -100..100; a UI mostra 0..100 (`displayScore`).
- Quem dorme atravessando o meio-dia pode ter a primeira janela subestimada.
- Horário de verão não é tratado (o Brasil não tem desde 2019).
- Apagar uma etiqueta não reemite `watchNights` (observe `watchTags`).
- google_fonts baixa a fonte em runtime; embutir Plus Jakarta Sans para uso offline.
