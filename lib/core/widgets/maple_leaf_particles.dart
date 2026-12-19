import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'erable_widgets.dart';

/// Petit éclat de 6 feuilles d'érable rouges et vertes qui s'échappent d'une
/// tuile de bonne réponse et s'estompent (~600 ms). Dessiné au [CustomPainter],
/// sans aucune image.
class MapleLeafBurst extends StatefulWidget {
  const MapleLeafBurst({super.key, required this.active, this.animate = true});

  final bool active;
  final bool animate;

  @override
  State<MapleLeafBurst> createState() => _MapleLeafBurstState();
}

class _MapleLeafBurstState extends State<MapleLeafBurst>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _initialized = false;

  bool _shouldAnimate(BuildContext context) =>
      widget.animate &&
      !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 620),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (widget.active && _shouldAnimate(context)) {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void didUpdateWidget(covariant MapleLeafBurst oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.active && widget.active && _shouldAnimate(context)) {
      _controller.forward(from: 0);
    } else if (!widget.active) {
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active || !_shouldAnimate(context)) {
      return const SizedBox.shrink();
    }
    final palette = ErablePalette.of(context);
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            if (_controller.value == 0 || _controller.isCompleted) {
              return const SizedBox.shrink();
            }
            return CustomPaint(
              painter: _MapleLeafBurstPainter(
                progress: _controller.value,
                red: palette.red,
                green: palette.success,
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _BurstParticle {
  const _BurstParticle({
    required this.originX,
    required this.originY,
    required this.dx,
    required this.dy,
    required this.size,
    required this.rotation,
    required this.isRed,
  });

  final double originX;
  final double originY;
  final double dx;
  final double dy;
  final double size;
  final double rotation;
  final bool isRed;
}

class _MapleLeafBurstPainter extends CustomPainter {
  _MapleLeafBurstPainter({
    required this.progress,
    required this.red,
    required this.green,
  });

  final double progress;
  final Color red;
  final Color green;

  static const List<_BurstParticle> _particles = [
    _BurstParticle(
      originX: 0.14,
      originY: 0.45,
      dx: -36,
      dy: -42,
      size: 16,
      rotation: -0.9,
      isRed: true,
    ),
    _BurstParticle(
      originX: 0.30,
      originY: 0.25,
      dx: -18,
      dy: -54,
      size: 14,
      rotation: 0.7,
      isRed: false,
    ),
    _BurstParticle(
      originX: 0.52,
      originY: 0.20,
      dx: 10,
      dy: -58,
      size: 17,
      rotation: -0.6,
      isRed: true,
    ),
    _BurstParticle(
      originX: 0.74,
      originY: 0.28,
      dx: 28,
      dy: -48,
      size: 15,
      rotation: 1.0,
      isRed: false,
    ),
    _BurstParticle(
      originX: 0.88,
      originY: 0.50,
      dx: 38,
      dy: -32,
      size: 16,
      rotation: 1.2,
      isRed: true,
    ),
    _BurstParticle(
      originX: 0.62,
      originY: 0.78,
      dx: 22,
      dy: 32,
      size: 14,
      rotation: -1.1,
      isRed: false,
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final eased = Curves.easeOutCubic.transform(progress);
    final opacity = (1.0 - Curves.easeIn.transform(progress)).clamp(0.0, 1.0);
    if (opacity <= 0) return;

    final scale = progress < 0.25
        ? 0.45 + 0.65 * (progress / 0.25)
        : 1.1 - 0.35 * ((progress - 0.25) / 0.75);

    for (final p in _particles) {
      final cx = size.width * p.originX + p.dx * eased;
      final cy =
          size.height * p.originY + p.dy * eased + 18 * progress * progress;
      final leafSize = p.size * scale;
      final path = buildMapleLeafPath(leafSize);
      final paint = Paint()
        ..color = (p.isRed ? red : green).withValues(alpha: opacity);

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(p.rotation * eased);
      canvas.translate(-leafSize / 2, -leafSize / 2);
      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MapleLeafBurstPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.red != red ||
      oldDelegate.green != green;
}

/// Pluie célébratoire de feuilles d'érable rouges et vertes pour l'écran de
/// résumé lorsque le score atteint au moins 75 %. Durée finie pour éviter toute
/// animation infinie.
class MapleLeafRain extends StatefulWidget {
  const MapleLeafRain({super.key, this.animate = true});

  final bool animate;

  @override
  State<MapleLeafRain> createState() => _MapleLeafRainState();
}

class _MapleLeafRainState extends State<MapleLeafRain>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _initialized = false;

  bool _shouldAnimate(BuildContext context) =>
      widget.animate &&
      !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (_shouldAnimate(context)) {
        _controller.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_shouldAnimate(context)) {
      return const SizedBox.shrink();
    }
    final palette = ErablePalette.of(context);
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            if (_controller.isCompleted) {
              return const SizedBox.shrink();
            }
            return CustomPaint(
              painter: _MapleLeafRainPainter(
                progress: _controller.value,
                colors: [palette.red, palette.success, palette.deepRed],
              ),
              size: Size.infinite,
            );
          },
        ),
      ),
    );
  }
}

class _RainLeaf {
  const _RainLeaf({
    required this.xFrac,
    required this.startDelay,
    required this.speed,
    required this.size,
    required this.swayAmplitude,
    required this.swayPhase,
    required this.spin,
    required this.colorIndex,
  });

  final double xFrac;
  final double startDelay;
  final double speed;
  final double size;
  final double swayAmplitude;
  final double swayPhase;
  final double spin;
  final int colorIndex;
}

class _MapleLeafRainPainter extends CustomPainter {
  _MapleLeafRainPainter({required this.progress, required this.colors});

  final double progress;
  final List<Color> colors;

  static final List<_RainLeaf> _leaves = List.generate(24, (i) {
    // Génère une distribution déterministe sans aléatoire non reproductible.
    final rng = math.Random(1867 + i * 31);
    return _RainLeaf(
      xFrac: 0.05 + rng.nextDouble() * 0.90,
      startDelay: rng.nextDouble() * 0.32,
      speed: 0.72 + rng.nextDouble() * 0.45,
      size: 14 + rng.nextDouble() * 12,
      swayAmplitude: 14 + rng.nextDouble() * 22,
      swayPhase: rng.nextDouble() * math.pi * 2,
      spin: (rng.nextBool() ? 1 : -1) * (2.0 + rng.nextDouble() * 3.0),
      colorIndex: i % 3,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final leaf in _leaves) {
      final localT = ((progress - leaf.startDelay) / (1.0 - leaf.startDelay))
          .clamp(0.0, 1.0);
      if (localT <= 0) continue;

      final y =
          -leaf.size + (size.height + leaf.size * 2) * localT * leaf.speed;
      if (y > size.height + leaf.size) continue;

      final x =
          size.width * leaf.xFrac +
          math.sin(localT * math.pi * 3 + leaf.swayPhase) * leaf.swayAmplitude;

      final fadeIn = (localT / 0.12).clamp(0.0, 1.0);
      final fadeOut = ((1.0 - localT) / 0.25).clamp(0.0, 1.0);
      final alpha = (fadeIn * fadeOut * 0.92).clamp(0.0, 1.0);
      if (alpha <= 0) continue;

      final path = buildMapleLeafPath(leaf.size);
      final paint = Paint()
        ..color = colors[leaf.colorIndex % colors.length].withValues(
          alpha: alpha,
        );

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(localT * leaf.spin);
      canvas.translate(-leaf.size / 2, -leaf.size / 2);
      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MapleLeafRainPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
