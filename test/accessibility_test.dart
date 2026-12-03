import 'package:tande/features/explore/explore_providers.dart';
import 'package:tande/features/tournament/tournament_detail_screen.dart';
import 'package:flutter/material.dart';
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

  testWidgets('the login password toggle is labelled for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        appHarness(signedIn: false, initialView: ExploreView.list),
      );
      await tester.pumpAndSettle();

      // Signed out, the organizer tab redirects to login.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.byIcon(Icons.emoji_events_outlined),
        ),
      );
      await tester.pumpAndSettle();

      // The toggle is an icon-only button: its only spoken name is the
      // tooltip, which lands on the semantics node as `tooltip` rather than
      // `label` (so `bySemanticsLabel` would miss it).
      final toggle = find.byTooltip('Mostrar contraseña');
      expect(toggle, findsOneWidget);
      expect(
        tester.getSemantics(toggle).getSemanticsData().tooltip,
        'Mostrar contraseña',
      );
    } finally {
      handle.dispose();
    }
  });

  testWidgets('the report dialog names every reason for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        appHarness(initialView: ExploreView.list),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Copa Centro 7v7'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(TournamentDetailScreen),
          matching: find.byIcon(Icons.more_vert),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reportar torneo'));
      await tester.pumpAndSettle();

      expect(
        find.bySemanticsLabel('¿Por qué reportás este torneo?'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Spam o publicidad'), findsOneWidget);
      expect(find.bySemanticsLabel('Contenido ofensivo'), findsOneWidget);
    } finally {
      handle.dispose();
    }
  });
}
