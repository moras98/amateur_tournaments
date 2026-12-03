import 'package:flutter/foundation.dart';

/// Logs a failed user action for diagnostics without putting backend text in
/// the UI.
///
/// Toasts are user-facing: a `PostgrestException` or `SocketException` there
/// is noise (and can leak internal details), so screens show localized,
/// actionable copy and pass the raw error here instead.
void logActionError(String action, Object error) {
  if (kDebugMode) debugPrint('[$action] $error');
}
