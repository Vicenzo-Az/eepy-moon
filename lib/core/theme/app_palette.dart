import 'package:flutter/material.dart';

/// Cores de um preset de tema. O preset troca só fundo e accent; texto, texto
/// secundário e perigo são fixos (constantes estáticas abaixo).
///
/// Todas as razões de contraste estão em test/core/theme/palette_contrast_test.dart:
/// um preset novo só entra se passar nas mesmas contas.
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.id,
    required this.name,
    required this.bg,
    required this.surface,
    required this.accent,
    required this.accent2,
    required this.onAccent,
  });

  /// Identificador estável, gravado nas configurações (theme_preset).
  final String id;
  final String name;
  final Color bg;
  final Color surface;

  /// Botões e barras do gráfico.
  final Color accent;

  /// Texto e ícones em destaque.
  final Color accent2;

  /// Texto sobre [accent].
  final Color onAccent;

  // Fixas, iguais em todos os presets.
  static const text = Color(0xFFE7E6F5);
  static const muted = Color(0xFF8D8CA8);
  static const danger = Color(0xFFF09595);

  /// Parte iluminada da lua de qualidade e barras do mês de comparação.
  static const moonLit = Color(0xFFC9C4FF);

  /// Divisores e bordas (branco a 12%).
  static const line = Color(0x1FFFFFFF);

  /// Fundo de campos e controles segmentados (branco a 5%).
  static const field = Color(0x0DFFFFFF);

  /// Opacidade das barras do mês de comparação. A 32% o contraste dava 2,2:1;
  /// a partir de 43% passa de 3:1.
  static const comparisonAlpha = 0.45;

  /// Barra do mês de comparação já composta sobre [surface].
  Color get comparisonBar => Color.alphaBlend(
        const Color.fromRGBO(0xC9, 0xC4, 0xFF, comparisonAlpha),
        surface,
      );

  /// Preset com as cores medidas no logo da marca (opção, não é o padrão).
  static const eepy = AppPalette(
    id: 'eepy',
    name: 'Eepy',
    bg: Color(0xFF050819),
    surface: Color(0xFF0E1230),
    accent: Color(0xFF6C60E8),
    accent2: Color(0xFFA19CFB),
    onAccent: Color(0xFFFFFFFF),
  );

  static const midnight = AppPalette(
    id: 'midnight',
    name: 'Meia-noite',
    bg: Color(0xFF0B0E1A),
    surface: Color(0xFF141829),
    accent: Color(0xFF7168FF),
    accent2: Color(0xFF8A7CFF),
    onAccent: Color(0xFF0B0E1A),
  );

  static const amethyst = AppPalette(
    id: 'amethyst',
    name: 'Ametista',
    bg: Color(0xFF120B1A),
    surface: Color(0xFF1D1229),
    accent: Color(0xFF9B59B6),
    accent2: Color(0xFFC589E8),
    onAccent: Color(0xFFFFFFFF),
  );

  static const eclipse = AppPalette(
    id: 'eclipse',
    name: 'Eclipse',
    bg: Color(0xFF0A0C12),
    surface: Color(0xFF15171F),
    accent: Color(0xFF4A5AE8),
    accent2: Color(0xFF7B88F0),
    onAccent: Color(0xFFFFFFFF),
  );

  static const List<AppPalette> all = [midnight, eepy, amethyst, eclipse];

  /// Preset de quem ainda não escolheu nenhum.
  static const AppPalette defaultPreset = midnight;

  /// Preset pelo [id] gravado; id desconhecido cai no preset padrão ([defaultPreset]).
  static AppPalette byId(String id) =>
      all.firstWhere((p) => p.id == id, orElse: () => defaultPreset);

  @override
  AppPalette copyWith({
    String? id,
    String? name,
    Color? bg,
    Color? surface,
    Color? accent,
    Color? accent2,
    Color? onAccent,
  }) {
    return AppPalette(
      id: id ?? this.id,
      name: name ?? this.name,
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      accent: accent ?? this.accent,
      accent2: accent2 ?? this.accent2,
      onAccent: onAccent ?? this.onAccent,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      id: t < 0.5 ? id : other.id,
      name: t < 0.5 ? name : other.name,
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accent2: Color.lerp(accent2, other.accent2, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
    );
  }
}
