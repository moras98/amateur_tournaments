import 'package:flutter/material.dart';

/// The app's load-failure state.
///
/// A raw exception string in the middle of the screen reads as a crash and
/// leaks backend detail the user can't act on. This mirrors
/// [TandeEmptyState]'s shape (tinted squircle, bold title, quiet body) but
/// uses the error palette and offers the one action that helps: retry.
class TandeErrorState extends StatelessWidget {
  const TandeErrorState({
    super.key,
    required this.title,
    required this.body,
    this.onRetry,
    this.retryLabel,
    this.retryIcon = Icons.refresh_rounded,
    this.icon = Icons.cloud_off_rounded,
  }) : assert(
         onRetry == null || retryLabel != null,
         'retryLabel is required when onRetry is set',
       );

  final String title;
  final String body;
  final VoidCallback? onRetry;
  final String? retryLabel;
  final IconData retryIcon;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 32, 32, 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                color: scheme.errorContainer.withValues(alpha: 0.55),
                border: Border.all(color: scheme.error.withValues(alpha: 0.18)),
              ),
              child: Icon(icon, size: 34, color: scheme.error),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              FilledButton.tonalIcon(
                onPressed: onRetry,
                icon: Icon(retryIcon, size: 18),
                label: Text(retryLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
