import 'dart:async';

import 'package:tande/data/notifications/inscription_event.dart';
import 'package:tande/data/notifications/inscription_realtime.dart';
import 'package:tande/data/repositories/mock/mock_store.dart';
import 'package:tande/features/organizer/event_requests_screen.dart';
import 'package:tande/models/inscription_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

class _FakeInscriptionRealtime implements InscriptionRealtime {
  final _controller = StreamController<InscriptionEvent>.broadcast();

  @override
  Stream<InscriptionEvent> watch() => _controller.stream;

  @override
  Future<void> dispose() async {
    await _controller.close();
  }

  void emit(InscriptionEvent event) => _controller.add(event);
}

void main() {
  setUp(MockStore().reset);

  testWidgets('an organizer gets a live toast for a new request', (
    tester,
  ) async {
    final realtime = _FakeInscriptionRealtime();
    addTearDown(realtime.dispose);

    await tester.pumpWidget(
      appHarness(signedInAs: 'u-org-1', realtime: realtime),
    );
    await tester.pumpAndSettle();

    realtime.emit(
      const InscriptionEvent(
        kind: InscriptionEventKind.insert,
        inscriptionId: 'i-live',
        tournamentId: 't-1',
        playerId: 'u-player-2',
        status: InscriptionStatus.pending,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Nueva solicitud para Copa Centro 7v7'), findsOneWidget);

    // The toast's action opens the event's requests screen.
    await tester.tap(find.text('Ver'));
    await tester.pumpAndSettle();
    expect(find.byType(EventRequestsScreen), findsOneWidget);
  });

  testWidgets('a player gets the decision on their inscription', (
    tester,
  ) async {
    final realtime = _FakeInscriptionRealtime();
    addTearDown(realtime.dispose);

    await tester.pumpWidget(
      appHarness(signedInAs: 'u-player-1', realtime: realtime),
    );
    await tester.pumpAndSettle();

    realtime.emit(
      const InscriptionEvent(
        kind: InscriptionEventKind.update,
        inscriptionId: 'i-1',
        tournamentId: 't-1',
        playerId: 'u-player-1',
        status: InscriptionStatus.confirmed,
        previousStatus: InscriptionStatus.pending,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Confirmaron tu inscripción'), findsOneWidget);
  });

  testWidgets('a player is not toasted for their own pending request', (
    tester,
  ) async {
    final realtime = _FakeInscriptionRealtime();
    addTearDown(realtime.dispose);

    await tester.pumpWidget(
      appHarness(signedInAs: 'u-player-1', realtime: realtime),
    );
    await tester.pumpAndSettle();

    realtime.emit(
      const InscriptionEvent(
        kind: InscriptionEventKind.insert,
        inscriptionId: 'i-live',
        tournamentId: 't-1',
        playerId: 'u-player-1',
        status: InscriptionStatus.pending,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Nueva solicitud'), findsNothing);
  });
}
