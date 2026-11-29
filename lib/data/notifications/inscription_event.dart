import 'package:tande/models/inscription_model.dart';

/// What happened to an inscription row, as seen by Supabase Realtime.
enum InscriptionEventKind { insert, update, delete }

/// A change on `public.inscriptions` while the app is open.
///
/// Kept independent from the Supabase payload type so the notification rules
/// (and their tests) don't need a Realtime client.
class InscriptionEvent {
  const InscriptionEvent({
    required this.kind,
    required this.inscriptionId,
    required this.tournamentId,
    required this.playerId,
    required this.status,
    this.previousStatus,
    this.teamName = '',
  });

  final InscriptionEventKind kind;
  final String inscriptionId;
  final String tournamentId;
  final String playerId;
  final InscriptionStatus status;

  /// Status before an UPDATE (`null` on INSERT).
  final InscriptionStatus? previousStatus;

  final String teamName;

  /// Builds from a `postgres_changes` payload. Returns `null` when the row
  /// doesn't carry the columns the rules need — e.g. a DELETE only includes
  /// the primary key unless the table uses `replica identity full`.
  static InscriptionEvent? fromPayload({
    required String type,
    required Map<String, dynamic> record,
    Map<String, dynamic>? oldRecord,
  }) {
    final kind = switch (type.toUpperCase()) {
      'INSERT' => InscriptionEventKind.insert,
      'UPDATE' => InscriptionEventKind.update,
      'DELETE' => InscriptionEventKind.delete,
      _ => null,
    };
    if (kind == null) return null;

    final row = record.isNotEmpty ? record : (oldRecord ?? const {});
    final inscriptionId = row['id'] as String?;
    final tournamentId = row['tournament_id'] as String?;
    final playerId = row['player_id'] as String?;
    if (inscriptionId == null || tournamentId == null || playerId == null) {
      return null;
    }

    final previous = oldRecord?['status'] as String?;
    return InscriptionEvent(
      kind: kind,
      inscriptionId: inscriptionId,
      tournamentId: tournamentId,
      playerId: playerId,
      status: InscriptionStatus.fromValue(row['status'] as String?),
      previousStatus: previous == null
          ? null
          : InscriptionStatus.fromValue(previous),
      teamName: row['team_name'] as String? ?? '',
    );
  }
}
