import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/count_up.dart';
import '../widgets/glass_card.dart';
import '../widgets/shader_background.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.navIndex,
    required this.onNavSelect,
  });

  final int navIndex;
  final ValueChanged<int> onNavSelect;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _range = '1M';

  void _quickAction(String label, IconData icon) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.surfaceContainerHigh,
          content: Row(
            children: [
              Icon(icon, color: AppColors.primaryContainer, size: 18),
              const SizedBox(width: 8),
              Text(
                '$label started',
                style: const TextStyle(color: AppColors.primary),
              ),
            ],
          ),
        ),
      );
  }

  void _openTransaction(
    String title,
    String subtitle,
    String amount,
    IconData icon,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _TransactionSheet(
        title: title,
        subtitle: subtitle,
        amount: amount,
        icon: icon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          const Positioned.fill(child: ShaderBackground()),
          SafeArea(
            child: Stack(
              children: [
                RefreshIndicator(
                  color: AppColors.primaryContainer,
                  backgroundColor: AppColors.surfaceContainerHigh,
                  onRefresh: () =>
                      Future.delayed(const Duration(milliseconds: 700)),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
                    children: [
                      const AnimatedEntrance(index: 0, child: _Header()),
                      const SizedBox(height: 40),
                      AnimatedEntrance(index: 1, child: _HealthAndBalanceRow()),
                      const SizedBox(height: 8),
                      AnimatedEntrance(
                        index: 2,
                        child: _QuickActions(onTap: _quickAction),
                      ),
                      const SizedBox(height: 24),
                      AnimatedEntrance(
                        index: 3,
                        child: _SpendingOverviewCard(
                          range: _range,
                          onRangeChanged: (r) => setState(() => _range = r),
                        ),
                      ),
                      const SizedBox(height: 40),
                      AnimatedEntrance(
                        index: 4,
                        child: _RecentActivity(onTap: _openTransaction),
                      ),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: AppBottomNav(
                      currentIndex: widget.navIndex,
                      onSelect: widget.onNavSelect,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Good evening, Alex',
              style: TextStyle(
                fontFamily: 'HankenGrotesk',
                fontSize: 28,
                height: 34 / 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.02 * 28,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Your financial health is optimal.',
              style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 16),
            ),
          ],
        ),
        Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => showModalBottomSheet(
              context: context,
              backgroundColor: Colors.transparent,
              builder: (context) => const _ProfileSheet(),
            ),
            child: ClipOval(
              child: Container(
                width: 48,
                height: 48,
                color: AppColors.surfaceContainerHigh,
                child: Image.network(
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuA9sZBjWzzwWUVSk7kKHMDMrjmzCGt5XB6Tye4wUipfYNSD899PsHsW8DCirzd9NLxCHSAB5wk4EQ2zl_0fqDVd013QegHj8wwOhdvuLx4DS8OkGvYvqP-tKhk_gFAeXmygEm8pS1JLfvIy3vl1xLEdruFOiurnhDTVaZgx81Ua9dpxxdpuTHNE2cfPeUiGQRe1TnY42HKqQqJWPY6ijJFA3extUFMBi35HRTvcndPUALduVotqaQhc',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.person,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileSheet extends StatelessWidget {
  const _ProfileSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: GlassCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'Alex Morgan',
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 4),
              Text(
                'alex@voltcore.app',
                style: TextStyle(color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HealthAndBalanceRow extends StatelessWidget {
  const _HealthAndBalanceRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AspectRatio(
            aspectRatio: 1,
            child: GlassCard(
              borderRadius: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'HEALTH SCORE',
                        style: TextStyle(
                          fontSize: 12,
                          letterSpacing: 0.6,
                          fontWeight: FontWeight.w500,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.7, end: 1.0),
                        duration: const Duration(milliseconds: 1400),
                        curve: Curves.elasticOut,
                        builder: (context, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: const Icon(
                          Icons.favorite,
                          color: AppColors.primaryContainer,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CountUp(
                        value: 86,
                        builder: (context, formatted) => Text(
                          formatted,
                          style: TextStyle(
                            fontFamily: 'HankenGrotesk',
                            fontSize: 48,
                            height: 1.0,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.04 * 48,
                            color: AppColors.primaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _Pulse(
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'Excellent',
                            style: TextStyle(
                              color: AppColors.primaryContainer,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: AspectRatio(
            aspectRatio: 1,
            child: GlassCard(
              borderRadius: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'BALANCE',
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CountUp(
                        value: 24860.40,
                        decimals: 2,
                        builder: (context, formatted) {
                          final parts = formatted.split('.');
                          return RichText(
                            text: TextSpan(
                              style: TextStyle(
                                fontFamily: 'Geist',
                                fontSize: 24,
                                height: 30 / 24,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.01 * 24,
                                color: AppColors.primary,
                              ),
                              children: [
                                TextSpan(text: '\$${parts[0]}'),
                                TextSpan(
                                  text: '.${parts[1]}',
                                  style: TextStyle(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.trending_up,
                            color: AppColors.primaryContainer,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            '+12.4% this month',
                            style: TextStyle(
                              color: AppColors.primaryContainer,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Pulse extends StatefulWidget {
  const _Pulse({required this.child});
  final Widget child;

  @override
  State<_Pulse> createState() => _PulseState();
}

class _PulseState extends State<_Pulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween(begin: 0.4, end: 1.0).animate(_controller),
      child: widget.child,
    );
  }
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.onTap});

  final void Function(String label, IconData icon) onTap;

  @override
  Widget build(BuildContext context) {
    Widget button(IconData icon, String label) {
      return Expanded(
        child: Material(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => onTap(label, icon),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: AppColors.glassBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: AppColors.primaryContainer, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    label.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 12,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w500,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          button(Icons.send, 'Send'),
          const SizedBox(width: 8),
          button(Icons.payments_outlined, 'Pay'),
          const SizedBox(width: 8),
          button(Icons.add_circle_outline, 'Top up'),
        ],
      ),
    );
  }
}

const Map<String, List<double>> _spendSeries = {
  '1W': [20, 45, 30, 60, 50, 80, 65],
  '1M': [130, 120, 140, 90, 40, 80, 50, 20, 30],
  '1Y': [80, 60, 90, 40, 70, 30, 100, 50, 20, 60, 35, 10],
};

class _SpendingOverviewCard extends StatelessWidget {
  const _SpendingOverviewCard({
    required this.range,
    required this.onRangeChanged,
  });

  final String range;
  final ValueChanged<String> onRangeChanged;

  Widget _rangeChip(String label) {
    final active = label == range;
    return GestureDetector(
      onTap: () => onRangeChanged(label),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: active
              ? AppColors.primaryContainer
              : AppColors.surfaceVariant.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(999),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: AppColors.glowColor.withValues(alpha: 0.15),
                    blurRadius: 20,
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: active
                ? AppColors.onPrimaryContainer
                : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 12,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Spending Overview',
                style: TextStyle(
                  fontSize: 18,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  _rangeChip('1W'),
                  const SizedBox(width: 8),
                  _rangeChip('1M'),
                  const SizedBox(width: 8),
                  _rangeChip('1Y'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 192,
            width: double.infinity,
            child: TweenAnimationBuilder<double>(
              key: ValueKey(range),
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, progress, _) => CustomPaint(
                painter: _SpendingChartPainter(_spendSeries[range]!, progress),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpendingChartPainter extends CustomPainter {
  _SpendingChartPainter(this.values, this.progress);

  final List<double> values;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final maxV = values.reduce((a, b) => a > b ? a : b);
    final minV = values.reduce((a, b) => a < b ? a : b);
    final range = (maxV - minV).clamp(1, double.infinity);
    final stepX = size.width / (values.length - 1);

    Offset pointAt(int i) {
      final normalized = (values[i] - minV) / range;
      final y =
          size.height - normalized * size.height * 0.8 - size.height * 0.1;
      return Offset(stepX * i, y);
    }

    final line = Path()..moveTo(pointAt(0).dx, pointAt(0).dy);
    for (var i = 1; i < values.length; i++) {
      final p0 = pointAt(i - 1);
      final p1 = pointAt(i);
      final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
      line.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
      if (i == values.length - 1) line.lineTo(p1.dx, p1.dy);
    }

    final metric = line.computeMetrics().first;
    final animatedLine = metric.extractPath(0, metric.length * progress);

    final fill = Path.from(animatedLine)
      ..lineTo(stepX * (values.length - 1) * progress, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppColors.glowColor.withValues(alpha: 0.2),
          AppColors.glowColor.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fill, fillPaint);

    final strokePaint = Paint()
      ..color = AppColors.glowColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
    canvas.drawPath(animatedLine, strokePaint);

    if (progress > 0.95) {
      final dot = pointAt(values.length - 1);
      canvas.drawCircle(dot, 4, Paint()..color = AppColors.background);
      canvas.drawCircle(
        dot,
        4,
        Paint()
          ..color = AppColors.glowColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SpendingChartPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.progress != progress;
}

class _RecentActivity extends StatelessWidget {
  const _RecentActivity({required this.onTap});

  final void Function(
    String title,
    String subtitle,
    String amount,
    IconData icon,
  )
  onTap;

  Widget _transaction(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    String amount,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onTap(title, subtitle, amount, icon),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.05),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: Icon(
                          icon,
                          color: AppColors.primary,
                          size: 22,
                          weight: 300,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.onSurfaceVariant,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  amount,
                  style: const TextStyle(
                    fontFamily: 'Geist',
                    fontSize: 16,
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 18,
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: AppColors.surfaceContainerHigh,
                    content: Text(
                      'Full history coming soon',
                      style: TextStyle(color: AppColors.primary),
                    ),
                  ),
                ),
              child: const Text(
                'See all',
                style: TextStyle(color: AppColors.onSurfaceVariant),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        _transaction(
          context,
          Icons.devices_outlined,
          'Apple Store',
          'Electronics • Today, 14:32',
          '-\$1,299.00',
        ),
        _transaction(
          context,
          Icons.local_cafe_outlined,
          'Starbucks',
          'Food & Drink • Yesterday, 09:15',
          '-\$6.40',
        ),
        _transaction(
          context,
          Icons.directions_car_outlined,
          'Uber',
          'Transport • Mon, 18:45',
          '-\$24.50',
        ),
      ],
    );
  }
}

class _TransactionSheet extends StatelessWidget {
  const _TransactionSheet({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String amount;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: GlassCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Icon(icon, color: AppColors.primaryContainer),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: AppColors.primary,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          subtitle,
                          style: const TextStyle(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    amount,
                    style: const TextStyle(
                      color: AppColors.primary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Divider(color: AppColors.glassBorder),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Status',
                    style: TextStyle(color: AppColors.onSurfaceVariant),
                  ),
                  Text(
                    'Completed',
                    style: TextStyle(color: AppColors.primaryContainer),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryContainer,
                    foregroundColor: AppColors.onPrimaryContainer,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
