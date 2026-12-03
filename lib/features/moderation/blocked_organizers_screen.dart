import 'package:tande/core/widgets/tande_toast.dart';
import 'package:tande/core/widgets/tande_error_state.dart';
import 'package:tande/core/widgets/tande_empty_state.dart';
import 'package:tande/core/widgets/tande_loading.dart';
import 'package:tande/data/moderation/blocked_organizers.dart';
import 'package:tande/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Organizers blocked on this device. Play's UGC policy asks for a block
/// mechanism, and an unblock path keeps it reversible.
class BlockedOrganizersScreen extends ConsumerWidget {
  const BlockedOrganizersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.blockedOrganizers)),
      body: ref
          .watch(blockedOrganizersProvider)
          .when(
            loading: () => const TandeLoading(),
            error: (error, _) => TandeErrorState(
              title: l10n.loadErrorTitle,
              body: l10n.loadErrorBody,
              retryLabel: l10n.retry,
              onRetry: () => ref.invalidate(blockedOrganizersProvider),
            ),
            data: (blocked) {
              if (blocked.isEmpty) {
                return TandeEmptyState(
                  icon: Icons.block_outlined,
                  title: l10n.blockedOrganizers,
                  body: l10n.blockedOrganizersEmpty,
                );
              }
              return ListView.separated(
                itemCount: blocked.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final organizer = blocked[index];
                  final name = organizer.name.isEmpty
                      ? l10n.organizerFallback
                      : organizer.name;
                  return ListTile(
                    leading: const Icon(Icons.block_outlined),
                    title: Text(name),
                    subtitle: Text(l10n.blockedOrganizersHint),
                    trailing: TextButton(
                      onPressed: () async {
                        await ref
                            .read(blockedOrganizersProvider.notifier)
                            .unblock(organizer.id);
                        if (!context.mounted) return;
                        showTandeToast(
                          context,
                          l10n.unblockedOrganizer(name),
                          kind: ToastKind.success,
                        );
                      },
                      child: Text(l10n.unblockOrganizer),
                    ),
                  );
                },
              );
            },
          ),
    );
  }
}
