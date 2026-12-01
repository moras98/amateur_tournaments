import 'package:tande/data/repositories/moderation_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase-backed moderation. Writes go straight to `public.reports`
/// (migration 0018); RLS only accepts rows whose `reporter_id` matches the
/// signed-in user, and nobody can read the table from the app.
class SupabaseModerationRepository implements ModerationRepository {
  SupabaseModerationRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> reportTournament({
    required String tournamentId,
    required String reportedUserId,
    required ReportReason reason,
    String details = '',
  }) async {
    final reporter = _client.auth.currentUser;
    if (reporter == null) {
      throw StateError('reportTournament requires a signed-in user');
    }
    await _client.from('reports').insert({
      'reporter_id': reporter.id,
      'tournament_id': tournamentId,
      'reported_user_id': reportedUserId,
      'reason': reason.value,
      'details': details.trim(),
    });
  }
}
