import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';

/// Fundo do céu: igual à cor lisa da splash nativa do Android 12+, para a troca
/// da splash do sistema para esta tela passar despercebida.
const Color kIntroBackground = Color(0xFF080B20);

/// Tela de abertura: céu estrelado que pisca, com a lua no centro (sem texto:
/// um `Text` aqui ficaria fora de um Material e sairia sublinhado).
///
/// A splash nativa do Android 12+ só aceita cor lisa + ícone (sem imagem de
/// fundo), então o céu estrelado vive aqui, em Flutter.
class StarryIntro extends StatefulWidget {
  const StarryIntro({super.key});

  @override
  State<StarryIntro> createState() => _StarryIntroState();
}

class _StarryIntroState extends State<StarryIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 6),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // "Remover animações" do sistema: céu parado.
    if (MediaQuery.disableAnimationsOf(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final moon = math.min(width * 0.95, 460.0);
    return Semantics(
      label: 'Eepy Moon',
      child: ColoredBox(
        key: const ValueKey('intro'),
        color: kIntroBackground,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => CustomPaint(
                  painter: _SkyPainter(_c.value),
                ),
              ),
            ),
            Center(
              child: ExcludeSemantics(
                child: Image.asset(
                  'assets/icon/icon_foreground.png',
                  width: moon,
                  height: moon,
                  errorBuilder: (_, __, ___) => SizedBox(width: moon),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Star {
  const _Star(this.x, this.y, this.radius, this.base, this.cycles, this.phase);
  final double x; // 0..1
  final double y; // 0..1
  final double radius;
  final double base; // brilho médio 0..1
  final int cycles; // piscadas por volta (inteiro: o loop fecha sem salto)
  final double phase;
}

final List<_Star> _stars = () {
  final r = math.Random(7);
  final out = <_Star>[];
  while (out.length < 130) {
    final x = r.nextDouble();
    final y = r.nextDouble();
    // Centro mais vazio, para a lua respirar.
    final dx = (x - 0.5) / 0.36;
    final dy = (y - 0.46) / 0.16;
    if (dx * dx + dy * dy < 1 && r.nextDouble() < 0.8) continue;
    final big = r.nextDouble();
    out.add(_Star(
      x,
      y,
      0.7 + big * big * big * 2.2,
      0.4 + 0.6 * r.nextDouble() * (0.5 + big),
      1 + r.nextInt(3),
      r.nextDouble() * 2 * math.pi,
    ));
  }
  return out;
}();

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.t);

  final double t; // 0..1, uma volta

  static const _tints = [
    Color(0xFFFFFFFF),
    Color(0xFFC9C4FF),
    Color(0xFFA19CFB),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint();
    for (var i = 0; i < _stars.length; i++) {
      final s = _stars[i];
      final wave = 0.5 + 0.5 * math.sin(2 * math.pi * s.cycles * t + s.phase);
      final a = (s.base * (0.35 + 0.65 * wave)).clamp(0.0, 1.0);
      paint.color = _tints[i % _tints.length].withValues(alpha: a);
      canvas.drawCircle(
        Offset(s.x * size.width, s.y * size.height),
        s.radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.t != t;
}

/// Mostra [StarryIntro] por um tempo mínimo e até as configurações carregarem;
/// então troca para [child] com um fade.
class IntroGate extends ConsumerStatefulWidget {
  const IntroGate({
    super.key,
    required this.child,
    this.minimum = const Duration(milliseconds: 1600),
  });

  final Widget child;
  final Duration minimum;

  @override
  ConsumerState<IntroGate> createState() => _IntroGateState();
}

class _IntroGateState extends ConsumerState<IntroGate> {
  bool _timeUp = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(widget.minimum, () {
      if (mounted) setState(() => _timeUp = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ready = ref.watch(settingsProvider).hasValue;
    final done = _timeUp && ready;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedSwitcher(
      duration: reduce ? Duration.zero : const Duration(milliseconds: 450),
      child: done
          ? KeyedSubtree(key: const ValueKey('app'), child: widget.child)
          : const StarryIntro(),
    );
  }
}
