# Eepy Moon 🌙

**Um sono melhor, todo dia.** App Flutter para registrar e entender o próprio sono: horários, qualidade, sonecas e hábitos, com análises que mostram padrões sem prometer diagnósticos. Interface em português (pt-BR), dados 100% locais.

> Projeto pessoal, em desenvolvimento. Não é um dispositivo médico.

## Recursos

- **Registro de noites** com horário de deitar e acordar, latência para dormir, qualidade (de 1 a 5 luas) e notas. Uma noite por dia, com tratamento de noites esquecidas e conferência de horários improváveis.
- **Sonecas** somadas ao detalhe do dia e ao gráfico.
- **Home** com a última noite versus a meta, eficiência do sono, **SRI** (Sleep Regularity Index) e gráfico dos últimos 7 dias.
- **Histórico** mensal por semanas, com editar, excluir e desfazer.
- **Análises**: gráfico mensal, comparação lado a lado entre dois meses e análise por etiqueta.
- **Etiquetas** em duas famílias, "antes de dormir" (causa) e "durante a noite" (efeito), gerenciáveis e reordenáveis por arrastar. A análise compara médias das noites **com** e **sem** cada etiqueta, mostra o tamanho da amostra e só exibe um destaque na Home quando o padrão é forte.
- **Lembretes locais** de registro, sem servidor.
- **Backup manual em JSON**: exportar e importar por mesclagem, com confirmação detalhada do que será feito antes de gravar.
- **Sobre e política de privacidade** dentro do app.
- **Temas** (4 presets), fonte embutida (funciona offline), splash e introdução com céu estrelado animado.
- **Acessibilidade**: rótulos e ações para leitor de tela, alvos de toque de 48dp, contraste verificado em todos os temas e respeito à opção "remover animações".

## Decisões técnicas

- **SRI validado de forma independente**: o cálculo em Dart é conferido contra uma implementação em Python (`tools/sri_reference.py`) com os mesmos cenários dos testes.
- **"Hora flutuante"**: horários são a hora de parede, gravada como UTC com os mesmos componentes. Viajar de fuso não reescreve o histórico. Só `updatedAt` é um instante real.
- **Pronto para sincronizar**: exclusão lógica, `updatedAt` em cada registro, sem chaves estrangeiras e resolução de conflitos por "último a editar vence". O backup já usa essa mesma regra de mesclagem.
- **Importação segura**: o plano de mesclagem é calculado antes de qualquer escrita, nada é apagado por ausência no arquivo e importar duas vezes dá o mesmo resultado.
- **Uma suíte de contrato, duas implementações**: os mesmos testes rodam contra o repositório em memória e contra o Drift.
- **Privacidade por construção**: sem conta, sem analytics e sem envio de dados para servidores. A política de privacidade é um único arquivo Markdown usado no app e na página publicada.
- **Migrações de banco** versionadas (schema atual: v4).

Detalhes e justificativas por funcionalidade: [`docs/DECISOES.md`](docs/DECISOES.md).

## Arquitetura

Camadas simples, dependências apontando para o domínio:

```
lib/
├── app/            raiz do app, providers (Riverpod), informações do app
├── core/theme/     tokens de design, paletas, tema
├── domain/         entidades, regras (SRI, análises, etiquetas, backup), portas (repositórios)
├── data/           Drift (SQLite), repositórios, fakes em memória, notificações, backup em arquivo
└── presentation/   telas e widgets por funcionalidade
```

- **Domínio** em Dart puro, sem Flutter, com repositórios como interfaces.
- **Injeção** via Riverpod: repositórios, relógio e gerador de ids são substituíveis, o que torna os testes determinísticos.
- **Dados** locais com Drift. Uma sincronização futura seria outra implementação (ou decorador) das mesmas portas.

## Stack

Flutter · Dart · Riverpod · Drift (SQLite) · flutter_local_notifications · flutter_svg · google_fonts (fonte embutida) · share_plus · file_selector · package_info_plus

## Como executar

Requisitos: [Flutter](https://docs.flutter.dev/get-started/install) estável recente (Dart ≥ 3.5) e, para rodar no celular, Android SDK ou emulador configurado.

```bash
git clone Vicenzo-Az/eepy-moon
cd eepy_moon

flutter pub get
dart run build_runner build --delete-conflicting-outputs   # gera lib/data/local/database.g.dart
flutter run
```

O passo do `build_runner` é obrigatório na primeira vez e **sempre que o schema do banco mudar**. Sem ele, o projeto não compila.

## Testes

```bash
flutter test                 # toda a suíte
flutter analyze              # análise estática
python3 tools/sri_reference.py   # referência independente do SRI
```

381 testes cobrem domínio, repositórios, telas, acessibilidade e contraste dos temas. Os testes do Drift usam SQLite nativo da máquina (macOS já tem; Linux: `libsqlite3-dev`; Windows: `sqlite3.dll` no PATH). Testes de widget usam `test/support/test_app.dart` (relógio fixo, repositórios em memória, fonte do sistema).

## Limitações conhecidas

- O SRI original vai de -100 a 100; a interface mostra 0 a 100.
- Quem dorme atravessando o meio-dia pode ter a primeira janela do SRI subestimada.
- Um registro de noite por dia (por design, nesta versão).
- Sem sincronização em nuvem: o backup é manual.
- Ainda não publicado na Google Play. O roteiro de publicação está em [`docs/RELEASE.md`](docs/RELEASE.md).

## Documentação

- [`docs/DECISOES.md`](docs/DECISOES.md): decisões de design e implementação por funcionalidade.
- [`docs/RELEASE.md`](docs/RELEASE.md): assinatura, build e publicação na Play Store.
- [`docs/politica-de-privacidade.md`](docs/politica-de-privacidade.md): política de privacidade.

## Licença

Código sob a licença [MIT](LICENSE). A fonte Plus Jakarta Sans (`assets/google_fonts/`) segue a licença OFL, incluída em `OFL.txt`. O nome "Eepy Moon", o logotipo e o ícone (`assets/brand/`, `assets/icon/`) são identidade visual do autor e não estão cobertos pela MIT: ao publicar uma versão derivada, use outro nome e outra identidade.

## Autor

Vicenzo Escobar de Azambuja
