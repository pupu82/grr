import 'package:flutter/material.dart';

import '../../../components/buttons/app_button.dart';
import '../../../components/dashboard/dashboard_kpi_card.dart';
import '../../../components/dashboard/dashboard_state_card.dart';
import '../../../components/dashboard/dashboard_status_chip.dart';
import '../../../constants/app_enums.dart';
import '../../../generated/localization/app_localizations.dart';
import '../../../model/report/session_summary.dart';
import '../../../model/user/user.dart';
import '../../../router/app_routes.dart';
import '../../../store/sessions/dashboard_metrics_store.dart';
import '../../../store/sessions/dashboard_sessions_store.dart';
import '../../../theme/app_theme.dart';
import '../../../utils/error_message.dart';
import '../../../utils/localized_labels.dart';
import '../../../utils/metric_format.dart';
import 'agreement_comparison_chart.dart';
import 'judgement_badge.dart';

/// Manager dashboard: read-only reporting over completed sessions.
///
/// Every rate and judgement comes from
/// `GET /api/v1/sessions/{session}/evaluation`; this screen never computes
/// them. The latest completed session provides the headline KPIs.
class ManagerDashboard extends StatefulWidget {
  const ManagerDashboard({
    super.key,
    required this.user,
    required this.sessionsStore,
    required this.metricsStore,
  });

  final User? user;
  final DashboardSessionsStore sessionsStore;
  final DashboardMetricsStore metricsStore;

  @override
  State<ManagerDashboard> createState() => _ManagerDashboardState();
}

class _ManagerDashboardState extends State<ManagerDashboard> {
  String? _metricsSessionId;

  @override
  void initState() {
    super.initState();
    widget.sessionsStore.addListener(_handleSessionsChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.sessionsStore.load();
      }
    });
  }

  @override
  void dispose() {
    widget.sessionsStore.removeListener(_handleSessionsChanged);
    super.dispose();
  }

  List<SessionSummary> get _completedSessions {
    return widget.sessionsStore.sessions
        .where((session) => session.status == SessionStatus.completed)
        .toList(growable: false);
  }

  void _handleSessionsChanged() {
    if (widget.sessionsStore.status != DashboardSessionsStatus.success) {
      return;
    }

    final completed = _completedSessions;
    if (completed.isEmpty) {
      if (_metricsSessionId != null) {
        _metricsSessionId = null;
        widget.metricsStore.clear();
      }
      return;
    }

    final latestId = completed.first.id;
    final metricsStore = widget.metricsStore;
    if (latestId == _metricsSessionId &&
        metricsStore.status == DashboardMetricsStatus.loading) {
      return;
    }
    _metricsSessionId = latestId;
    metricsStore.load(latestId);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([widget.sessionsStore, widget.metricsStore]),
      builder: (context, _) => _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);
    final sessionsStore = widget.sessionsStore;
    final metricsStore = widget.metricsStore;
    final sessions = sessionsStore.sessions;
    final completedSessions = _completedSessions;
    final agreement = metricsStore.result?.agreement;
    final metricsLoading =
        metricsStore.status == DashboardMetricsStatus.loading;
    final judgement = agreement?.judgement;

    if (sessionsStore.status == DashboardSessionsStatus.loading &&
        sessions.isEmpty) {
      return DashboardStateCard(
        icon: Icons.hourglass_empty,
        isLoading: true,
        title: l10n.dashboardLoadingSessions,
        message: l10n.dashboardLoadingSessionsHint,
      );
    }

    if (sessionsStore.status == DashboardSessionsStatus.error &&
        sessions.isEmpty) {
      return DashboardStateCard(
        icon: Icons.cloud_off_outlined,
        tone: DashboardStateTone.error,
        title: l10n.dashboardLoadFailed,
        message: localizeAppException(l10n, sessionsStore.error!),
        actionLabel: l10n.actionRetry,
        onAction: sessionsStore.refresh,
      );
    }

    // The agreement chart leads the panel so it is visible without scrolling on
    // a phone. The KPI tiles below repeat the two headline rates as detail.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LatestEvaluationCard(
          latestSession: completedSessions.isEmpty
              ? null
              : completedSessions.first,
          metricsStore: metricsStore,
          onOpenEvaluation: completedSessions.isEmpty
              ? null
              : () => _openEvaluation(context, completedSessions.first.id),
        ),
        const SizedBox(height: AppSpacing.xl),
        DashboardKpiGrid(
          children: [
            DashboardKpiCard(
              icon: Icons.verified_outlined,
              label: l10n.evaluationAllVsStandard,
              value: formatRate(context, agreement?.allVsStandard),
              caption: judgement == null
                  ? null
                  : localizeJudgement(l10n, judgement),
              badge: judgement == null
                  ? null
                  : JudgementBadge(judgement: judgement),
              isLoading: metricsLoading,
            ),
            DashboardKpiCard(
              icon: Icons.groups_outlined,
              label: l10n.evaluationBetweenAgreement,
              value: formatRate(context, agreement?.betweenAgreement),
              isLoading: metricsLoading,
            ),
            DashboardKpiCard(
              icon: Icons.task_alt,
              label: l10n.dashboardCompletedSessions,
              value: '${completedSessions.length}',
              accent: palette.success,
            ),
          ],
        ),
      ],
    );
  }

  void _openEvaluation(BuildContext context, String sessionId) {
    Navigator.of(context).pushNamed(AppRoutes.sessionEvaluation(sessionId));
  }
}

