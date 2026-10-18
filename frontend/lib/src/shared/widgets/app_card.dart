import 'package:flutter/material.dart';
import 'package:frontend/src/core/theme/app_colors.dart';

/// Reusable card container matching Campus LMS card specifications.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color borderColor;
  final double borderRadius;
  final Color? leftAccentColor;
  final double leftAccentWidth;
  final VoidCallback? onTap;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor = AppColors.cardBg,
    this.borderColor = AppColors.cardBorder,
    this.borderRadius = 16,
    this.leftAccentColor,
    this.leftAccentWidth = 4,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget cardContent = Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: leftAccentColor != null
            ? IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: leftAccentWidth,
                      color: leftAccentColor,
                    ),
                    Expanded(
                      child: Padding(
                        padding: padding,
                        child: child,
                      ),
                    ),
                  ],
                ),
              )
            : Padding(
                padding: padding,
                child: child,
              ),
      ),
    );

    if (onTap != null) {
      return GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: cardContent,
      );
    }

    return cardContent;
  }
}
