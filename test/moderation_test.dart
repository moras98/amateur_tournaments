import 'package:tande/data/moderation/blocked_organizers.dart';
import 'package:tande/data/repositories/mock/mock_store.dart';
import 'package:tande/features/explore/explore_providers.dart';
import 'package:tande/features/tournament/tournament_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  setUp(MockStore().reset);

  Future<void> openTournament(WidgetTester tester) async {
    await tester.pumpWidget(appHarness(initialView: ExploreView.list));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copa Centro 7v7'));
    await tester.pumpAndSettle();
  }

  Future<void> openEventMenu(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(TournamentDetailScreen),
        matching: find.byIcon(Icons.more_vert),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('reports a tournament with a reason', (tester) async {
    await openTournament(tester);
    await openEventMenu(tester);

    await tester.tap(find.text('Reportar torneo'));
    await tester.pumpAndSettle();
    expect(find.text('¿Por qué reportás este torneo?'), findsOneWidget);

    // The send button stays disabled until a reason is chosen.
    final send = find.widgetWithText(FilledButton, 'Enviar reporte');
    expect(tester.widget<FilledButton>(send).onPressed, isNull);

    await tester.tap(find.text('Spam o publicidad'));
    await tester.pumpAndSettle();
    await tester.tap(send);
    await tester.pumpAndSettle();

    final report = MockStore().reports.single;
    expect(report.tournamentId, 't-1');
    expect(report.reportedUserId, 'u-org-1');
    expect(report.reason, 'spam');
    expect(
      find.text('Recibimos tu reporte. Gracias por avisar.'),
      findsOneWidget,
    );
  });

  testWidgets('blocking an organizer hides their events from Explore', (
    tester,
  ) async {
    await openTournament(tester);
    await openEventMenu(tester);

    await tester.tap(find.text('Bloquear organizador'));
    await tester.pumpAndSettle();
    expect(find.text('¿Bloquear a Carlos Ruiz?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Bloquear'));
    await tester.pumpAndSettle();

    // The detail pops back to Explore and the block list filters the event.
    expect(find.byType(TournamentDetailScreen), findsNothing);
    expect(find.text('Copa Centro 7v7'), findsNothing);
  });

  test('the block list persists and unblocks', () async {
    final store = MemoryBlockedOrganizersStore();
    final container = ProviderContainer(
      overrides: [blockedOrganizersStoreProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);

    await container.read(blockedOrganizersProvider.future);
    expect(container.read(blockedOrganizerIdsProvider), isEmpty);

    await container
        .read(blockedOrganizersProvider.notifier)
        .block(const BlockedOrganizer(id: 'u-org-1', name: 'Carlos Ruiz'));

    expect(container.read(blockedOrganizerIdsProvider), contains('u-org-1'));
    expect((await store.load()).single.name, 'Carlos Ruiz');

    await container.read(blockedOrganizersProvider.notifier).unblock('u-org-1');

    expect(container.read(blockedOrganizerIdsProvider), isEmpty);
    expect(await store.load(), isEmpty);
  });
}
