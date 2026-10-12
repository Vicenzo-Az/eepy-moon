# Design system — app de controle de sono

Oct 10, 2026 · @ectroluy

## Princípios

O app é calmo, escuro e direto: cada tela responde uma pergunta e o resto fica a um toque de distância.

1. **Uma pergunta por tela.** Home mostra como foi a última noite, Histórico mostra o que foi registrado, Gráfico mostra como as noites mudaram, Configurações define como o app funciona.
2. **Escuro e sem brilho agressivo.** A pessoa abre o app perto da hora de dormir, então o accent saturado fica só em ações e no dado principal.
3. **Cor não carrega significado sozinha.** O preset define a identidade; “melhor” ou “pior” aparece como seta (↑ ↓), sinal (+ −) e texto, nunca como semáforo verde e vermelho.
4. **Soneca é camada, não soma.** Aparece como versão mais clara do dado principal e fica fora do total da noite.
5. **Gesto contínuo onde o dado é denso.** Um gráfico com 31 colunas de \~7px não recebe toques isolados: arrasta-se o dedo sobre ele e há botões ‹ › de 44px para precisão.

## Cores

Cada preset troca só fundo e accent; texto, texto secundário e cor de perigo são fixos. Todas as razões abaixo foram calculadas pela fórmula WCAG 2.x (mínimo de 4,5:1 para texto e 3:1 para elementos gráficos).

**Tokens por preset**

| Token | Meia-noite | Ametista | Eclipse |
| --- | --- | --- | --- |
| `bg` | `#0B0E1A` | `#120B1A` | `#0A0C12` |
| `surface` | `#141829` | `#1D1229` | `#15171F` |
| `accent` | `#7168FF` | `#9B59B6` | `#4A5AE8` |
| `accent2` (texto e ícone em destaque) | `#8A7CFF` | `#C589E8` | `#7B88F0` |
| `onAccent` (texto sobre botão) | `#0B0E1A` | `#FFFFFF` | `#FFFFFF` |
| `onAccent` sobre `accent` | 4,69:1 | 4,67:1 | 5,36:1 |
| `accent2` sobre `surface` | 5,37:1 | 6,93:1 | 5,64:1 |
| `accent` sobre `surface` (barras) | 4,30:1 | 3,84:1 | 3,34:1 |

O `accent` do Meia-noite mudou de `#6C63FF` para `#7168FF`: o tom antigo dava 4,46:1 com texto escuro, abaixo do mínimo.

**Cores fixas e camadas de dado**

| Token | Valor | Regra |
| --- | --- | --- |
| `text` | `#E7E6F5` | 14,3 a 14,6:1 sobre `surface` |
| `muted` | `#8D8CA8` | 5,4 a 5,5:1 sobre `surface`; rótulos e apoio |
| `danger` | `#F09595` | 7,9 a 8,1:1; só para excluir |
| `line` | branco a 12% | divisores e bordas |
| `field` | branco a 5% | fundo de campos e controles segmentados |
| `moonLit` | `#C9C4FF` | parte iluminada da lua de qualidade |
| Mês de comparação | `#C9C4FF` a 45% | a 32% (mockup) dava 2,2:1; 43% já atinge 3:1 |
| Soneca | `accent` com contorno de 1px e 25% de preenchimento | só por opacidade seria 1,5 a 1,7:1; o contorno mantém 3:1 ou mais |

Nenhuma cor muda de significado entre presets: o que muda é a identidade.

## Tipografia

Plus Jakarta Sans em dois pesos (400 e 500) e sete estilos cobrem todas as telas; negrito pesado não aparece em lugar nenhum.

| Estilo | Tamanho / peso | Uso |
| --- | --- | --- |
| `display` | 28 / 500 | sono da noite na Home |
| `title` | 20 / 500 | título de tela, meta por noite |
| `value` | 15 / 500 | totais nos cards, média do mês |
| `body` | 13 / 400 e 500 | rótulos de linha, botões, campos |
| `caption` | 12 / 400 | apoio, horários, leitura do gráfico |
| `label` | 11 / 400, caixa alta, espaçamento 0,04em | cabeçalhos de seção |
| `micro` | 10 / 400 | eixos do gráfico, legendas |

