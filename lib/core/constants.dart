import 'package:flutter/foundation.dart';

/// App-wide constants and configuration.
///
/// Supabase credentials are injected at build time:
/// `flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
abstract class AppConstants {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Until Supabase is configured the app runs on repository mocks.
  static bool get hasSupabase =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  // --- Observabilidad ------------------------------------------------------

  /// Sentry DSN injected at build time (`--dart-define=SENTRY_DSN=...`).
  /// Empty = crash reporting disabled (tests, mock builds, local dev).
  static const sentryDsn = String.fromEnvironment('SENTRY_DSN');

  static const sentryEnvironment = String.fromEnvironment(
    'SENTRY_ENVIRONMENT',
    defaultValue: 'production',
  );

  /// Build version sent to Sentry, so a crash can be tied to a release.
  /// `scripts/build-release.sh` overrides it with the `pubspec.yaml` version.
  static const appRelease = String.fromEnvironment(
    'APP_RELEASE',
    defaultValue: '1.0.0+1',
  );

  static bool get hasSentry => sentryDsn.isNotEmpty;

  static const appName = 'Tande';

  /// Where Supabase sends the user back after the browser OAuth flow
  /// (Google, Apple). Registered as a deep-link scheme in AndroidManifest.xml
  /// and Info.plist, and allow-listed in each provider's dashboard settings.
  static const oauthRedirectUrl =
      'io.supabase.amateurtournaments://login-callback';

  /// Show the Google/Apple buttons. Release/store builds hide them unless the
  /// providers are configured in Supabase and the build passes
  /// `--dart-define=ENABLE_OAUTH=true`; a visible button whose provider
  /// returns "provider is not enabled" reads as a broken app. Mock/demo
  /// builds (no Supabase) keep them for the seeded social accounts.
  static const oauthEnabled = bool.fromEnvironment('ENABLE_OAUTH');

  static bool get showOAuthButtons => oauthEnabled || !hasSupabase;

  // --- Tande Pro (LAUNCH.md §7) ------------------------------------

  /// Play Console product ids (one subscription each, base plans on top).
  ///
  /// **Creating these in Play Console switches paying mode ON** for every
  /// user without an entitlement: the paywall goes from "próximamente"
  /// (benefits only, informational) to a live purchase flow, and the
  /// free-tier gate starts enforcing. The profile entry is visible to
  /// organizers either way. Do it only when Pro really launches (after
  /// the closed test, once the Pro features ship).
  static const proMonthlyId = 'tande_pro_monthly';
  static const proYearlyId = 'tande_pro_yearly';
  static const proProductIds = [proMonthlyId, proYearlyId];

  /// Free tier: active tournaments an organizer runs without Pro
  /// (active = not closed and not over yet; nothing is blocked until
  /// [proProductIds] exist in Play Console).
  ///
  /// 2, not 1: an organizer running a Saturday league and a Sunday cup in
  /// parallel is the normal case, and walling them on the second tournament
  /// reads as extortion — the organizers are the supply this marketplace
  /// needs. Pro's value is "unlimited + CSV", not "the second one".
  static const freeActiveTournaments = 2;

  /// Mirrors the free-trial length configured on the Play base plan — the
  /// billing plugin can't read it, so keep this in sync. `null` = no
  /// trial: the paywall drops the trial copy entirely.
  // ignore: unnecessary_nullable_for_final_variable_declarations
  static const int? proTrialDays = 7;

  /// Public URLs of the legal documents (hosted with GitHub Pages from
  /// `docs/`; see `.github/workflows/pages.yml`). Opened from the
  /// registration forms and the paywall.
  static const legalBaseUrl = 'https://moras98.github.io/amateur_tournaments';

  static const termsUrl = '$legalBaseUrl/terms-and-conditions/';
  static const privacyUrl = '$legalBaseUrl/privacy-policy/';

  /// Web resource Play requires for account-deletion requests, in addition to
  /// the in-app Perfil → Eliminar cuenta flow (migration 0012).
  static const accountDeletionUrl = '$legalBaseUrl/account-deletion/';

  /// Public contact for support and privacy requests (also on the legal
  /// pages and in the store listing).
  static const supportEmail = 'a.morascastro@gmail.com';

  // --- Share sheet (§4.10-c: el loop de crecimiento del producto) ---------

  /// Play listing — stable from the first upload: the package name never
  /// changes after publishing.
  static const playStoreUrl =
      'https://play.google.com/store/apps/details?id=com.tande.app';

  /// App Store listing. App Store Connect assigns the numeric `idNNNNNNN`
  /// when the app record is created (Fase 3) — until then this stays empty
  /// and iOS shares the event text without a link instead of a broken one.
  static const appStoreUrl = '';

  /// Where the share sheet points at, per store. iOS gets the App Store
  /// link only once [appStoreUrl] is filled; Android always has Play.
  static String get storeListingUrl => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => appStoreUrl,
    _ => playStoreUrl,
  };

  /// Supported sports. Values are stored as-is in `tournaments.sport`;
  /// the human labels come from `AppLocalizations.sportLabel`.
  static const sports = ['football', 'padel', 'tennis', 'basketball'];

  /// Tournament formats (labels in `AppLocalizations.kindLabel`).
  static const kinds = ['elimination', 'league'];
}