class _LatestEvaluationCard extends StatelessWidget {
  const _LatestEvaluationCard({
    required this.latestSession,
    required this.metricsStore,
    required this.onOpenEvaluation,
  });

  final SessionSummary? latestSession;
  final DashboardMetricsStore metricsStore;
  final VoidCallback? onOpenEvaluation;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);
    final session = latestSession;

    if (session == null) {
      return DashboardStateCard(
        icon: Icons.inbox_outlined,
        title: l10n.dashboardNoCompletedSessionsTitle,
        message: l10n.dashboardNoCompletedSessionsMessage,
      );
    }

    if (metricsStore.status == DashboardMetricsStatus.error) {
      return DashboardStateCard(
        icon: Icons.cloud_off_outlined,
        tone: DashboardStateTone.error,
        title: l10n.dashboardLoadFailed,
        message: localizeAppException(l10n, metricsStore.error!),
        actionLabel: l10n.actionRetry,
        onAction: () => metricsStore.load(session.id),
      );
    }

    if (metricsStore.status == DashboardMetricsStatus.idle ||
        metricsStore.status == DashboardMetricsStatus.loading) {
      return DashboardStateCard(
        icon: Icons.hourglass_empty,
        isLoading: true,
        title: l10n.dashboardLoadingEvaluation,
        message: l10n.dashboardLoadingEvaluationHint,
      );
    }

    final agreement = metricsStore.result?.agreement;
    if (agreement == null) {
      return DashboardStateCard(
        icon: Icons.info_outline,
        title: l10n.dashboardLatestEvaluation,
        message: l10n.evaluationNotAvailable,
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.dashboardLatestEvaluation,
                        style: AppTextStyles.caption.copyWith(
                          letterSpacing: 0.6,
                          fontWeight: FontWeight.w700,
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        session.token ?? session.id,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.title.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        formatDate(context, session.sessionDate),
                        style: AppTextStyles.caption.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                JudgementBadge(judgement: agreement.judgement),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            // The chart comes before the context counters so it stays inside
            // the first screenful on a phone.
            if (agreement.hasRates)
              AgreementComparisonChart(
                allVsStandard: agreement.allVsStandard,
                betweenAgreement: agreement.betweenAgreement,
                height: 180,
              )
            else
              Text(
                l10n.evaluationAgreementUnavailableHint,
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              children: [
                DashboardContextChip(
                  label: l10n.evaluationComparedSamples,
                  value: formatCount(context, agreement.comparedSamples),
                ),
                DashboardContextChip(
                  label: l10n.evaluationExcludedSamples,
                  value: formatCount(context, agreement.excludedSamples),
                ),
                DashboardContextChip(
                  label: l10n.evaluationParticipantsCompared,
                  value: formatCount(context, agreement.participantsCompared),
                ),
              ],
            ),
            if (onOpenEvaluation != null) ...[
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: l10n.dashboardOpenEvaluation,
                variant: AppButtonVariant.outline,
                icon: Icons.insights_outlined,
                expand: false,
                onPressed: onOpenEvaluation,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
