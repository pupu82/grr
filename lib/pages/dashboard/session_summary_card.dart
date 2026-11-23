import 'package:flutter/material.dart';

import '../../components/buttons/app_button.dart';
import '../../components/dashboard/dashboard_status_chip.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/report/session_summary.dart';
import '../../theme/app_theme.dart';
import '../../utils/localized_labels.dart';
import '../../utils/metric_format.dart';

/// Color used for a backend session status.
Color sessionStatusColor(AppPalette palette, SessionStatus? status) {
  return switch (status) {
    SessionStatus.draft => palette.textSecondary,
    SessionStatus.inProgress => palette.warning,
    SessionStatus.completed => palette.success,
    null => palette.textSecondary,
  };
}

/// Card that summarizes one inspection session.
///
/// Feature widget: it renders a typed [SessionSummary] and forwards the action
/// callback. It never requests data.
class SessionSummaryCard extends StatelessWidget {
  const SessionSummaryCard({
    super.key,
    required this.session,
    this.onTap,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.isActionLoading = false,
  });

  final SessionSummary session;

  /// Opens the session detail. Tapping the action button only triggers
  /// [onAction].
  final VoidCallback? onTap;

  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final bool isActionLoading;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);
    final status = session.status;
    final statusTint = sessionStatusColor(palette, status);
    final token = session.token ?? session.id;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: statusTint, width: 4)),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: statusTint.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                      child: Icon(
                        _statusIcon(status),
                        size: 20,
                        color: statusTint,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            token,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.sectionTitle.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              DashboardStatusChip(
                                label: localizeSessionStatus(l10n, status),
                                color: statusTint,
                              ),
                              Text(
                                formatDate(context, session.sessionDate),
                                style: AppTextStyles.caption.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (session.samplesCount != null ||
                    session.participantsCount != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      if (session.samplesCount != null)
                        DashboardStatusChip(
                          icon: Icons.inventory_2_outlined,
                          label: l10n.dashboardSamplesCount(
                            session.samplesCount!,
                          ),
                          color: palette.textSecondary,
                        ),
                      if (session.participantsCount != null)
                        DashboardStatusChip(
                          icon: Icons.groups_outlined,
                          label: l10n.dashboardParticipantsCount(
                            session.participantsCount!,
                          ),
                          color: palette.textSecondary,
                        ),
                    ],
                  ),
                ],
                if (actionLabel != null && onAction != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: AppButton(
                      label: actionLabel!,
                      variant: AppButtonVariant.outline,
                      icon: actionIcon,
                      expand: false,
                      isLoading: isActionLoading,
                      onPressed: onAction,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static IconData _statusIcon(SessionStatus? status) {
    return switch (status) {
      SessionStatus.draft => Icons.edit_note_outlined,
      SessionStatus.inProgress => Icons.play_circle_outline,
      SessionStatus.completed => Icons.verified_outlined,
      null => Icons.help_outline,
    };
  }
}
