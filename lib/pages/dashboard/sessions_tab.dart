import 'package:flutter/material.dart';

import '../../components/dashboard/dashboard_state_card.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/report/session_summary.dart';
import '../../model/user/user.dart';
import '../../router/app_routes.dart';
import '../../store/sessions/dashboard_sessions_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/error_message.dart';
import 'session_actions.dart';
import 'session_summary_card.dart';

/// Full session browser used by the "Sessions" tab of the dashboard.
///
/// The list comes from `GET /api/v1/sessions`; filtering happens on the data
/// the backend already returned and never changes authorization. Actions are
/// shown per role, but Laravel still authorizes every request.
class SessionsTab extends StatefulWidget {
  const SessionsTab({
    super.key,
    required this.user,
    required this.sessionsStore,
  });

  final User? user;
  final DashboardSessionsStore sessionsStore;

  @override
  State<SessionsTab> createState() => _SessionsTabState();
}

class _SessionsTabState extends State<SessionsTab> {
  /// `null` shows every session returned by the backend.
  SessionStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return ListenableBuilder(
      listenable: widget.sessionsStore,
      builder: (context, _) => _buildContent(context, l10n),
    );
  }

  Widget _buildContent(BuildContext context, AppLocalizations l10n) {
    final store = widget.sessionsStore;
    final sessions = store.sessions;

    if (store.status == DashboardSessionsStatus.loading && sessions.isEmpty) {
      return _scrollable(
        DashboardStateCard(
          icon: Icons.hourglass_empty,
          isLoading: true,
          title: l10n.dashboardLoadingSessions,
          message: l10n.dashboardLoadingSessionsHint,
        ),
      );
    }

    if (store.status == DashboardSessionsStatus.error && sessions.isEmpty) {
      return _scrollable(
        DashboardStateCard(
          icon: Icons.cloud_off_outlined,
          tone: DashboardStateTone.error,
          title: l10n.dashboardLoadFailed,
          message: localizeAppException(l10n, store.error!),
          actionLabel: l10n.actionRetry,
          onAction: store.refresh,
        ),
      );
    }

    if (sessions.isEmpty) {
      return _scrollable(
        DashboardStateCard(
          icon: Icons.inbox_outlined,
          title: l10n.dashboardNoSessionsTitle,
          message: l10n.dashboardNoSessionsMessage,
        ),
      );
    }

    final filtered = _statusFilter == null
        ? sessions
        : sessions
              .where((session) => session.status == _statusFilter)
              .toList(growable: false);

    return RefreshIndicator(
      onRefresh: store.refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xl,
          AppSpacing.xxl,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SessionFilterBar(
                  selected: _statusFilter,
                  onChanged: (status) => setState(() => _statusFilter = status),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (filtered.isEmpty)
                  DashboardStateCard(
                    icon: Icons.filter_alt_off_outlined,
                    title: l10n.sessionsEmptyFilterTitle,
                    message: l10n.sessionsEmptyFilterMessage,
                  )
                else
                  for (var index = 0; index < filtered.length; index++) ...[
                    if (index > 0) const SizedBox(height: AppSpacing.md),
                    _buildSessionCard(context, l10n, filtered[index]),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _scrollable(Widget child) {
    return RefreshIndicator(
      onRefresh: widget.sessionsStore.refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _buildSessionCard(
    BuildContext context,
    AppLocalizations l10n,
    SessionSummary session,
  ) {
    final role = widget.user?.role;

    if (session.status == SessionStatus.completed &&
        (role == UserRole.admin || role == UserRole.manager)) {
      return SessionSummaryCard(
        session: session,
        actionLabel: l10n.dashboardOpenEvaluation,
        actionIcon: Icons.insights_outlined,
        onAction: () =>
            Navigator.of(context)
                .pushNamed(AppRoutes.sessionEvaluation(session.id)),
      );
    }

    if (session.status == SessionStatus.inProgress && role == UserRole.admin) {
      return SessionSummaryCard(
        session: session,
        actionLabel: l10n.dashboardForceClose,
        actionIcon: Icons.stop_circle_outlined,
        isActionLoading: widget.sessionsStore.isClosing(session.id),
        onAction: () => confirmForceCloseSession(
          context: context,
          store: widget.sessionsStore,
          session: session,
        ),
      );
    }

    if (session.status == SessionStatus.inProgress &&
        role == UserRole.inspector) {
      return SessionSummaryCard(
        session: session,
        actionLabel: l10n.dashboardQuickStart,
        actionIcon: Icons.play_arrow_outlined,
        onAction: () => showSessionFeatureComingSoon(context),
      );
    }

    return SessionSummaryCard(session: session);
  }
}

class _SessionFilterBar extends StatelessWidget {
  const _SessionFilterBar({required this.selected, required this.onChanged});

  final SessionStatus? selected;
  final ValueChanged<SessionStatus?> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);

    final options = <_FilterOption>[
      _FilterOption(label: l10n.sessionsFilterAll, status: null),
      _FilterOption(
        label: l10n.sessionStatusDraft,
        status: SessionStatus.draft,
      ),
      _FilterOption(
        label: l10n.sessionStatusInProgress,
        status: SessionStatus.inProgress,
      ),
      _FilterOption(
        label: l10n.sessionStatusCompleted,
        status: SessionStatus.completed,
      ),
    ];

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final option in options)
          FilterChip(
            label: Text(option.label),
            selected: selected == option.status,
            showCheckmark: false,
            labelStyle: AppTextStyles.label.copyWith(
              color: selected == option.status
                  ? palette.accent
                  : palette.textSecondary,
              fontWeight: selected == option.status
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
            backgroundColor: palette.surfaceRaised,
            selectedColor: palette.accent.withValues(alpha: 0.12),
            side: BorderSide(
              color: selected == option.status
                  ? palette.accent.withValues(alpha: 0.45)
                  : palette.border,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            onSelected: (_) => onChanged(option.status),
          ),
      ],
    );
  }
}

class _FilterOption {
  const _FilterOption({required this.label, required this.status});

  final String label;
  final SessionStatus? status;
}
