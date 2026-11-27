import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

/// The map's pins and the device dot are drawn, not labelled, so screen
/// readers only see them through the Semantics wrappers. This test pins
/// those labels so a refactor can't silently make the map opaque to
/// TalkBack/VoiceOver.
void main() {
  testWidgets('map pins and the device dot expose semantic labels', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        appHarness(signedInAs: 'u-org-1', withLocation: true),
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Tu ubicación'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('Futbol 5 Nocturno Cordón')),
        findsWidgets,
      );
      expect(
        find.bySemanticsLabel(RegExp('Liga Abierta de Padel Parque Rodó')),
        findsWidgets,
      );
    } finally {
      // Dispose inline: the framework verifies semantics handles before
      // addTearDown callbacks run.
      handle.dispose();
    }
  });
}
