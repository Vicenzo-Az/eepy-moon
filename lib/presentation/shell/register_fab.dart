import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';

/// Botão de registro: o "+" fixo na barra e o botão "Registrar" que nasce dele.
///
/// O "+" redondo fica sempre no centro da barra, 16dp acima da borda. Na Home
/// ([expanded]) uma forma da mesma cor sai de dentro dele e sobe na vertical,
/// sem se mexer para os lados; só quando já saiu inteira da área da barra ela
/// começa a se espalhar até virar o botão "Registrar", na largura da página.
/// Fora da Home é o inverso: primeiro ela se recolhe na horizontal, ainda acima
/// da barra, e só então desce para dentro do "+". Assim a animação nunca cobre
/// a barra, e como o "+" não sai do lugar, não sobra vão nela.
///
/// Deve ser usado como filho de um `Stack` que ocupa a tela toda (dentro de um
/// `Positioned.fill`); [barHeight] é a altura total da barra inferior.
class RegisterFab extends StatefulWidget {
  const RegisterFab({
    super.key,
    required this.expanded,
    required this.barHeight,
    required this.onTap,
    this.label = 'Registrar',
    this.plusLabel = 'Novo registro',
  });

  final bool expanded;
  final double barHeight;
  final VoidCallback onTap;
  final String label;
  final String plusLabel;

  static const double size = 52;

  /// Quanto o "+" sobe acima da borda superior da barra.
  static const double lift = 16;

  /// Distância entre o topo do "+" e o botão expandido.
  static const double expandedGap = 12;
  static const double expandedMargin = Space.s20;

  /// Altura acima da barra ocupada pelo botão expandido (do topo da barra até
  /// o topo do botão).
  static const double expandedReach = lift + expandedGap + size;

  @override
  State<RegisterFab> createState() => _RegisterFabState();
}

class _RegisterFabState extends State<RegisterFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 680),
    reverseDuration: const Duration(milliseconds: 560),
    value: widget.expanded ? 1 : 0,
  );

  // Instante da animação em que a forma termina de sair da área da barra. Até
  // aí ela só sobe; daí em diante se espalha (e, na volta, termina de se
  // recolher exatamente aqui, antes de entrar na barra).
  static const _clear = 0.3;

  // Espalha na largura com um leve "espirro": passa um pouco do alvo e assenta.
  static const _spread = Cubic(0.2, 1.18, 0.3, 1);

  @override
  void didUpdateWidget(RegisterFab old) {
    super.didUpdateWidget(old);
    if (old.expanded == widget.expanded) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.value = widget.expanded ? 1 : 0;
    } else if (widget.expanded) {
      _c.forward();
    } else {
      _c.reverse();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _phase(double t, double a, double b) =>
      ((t - a) / (b - a)).clamp(0.0, 1.0);

  BoxShadow _glow(Color accent, double strength) => BoxShadow(
        color: accent.withValues(alpha: 0.35 * strength),
        blurRadius: 14,
        offset: const Offset(0, 4),
      );

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;
    final width = MediaQuery.sizeOf(context).width;
    const size = RegisterFab.size;
    final fullWidth = width - 2 * RegisterFab.expandedMargin;
    final plusBottom = widget.barHeight - (size - RegisterFab.lift);
    final ctaBottom = widget.barHeight + RegisterFab.lift + RegisterFab.expandedGap;
    final travel = ctaBottom - plusBottom;
    final labelStyle = AppText.value
        .copyWith(fontWeight: FontWeight.w600, color: p.onAccent);

    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final t = _c.value; // 0 recolhido, 1 expandido
        final reversing = _c.status == AnimationStatus.reverse;

        // Base da forma: acelera até sair da barra e desacelera até a posição
        // final. O topo vai à frente, então a forma se estica como uma gota
        // puxada de dentro do "+" (ainda estreita) e assenta no fim.
        final leave = widget.barHeight - plusBottom; // quanto falta para sair
        final base = plusBottom +
            leave * Curves.easeIn.transform(_phase(t, 0, _clear)) +
            (travel - leave) *
                Curves.easeOutCubic.transform(_phase(t, _clear, 0.7));
        final top = plusBottom +
            size +
            travel * Curves.easeOutCubic.transform(_phase(t, 0, 0.6));
        final height = math.max(size, top - base);

        // Largura: só depois de fora da barra. Na volta, sem "espirro".
        final spread = reversing
            ? Curves.easeInOutCubic.transform(_phase(t, _clear, 1))
            : _spread.transform(_phase(t, _clear, 1));
        final w = math.max(size, size + (fullWidth - size) * spread);
        final bottom = base;
        final radius = 26 - 10 * spread.clamp(0.0, 1.0);
        final labelOpacity = _phase(t, 0.65, 0.95);

        return Stack(
          clipBehavior: Clip.none,
          children: [
            // O botão "Registrar": nasce atrás do "+", do mesmo tamanho e cor.
            Positioned(
              left: (width - w) / 2,
              width: w,
              bottom: bottom,
              height: height,
              child: IgnorePointer(
                ignoring: !widget.expanded,
                child: Semantics(
                  button: true,
                  label: widget.label,
                  excludeSemantics: true,
                  onTap: widget.onTap,
                  child: DecoratedBox(
                    key: const ValueKey('register-cta'),
                    decoration: BoxDecoration(
                      color: p.accent,
                      borderRadius: BorderRadius.circular(radius),
                      boxShadow: [_glow(p.accent, spread.clamp(0.0, 1.0))],
                    ),
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: widget.onTap,
                        borderRadius: BorderRadius.circular(radius),
                        child: ClipRect(
                          child: Center(
                            child: Opacity(
                              opacity: labelOpacity,
                              child: Text(
                                widget.label,
                                maxLines: 1,
                                softWrap: false,
                                overflow: TextOverflow.clip,
                                style: labelStyle,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            // O "+": sempre no mesmo lugar, por cima.
            Positioned(
              left: (width - size) / 2,
              width: size,
              bottom: plusBottom,
              height: size,
              child: Semantics(
                button: true,
                label: widget.plusLabel,
                excludeSemantics: true,
                onTap: widget.onTap,
                child: DecoratedBox(
                  key: const ValueKey('bar-action'),
                  decoration: BoxDecoration(
                    color: p.accent,
                    shape: BoxShape.circle,
                    boxShadow: [_glow(p.accent, 1)],
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: widget.onTap,
                      customBorder: const CircleBorder(),
                      child: Icon(Icons.add_rounded,
                          size: 28, color: p.onAccent),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
