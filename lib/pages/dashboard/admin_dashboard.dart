import 'package:flutter/material.dart';

import '../../../components/dashboard/dashboard_kpi_card.dart';
import '../../../components/dashboard/dashboard_section_header.dart';
import '../../../components/dashboard/dashboard_skeleton.dart';
import '../../../components/dashboard/dashboard_state_card.dart';
import '../../../constants/app_enums.dart';
import '../../../generated/localization/app_localizations.dart';
import '../../../model/user/user.dart';
import '../../../store/sessions/dashboard_sessions_store.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/error_message.dart';
import 'session_actions.dart';
import 'session_status_chart.dart';
import 'session_summary_card.dart';

/// Admin dashboard: audit focus with actionable force-close operations.
class AdminDashboard extends StatefulWidget {
  const AdminDashboard({
    super.key,
    required this.user,
    required this.sessionsStore,
  });

  final User? user;
  final DashboardSessionsStore sessionsStore;

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.sessionsStore.load();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.sessionsStore,
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);
    final store = widget.sessionsStore;
    final sessions = store.sessions;
    final inProgressSessions = sessions
        .where((session) => session.status == SessionStatus.inProgress)
        .toList(growable: false);
    final completedSessions = sessions
        .where((session) => session.status == SessionStatus.completed)
        .toList(growable: false);

    if (store.status == DashboardSessionsStatus.loading && sessions.isEmpty) {
      return DashboardSkeleton.overview(
        semanticLabel:
            '${l10n.dashboardLoadingSessions} ${l10n.dashboardLoadingSessionsHint}',
      );
    }

    if (store.status == DashboardSessionsStatus.error && sessions.isEmpty) {
      return DashboardStateCard(
        icon: Icons.cloud_off_outlined,
        tone: DashboardStateTone.error,
        title: l10n.dashboardLoadFailed,
        message: localizeAppException(l10n, store.error!),
        actionLabel: l10n.actionRetry,
        onAction: store.refresh,
      );
    }

    // The composition chart leads the panel so it is visible without scrolling
    // on a phone; the KPI tiles repeat the same counts as supporting detail.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (sessions.isEmpty)
          DashboardStateCard(
            icon: Icons.inbox_outlined,
            title: l10n.dashboardNoSessionsTitle,
            message: l10n.dashboardNoSessionsMessage,
          )
        else
          SessionStatusChart(sessions: sessions),
        const SizedBox(height: AppSpacing.xl),
        DashboardKpiGrid(
          children: [
            DashboardKpiCard(
              icon: Icons.pending_actions_outlined,
              label: l10n.dashboardActiveSessions,
              value: '${inProgressSessions.length}',
              accent: palette.warning,
            ),
            DashboardKpiCard(
              icon: Icons.verified_outlined,
              label: l10n.dashboardCompletedSessions,
              value: '${completedSessions.length}',
              accent: palette.success,
            ),
            DashboardKpiCard(
              icon: Icons.layers_outlined,
              label: l10n.dashboardTotalSessions,
              value: '${sessions.length}',
            ),
          ],
        ),
        if (sessions.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xl),
          DashboardSectionHeader(title: l10n.dashboardAuditAttention),
          const SizedBox(height: AppSpacing.md),
          if (inProgressSessions.isEmpty)
            DashboardStateCard(
              icon: Icons.task_alt,
              title: l10n.dashboardNoActiveSessionsTitle,
              message: l10n.dashboardNoActiveSessionsMessage,
            )
          else
            Column(
              children: [
                for (
                  var index = 0;
                  index < inProgressSessions.length;
                  index++
                ) ...[
                  if (index > 0) const SizedBox(height: AppSpacing.md),
                  SessionSummaryCard(
                    session: inProgressSessions[index],
                    actionLabel: l10n.dashboardForceClose,
                    actionIcon: Icons.stop_circle_outlined,
                    isActionLoading: store.isClosing(
                      inProgressSessions[index].id,
                    ),
                    onAction: () => confirmForceCloseSession(
                      context: context,
                      store: store,
                      session: inProgressSessions[index],
                    ),
                  ),
                ],
              ],
            ),
        ],
      ],
    );
  }
}
