import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/buttons/app_button.dart';
import '../../components/dashboard/dashboard_skeleton.dart';
import '../../components/dashboard/dashboard_state_card.dart';
import '../../components/forms/selection_picker.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/report/session_summary.dart';
import '../../model/user/user.dart';
import '../../router/app_routes.dart';
import '../../store/master_data/master_data_store.dart';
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

  // Team and part type are backend filters, so their selection follows the
  // store state. The labels are kept locally to avoid reading another store in
  // build() and to keep this page usable without a MasterDataStore provider.
  int? _teamIdFilter;
  List<int> _partTypeIdsFilter = const <int>[];
  String? _teamFilterLabel;
  String? _partTypeFilterLabel;

  bool get _isAdmin => widget.user?.role == UserRole.admin;

  /// Opens the Cupertino picker for the team filter.
  Future<void> _pickTeamFilter() async {
    final l10n = AppLocalizations.of(context);
    final masterDataStore = context.read<MasterDataStore>();
    if (masterDataStore.teams.isEmpty) {
      await masterDataStore.ensureLoaded();
      // The picker needs the complete, unfiltered team list.
      await masterDataStore.ensureSectionLoaded(MasterDataSection.teams);
    }
    if (!mounted) {
      return;
    }

    final teamNames = <int, String>{
      for (final team in masterDataStore.teams) team.id: team.name,
    };
    final selection = await showAppFilterPicker<int>(
      context: context,
      title: l10n.sessionsFilterTeam,
      items: teamNames.keys.toList(growable: false),
      selected: _teamIdFilter,
      labelOf: (id) => teamNames[id] ?? '',
      allLabel: l10n.sessionsAllTeams,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.actionSelect,
    );
    if (selection == null || !mounted) {
      return;
    }

    final teamId = selection.value;
    setState(() {
      _teamIdFilter = teamId;
      _teamFilterLabel = teamId == null ? null : teamNames[teamId];
    });
    await widget.sessionsStore.load(
      status: widget.sessionsStore.statusFilter,
      teamId: teamId,
      partTypeIds: widget.sessionsStore.partTypeIdsFilter.isEmpty
          ? null
          : widget.sessionsStore.partTypeIdsFilter,
    );
  }

  /// Opens the Cupertino picker for the part type filter.
  Future<void> _pickPartTypeFilter() async {
    final l10n = AppLocalizations.of(context);
    final masterDataStore = context.read<MasterDataStore>();
    if (masterDataStore.partTypes.isEmpty) {
      await masterDataStore.ensureLoaded();
      // The picker needs the complete, unfiltered part type list.
      await masterDataStore.ensureSectionLoaded(MasterDataSection.partTypes);
    }
    if (!mounted) {
      return;
    }

    final partTypeNames = <int, String>{
      for (final partType in masterDataStore.partTypes)
        partType.id: partType.name,
    };

    // Use a multi-select bottom sheet instead of single-select picker
    final selected = <int>{..._partTypeIdsFilter};
    final result = await showModalBottomSheet<List<int>>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            final palette = AppPalette.of(context);
            final partTypes = masterDataStore.partTypes;

            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.actionCancel),
                      ),
                      Expanded(
                        child: Text(
                          l10n.sessionsFilterPartType,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.label.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            Navigator.of(context).pop(selected.toList()),
                        child: Text(l10n.actionSelect),
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final partType in partTypes)
                        CheckboxListTile(
                          title: Text(partType.name),
                          value: selected.contains(partType.id),
                          onChanged: (checked) {
                            setState(() {
                              if (checked == true) {
                                selected.add(partType.id);
                              } else {
                                selected.remove(partType.id);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (result == null || !mounted) {
      return;
    }

    final partTypeIds = result;
    setState(() {
      _partTypeIdsFilter = partTypeIds;
      final label = partTypeIds.isEmpty
          ? null
          : partTypeIds
                .map((id) => partTypeNames[id])
                .whereType<String>()
                .join(', ');
      _partTypeFilterLabel = label?.isEmpty ?? true ? null : label;
    });
    await widget.sessionsStore.load(
      status: widget.sessionsStore.statusFilter,
      teamId: widget.sessionsStore.teamIdFilter,
      partTypeIds: partTypeIds.isEmpty ? null : partTypeIds,
    );
  }

  /// Opens the create flow, then the detail page of the new session.
  Future<void> _openCreateSession() async {
    // The router builds untyped MaterialPageRoutes, so push without a type
    // argument and cast the popped value instead. pushNamed<String> makes the
    // Navigator cast the route itself and fails at runtime.
    final createdId = await Navigator.of(
      context,
    ).pushNamed(AppRoutes.sessionCreate) as String?;
    if (!mounted) {
      return;
    }
    if (createdId != null) {
      await Navigator.of(context).pushNamed(AppRoutes.sessionDetail(createdId));
    }
    if (!mounted) {
      return;
    }
    await widget.sessionsStore.refresh();
  }

  Future<void> _openDetail(SessionSummary session) async {
    await Navigator.of(context).pushNamed(AppRoutes.sessionDetail(session.id));
    if (!mounted) {
      return;
    }
    await widget.sessionsStore.refresh();
  }

  /// Opens the inspector run and refreshes the list when it closes.
  Future<void> _openRun(SessionSummary session) async {
    await Navigator.of(context).pushNamed(AppRoutes.sessionRun(session.id));
    if (!mounted) {
      return;
    }
    await widget.sessionsStore.refresh();
  }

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
        DashboardSkeleton.list(
          semanticLabel:
              '${l10n.dashboardLoadingSessions} ${l10n.dashboardLoadingSessionsHint}',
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
          actionLabel: _isAdmin ? l10n.sessionsCreateAction : null,
          actionIcon: Icons.add_rounded,
          onAction: _isAdmin ? _openCreateSession : null,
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
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isAdmin) ...[
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: AppButton(
                        label: l10n.sessionsCreateAction,
                        icon: Icons.add_rounded,
                        expand: false,
                        onPressed: _openCreateSession,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],
                  _SessionResourceFilterBar(
                    teamLabel: _teamFilterLabel ?? l10n.sessionsAllTeams,
                    partTypeLabel:
                        _partTypeFilterLabel ?? l10n.sessionsAllPartTypes,
                    onPickTeam: _pickTeamFilter,
                    onPickPartType: _pickPartTypeFilter,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _SessionFilterBar(
                    selected: _statusFilter,
                    onChanged: (status) =>
                        setState(() => _statusFilter = status),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
          if (filtered.isEmpty)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: DashboardStateCard(
                  icon: Icons.filter_alt_off_outlined,
                  title: l10n.sessionsEmptyFilterTitle,
                  message: l10n.sessionsEmptyFilterMessage,
                ),
              ),
            )
          else
            SliverList.builder(
              itemCount: filtered.length + 1,
              itemBuilder: (context, index) {
                if (index == filtered.length) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.md,
                      AppSpacing.xl,
                      AppSpacing.xxl,
                    ),
                    child: _buildLoadMore(store, l10n),
                  );
                }
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    index == 0 ? 0 : AppSpacing.md,
                    AppSpacing.xl,
                    0,
                  ),
                  child: _buildSessionCard(context, l10n, filtered[index]),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildLoadMore(DashboardSessionsStore store, AppLocalizations l10n) {
    if (!store.hasMore) {
      return const SizedBox(height: AppSpacing.lg);
    }

    final isLoading = store.isLoadingMore;
    return Center(
      child: AppButton(
        label: l10n.actionLoadMore,
        variant: AppButtonVariant.outline,
        isLoading: isLoading,
        expand: false,
        onPressed: isLoading ? null : store.loadMore,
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
        onTap: () => _openDetail(session),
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
        onTap: () => _openDetail(session),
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
        onTap: () => _openDetail(session),
        actionLabel: l10n.inspectionRunStartAction,
        actionIcon: Icons.play_arrow_outlined,
        onAction: () => _openRun(session),
      );
    }

    return SessionSummaryCard(
      session: session,
      onTap: () => _openDetail(session),
    );
  }
}

/// Backend filters shown next to the client-side status chips.
class _SessionResourceFilterBar extends StatelessWidget {
  const _SessionResourceFilterBar({
    required this.teamLabel,
    required this.partTypeLabel,
    required this.onPickTeam,
    required this.onPickPartType,
  });

  final String? teamLabel;
  final String? partTypeLabel;
  final VoidCallback onPickTeam;
  final VoidCallback onPickPartType;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final teamField = AppPickerField(
      label: l10n.sessionsFilterTeam,
      valueLabel: teamLabel,
      icon: Icons.groups_outlined,
      onTap: onPickTeam,
    );
    final partTypeField = AppPickerField(
      label: l10n.sessionsFilterPartType,
      valueLabel: partTypeLabel,
      icon: Icons.category_outlined,
      onTap: onPickPartType,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) {
          return Column(
            children: [
              teamField,
              const SizedBox(height: AppSpacing.md),
              partTypeField,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: teamField),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: partTypeField),
          ],
        );
      },
    );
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
