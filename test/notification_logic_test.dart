import 'package:tande/data/notifications/inscription_event.dart';
import 'package:tande/features/notifications/notification_logic.dart';
import 'package:tande/models/inscription_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const organizer = 'u-org-1';
  const player = 'u-player-1';

  InscriptionEvent event({
    InscriptionEventKind kind = InscriptionEventKind.insert,
    String tournamentId = 't-1',
    String playerId = player,
    InscriptionStatus status = InscriptionStatus.pending,
    InscriptionStatus? previous,
  }) => InscriptionEvent(
    kind: kind,
    inscriptionId: 'i-1',
    tournamentId: tournamentId,
    playerId: playerId,
    status: status,
    previousStatus: previous,
  );

  group('inscriptionNoticeFor', () {
    test('a new request notifies the event owner', () {
      final notice = inscriptionNoticeFor(
        event: event(),
        userId: organizer,
        ownedTournamentIds: const {'t-1'},
      );
      expect(notice?.kind, InscriptionNoticeKind.newRequest);
      expect(notice?.tournamentId, 't-1');
    });

    test('another organizer does not see it', () {
      expect(
        inscriptionNoticeFor(
          event: event(),
          userId: 'u-org-2',
          ownedTournamentIds: const {'t-2'},
        ),
        isNull,
      );
    });

    test('an unloaded organizer list does not drop the first request', () {
      final notice = inscriptionNoticeFor(
        event: event(),
        userId: organizer,
        ownedTournamentIds: const {},
      );
      expect(notice?.kind, InscriptionNoticeKind.newRequest);
    });

    test('the player does not get their own pending request', () {
      expect(
        inscriptionNoticeFor(
          event: event(),
          userId: player,
          ownedTournamentIds: const {},
        ),
        isNull,
      );
    });

    test('a confirmed decision notifies the player', () {
      final notice = inscriptionNoticeFor(
        event: event(
          kind: InscriptionEventKind.update,
          status: InscriptionStatus.confirmed,
          previous: InscriptionStatus.pending,
        ),
        userId: player,
        ownedTournamentIds: const {},
      );
      expect(notice?.kind, InscriptionNoticeKind.confirmed);
    });

    test('a rejected decision notifies the player', () {
      final notice = inscriptionNoticeFor(
        event: event(
          kind: InscriptionEventKind.update,
          status: InscriptionStatus.rejected,
          previous: InscriptionStatus.pending,
        ),
        userId: player,
        ownedTournamentIds: const {},
      );
      expect(notice?.kind, InscriptionNoticeKind.rejected);
    });

    test('a waitlist promotion notifies the player', () {
      final notice = inscriptionNoticeFor(
        event: event(
          kind: InscriptionEventKind.update,
          status: InscriptionStatus.confirmed,
          previous: InscriptionStatus.waitlisted,
        ),
        userId: player,
        ownedTournamentIds: const {},
      );
      expect(notice?.kind, InscriptionNoticeKind.confirmed);
    });

    test('the organizer does not get a toast for a decision', () {
      expect(
        inscriptionNoticeFor(
          event: event(
            kind: InscriptionEventKind.update,
            status: InscriptionStatus.confirmed,
            previous: InscriptionStatus.pending,
          ),
          userId: organizer,
          ownedTournamentIds: const {'t-1'},
        ),
        isNull,
      );
    });

    test('a cancel is ignored', () {
      expect(
        inscriptionNoticeFor(
          event: event(
            kind: InscriptionEventKind.update,
            status: InscriptionStatus.cancelled,
            previous: InscriptionStatus.pending,
          ),
          userId: player,
          ownedTournamentIds: const {},
        ),
        isNull,
      );
    });

    test('an update that does not change the status is ignored', () {
      expect(
        inscriptionNoticeFor(
          event: event(
            kind: InscriptionEventKind.update,
            status: InscriptionStatus.confirmed,
            previous: InscriptionStatus.confirmed,
          ),
          userId: player,
          ownedTournamentIds: const {},
        ),
        isNull,
      );
    });

    test('a re-opened request notifies the organizer again', () {
      final notice = inscriptionNoticeFor(
        event: event(
          kind: InscriptionEventKind.update,
          status: InscriptionStatus.pending,
          previous: InscriptionStatus.rejected,
        ),
        userId: organizer,
        ownedTournamentIds: const {'t-1'},
      );
      expect(notice?.kind, InscriptionNoticeKind.newRequest);
    });

    test('a delete is ignored', () {
      expect(
        inscriptionNoticeFor(
          event: event(kind: InscriptionEventKind.delete),
          userId: organizer,
          ownedTournamentIds: const {'t-1'},
        ),
        isNull,
      );
    });
  });

  group('InscriptionEvent.fromPayload', () {
    test('maps a realtime update, including the previous status', () {
      final event = InscriptionEvent.fromPayload(
        type: 'UPDATE',
        record: {
          'id': 'i-1',
          'tournament_id': 't-1',
          'player_id': player,
          'status': 'confirmed',
          'team_name': 'Los Pibes',
        },
        oldRecord: {'status': 'pending'},
      );

      expect(event, isNotNull);
      expect(event!.kind, InscriptionEventKind.update);
      expect(event.status, InscriptionStatus.confirmed);
      expect(event.previousStatus, InscriptionStatus.pending);
      expect(event.teamName, 'Los Pibes');
    });

    test('drops a payload without the columns the rules need', () {
      expect(
        InscriptionEvent.fromPayload(
          type: 'DELETE',
          record: const {},
          oldRecord: const {'id': 'i-1'},
        ),
        isNull,
      );
    });
  });
}
