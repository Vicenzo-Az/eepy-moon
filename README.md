# Eepy Moon — Etapa 5 (passos 1–2)

Tokens do design system + camada de domínio (entidades, SRI, analytics) com testes.

## Rodar
```
flutter create eepy_moon   # projeto limpo (android/ios)
# copie para dentro dele: lib/ test/ pubspec.yaml analysis_options.yaml
rm test/widget_test.dart
flutter pub get
flutter test
```
Dentro do pacote, ajuste `name:` se o projeto limpo tiver outro nome (os imports usam `eepy_moon`).

## Validação do SRI
`python3 tools/sri_reference.py` — implementação independente (conjuntos de
minutos absolutos) com os mesmos cenários dos testes Dart. Todos os cenários passam.

## Limitações conhecidas
- SRI original: -100..100; a UI mostra 0..100 (`displayScore`).
- Quem dorme atravessando o meio-dia pode ter a primeira janela subestimada.
- Sem tratamento de horário de verão (janelas de 24h em hora de parede).
- google_fonts baixa a fonte em runtime; embutir Plus Jakarta Sans nos assets para uso offline.