Valores que mudam ao vivo (meta, leitura do gráfico, sono estimado) usam números tabulares (`FontFeature.tabularFigures()`), para o texto não balançar a cada dígito. O app respeita o tamanho de fonte do sistema; `micro` é o piso e nenhum texto fica abaixo dele.

## Espaçamento, raios e grid

Tudo cabe numa grade de 4: seis espaçamentos e três raios, em coluna única com 20 de margem lateral. Os mockups usaram 14 e 18 em alguns pontos; no código eles viram 16 e 20.

| Token | Valor (dp) | Uso |
| --- | --- | --- |
| `s4` | 4 | espaço entre texto e subtexto |
| `s8` | 8 | rótulo de seção até o card, entre chips |
| `s12` | 12 | entre itens dentro de um card |
| `s16` | 16 | padding de card, entre cards |
| `s20` | 20 | margem lateral da tela, entre título e conteúdo |
| `s28` | 28 | abaixo da área de status, antes do título da tela |
| `r8` | 8 | campos de horário |
| `r12` | 12 | botões, seletores de mês, controle segmentado |
| `r16` | 16 | cards |
| `rFull` | pill | tags, interruptores, etiqueta "Em breve" |

- **Safe area:** `SafeArea` no topo e na navegação inferior; o `s28` conta a partir do fim da área de status.
- **Alvo de toque:** mínimo de 48dp em qualquer controle, mesmo quando o desenho é menor (o botão ‹ › e o `+` da meta têm ícone de 30dp dentro de área de 48dp).
- **Rolagem:** nenhuma barra de rolagem visível; listas usam o comportamento padrão do sistema.

## Movimento

O app se move pouco e devagar, e a única animação de destaque é a lua da qualidade; todo o resto responde na hora ou em 200ms.

| Elemento | Duração | Curva | Regra |
| --- | --- | --- | --- |
| Lua de qualidade | 650ms | `easeOutCubic` | interpola a fração iluminada (0,1 / 0,3 / 0,5 / 0,75 / 1,0) e o brilho ao redor |
| Interruptor | 200ms | `easeOut` | só a posição do botão e a cor da trilha |
| Card do histórico abrindo | 200ms | `easeOut` | `AnimatedSize`; só um card aberto por vez |
| Seleção de dia no gráfico | 0ms | — | acompanha o dedo sem atraso |
| Aviso de desfazer | 5s na tela | — | some sozinho; "Desfazer" restaura o registro |

- **Reduzir movimento:** com `MediaQuery.disableAnimations` ligado, todas as durações viram 0ms e a lua troca de fase direto.
- **Vibração curta:** `HapticFeedback.selectionClick()` a cada dia novo ao arrastar sobre o gráfico, respeitando a configuração do sistema.

## Componentes

Treze componentes reutilizáveis, listados em dez linhas, cobrem as cinco telas; cada um deve virar um widget com estados e acessibilidade próprios.

| Componente | Onde aparece | Anatomia e estados |
| --- | --- | --- |
| `StatCard` | Home, resumo do Histórico | rótulo `caption`, valor `value` ou `display`; toque abre diálogo explicativo (SRI e Eficiência) |
| `SleepBarChart` | Home (7 dias), Gráfico mensal | `CustomPainter`; barra principal, mês de comparação atrás, camada de soneca, linha de meta; arrastar seleciona o dia |
| `DayScrubber` | Gráfico mensal | botões ‹ › de 48dp, título do dia e linhas de leitura por mês com diferença |
| `MoonRating` | Registro, Histórico | lua grande animada + 5 luas de escolha; no Histórico só a lua pequena, sem animação |
| `EntryCard` | Histórico | fechado: dia, total, horários, chip de soneca, lua; aberto: tempo para dormir, eficiência, tempo na cama, tags, Editar e Excluir |
| `MonthSwitcher` e `MonthChip` | Histórico, Gráfico mensal | setas com último mês desabilitado; chip abre lista só de meses com registro |
| `TagChip` | Registro, Histórico | contorno `line`; selecionado preenche com `accent` e usa `onAccent` |
| `SwitchRow` e `Segmented` | Configurações, Gráfico | interruptor 38x22; controle segmentado com `field` e opção ativa em `accent` |
| `ConfirmDelete` e `UndoSnackbar` | Histórico | confirmação em linha no próprio card; exclusão marca `is_deleted` e o desfazer limpa a marca |
| `EmptyState` | Histórico | ícone de lua, frase curta, botão "Registrar noite" |

