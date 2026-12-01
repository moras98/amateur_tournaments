/// Why a user reported a tournament. Values are stored as-is in
/// `public.reports.reason` (migration 0018) — keep them in sync.
enum ReportReason {
  spam('spam'),
  scam('scam'),
  offensive('offensive'),
  wrongInfo('wrong_info'),
  other('other');

  const ReportReason(this.value);

  final String value;
}

/// User-generated-content moderation: reporting a tournament or its
/// organizer for review.
///
/// Blocking an organizer is a separate, local concern (no network call) and
/// lives in `lib/data/moderation/blocked_organizers.dart`. Reports are
/// insert-only: clients never read the moderation queue.
abstract class ModerationRepository {
  Future<void> reportTournament({
    required String tournamentId,
    required String reportedUserId,
    required ReportReason reason,
    String details = '',
  });
}
