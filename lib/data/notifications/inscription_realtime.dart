import 'dart:async';

import 'package:tande/data/notifications/inscription_event.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Live changes on the inscriptions table while the app is open.
///
/// This is the zero-credentials half of notifications: Realtime works with
/// nothing but the Supabase project, and RLS decides what each user receives
/// (a player only their own rows, an organizer the rows of their events).
/// Remote push (app closed) is the Edge Function's job — see
/// docs/NOTIFICATIONS.md.
abstract class InscriptionRealtime {
  /// Opens the subscription on first call and returns the shared stream.
  Stream<InscriptionEvent> watch();

  Future<void> dispose();
}

/// Mock/desktop builds: no subscription, no events.
class NoopInscriptionRealtime implements InscriptionRealtime {
  const NoopInscriptionRealtime();

  @override
  Stream<InscriptionEvent> watch() => const Stream<InscriptionEvent>.empty();

  @override
  Future<void> dispose() async {}
}

class SupabaseInscriptionRealtime implements InscriptionRealtime {
  SupabaseInscriptionRealtime(this._client, {required this.userId});

  final SupabaseClient _client;

  /// Part of the channel name: a new session must not join the channel the
  /// previous user's socket is still leaving.
  final String userId;

  final _controller = StreamController<InscriptionEvent>.broadcast();
  RealtimeChannel? _channel;
  bool _closed = false;

  @override
  Stream<InscriptionEvent> watch() {
    if (_channel != null) return _controller.stream;

    final channel = _client
        .channel('tande:inscriptions:$userId')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'inscriptions',
          callback: (payload) {
            if (_closed) return;
            final event = InscriptionEvent.fromPayload(
              type: payload.eventType.name,
              record: payload.newRecord,
              oldRecord: payload.oldRecord,
            );
            if (event != null) _controller.add(event);
          },
        );
    _channel = channel;
    channel.subscribe();
    return _controller.stream;
  }

  @override
  Future<void> dispose() async {
    _closed = true;
    final channel = _channel;
    _channel = null;
    await _controller.close();
    if (channel != null) {
      await _client.removeChannel(channel);
    }
  }
}
