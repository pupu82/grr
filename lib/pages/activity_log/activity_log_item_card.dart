import 'package:flutter/material.dart';

import '../../generated/localization/app_localizations.dart';
import '../../model/activity_log/activity_log_entry.dart';
import '../../theme/app_theme.dart';
import '../../utils/localized_labels.dart';
import '../../utils/metric_format.dart';

/// Read-only row for one administrative activity entry.
class ActivityLogItemCard extends StatelessWidget {
  const ActivityLogItemCard({super.key, required this.entry});

  final ActivityLogEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final actorName =
        entry.actorName ?? entry.actor?.name ?? l10n.activityLogsSystemActor;
    final subjectLabel = localizeActivityLogSubjectType(
      l10n,
      entry.subjectType,
    );
    final subjectId = entry.subjectId ?? l10n.unknownValue;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.history, color: palette.accent),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    localizeActivityLogAction(l10n, entry.action),
                    style: AppTextStyles.sectionTitle.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  formatDateTime(context, entry.createdAt),
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            _DetailRow(label: l10n.activityLogsActorLabel, value: actorName),
            const SizedBox(height: AppSpacing.xxs),
            _DetailRow(
              label: l10n.activityLogsSubjectLabel,
              value: '$subjectLabel · $subjectId',
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label: ',
          style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTextStyles.body.copyWith(color: palette.textPrimary),
          ),
        ),
      ],
    );
  }
}
