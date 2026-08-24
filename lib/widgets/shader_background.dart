import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// A lightweight Flutter approximation of the WebGL "luxury" background
/// shader used behind the HTML screens: a deep-black gradient with a
/// subtle animated electric-lime glow in the upper right.
class ShaderBackground extends StatefulWidget {
  const ShaderBackground({super.key, this.opacity = 0.4});

  final double opacity;

  @override
  State<ShaderBackground> createState() => _ShaderBackgroundState();
}

class _ShaderBackgroundState extends State<ShaderBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: widget.opacity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final t = _controller.value;
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0.6, -0.6),
                radius: 1.2,
                colors: [
                  AppColors.glowColor.withValues(alpha: 0.06 + 0.02 * t),
                  const Color(0xFF0D0D12),
                  const Color(0xFF050506),
                ],
                stops: const [0.0, 0.5, 1.0],
              ),
            ),
          );
        },
      ),
    );
  }
}
