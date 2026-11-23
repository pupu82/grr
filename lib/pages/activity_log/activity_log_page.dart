import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/buttons/app_button.dart';
import '../../components/dashboard/dashboard_section_header.dart';
import '../../components/dashboard/dashboard_state_card.dart';
import '../../generated/localization/app_localizations.dart';
import '../../store/activity_log/activity_logs_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_exception.dart';
import '../../utils/error_message.dart';
import 'activity_log_filter_sheet.dart';
import 'activity_log_item_card.dart';

/// Admin-only, read-only view of the Laravel activity log.
///
/// Authorization is enforced by Laravel; this page is only reachable through
/// the Admin sidebar and shows a `403` message locally if access is denied.
class ActivityLogPage extends StatefulWidget {
  const ActivityLogPage({super.key});

  @override
  State<ActivityLogPage> createState() => _ActivityLogPageState();
}

class _ActivityLogPageState extends State<ActivityLogPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ActivityLogsStore>().ensureLoaded();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<ActivityLogsStore>();
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.activityLogsTitle)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: store.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              l10n.activityLogsSubtitle,
                              style: AppTextStyles.body.copyWith(
                                color: AppPalette.of(context).textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          _FilterTrigger(
                            count: store.activeFilterCount,
                            onTap: _openFilters,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      DashboardSectionHeader(
                        title: l10n.activityLogsTitle,
                        subtitle: l10n.activityLogsRecordCount(
                          store.totalCount,
                        ),
                      ),
                      if (store.status == ActivityLogsStatus.loading &&
                          store.entries.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        const LinearProgressIndicator(minHeight: 2),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      ..._buildContent(store, l10n),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildContent(ActivityLogsStore store, AppLocalizations l10n) {
    if (store.status == ActivityLogsStatus.loading && store.entries.isEmpty) {
      return [
        DashboardStateCard(
          icon: Icons.hourglass_empty,
          isLoading: true,
          title: l10n.activityLogsLoading,
          message: l10n.activityLogsLoadingHint,
        ),
      ];
    }

    if (store.status == ActivityLogsStatus.error && store.entries.isEmpty) {
      return [
        DashboardStateCard(
          icon: Icons.cloud_off_outlined,
          tone: DashboardStateTone.error,
          title: l10n.activityLogsLoadFailed,
          message: localizeAppException(l10n, store.error!),
          actionLabel: l10n.actionRetry,
          onAction: store.refresh,
        ),
      ];
    }

    if (store.entries.isEmpty) {
      return [
        DashboardStateCard(
          icon: Icons.history,
          title: l10n.activityLogsEmptyTitle,
          message: l10n.activityLogsEmptyMessage,
        ),
      ];
    }

    return [
      for (final entry in store.entries) ...[
        ActivityLogItemCard(entry: entry),
        const SizedBox(height: AppSpacing.sm),
      ],
      if (store.hasMore && store.status == ActivityLogsStatus.success) ...[
        const SizedBox(height: AppSpacing.md),
        Center(
          child: AppButton(
            label: l10n.activityLogsLoadMore,
            icon: Icons.expand_more_rounded,
            variant: AppButtonVariant.outline,
            expand: false,
            isLoading: store.isLoadingMore,
            onPressed: _loadMore,
          ),
        ),
      ],
    ];
  }

  Future<void> _openFilters() async {
    final store = context.read<ActivityLogsStore>();
    final values = await showActivityLogFilterSheet(
      context: context,
      initial: ActivityLogFilterValues(
        actions: store.actions,
        actorIds: store.actorIds,
        subjectType: store.subjectType,
        subjectIds: store.subjectIds,
        dateFrom: store.dateFrom,
        dateTo: store.dateTo,
      ),
    );
    if (values == null || !mounted) {
      return;
    }
    await store.setFilters(
      actions: values.actions,
      actorIds: values.actorIds,
      subjectType: values.subjectType,
      subjectIds: values.subjectIds,
      dateFrom: values.dateFrom?.isEmpty ?? true ? null : values.dateFrom,
      dateTo: values.dateTo?.isEmpty ?? true ? null : values.dateTo,
    );
  }

  Future<void> _loadMore() async {
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<ActivityLogsStore>().loadMore();
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(localizeAppException(l10n, error))),
        );
    }
  }
}

/// Filter trigger with a visible count of active filters.
class _FilterTrigger extends StatelessWidget {
  const _FilterTrigger({required this.count, required this.onTap});

  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final active = count > 0;

    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Badge(
        isLabelVisible: active,
        label: Text('$count'),
        child: Icon(
          Icons.tune_rounded,
          color: active ? palette.accent : palette.textSecondary,
        ),
      ),
      label: Text(l10n.activityLogsFilter),
    );
  }
}
