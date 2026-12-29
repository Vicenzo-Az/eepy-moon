# Decisões de design e implementação

Notas detalhadas por funcionalidade, mantidas desde o início do projeto. Visão geral no [README](../README.md).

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
- Lembretes: liga/desliga e horário gravados e agendados como notificação local (ver "Lembretes locais").
  Backup: ver "Backup, Sobre e Privacidade".
- Terceira aba da barra inferior, rotulada "Ajustes" (cabe melhor que "Configurações").

## Decisões das Análises (gráfico mensal e comparação)
- Aba própria na barra inferior ("Análises"); tocar no gráfico de 7 dias da Home leva a ela. A aba
  ativa fica em `shellTabProvider`.
- Uma barra por dia do mês, eixo Y em horas, linha tracejada da meta, sonecas em contorno (com
  interruptor "Mostrar sonecas"). Sem barra de rolagem.
- Dia escolhido tocando ou **arrastando o dedo**, ou pelos ‹ › de 48dp. Abre em hoje (mês atual) ou no
  último dia com registro. Acessível como "slider".
- **Comparação detalhada:** interruptor "Comparar com outro mês" no topo; dois **chips** de mesmo
  tamanho (mês + nº de noites). O chip abre uma **folha com navegação por ano** (‹ 2026 ›) e grade de
  12 meses, cada um com a contagem de noites: escala para qualquer histórico (só crescem os anos, que
  se percorrem com as setas; o limite é o ano do registro mais antigo). Meses futuros e o mês do outro
  chip ficam bloqueados.
- Gráfico em um cartão (interruptor de sonecas no cabeçalho, legenda da meta e da soneca); o **dia
  escolhido** tem cartão próprio (‹ título › + valor grande). Na comparação, um bloco por mês, **iguais
  em largura e altura**, com a diferença embaixo. O outro mês é desenhado por trás, na mesma escala, alinhado pelo dia do mês; leitura do dia com uma linha por mês e
  "Diferença"; tabela **Média de sono / Eficiência / Noites na meta / SRI** com colunas dos dois meses
  e "Dif." (↑ em destaque, ↓ discreta; diferenças de eficiência e metas em %). A diferença é calculada sobre os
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

## Lembretes locais

- Porta `ReminderScheduler` (domínio) + `syncReminders(settings, scheduler)`: liga agenda, desliga cancela. Só o `LocalNotificationsScheduler` conhece o plugin `flutter_local_notifications`.
- Horário é hora de parede; a próxima ocorrência vira instante UTC e repete por horário (`DateTimeComponents.time`), sem precisar do nome do fuso. O app reagenda a cada abertura, então mudança de fuso se corrige na próxima abertura.
- Agendamento aproximado (`inexactAllowWhileIdle`): não exige permissão de alarme exato; pode atrasar alguns minutos.
- Ao ligar um lembrete, pede permissão; se negada, o lembrete fica desligado e aparece um aviso.
- `reminderSyncProvider` só reagenda quando um dos 4 campos de lembrete muda.

### Configuração manual das plataformas

Android (`android/app/build.gradle(.kts)`): `compileOptions { sourceCompatibility = JavaVersion.VERSION_17; targetCompatibility = JavaVersion.VERSION_17; isCoreLibraryDesugaringEnabled = true }`, `kotlinOptions { jvmTarget = "17" }` e `dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }`.

`AndroidManifest.xml`: permissões `POST_NOTIFICATIONS` e `RECEIVE_BOOT_COMPLETED`; dentro de `<application>` os receivers `com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver` e `ScheduledNotificationBootReceiver` (este com intent-filter `BOOT_COMPLETED`, `exported="false"` no primeiro). Conferir o exemplo na documentação da versão instalada.

iOS (`AppDelegate`): `UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate`.

## Acessibilidade

- Controles que usam `Semantics(excludeSemantics: true)` declaram `onTap` no próprio nó (senão o TalkBack lê o rótulo, mas não ativa o controle). `test/presentation/a11y_test.dart` verifica isso e as guidelines de alvo de toque (48dp) e de rótulo.
- Contraste de todos os presets: `test/core/theme/palette_contrast_test.dart`.
- Animações respeitam "remover animações" do sistema (`MediaQuery.disableAnimationsOf`).
- Verificação manual recomendada: TalkBack ligado percorrendo as 4 abas e o Registro; Configurações do sistema → tamanho da fonte no máximo e "tamanho de exibição" grande (os testes automáticos não cobrem isso: a fonte de teste, Ahem, é larga demais para um teste de escala ser confiável).

## Fonte embutida

