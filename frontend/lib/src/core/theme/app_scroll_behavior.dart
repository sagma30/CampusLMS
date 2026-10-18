import 'package:flutter/material.dart';

/// Application-wide scroll behavior providing consistent non-stretching clamping scrolling.
/// Suppresses Android 12+ rubber-band stretch distortion across all scrollables while
/// preserving standard touch drag and fling physics.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => const ClampingScrollPhysics();

  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) {
    // Returning child directly suppresses both StretchingOverscrollIndicator
    // and GlowingOverscrollIndicator across all scrollable widgets.
    return child;
  }
}
