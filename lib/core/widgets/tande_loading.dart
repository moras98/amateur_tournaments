import 'package:tande/core/theme/app_gradients.dart';
import 'package:tande/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Branded full-screen loader used while a provider resolves its first value.
///
/// A bare spinner in the middle of a blank screen reads as "the app is
/// thinking"; the mark inside the progress ring keeps the screen on-brand and
/// tells the user *what* is loading. Button-level spinners stay untouched:
/// this is only for screen-sized waits.
class TandeLoading extends StatelessWidget {
  const TandeLoading({super.key, this.label});

  /// Optional context line ("Cargando eventos…"). Defaults to a generic
  /// localized loading label.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Semantics(
        liveRegion: true,
        label: label ?? l10n.loading,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 72,
              height: 72,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const SizedBox.expand(
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                  Container(
                    width: 54,
                    height: 54,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppGradients.brand,
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: Image.asset('assets/icon_white.png'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              label ?? l10n.loading,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