**Estados obrigatórios em todo componente de dado:** vazio ("sem registro", nunca zero), parcial (mês com poucas noites mostra a contagem) e carregando (esqueleto da mesma forma, sem spinner).

## Acessibilidade

O app deve cumprir os mínimos do WCAG AA para contraste, ter alvos de toque de 48dp e não depender só de cor para dizer nada.

- **Contraste:** texto 4,5:1 ou mais, elementos gráficos 3:1 ou mais, medidos por preset (seção Cores). Qualquer preset novo precisa passar nas mesmas contas antes de entrar.
- **Cor não é o único sinal:** diferenças entre meses usam seta e sinal; a soneca usa contorno; o dia selecionado no gráfico usa linha e etiqueta, não só realce.
- **Leitor de tela:** o gráfico tem `Semantics` com resumo (mês, média, noites registradas) e a leitura do dia atualiza como região ao vivo; os botões ‹ › fazem o mesmo trabalho do arrastar, sem gesto.
- **Rótulos:** cada lua de qualidade tem rótulo falado ("Qualidade 4 de 5: Boa"); interruptores e campos de horário têm rótulo próprio.
- **Texto:** acompanha a escala de fonte do sistema até 200% sem cortar; layouts de card crescem em altura.

## Tokens em Flutter

Os tokens ficam num `ThemeExtension` por preset, mais constantes para espaçamento, raios e texto; trocar de tema é trocar o `AppPalette` ativo.

