import 'package:flutter/material.dart';

import '../theme/colors.dart';

/// The one solid green on the screen: the focal point.
/// Disabled ([onPressed] null) it softens into a pale green and stops being the focus.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      decoration: BoxDecoration(
        color: enabled
            ? AppColors.forest
            : AppColors.forest.withValues(alpha: .22),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onPressed,
          child: Container(
            height: 42,
            alignment: Alignment.center,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Text(
                label,
                key: ValueKey(label),
                style: TextStyle(
                  fontSize: 15,
                  letterSpacing: .3,
                  color: enabled
                      ? AppColors.base
                      : AppColors.forest.withValues(alpha: .55),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
