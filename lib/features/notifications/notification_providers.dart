import 'dart:async';

import 'package:tande/core/constants.dart';
import 'package:tande/core/utils/format.dart';
import 'package:tande/data/auth/auth_repository.dart';
import 'package:tande/data/notifications/inscription_event.dart';
import 'package:tande/data/notifications/inscription_realtime.dart';
import 'package:tande/data/notifications/push_service.dart';
import 'package:tande/data/repositories/providers.dart';
import 'package:tande/features/inscriptions/inscriptions_providers.dart';
import 'package:tande/features/organizer/organizer_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Realtime subscription, one per signed-in user (the channel's RLS context
/// is the JWT at subscribe time, so a new session gets a new channel).
final inscriptionRealtimeProvider =
    Provider.autoDispose.family<InscriptionRealtime, String>((ref, userId) {
      if (!AppConstants.hasSupabase) return const NoopInscriptionRealtime();
      final realtime = SupabaseInscriptionRealtime(
        Supabase.instance.client,
        userId: userId,
      );
      ref.onDispose(realtime.dispose);
      return realtime;
    });

/// Live inscription changes for the current session.
final inscriptionEventsProvider =
    StreamProvider.autoDispose<InscriptionEvent>((ref) {
      final session = ref.watch(authStateProvider);
      if (session == null) return const Stream<InscriptionEvent>.empty();
      return ref.watch(inscriptionRealtimeProvider(session.userId)).watch();
    });

/// Taps on a remote notification (including the one that launched the app).
final pushTapProvider = StreamProvider<PushTap>((ref) {
  return ref.watch(pushServiceProvider).taps;
});

/// Keeps the device token registered with the session and refreshes the
/// notification caches when the app returns to the foreground.
///
/// Realtime only delivers while the socket is up; a phone that was asleep for
/// an hour may have missed events, so resume is also a cheap resync point.
final pushCoordinatorProvider = Provider<void>((ref) {
  final service = ref.watch(pushServiceProvider);

  void sync(AuthSession? session) {
    if (session == null) {
      unawaited(service.stop());
    } else {
      unawaited(
        service.start(
          userId: session.userId,
          locale: activeLocale.startsWith('en') ? 'en' : 'es',
        ),
      );
    }
  }

  ref.listen<AuthSession?>(
    authStateProvider,
    (previous, next) => sync(next),
    fireImmediately: true,
  );

  final lifecycle = AppLifecycleListener(
    onResume: () {
      final session = ref.read(authStateProvider);
      if (session == null) return;
      sync(session);
      ref
        ..invalidate(pendingRequestsCountProvider)
        ..invalidate(myInscriptionsProvider);
    },
  );
  ref.onDispose(lifecycle.dispose);
});
