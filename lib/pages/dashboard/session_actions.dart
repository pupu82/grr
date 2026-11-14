import 'package:flutter/cupertino.dart'
    show CupertinoAlertDialog, CupertinoDialogAction, showCupertinoDialog;
import 'package:flutter/material.dart';

import '../../generated/localization/app_localizations.dart';
import '../../model/report/session_summary.dart';
import '../../store/sessions/dashboard_sessions_store.dart';
import '../../utils/app_exception.dart';
import '../../utils/error_message.dart';

/// Asks the admin for confirmation and force-closes [session].
///
/// Laravel remains the authority: the request fails with `forbidden` or
/// `validation_failed` when the account or the session status does not allow
/// it, and the error is localized for the user.
Future<void> confirmForceCloseSession({
  required BuildContext context,
  required DashboardSessionsStore store,
  required SessionSummary session,
}) async {
  final l10n = AppLocalizations.of(context);
  final confirmed = await showCupertinoDialog<bool>(
    context: context,
    builder: (dialogContext) => CupertinoAlertDialog(
      title: Text(l10n.dashboardForceClose),
      content: Text(l10n.forceCloseConfirmMessage),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(l10n.actionCancel),
        ),
        CupertinoDialogAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: Text(l10n.dashboardForceClose),
        ),
      ],
    ),
  );

  if (confirmed != true || !context.mounted) {
    return;
  }

  try {
    await store.closeSession(session.id);
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.dashboardForceCloseSuccess)));
  } on AppException catch (error) {
    if (!context.mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(localizeAppException(l10n, error))));
  }
}

/// Feedback for session actions that have no route in this client yet.
void showSessionFeatureComingSoon(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(l10n.featureComingSoon)));
}
