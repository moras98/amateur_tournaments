import 'package:tande/core/theme/adaptive.dart';
import 'package:tande/data/repositories/moderation_repository.dart';
import 'package:tande/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// What the report dialog collected.
class ReportDialogResult {
  const ReportDialogResult({required this.reason, this.details = ''});

  final ReportReason reason;
  final String details;
}

Future<ReportDialogResult?> showReportDialog(BuildContext context) {
  return showDialog<ReportDialogResult>(
    context: context,
    builder: (_) => const ReportDialog(),
  );
}

/// Asks for a reason and optional details before writing `public.reports`
/// (migration 0018). The reason is mandatory: a bare "report" is hard to act
/// on and the store policies expect a usable reporting flow.
class ReportDialog extends StatefulWidget {
  const ReportDialog({super.key});

  @override
  State<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<ReportDialog> {
  final _details = TextEditingController();
  ReportReason? _reason;

  static const _reasons = [
    ReportReason.spam,
    ReportReason.scam,
    ReportReason.offensive,
    ReportReason.wrongInfo,
    ReportReason.other,
  ];

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  String _reasonLabel(AppLocalizations l10n, ReportReason reason) {
    return switch (reason) {
      ReportReason.spam => l10n.reportReasonSpam,
      ReportReason.scam => l10n.reportReasonScam,
      ReportReason.offensive => l10n.reportReasonOffensive,
      ReportReason.wrongInfo => l10n.reportReasonWrongInfo,
      ReportReason.other => l10n.reportReasonOther,
    };
  }

  void _submit() {
    final reason = _reason;
    if (reason == null) return;
    Navigator.of(
      context,
    ).pop(ReportDialogResult(reason: reason, details: _details.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    final body = ConstrainedBox(
      // The reason list + details field can exceed a short screen at
      // large text sizes; the dialog stays usable instead of overflowing.
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.5,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.reportEventBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            RadioGroup<ReportReason>(
              groupValue: _reason,
              onChanged: (value) => setState(() => _reason = value),
              child: Column(
                children: [
                  for (final reason in _reasons)
                    RadioListTile<ReportReason>(
                      value: reason,
                      contentPadding: EdgeInsets.zero,
                      title: Text(_reasonLabel(l10n, reason)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _details,
              minLines: 2,
              maxLines: 3,
              maxLength: 500,
              decoration: InputDecoration(
                labelText: l10n.reportDetailsLabel,
                alignLabelWithHint: true,
              ),
            ),
          ],
        ),
      ),
    );

    if (isCupertino(context)) {
      return CupertinoCloseAlert(
        title: l10n.reportEventTitle,
        content: body,
        confirmLabel: l10n.reportSubmit,
        confirmEnabled: _reason != null,
        onConfirm: _submit,
      );
    }

    return CloseTopDialog(
      icon: Icons.flag_outlined,
      title: l10n.reportEventTitle,
      confirmLabel: l10n.reportSubmit,
      confirmEnabled: _reason != null,
      onConfirm: _submit,
      body: body,
    );
  }
}