```dart
import 'dart:ui' show FontFeature;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.name,
    required this.bg,
    required this.surface,
    required this.accent,
    required this.accent2,
    required this.onAccent,
  });

  final String name;
  final Color bg, surface, accent, accent2, onAccent;

  // Fixas, iguais em todos os presets
  static const text = Color(0xFFE7E6F5);
  static const muted = Color(0xFF8D8CA8);
  static const danger = Color(0xFFF09595);
  static const moonLit = Color(0xFFC9C4FF);
  static const line = Color(0x1FFFFFFF);   // branco a 12%
  static const field = Color(0x0DFFFFFF);  // branco a 5%
  static const comparisonAlpha = 0.45;     // mês de comparação no gráfico

  static const midnight = AppPalette(
    name: 'Meia-noite',
    bg: Color(0xFF0B0E1A), surface: Color(0xFF141829),
    accent: Color(0xFF7168FF), accent2: Color(0xFF8A7CFF),
    onAccent: Color(0xFF0B0E1A),
  );
  static const amethyst = AppPalette(
    name: 'Ametista',
    bg: Color(0xFF120B1A), surface: Color(0xFF1D1229),
    accent: Color(0xFF9B59B6), accent2: Color(0xFFC589E8),
    onAccent: Color(0xFFFFFFFF),
  );
  static const eclipse = AppPalette(
    name: 'Eclipse',
    bg: Color(0xFF0A0C12), surface: Color(0xFF15171F),
    accent: Color(0xFF4A5AE8), accent2: Color(0xFF7B88F0),
    onAccent: Color(0xFFFFFFFF),
  );
  static const all = [midnight, amethyst, eclipse];

  @override
  AppPalette copyWith({
    String? name, Color? bg, Color? surface,
    Color? accent, Color? accent2, Color? onAccent,
  }) => AppPalette(
        name: name ?? this.name,
        bg: bg ?? this.bg,
        surface: surface ?? this.surface,
        accent: accent ?? this.accent,
        accent2: accent2 ?? this.accent2,
        onAccent: onAccent ?? this.onAccent,
      );

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      name: t < 0.5 ? name : other.name,
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accent2: Color.lerp(accent2, other.accent2, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}

abstract final class Space {
  static const s4 = 4.0, s8 = 8.0, s12 = 12.0, s16 = 16.0, s20 = 20.0, s28 = 28.0;
}

abstract final class Radii {
  static const r8 = BorderRadius.all(Radius.circular(8));
  static const r12 = BorderRadius.all(Radius.circular(12));
  static const r16 = BorderRadius.all(Radius.circular(16));
  static const full = BorderRadius.all(Radius.circular(999));
}

abstract final class AppText {
  static const _tab = [FontFeature.tabularFigures()];
  static TextStyle _s(double size, FontWeight w, {double? ls}) =>
      GoogleFonts.plusJakartaSans(
          fontSize: size, fontWeight: w, letterSpacing: ls, fontFeatures: _tab);

  static TextStyle get display => _s(28, FontWeight.w500);
  static TextStyle get title => _s(20, FontWeight.w500);
  static TextStyle get value => _s(15, FontWeight.w500);
  static TextStyle get body => _s(13, FontWeight.w400);
  static TextStyle get caption => _s(12, FontWeight.w400);
  static TextStyle get label => _s(11, FontWeight.w400, ls: 0.44); // 0,04em
  static TextStyle get micro => _s(10, FontWeight.w400);
}

ThemeData buildTheme(AppPalette p) => ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: p.bg,
      colorScheme: ColorScheme.dark(
        surface: p.surface,
        primary: p.accent,
        onPrimary: p.onAccent,
        error: AppPalette.danger,
      ),
      extensions: [p],
    );

// Uso: final p = Theme.of(context).extension<AppPalette>()!;
```

## Pendências e próximos passos

Os mockups têm sete pontos que não seguem este documento, e um deles muda o schema da Etapa 2.

| Onde | Ajuste | Motivo |
| --- | --- | --- |
| Todas as telas | `accent` do Meia-noite vira `#7168FF`; texto de botão usa `onAccent` por preset | contraste do botão era 4,46:1 |
| Todas as telas | acentuação dos textos (Péssima, Razoável, Ótima, Eficiência, Últimos 7 dias, sáb) | Home e Registro foram escritos sem acento |
| Home | `SafeArea` e `s28` no topo; exemplo "7h 20min" vira 7h 17min | com deitar 23:40, SOL de 15 min e acordar 07:12 o cálculo dá 7h 17min |
| Histórico | esconder a barra de rolagem em todos os navegadores | a regra só valia no Chrome |
| Gráfico mensal | mês de comparação a 45%; soneca com contorno; eixo de 9 para 10 (piso `micro`); botões ‹ › de 44 para 48dp | contraste, tipografia e alvo de toque |
| Todas as telas | raio de card 14 vira 16; espaçamentos de 14 e 18 viram 16 e 20 | alinhar à grade de 4 definida em Espaçamento, raios e grid |
| Schema (Etapa 2) | trocar `sleep_goal_hours` (float) por `sleep_goal_minutes` (int) e guardar `theme_preset`, `bedtime_reminder_enabled`, `bedtime_reminder_time`, `log_reminder_enabled`, `log_reminder_time` | a meta anda de 15 em 15 minutos e Configurações salva tema e lembretes, que o schema não tinha |

**Etapa 5, implementação incremental, nesta ordem:**

1. Projeto Flutter com `AppPalette`, `Space`, `Radii` e `AppText`.
2. Domínio sem UI: entidades, cálculo de sono total e eficiência, `SriCalculator`, com testes unitários.
3. Drift com o schema revisado e `SleepRepository` abstrato.
4. Telas, da mais simples para a mais complexa: Registro, Home, Histórico, Configurações, Gráfico mensal.
5. Lembretes locais e polimento de acessibilidade.
