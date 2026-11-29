import 'dart:async';

import 'package:tande/core/router/app_router.dart';
import 'package:tande/core/widgets/tande_toast.dart';
import 'package:tande/data/notifications/inscription_event.dart';
import 'package:tande/data/notifications/push_service.dart';
import 'package:tande/data/repositories/providers.dart';
import 'package:tande/features/explore/explore_providers.dart';
import 'package:tande/features/inscriptions/inscriptions_providers.dart';
import 'package:tande/features/notifications/notification_logic.dart';
import 'package:tande/features/notifications/notification_providers.dart';
import 'package:tande/features/organizer/organizer_providers.dart';
import 'package:tande/features/tournament/tournament_providers.dart';
import 'package:tande/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Turns live inscription events and notification taps into the app's own
/// feedback: a toast, cache invalidation, and navigation.
///
/// Mounted once in `MaterialApp.builder` so it works on every screen (and on
/// the auth screens). It never blocks a build: all work is fire-and-forget.
class NotificationPresenter extends ConsumerWidget {
  const NotificationPresenter({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<AsyncValue<InscriptionEvent>>(inscriptionEventsProvider, (
      previous,
      next,
    ) {
      final event = next.valueOrNull;
      if (event != null) {
        unawaited(_onInscription(context, ref, event));
      }
    });

    ref.listen<AsyncValue<PushTap>>(pushTapProvider, (previous, next) {
      final tap = next.valueOrNull;
      if (tap != null) _open(ref, tap.route);
    });

    return child;
  }

  Future<void> _onInscription(
    BuildContext context,
    WidgetRef ref,
    InscriptionEvent event,
  ) async {
    final session = ref.read(authStateProvider);
    if (session == null) return;

    final owned =
        ref
            .read(myTournamentsProvider)
            .valueOrNull
            ?.map((tournament) => tournament.id)
            .toSet() ??
        const <String>{};

    final notice = inscriptionNoticeFor(
      event: event,
      userId: session.userId,
      ownedTournamentIds: owned,
    );
    if (notice == null) return;

    final l10n = AppLocalizations.of(context);
    if (l10n == null) return;

    switch (notice.kind) {
      case InscriptionNoticeKind.newRequest:
        ref
          ..invalidate(pendingRequestsCountProvider)
          ..invalidate(tournamentInscriptionsProvider(notice.tournamentId));
        final title = _ownedTitle(ref, notice.tournamentId);
        showTandeToast(
          context,
          l10n.notifNewRequest(title ?? l10n.notifFallbackEvent),
          kind: ToastKind.info,
          actionLabel: l10n.notifView,
          onAction: () =>
              _open(ref, '/organize/event/${notice.tournamentId}'),
        );

      case InscriptionNoticeKind.confirmed:
        _refreshPlayer(ref, notice.tournamentId);
        showTandeToast(
          context,
          l10n.notifConfirmed(
            _playerTitle(ref, notice.tournamentId) ?? l10n.notifFallbackEvent,
          ),
          kind: ToastKind.success,
          actionLabel: l10n.notifView,
          onAction: () => _open(ref, '/inscriptions'),
        );

      case InscriptionNoticeKind.rejected:
        _refreshPlayer(ref, notice.tournamentId);
        showTandeToast(
          context,
          l10n.notifRejected(
            _playerTitle(ref, notice.tournamentId) ?? l10n.notifFallbackEvent,
          ),
          kind: ToastKind.error,
          actionLabel: l10n.notifView,
          onAction: () => _open(ref, '/inscriptions'),
        );

      case InscriptionNoticeKind.waitlisted:
        _refreshPlayer(ref, notice.tournamentId);
        showTandeToast(
          context,
          l10n.notifWaitlisted(
            _playerTitle(ref, notice.tournamentId) ?? l10n.notifFallbackEvent,
          ),
          kind: ToastKind.info,
          actionLabel: l10n.notifView,
          onAction: () => _open(ref, '/inscriptions'),
        );
    }
  }

  void _refreshPlayer(WidgetRef ref, String tournamentId) {
    ref
      ..invalidate(myInscriptionsProvider)
      ..invalidate(myInscriptionProvider(tournamentId))
      ..invalidate(tournamentProvider(tournamentId))
      ..invalidate(exploreResultsProvider);
  }

  String? _ownedTitle(WidgetRef ref, String tournamentId) {
    for (final tournament
        in ref.read(myTournamentsProvider).valueOrNull ?? const []) {
      if (tournament.id == tournamentId) return tournament.title;
    }
    return null;
  }

  String? _playerTitle(WidgetRef ref, String tournamentId) {
    for (final entry
        in ref.read(myInscriptionsProvider).valueOrNull ?? const []) {
      if (entry.inscription.tournamentId == tournamentId) {
        return entry.tournament?.title;
      }
    }
    return null;
  }

  void _open(WidgetRef ref, String route) {
    if (route.isEmpty) return;
    final router = ref.read(routerProvider);
    // Tabs are switched with `go`; pushed detail screens keep the back stack.
    if (route == '/inscriptions') {
      router.go(route);
    } else {
      router.push(route);
    }
  }
}
