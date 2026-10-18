import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/src/core/theme/app_scroll_behavior.dart';

void main() {
  group('AppScrollBehavior Tests', () {
    test('Configures ClampingScrollPhysics as default scroll physics', () {
      const behavior = AppScrollBehavior();
      // Provide a dummy context using a test element
      final physics = behavior.getScrollPhysics(_FakeBuildContext());
      expect(physics, isA<ClampingScrollPhysics>());
    });

    testWidgets('Suppresses StretchingOverscrollIndicator app-wide', (WidgetTester tester) async {
      const behavior = AppScrollBehavior();
      const testChild = SizedBox(key: Key('test_child'), width: 100, height: 100);

      await tester.pumpWidget(
        MaterialApp(
          scrollBehavior: behavior,
          home: Builder(
            builder: (context) {
              return behavior.buildOverscrollIndicator(
                context,
                testChild,
                const ScrollableDetails(
                  direction: AxisDirection.down,
                  controller: null,
                ),
              );
            },
          ),
        ),
      );

      // Verify child is rendered directly without StretchingOverscrollIndicator wrapping
      expect(find.byKey(const Key('test_child')), findsOneWidget);
      expect(find.byType(StretchingOverscrollIndicator), findsNothing);
      expect(find.byType(GlowingOverscrollIndicator), findsNothing);
    });
  });
}

class _FakeBuildContext extends Fake implements BuildContext {}
