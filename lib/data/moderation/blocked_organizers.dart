import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// An organizer the signed-in user blocked from their device.
///
/// The name is stored alongside the id so the blocked list can show who is
/// blocked without another network call; it is only a local label.
class BlockedOrganizer {
  const BlockedOrganizer({required this.id, required this.name});

  final String id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  factory BlockedOrganizer.fromJson(Map<String, dynamic> json) {
    return BlockedOrganizer(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }
}

/// Persists the local block list.
abstract class BlockedOrganizersStore {
  Future<List<BlockedOrganizer>> load();
  Future<void> save(List<BlockedOrganizer> blocked);
}

/// `shared_preferences`-backed store. Failures (e.g. a test without the
/// platform channel) degrade to "nothing blocked" instead of breaking Explore.
class SharedPrefsBlockedOrganizersStore implements BlockedOrganizersStore {
  static const _key = 'blocked_organizers_v1';

  @override
  Future<List<BlockedOrganizer>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map(
            (entry) =>
                BlockedOrganizer.fromJson(Map<String, dynamic>.from(entry)),
          )
          .where((organizer) => organizer.id.isNotEmpty)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  @override
  Future<void> save(List<BlockedOrganizer> blocked) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode(blocked.map((organizer) => organizer.toJson()).toList()),
      );
    } catch (_) {
      // Best-effort: a failed local write must never break the UI.
    }
  }
}

final blockedOrganizersStoreProvider = Provider<BlockedOrganizersStore>(
  (ref) => SharedPrefsBlockedOrganizersStore(),
);

/// The local block list, kept in memory and mirrored to the store.
class BlockedOrganizersController
    extends AsyncNotifier<List<BlockedOrganizer>> {
  @override
  Future<List<BlockedOrganizer>> build() {
    return ref.watch(blockedOrganizersStoreProvider).load();
  }

  Future<void> block(BlockedOrganizer organizer) async {
    final current = await future;
    if (current.any((entry) => entry.id == organizer.id)) return;
    final next = [...current, organizer];
    await ref.read(blockedOrganizersStoreProvider).save(next);
    state = AsyncData(next);
  }

  Future<void> unblock(String id) async {
    final current = await future;
    final next = current.where((entry) => entry.id != id).toList();
    if (next.length == current.length) return;
    await ref.read(blockedOrganizersStoreProvider).save(next);
    state = AsyncData(next);
  }
}

final blockedOrganizersProvider =
    AsyncNotifierProvider<BlockedOrganizersController, List<BlockedOrganizer>>(
      BlockedOrganizersController.new,
    );

/// Owner ids to hide from Explore. Empty until the list loads.
final blockedOrganizerIdsProvider = Provider<Set<String>>((ref) {
  final blocked = ref.watch(blockedOrganizersProvider).valueOrNull;
  if (blocked == null || blocked.isEmpty) return const <String>{};
  return blocked.map((organizer) => organizer.id).toSet();
});
