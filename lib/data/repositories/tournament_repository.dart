import 'dart:typed_data';

import 'package:tande/models/tournament_model.dart';
import 'package:latlong2/latlong.dart';

/// One page of Explore results plus whether the store has more rows after it.
///
/// `hasMore` comes from asking for one extra row (the sentinel), so the UI
/// can offer "load more" instead of silently stopping at the page cap.
class TournamentPage {
  const TournamentPage(this.items, {this.hasMore = false});

  final List<TournamentModel> items;
  final bool hasMore;
}

/// Filter/sort options shared by map and list views.
class TournamentQuery {
  const TournamentQuery({
    this.sports = const [],
    this.text,
    this.city,
    this.near,
    this.onlyOpen = false,
    this.maxDistanceKm,
    this.limit = defaultLimit,
    this.offset = 0,
  });

  /// Default page size. PostgREST cuts any response at 1000 rows, and the
  /// distance filter/sort runs client-side, so the page stays bounded; the
  /// caller raises [limit] to load the next page.
  static const defaultLimit = 200;

  /// PostgREST's hard response cut: asking for more cannot return more.
  static const maxRows = 1000;

  /// Filter by sport (`football`, `padel`, ...); empty = every sport.
  final List<String> sports;

  /// Free-text search over title, venue and city.
  final String? text;

  /// Exact city filter.
  final String? city;

  /// When set, results are sorted by distance from this point.
  final LatLng? near;

  /// Only tournaments with spots left and status `open`.
  final bool onlyOpen;

  /// Drop results farther than this from [near].
  final double? maxDistanceKm;

  /// Maximum rows this query asks for.
  final int limit;

  /// Rows to skip (pagination).
  final int offset;

  TournamentQuery copyWith({
    List<String>? sports,
    String? Function()? text,
    String? Function()? city,
    LatLng? Function()? near,
    bool? onlyOpen,
    double? Function()? maxDistanceKm,
    int? limit,
    int? offset,
  }) {
    return TournamentQuery(
      sports: sports ?? this.sports,
      text: text != null ? text() : this.text,
      city: city != null ? city() : this.city,
      near: near != null ? near() : this.near,
      onlyOpen: onlyOpen ?? this.onlyOpen,
      maxDistanceKm: maxDistanceKm != null
          ? maxDistanceKm()
          : this.maxDistanceKm,
      limit: limit ?? this.limit,
      offset: offset ?? this.offset,
    );
  }
}

/// Reads and writes tournaments.
///
/// Supabase implementation: `SupabaseTournamentRepository`;
/// mock: `MockTournamentRepository`.
abstract class TournamentRepository {
  Future<TournamentPage> fetchTournaments(TournamentQuery query);

  Future<TournamentModel?> fetchById(String id);

  /// Tournaments owned by [ownerId] (organizer's "my events").
  Future<List<TournamentModel>> fetchByOwner(String ownerId);

  Future<TournamentModel> create(TournamentModel tournament);

  Future<TournamentModel> update(TournamentModel tournament);

  /// Sets how many teams were confirmed off the app for [tournament]
  /// (players who paid/confirmed outside the platform and never filed an
  /// inscription here). The displayed confirmed total is
  /// `confirmedTeams` (app rows) + this count. Owner-only; the generic
  /// [update] never writes it.
  Future<void> setManualConfirmed(TournamentModel tournament, int amount);

  /// Deletes an event and its inscriptions (owner only; RLS enforces it).
  /// The stored banner object, if any, is removed with it.
  Future<void> delete(String id);

  /// Stores the optional banner image for [tournamentId]; returns the path
  /// for `TournamentModel.bannerPath` (the caller persists it through
  /// [create]/[update]). Replaces any previous banner.
  Future<String> uploadBanner(String tournamentId, Uint8List bytes);

  /// Deletes the banner object at [path] — called once the row stopped
  /// pointing at it ([update] with `bannerPath: () => null`).
  Future<void> removeBanner(String path);
}
