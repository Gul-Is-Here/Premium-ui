import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Floating pill bottom nav shared by every screen. Tapping Dashboard or
/// Insights switches the visible screen; Accounts/Settings are not built
/// yet so they surface a snackbar instead of silently doing nothing.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentIndex, required this.onSelect});

  final int currentIndex;
  final ValueChanged<int> onSelect;

  static const _icons = [
    Icons.grid_view_rounded,
    Icons.insights_outlined,
    Icons.account_balance_outlined,
    Icons.settings_outlined,
  ];
  static const _labels = ['Dashboard', 'Insights', 'Accounts', 'Settings'];

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: AppColors.glassBorder),
            boxShadow: [BoxShadow(color: AppColors.glowColor.withValues(alpha: 0.05), blurRadius: 20)],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(_icons.length, (i) {
              final active = i == currentIndex;
              return GestureDetector(
                onTap: () {
                  if (i < 2) {
                    onSelect(i);
                  } else {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(SnackBar(
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: AppColors.surfaceContainerHigh,
                        content: Text('${_labels[i]} is coming soon',
                            style: const TextStyle(color: AppColors.primary)),
                      ));
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: active ? AppColors.primaryContainer : Colors.transparent,
                    shape: BoxShape.circle,
                    boxShadow: active
                        ? [BoxShadow(color: AppColors.glowColor.withValues(alpha: 0.3), blurRadius: 15)]
                        : null,
                  ),
                  child: Icon(
                    _icons[i],
                    color: active ? AppColors.onPrimaryContainer : AppColors.onSurfaceVariant,
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
