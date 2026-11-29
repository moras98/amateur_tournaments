import 'package:tande/data/notifications/inscription_event.dart';
import 'package:tande/models/inscription_model.dart';

/// What a Realtime inscription event means for the signed-in user.
enum InscriptionNoticeKind { newRequest, confirmed, rejected, waitlisted }

class InscriptionNotice {
  const InscriptionNotice({required this.kind, required this.tournamentId});

  final InscriptionNoticeKind kind;
  final String tournamentId;
}

/// Decides whether [event] deserves a toast for [userId], and which one.
///
/// Kept pure so the rules are unit-testable without a backend:
/// - organizer: a player asked to join (or re-opened a rejected request) on
///   one of [ownedTournamentIds];
/// - player: the organizer confirmed/rejected their request, or the waitlist
///   promoted them.
///
/// RLS already filters the stream, so a player never sees another player's
/// row and an organizer never sees another organizer's event. That is why an
/// empty [ownedTournamentIds] (the organizer list has not loaded yet, e.g.
/// right after a cold start) still counts as the owner: the only other way a
/// foreign player's row could arrive is a bug, and dropping the toast there
/// would lose the first request of the session.
InscriptionNotice? inscriptionNoticeFor({
  required InscriptionEvent event,
  required String userId,
  required Set<String> ownedTournamentIds,
}) {
  if (event.kind == InscriptionEventKind.delete) return null;

  final changed =
      event.kind == InscriptionEventKind.insert ||
      event.previousStatus != event.status;
  if (!changed) return null;

  // Organizer side. `playerId != userId` avoids notifying an organizer who
  // signed up for their own event. An empty owned set means "not loaded yet"
  // (RLS already restricts the stream), so it does not veto the toast.
  if ((ownedTournamentIds.isEmpty ||
          ownedTournamentIds.contains(event.tournamentId)) &&
      event.playerId != userId &&
      (event.status == InscriptionStatus.pending ||
          event.status == InscriptionStatus.waitlisted)) {
    return InscriptionNotice(
      kind: InscriptionNoticeKind.newRequest,
      tournamentId: event.tournamentId,
    );
  }

  // Player side: only decisions, never the player's own pending/cancel.
  if (event.playerId == userId) {
    return switch (event.status) {
      InscriptionStatus.confirmed => InscriptionNotice(
        kind: InscriptionNoticeKind.confirmed,
        tournamentId: event.tournamentId,
      ),
      InscriptionStatus.rejected => InscriptionNotice(
        kind: InscriptionNoticeKind.rejected,
        tournamentId: event.tournamentId,
      ),
      InscriptionStatus.waitlisted => InscriptionNotice(
        kind: InscriptionNoticeKind.waitlisted,
        tournamentId: event.tournamentId,
      ),
      _ => null,
    };
  }

  return null;
}
