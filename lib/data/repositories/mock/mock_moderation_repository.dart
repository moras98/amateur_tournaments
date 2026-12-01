import 'package:tande/data/repositories/mock/mock_store.dart';
import 'package:tande/data/repositories/moderation_repository.dart';

/// In-memory moderation queue backed by [MockStore.reports].
class MockModerationRepository implements ModerationRepository {
  MockModerationRepository([MockStore? store]) : _store = store ?? MockStore();

  final MockStore _store;

  @override
  Future<void> reportTournament({
    required String tournamentId,
    required String reportedUserId,
    required ReportReason reason,
    String details = '',
  }) async {
    _store.reports.add(
      MockReport(
        tournamentId: tournamentId,
        reportedUserId: reportedUserId,
        reason: reason.value,
        details: details.trim(),
      ),
    );
    _store.bump();
  }
}
