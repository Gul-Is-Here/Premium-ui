import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/animated_entrance.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/ai_orb.dart';
import '../widgets/glass_card.dart';
import '../widgets/shader_background.dart';

class AiInsightScreen extends StatefulWidget {
  const AiInsightScreen({super.key, required this.navIndex, required this.onNavSelect});

  final int navIndex;
  final ValueChanged<int> onNavSelect;

  @override
  State<AiInsightScreen> createState() => _AiInsightScreenState();
}

class _AiInsightScreenState extends State<AiInsightScreen> {
  final _controller = TextEditingController();
  final _burstTrigger = OrbBurstTrigger();
  String? _reply;

  static const _canned = <String, String>{
    'save': 'At this pace you\'ll hit your Travel Fund goal in about 11 weeks.',
    'spend': 'Your biggest category this month is Electronics at \$1,299.',
    'default': 'Got it — I\'ll keep an eye on that and let you know if anything changes.',
  };

  void _send([String? preset]) {
    final text = preset ?? _controller.text.trim();
    if (text.isEmpty) return;
    final key = _canned.keys.firstWhere(
      (k) => text.toLowerCase().contains(k),
      orElse: () => 'default',
    );
    setState(() => _reply = _canned[key]);
    _burstTrigger.fire();
    _controller.clear();
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    _controller.dispose();
    _burstTrigger.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          const Positioned.fill(child: ShaderBackground()),
          SafeArea(
            child: Column(
              children: [
                const AnimatedEntrance(index: 0, child: _TopAppBar()),
                Expanded(
                  child: Stack(
                    children: [
                      ListView(
                        padding: const EdgeInsets.fromLTRB(20, 32, 20, 220),
                        children: [
                          const AnimatedEntrance(index: 1, child: _HeroSection()),
                          AnimatedEntrance(
                            index: 2,
                            child: SizedBox(
                              height: 280,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Container(
                                    width: 220,
                                    height: 220,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.glowColor.withValues(alpha: 0.08),
                                          blurRadius: 80,
                                          spreadRadius: 20,
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(
                                    width: 260,
                                    height: 260,
                                    child: AiOrb(burstTrigger: _burstTrigger),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: _reply == null
                                ? const SizedBox.shrink(key: ValueKey('empty'))
                                : Padding(
                                    key: ValueKey(_reply),
                                    padding: const EdgeInsets.only(bottom: 16),
                                    child: GlassCard(
                                      padding: const EdgeInsets.all(16),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Icon(Icons.auto_awesome, color: AppColors.primaryContainer, size: 18),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(_reply!,
                                                style: const TextStyle(color: AppColors.primary)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                          ),
                          AnimatedEntrance(index: 3, child: _SavingsGoalCard()),
                          const SizedBox(height: 12),
                          AnimatedEntrance(
                            index: 4,
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                _SuggestionChip('How much can I save?', onTap: () => _send('save')),
                                _SuggestionChip('Where did I overspend?', onTap: () => _send('spend')),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 96),
                          child: _AskAiInput(controller: _controller, onSend: () => _send()),
                        ),
                      ),
                    ],
                  ),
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
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip(this.label, {required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.04),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Text(label, style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13)),
        ),
      ),
    );
  }
}

class _TopAppBar extends StatelessWidget {
  const _TopAppBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.8),
        border: const Border(bottom: BorderSide(color: AppColors.glassBorder)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            onPressed: () => Scaffold.maybeOf(context),
            icon: const Icon(Icons.menu, color: AppColors.onSurfaceVariant),
          ),
          const Text(
            'VOLT_CORE',
            style: TextStyle(
              fontFamily: 'HankenGrotesk',
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.04 * 24,
              color: AppColors.primaryContainer,
            ),
          ),
          IconButton(
            onPressed: () => ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(const SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppColors.surfaceContainerHigh,
                content: Text('Wallet coming soon', style: TextStyle(color: AppColors.primary)),
              )),
            icon: const Icon(Icons.account_balance_wallet_outlined, color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'You spent 18% less this month.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'HankenGrotesk',
            fontSize: 28,
            height: 34 / 28,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.02 * 28,
            color: AppColors.tertiary,
          ),
        ),
        const SizedBox(height: 24),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.easeOutBack,
          builder: (context, v, child) => Transform.scale(scale: 0.85 + v * 0.15, child: child),
          child: Text(
            '-18%',
            style: TextStyle(
              fontFamily: 'HankenGrotesk',
              fontSize: 72,
              height: 1.0,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.04 * 72,
              color: AppColors.primaryContainer,
              shadows: [
                Shadow(color: AppColors.glowColor.withValues(alpha: 0.4), blurRadius: 30),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'You saved \$420 more than usual.',
          style: TextStyle(color: AppColors.onSurfaceVariant, fontSize: 16),
        ),
      ],
    );
  }
}

class _SavingsGoalCard extends StatelessWidget {
  const _SavingsGoalCard();

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderRadius: 12,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SAVINGS GOAL',
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w500,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Travel Fund',
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppColors.tertiary,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    '\$4,100',
                    style: TextStyle(
                      fontFamily: 'Geist',
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryContainer,
                    ),
                  ),
                  Text(
                    '/ \$5,000',
                    style: TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                border: Border.all(color: AppColors.glassBorder),
                borderRadius: BorderRadius.circular(999),
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 0.82),
                duration: const Duration(milliseconds: 1200),
                curve: Curves.easeOutCubic,
                builder: (context, widthFactor, _) => FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: widthFactor,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(color: AppColors.glowColor.withValues(alpha: 0.15), blurRadius: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AskAiInput extends StatelessWidget {
  const _AskAiInput({required this.controller, required this.onSend});

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GlassCard(
        borderRadius: 999,
        padding: const EdgeInsets.fromLTRB(24, 4, 4, 4),
        child: Row(
          children: [
            const Icon(Icons.auto_awesome, color: AppColors.onSurfaceVariant, size: 16),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: controller,
                style: const TextStyle(color: AppColors.tertiary),
                onSubmitted: (_) => onSend(),
                decoration: InputDecoration(
                  hintText: 'Ask AI anything...',
                  hintStyle: TextStyle(color: AppColors.onSurfaceVariant),
                  border: InputBorder.none,
                ),
              ),
            ),
            Material(
              color: AppColors.primaryContainer,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onSend,
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(Icons.arrow_upward, color: AppColors.onPrimaryContainer, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