Plus Jakarta Sans (Regular 400, Medium 500, SemiBold 600 e Bold 700; licença OFL; o app só usa 400 e 500, os outros dois evitam erro caso um widget do Material peça negrito) está em `assets/google_fonts/`, declarada no `pubspec.yaml`. O `google_fonts` usa esses arquivos pelo nome (`PlusJakartaSans-Regular.ttf`, `-Medium.ttf`) e `allowRuntimeFetching = false` no `main` impede download. Se um dia algum texto usar outro peso (ex.: 300), adicione o arquivo correspondente, senão o app dará erro nesse texto em vez de baixar a fonte.

## Ícone e splash

Gerados a partir do logo (lua + nuvem, sem o texto): `assets/icon/icon.png` (1024px, fundo #080B20, iOS e Android antigo) e `assets/icon/icon_foreground.png` (1024px, fundo transparente, lua dentro da zona segura de 66% do ícone adaptativo do Android).

    flutter pub get
    dart run flutter_launcher_icons
    dart run flutter_native_splash:create

Os dois comandos escrevem nas pastas `android/` e `ios/`. Depois, desinstale o app e rode `flutter run` de novo (o Android guarda o ícone antigo).

## Diálogos, SnackBars e seletores

Estilizados no tema (`buildTheme`), não em cada chamada: `dialogTheme`, `snackBarTheme` (flutuante, com borda `line`), `bottomSheetTheme`, `timePickerTheme`, `datePickerTheme` e `textButtonTheme` (alvo de 48dp, texto em `accent2`). Todos usam a "superfície elevada" (surface + véu branco de 3%), que sai da paleta do preset. `test/core/theme/app_theme_test.dart` confere o contraste sobre ela em todos os presets.

Splash: `assets/icon/splash_bg.png` (1290x2796, céu estrelado gerado por script, centro livre para a lua) como `background_image`, com a lua por cima. No Android 12+ o sistema só permite cor lisa + ícone, então lá a splash não tem estrelas. A splash nativa é estática: estrelas piscando exigiriam uma tela de abertura em Flutter logo depois dela.

### Céu estrelado em Flutter

Como o Android 12+ ignora a imagem de fundo da splash nativa, o céu estrelado é uma tela em Flutter (`presentation/intro/starry_intro.dart`): estrelas que piscam (laço fechado, sem salto), e a lua no centro. `IntroGate` a mantém por no mínimo 1,6 s e até as configurações carregarem, depois troca para o app com fade. A cor de fundo é a mesma da splash nativa do Android 12+ (#080B20), então a passagem de uma para a outra não aparece. Com "remover animações" ligado, o céu fica parado e a troca é imediata.

## Barra inferior

- `AppBottomBar` (`presentation/shell/app_bottom_bar.dart`): barra compacta de 60dp, borda superior de 1px (`AppPalette.line`), dois destinos de cada lado e um vão central fixo de 76dp, para os ícones aproveitarem o resto da largura.
- `RegisterFab` (`presentation/shell/register_fab.dart`): o "+" redondo (52dp) é fixo no centro da barra, 16dp acima da borda, em qualquer aba, então a barra nunca fica com vão. Na Home, uma forma da mesma cor nasce de dentro do "+" e sobe só na vertical (o topo vai antes da base, como uma gota); quando já saiu inteira da área da barra (30% da animação) começa a se espalhar até virar o botão "Registrar", na largura da página, 12dp acima do "+" (680ms, com um leve "espirro" na largura). Fora da Home é o inverso: primeiro recolhe na horizontal, ainda acima da barra, e só então desce para dentro do "+" (560ms). Um teste garante que o botão largo nunca cobre a barra, na ida e na volta. Nos destinos da barra, ondulação e hover ficam só no oval do ícone. Com "remover animações" a troca é instantânea. Leitor de tela: o "+" é "Novo registro" e o botão da Home é "Registrar".
- O `AppShell` empilha, nesta ordem: conteúdo (termina onde a barra começa), barra e botão por cima. O rodapé da Home reserva `Sizes.floatingActionReserve` para o botão expandido não cobrir conteúdo.
- O botão "Registrar" fixo no rodapé da Home foi removido (é o próprio botão flutuante).

## Logotipo

`assets/brand/eepy_moon_wordmark.svg`: vetorização da tipografia "Eepy Moon" (traçada a partir da imagem, com o gradiente lavanda aplicado como preenchimento; a estrela do "o" é um furo, então o fundo aparece). Usado no topo da Home via `flutter_svg` (altura 40dp, rótulo de acessibilidade "Eepy Moon").

## Etiquetas

- Duas famílias (`TagKind`): **antes de dormir** (o que se fez antes de deitar: café, treino, tela) e **durante a noite** (barulho, calor, acordei no meio). Separar causa de efeito é o que torna a análise por etiqueta honesta.
- Schema v2: coluna `kind` em `tags` (padrão `before`; as etiquetas que já existiam ficam em "antes de dormir"). A migração também cria as padrão da noite (barulho, calor, acordei no meio). **Depois de baixar esta versão, regenere o Drift:** `dart run build_runner build --delete-conflicting-outputs`.
- Gerenciar: lápis no cartão de etiquetas do Registro e "Gerenciar etiquetas" em Ajustes abrem o mesmo diálogo (`TagManagerDialog`): lista por família com "em N noites", editar (nome e família), apagar (confirmação com a contagem) e "Nova etiqueta". Nome repetido é recusado sem diferenciar maiúsculas. Renomear ou trocar de família não mexe nas noites já marcadas.
- Registro (`TagPicker`): dois grupos, na ordem escolhida pela pessoa, check nas marcadas, contador "N marcadas" por grupo, e "+ Nova" em cada grupo já cria na família certa e marca na noite.
- Fluxos de criar/editar/apagar ficam em `presentation/etiquetas/tag_actions.dart`, usados pelo gerenciador e pelo Registro.
- Próximo: análise por etiqueta em Análises (noites com × sem, com tamanho da amostra) e o insight da Home.

### Etiquetas: lista recolhida
No Registro, cada família mostra as 6 primeiras na ordem escolhida (mais as marcadas, sempre visíveis) e um chip "Mais N" / "Ver menos".

### Aviso de "Noite registrada"
O `AppShell` usa `extendBody` + um `bottomNavigationBar` invisível com a altura da barra (e do botão "Registrar" na Home), para que SnackBars apareçam acima da barra e não por cima dela.

### Ordem das etiquetas
Cada etiqueta tem `position` (schema v3), por família. No gerenciador (lápis do Registro e Ajustes) a pessoa arrasta pela alça (ou usa as ações de acessibilidade "Mover para cima/baixo"); `reorderTags` grava o índice de cada id. Etiqueta nova entra no fim da família; trocar de família manda para o fim da nova. A migração v2 → v3 numera as existentes em ordem alfabética. O Registro segue essa ordem (não mais o uso), então as 6 primeiras ficam visíveis e o resto em "Mais".
Depois de atualizar: `dart run build_runner build --delete-conflicting-outputs`.

### Análise por etiqueta e destaque na Home
- `TagInsights` (`domain/services/tag_insights.dart`) compara, para cada etiqueta ativa, as médias das noites **com** e **sem** ela: tempo de sono, eficiência e qualidade percebida. Só compara com no mínimo 5 noites de cada lado (qualidade: 5 noites avaliadas de cada lado). Usa todo o histórico.
- Análises: cartão "Etiquetas e sono" no fim da tela, com com/sem/diferença e, abaixo, as etiquetas que ainda não têm noites suficientes. Etiquetas de "durante a noite" mostram o aviso de que são efeito, não causa.
- Home: um cartão discreto só quando uma etiqueta de "antes de dormir" tem padrão forte: 7 noites de cada lado e diferença de pelo menos 30 min de sono, 5 pontos de eficiência ou 0,7 de qualidade. Toque abre as Análises. O texto sempre diz "em média" e "padrão, não prova de causa".

## Backup, Sobre e Privacidade

- **Backup manual (JSON)**: Ajustes → Backup. `BackupCodec` (`lib/domain/backup/backup_file.dart`) grava arquivo versionado (`format: eepy-moon-backup`, `version: 1`) com noites, sonecas e etiquetas ativas, mais as configurações. Horários de parede são gravados sem deslocamento de fuso; instantes (`updatedAt`) em UTC.
- **Importar = só mesclar** (`BackupMerge`): vence o `updatedAt` mais novo (empate mantém o local); uma noite ativa por dia; etiquetas iguais por nome (sem diferenciar maiúsculas) são fundidas; nada é apagado por não estar no arquivo; registros apagados no aparelho que estão no arquivo voltam. O plano é calculado antes de gravar e mostrado num diálogo de confirmação; restaurar configurações é opcional (desligado por padrão). A importação é idempotente.
- **Último backup**: `lastBackupAt` em `AppSettings` (schema **v4**), gravado só se a folha de compartilhamento não foi dispensada.
- Pacotes: `share_plus`, `file_selector`, `package_info_plus`. Após mudar o schema: `dart run build_runner build --delete-conflicting-outputs`.
- **Sobre / Privacidade**: `docs/politica-de-privacidade.md` é a única fonte, usada como asset no app e como página do GitHub Pages. Procedimento de publicação e da loja: `docs/RELEASE.md`.
