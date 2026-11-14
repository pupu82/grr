import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/buttons/app_button.dart';
import '../../components/dashboard/dashboard_state_card.dart';
import '../../components/dashboard/dashboard_status_chip.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/master_data/sample.dart';
import '../../model/master_data/sample_key_history.dart';
import '../../store/master_data/master_data_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_exception.dart';
import '../../utils/error_message.dart';
import '../../utils/localized_labels.dart';
import '../../utils/metric_format.dart';

/// Shows the answer-key change history of [sample] in a bottom sheet.
Future<void> showSampleKeyHistorySheet(
  BuildContext context, {
  required Sample sample,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => _SampleKeyHistorySheet(sample: sample),
  );
}

class _SampleKeyHistorySheet extends StatefulWidget {
  const _SampleKeyHistorySheet({required this.sample});

  final Sample sample;

  @override
  State<_SampleKeyHistorySheet> createState() => _SampleKeyHistorySheetState();
}

class _SampleKeyHistorySheetState extends State<_SampleKeyHistorySheet> {
  late final MasterDataStore _store;

  @override
  void initState() {
    super.initState();
    _store = context.read<MasterDataStore>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _store.loadKeyHistories(widget.sample.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);

    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.65,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: ListenableBuilder(
          listenable: _store,
          builder: (context, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.masterDataKeyHistoryTitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.title.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxs),
                          Text(
                            widget.sample.code,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.masterDataCloseAction,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Expanded(child: _buildContent(l10n)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(AppLocalizations l10n) {
    if (_store.keyHistoryStatus == MasterDataStatus.loading &&
        _store.keyHistories.isEmpty) {
      return DashboardStateCard(
        icon: Icons.hourglass_empty,
        isLoading: true,
        title: l10n.masterDataLoadingHistory,
        message: l10n.masterDataLoadingHistoryHint,
      );
    }

    if (_store.keyHistoryStatus == MasterDataStatus.error) {
      return DashboardStateCard(
        icon: Icons.cloud_off_outlined,
        tone: DashboardStateTone.error,
        title: l10n.masterDataLoadFailed,
        message: localizeAppException(l10n, _store.keyHistoryError!),
        actionLabel: l10n.actionRetry,
        onAction: () => _store.loadKeyHistories(widget.sample.id),
      );
    }

    if (_store.keyHistories.isEmpty) {
      return DashboardStateCard(
        icon: Icons.history_toggle_off_rounded,
        title: l10n.masterDataKeyHistoryEmptyTitle,
        message: l10n.masterDataKeyHistoryEmpty,
      );
    }

    final historyCount = _store.keyHistories.length;
    final hasMore = _store.keyHistoryHasMore;

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: historyCount + (hasMore ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (index >= historyCount) {
          return Center(
            child: AppButton(
              label: l10n.masterDataLoadMore,
              icon: Icons.expand_more_rounded,
              variant: AppButtonVariant.outline,
              expand: false,
              isLoading: _store.isLoadingMoreKeyHistories,
              onPressed: () => _loadMore(l10n),
            ),
          );
        }
        return _KeyHistoryTile(history: _store.keyHistories[index]);
      },
    );
  }

  Future<void> _loadMore(AppLocalizations l10n) async {
    try {
      await _store.loadMoreKeyHistories();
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

class _KeyHistoryTile extends StatelessWidget {
  const _KeyHistoryTile({required this.history});

  final SampleKeyHistory history;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);
    final oldKey = history.oldKey;
    final newKey = history.newKey;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DashboardStatusChip(
                label: oldKey == null
                    ? l10n.unknownValue
                    : localizeVerdict(l10n, oldKey),
                color: palette.textSecondary,
              ),
              Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: palette.textSecondary,
              ),
              DashboardStatusChip(
                label: newKey == null
                    ? l10n.unknownValue
                    : localizeVerdict(l10n, newKey),
                color: palette.accent,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.masterDataKeyHistoryChangedBy(
              history.changedByName ?? l10n.unknownValue,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            formatDate(context, history.changedAt),
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}
