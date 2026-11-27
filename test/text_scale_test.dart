import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tande/features/explore/explore_providers.dart';
import 'package:tande/features/organizer/event_form_screen.dart';

import 'support/harness.dart';

/// design.md §tipo: copy must scale up to 200% without clipping. These tests
/// pump the busiest screens at 2x and fail on any RenderFlex overflow (the
/// framework reports those as exceptions during layout).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpAt2x(WidgetTester tester, Widget app) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  testWidgets('Explore list at 200% text scale has no overflow', (tester) async {
    await pumpAt2x(
      tester,
      appHarness(signedInAs: 'u-org-1', initialView: ExploreView.list),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('tournament detail at 200% text scale has no overflow', (
    tester,
  ) async {
    await pumpAt2x(
      tester,
      appHarness(signedInAs: 'u-org-1', initialView: ExploreView.list),
    );

    await tester.tap(find.text('Futbol 5 Nocturno Cordón'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('event form at 200% text scale has no overflow', (tester) async {
    await pumpAt2x(
      tester,
      appHarness(signedInAs: 'u-org-1', initialView: ExploreView.list),
    );

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.emoji_events_outlined),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.byType(EventFormScreen), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
