# Eepy Moon

Tokens do design system, domínio (SRI, analytics, entidades), repositórios
abstratos, persistência local (Drift) e as telas de Registro, Home, Histórico, Configurações e Gráfico mensal. Etapa 5, passos 1–4f.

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

## Decisões da Home
- **SRI e Eficiência usam a mesma janela** das Configurações (14 ou 28 dias; padrão 14). O rótulo
  mostra a janela. Eficiência = **média** das noites da janela, não só a última.
- SRI sem dados suficientes mostra "—" e "Faltam N noites" (precisa de 7 seguidas), nunca zero.
- Última noite = a mais recente até hoje, com diferença para a meta. Sem registros: mensagem vazia.
- Gráfico de 7 dias: só referência visual (sem eixo numérico), linha tracejada da meta, dia sem
  registro = toco discreto (nunca barra zero), sonecas em contorno. O toque no gráfico ainda mostra
  "em breve" (o gráfico mensal é o passo seguinte). Descrição falada para leitor de tela.
- Cálculo em `presentation/home/home_summary.dart` (função pura, testada sem widget).
- "Hoje" é lido ao montar a tela; não atualiza sozinho à meia-noite com o app aberto.
- Navegação (Histórico/Configurações) entra junto com essas telas.

## Decisões do Histórico
- Navegação principal: barra inferior (Início / Histórico), cada aba mantém seu estado. Configurações
  entra como terceira aba com a tela.
- Mês navegável com ‹ ›; não avança além do mês atual. Mês sem noites mostra estado vazio com
  "Registrar noite".
- Semanas de segunda a domingo, mais recente primeiro; a média da semana conta só as noites do mês
  mostrado. Resumo do mês: sono médio, eficiência média e noites na meta.
- Um card expandido por vez. Excluir pede confirmação dentro do próprio card e oferece "Desfazer"
  (restaura; se o dia foi ocupado nesse meio tempo, avisa). Editar abre o Registro da noite.
- Sonecas aparecem só como informação no detalhe do dia (soma); editar/excluir sonecas fica para depois.
- Cálculo em `presentation/historico/history_model.dart` (função pura, testada sem widget).

## Decisões das Configurações
- Tudo salva na hora (sem botão "Salvar"); trocar de tema é imediato (o app observa as configurações).
- Meta: botões − / + de 15 em 15 min, de 4h a 12h (limites do domínio). Janela do SRI: 14 ou 28 dias.
- Lembretes: o liga/desliga e o horário já são gravados, mas **nenhuma notificação dispara ainda** —
  isso entra na etapa de lembretes locais (a tela avisa o usuário). Backup: "Em breve".
- Terceira aba da barra inferior, rotulada "Ajustes" (cabe melhor que "Configurações").

## Decisões das Análises (gráfico mensal e comparação)
- Aba própria na barra inferior ("Análises"); tocar no gráfico de 7 dias da Home leva a ela. A aba
  ativa fica em `shellTabProvider`.
- Uma barra por dia do mês, eixo Y em horas, linha tracejada da meta, sonecas em contorno (com
  interruptor "Mostrar sonecas"). Sem barra de rolagem.
- Dia escolhido tocando ou **arrastando o dedo**, ou pelos ‹ › de 48dp. Abre em hoje (mês atual) ou no
  último dia com registro. Acessível como "slider".
- **Comparação detalhada (como no mockup):** seletor de mês principal e de comparação (lista de meses
  com a contagem de noites; o mês já usado no outro seletor fica bloqueado); o outro mês é desenhado
  por trás, na mesma escala, alinhado pelo dia do mês; leitura do dia com uma linha por mês e
  "Diferença"; tabela **Média de sono / Eficiência / Noites na meta / SRI** com colunas dos dois meses
  e "Dif." (↑ em destaque, ↓ discreta; pp = pontos percentuais). A diferença é calculada sobre os
  números já arredondados que o usuário lê.
- SRI do mês: só com 7 noites seguidas; senão "--".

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
