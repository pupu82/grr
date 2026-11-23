import 'package:flutter/material.dart';

import '../../../components/dashboard/dashboard_kpi_card.dart';
import '../../../components/dashboard/dashboard_section_header.dart';
import '../../../components/dashboard/dashboard_skeleton.dart';
import '../../../components/dashboard/dashboard_state_card.dart';
import '../../../constants/app_enums.dart';
import '../../../generated/localization/app_localizations.dart';
import '../../../model/report/session_summary.dart';
import '../../../model/user/user.dart';
import '../../../router/app_routes.dart';
import '../../../store/sessions/dashboard_sessions_store.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/error_message.dart';
import 'session_status_chart.dart';
import 'session_summary_card.dart';

/// Inspector dashboard: operational focus on the sessions they participate in.
///
/// The inspector never reads the evaluation endpoint, so this screen only
/// displays session data returned by `GET /api/v1/sessions`.
class InspectorDashboard extends StatefulWidget {
  const InspectorDashboard({
    super.key,
    required this.user,
    required this.sessionsStore,
  });

  final User? user;
  final DashboardSessionsStore sessionsStore;

  @override
  State<InspectorDashboard> createState() => _InspectorDashboardState();
}

class _InspectorDashboardState extends State<InspectorDashboard> {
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

  Future<void> _openDetail(SessionSummary session) async {
    await Navigator.of(context).pushNamed(AppRoutes.sessionDetail(session.id));
    if (!mounted) {
      return;
    }
    await widget.sessionsStore.refresh();
  }

  Future<void> _openRun(SessionSummary session) async {
    await Navigator.of(context).pushNamed(AppRoutes.sessionRun(session.id));
    if (!mounted) {
      return;
    }
    await widget.sessionsStore.refresh();
  }

  Widget _buildContent(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);
    final store = widget.sessionsStore;
    final sessions = store.sessions;
    final activeSessions = sessions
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
              icon: Icons.play_circle_outline,
              label: l10n.dashboardActiveSessions,
              value: '${activeSessions.length}',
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
          DashboardSectionHeader(title: l10n.dashboardActiveSessions),
          const SizedBox(height: AppSpacing.md),
          if (activeSessions.isEmpty)
            DashboardStateCard(
              icon: Icons.task_alt,
              title: l10n.dashboardNoActiveSessionsTitle,
              message: l10n.dashboardNoActiveSessionsMessage,
            )
          else
            _SessionList(
              sessions: activeSessions,
              onOpen: _openDetail,
              onQuickStart: _openRun,
            ),
        ],
      ],
    );
  }
}

class _SessionList extends StatelessWidget {
  const _SessionList({required this.sessions, this.onOpen, this.onQuickStart});

  final List<SessionSummary> sessions;
  final Future<void> Function(SessionSummary session)? onOpen;
  final Future<void> Function(SessionSummary session)? onQuickStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Column(
      children: [
        for (var index = 0; index < sessions.length; index++) ...[
          if (index > 0) const SizedBox(height: AppSpacing.md),
          SessionSummaryCard(
            session: sessions[index],
            onTap: onOpen == null ? null : () => onOpen!(sessions[index]),
            actionLabel: onQuickStart == null
                ? null
                : l10n.inspectionRunStartAction,
            actionIcon: Icons.play_arrow_outlined,
            onAction: onQuickStart == null
                ? null
                : () => onQuickStart!(sessions[index]),
          ),
        ],
      ],
    );
  }
}
