import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A tap on a push notification, carrying the in-app route to open.
class PushTap {
  const PushTap(this.route);

  final String route;
}

/// Remote notifications (app closed) plus the device-token lifecycle.
///
/// The native bridges are intentionally thin:
/// - iOS registers with APNs directly (no Firebase SDK).
/// - Android uses FCM (the only transport Google delivers in the background).
///
/// Without the bridge (mock builds, desktop, tests) every call is a no-op:
/// the app keeps working with Realtime and the Organize badge.
abstract class PushService {
  /// Taps on a notification, including the one that cold-started the app.
  Stream<PushTap> get taps;

  /// Asks permission, obtains the platform token and registers it for
  /// [userId]. Safe to call repeatedly (app start, resume, token refresh).
  Future<void> start({required String userId, required String locale});

  /// Removes the token for the signed-out account. Call before the auth
  /// session is cleared, otherwise RLS rejects the delete.
  Future<void> stop();

  void dispose();
}

class NoopPushService implements PushService {
  const NoopPushService();

  @override
  Stream<PushTap> get taps => const Stream<PushTap>.empty();

  @override
  Future<void> start({required String userId, required String locale}) async {}

  @override
  Future<void> stop() async {}

  @override
  void dispose() {}
}

class SupabasePushService implements PushService {
  SupabasePushService(this._client, {MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('tande/push');

  final SupabaseClient _client;
  final MethodChannel _channel;
  final _pendingTaps = <PushTap>[];

  /// Broadcast, but a tap that arrives before the UI listens is queued and
  /// flushed on first subscription (cold start from a notification).
  late final StreamController<PushTap> _taps =
      StreamController<PushTap>.broadcast(
        onListen: () {
          for (final tap in _pendingTaps) {
            _taps.add(tap);
          }
          _pendingTaps.clear();
        },
      );

  String? _token;
  String? _userId;
  String? _locale;
  bool _listening = false;
  bool _disposed = false;

  @override
  Stream<PushTap> get taps => _taps.stream;

  void _emitTap(PushTap tap) {
    if (_taps.hasListener) {
      _taps.add(tap);
    } else {
      _pendingTaps.add(tap);
    }
  }

  void _listen() {
    if (_listening || _disposed) return;
    _listening = true;
    _channel.setMethodCallHandler(_handleCall);
  }

  Future<dynamic> _handleCall(MethodCall call) async {
    if (_disposed) return null;
    switch (call.method) {
      case 'onToken':
        final token = call.arguments as String?;
        if (token != null && token.isNotEmpty && token != _token) {
          _token = token;
          await _register();
        }
      case 'onTap':
        final route = call.arguments as String?;
        if (route != null && route.isNotEmpty) {
          _emitTap(PushTap(route));
        }
    }
    return null;
  }

  @override
  Future<void> start({required String userId, required String locale}) async {
    if (_disposed) return;
    _userId = userId;
    _locale = locale;
    _listen();

    try {
      // `ready` also flushes a tap that cold-started the app before Dart was
      // listening; later taps arrive through `onTap`. It runs before the
      // permission check so a revoked permission can't swallow the tap.
      final pending = await _channel.invokeMethod<String>('ready');
      if (pending != null && pending.isNotEmpty) {
        _emitTap(PushTap(pending));
      }

      final granted =
          await _channel.invokeMethod<bool>('requestPermission') ?? false;
      if (!granted) return;

      final token = await _channel.invokeMethod<String>('getToken');
      if (token != null && token.isNotEmpty && token != _token) {
        _token = token;
        await _register();
      }
    } on MissingPluginException {
      // Mock/desktop build: no native bridge.
    } on PlatformException {
      // A denied permission or a bridge hiccup must never break the app.
    }
  }

  Future<void> _register() async {
    final token = _token;
    final userId = _userId;
    if (token == null || userId == null) return;

    // A sign-out race: never attach the device to a session that is gone.
    if (_client.auth.currentUser?.id != userId) return;

    final platform = defaultTargetPlatform == TargetPlatform.iOS
        ? 'ios'
        : 'android';
    final locale = _locale == 'en' ? 'en' : 'es';

    try {
      // Atomic reassignment: the token belongs to the device, so a new
      // account on the same phone takes it over (migration 0016).
      await _client.rpc(
        'claim_device_token',
        params: {
          'p_token': token,
          'p_platform': platform,
          'p_locale': locale,
        },
      );
      return;
    } catch (_) {
      // RPC not deployed yet: fall back to the plain row operations.
    }

    try {
      await _client.from('device_tokens').delete().eq('token', token);
      await _client.from('device_tokens').insert({
        'user_id': userId,
        'token': token,
        'platform': platform,
        'locale': locale,
      });
    } catch (_) {
      // Push is best-effort; Realtime and the badge still work.
    }
  }

  @override
  Future<void> stop() async {
    final token = _token;
    _token = null;
    _userId = null;
    if (token != null) {
      try {
        await _client.from('device_tokens').delete().eq('token', token);
      } catch (_) {
        // The session may already be gone; the next sign-in re-claims it.
      }
    }
    try {
      await _channel.invokeMethod<void>('deleteToken');
    } on MissingPluginException {
      // No bridge.
    } on PlatformException {
      // Best effort.
    }
  }

  @override
  void dispose() {
    _disposed = true;
    if (_listening) {
      _channel.setMethodCallHandler(null);
      _listening = false;
    }
    _taps.close();
  }
}
