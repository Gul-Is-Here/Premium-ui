import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Call [fire] to make any listening [AiOrb] pulse harder for a moment.
class OrbBurstTrigger extends ChangeNotifier {
  void fire() => notifyListeners();
}

/// A self-contained Flutter port of the HTML/Three.js "AI orb" animation:
/// a pulsing, slowly-rotating wireframe icosahedron rendered with a
/// CustomPainter (no WebGL/three.js dependency needed).
///
/// Drop this in anywhere the original page embedded the
/// `STITCH_THREEJS:ANIMATION_3` orb container.
class AiOrb extends StatefulWidget {
  const AiOrb({super.key, this.size, this.burstTrigger});

  /// Fixed size for the orb. If omitted, the orb fills its parent.
  final double? size;

  /// Notify this to make the orb pulse harder for a moment (e.g. when the
  /// user submits a question to the AI).
  final Listenable? burstTrigger;

  @override
  State<AiOrb> createState() => _AiOrbState();
}

class _AiOrbState extends State<AiOrb> with TickerProviderStateMixin {
  late final AnimationController _controller;
  late final AnimationController _burstController;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _burstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    widget.burstTrigger?.addListener(_onBurst);
  }

  void _onBurst() {
    _burstController.forward(from: 0);
  }

  @override
  void dispose() {
    widget.burstTrigger?.removeListener(_onBurst);
    _controller.dispose();
    _burstController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orb = AnimatedBuilder(
      animation: Listenable.merge([_controller, _burstController]),
      builder: (context, _) {
        final t = _controller.value * 2 * math.pi;
        // Pulsing scale, matching `1.0 + sin(time * 2) * 0.1` in the JS.
        final burst = math.sin(_burstController.value * math.pi) * 0.25;
        final scale = 1.0 + math.sin(t * 4) * 0.08 + burst;
        return Transform.scale(
          scale: scale,
          child: CustomPaint(
            painter: _OrbPainter(rotationX: t * 0.4, rotationY: t),
            child: const SizedBox.expand(),
          ),
        );
      },
    );

    if (widget.size != null) {
      return SizedBox(width: widget.size, height: widget.size, child: orb);
    }
    return orb;
  }
}

class _OrbPainter extends CustomPainter {
  _OrbPainter({required this.rotationX, required this.rotationY});

  final double rotationX;
  final double rotationY;

  // 12 vertices of an icosahedron.
  static final List<List<double>> _vertices = () {
    final phi = (1 + math.sqrt(5)) / 2;
    final raw = <List<double>>[
      [-1, phi, 0], [1, phi, 0], [-1, -phi, 0], [1, -phi, 0],
      [0, -1, phi], [0, 1, phi], [0, -1, -phi], [0, 1, -phi],
      [phi, 0, -1], [phi, 0, 1], [-phi, 0, -1], [-phi, 0, 1],
    ];
    final len = math.sqrt(1 + phi * phi);
    return raw.map((v) => v.map((c) => c / len).toList()).toList();
  }();

  static const List<List<int>> _edges = [
    [0, 1], [0, 5], [0, 7], [0, 10], [0, 11],
    [1, 5], [1, 7], [1, 8], [1, 9],
    [2, 3], [2, 4], [2, 6], [2, 10], [2, 11],
    [3, 4], [3, 6], [3, 8], [3, 9],
    [4, 5], [4, 9], [4, 11],
    [5, 9], [5, 11],
    [6, 7], [6, 8], [6, 10],
    [7, 8], [7, 10],
    [8, 9],
    [10, 11],
  ];

  List<double> _rotate(List<double> v) {
    final cosX = math.cos(rotationX), sinX = math.sin(rotationX);
    final cosY = math.cos(rotationY), sinY = math.sin(rotationY);

    // rotate around X
    var y = v[1] * cosX - v[2] * sinX;
    var z = v[1] * sinX + v[2] * cosX;
    var x = v[0];

    // rotate around Y
    final x2 = x * cosY + z * sinY;
    final z2 = -x * sinY + z * cosY;

    return [x2, y, z2];
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 * 0.9;
    const perspective = 3.0;

    final projected = <Offset>[];
    final depths = <double>[];
    for (final v in _vertices) {
      final r = _rotate(v);
      final scale = perspective / (perspective - r[2]);
      projected.add(Offset(
        center.dx + r[0] * radius * scale,
        center.dy + r[1] * radius * scale,
      ));
      depths.add(r[2]);
    }

    final glowPaint = Paint()
      ..color = AppColors.glowColor.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);

    final linePaint = Paint()
      ..color = AppColors.glowColor.withValues(alpha: 0.8)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    for (final e in _edges) {
      final a = projected[e[0]];
      final b = projected[e[1]];
      final depth = (depths[e[0]] + depths[e[1]]) / 2;
      final alpha = (depth + 1) / 2 * 0.6 + 0.2;
      canvas.drawLine(a, b, glowPaint..color = AppColors.glowColor.withValues(alpha: alpha * 0.3));
      canvas.drawLine(a, b, linePaint..color = AppColors.glowColor.withValues(alpha: alpha));
    }
  }

  @override
  bool shouldRepaint(covariant _OrbPainter oldDelegate) =>
      oldDelegate.rotationX != rotationX || oldDelegate.rotationY != rotationY;
}
