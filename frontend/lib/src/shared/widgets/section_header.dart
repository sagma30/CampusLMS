import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';

/// Section header displaying title, optional inline badge, and optional right-side action.
class SectionHeader extends StatelessWidget {
  final String title;
  final Widget? inlineBadge;
  final String? actionLabel;
  final VoidCallback? onActionTap;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.title,
    this.inlineBadge,
    this.actionLabel,
    this.onActionTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.brandRedDark,
            letterSpacing: -0.2,
          ),
        ),
        if (inlineBadge != null) ...[
          const SizedBox(width: 8),
          inlineBadge!,
        ],
        const Spacer(),
        if (actionLabel != null)
          GestureDetector(
            onTap: onActionTap,
            behavior: HitTestBehavior.opaque,
            child: Text(
              actionLabel!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: onActionTap != null ? AppColors.brandRedDark : AppColors.textMuted,
              ),
            ),
          )
        else
          trailing ?? const SizedBox.shrink(),
      ],
    );
  }
}
