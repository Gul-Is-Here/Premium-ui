import 'package:flutter/material.dart';

/// Animates a number counting up from 0 to [value] on first build.
class CountUp extends StatelessWidget {
  const CountUp({
    super.key,
    required this.value,
    required this.builder,
    this.duration = const Duration(milliseconds: 1100),
    this.decimals = 0,
  });

  final double value;
  final int decimals;
  final Duration duration;
  final Widget Function(BuildContext context, String formatted) builder;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, v, _) => builder(context, v.toStringAsFixed(decimals)),
    );
  }
}
