import 'package:flutter/material.dart';

import '../../generated/localization/app_localizations.dart';
import '../../theme/app_theme.dart';

/// Actions available on a master-data list item.
enum MasterDataItemAction { edit, history, delete }

/// Card that summarizes one master-data record.
///
/// Business-agnostic: it renders typed text and chips and forwards the chosen
/// action. It never requests data or decides access.
class MasterDataItemCard extends StatelessWidget {
  const MasterDataItemCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.chips = const <Widget>[],
    this.onEdit,
    this.onHistory,
    this.onDelete,
    this.isBusy = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final List<Widget> chips;
  final VoidCallback? onEdit;
  final VoidCallback? onHistory;
  final VoidCallback? onDelete;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: palette.accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(icon, size: 20, color: palette.accent),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sectionTitle.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      subtitle!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                  if (chips.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: chips,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (isBusy)
              const Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else
              PopupMenuButton<MasterDataItemAction>(
                tooltip: l10n.masterDataMoreActions,
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (action) {
                  switch (action) {
                    case MasterDataItemAction.edit:
                      onEdit?.call();
                    case MasterDataItemAction.history:
                      onHistory?.call();
                    case MasterDataItemAction.delete:
                      onDelete?.call();
                  }
                },
                itemBuilder: (context) => [
                  if (onEdit != null)
                    PopupMenuItem<MasterDataItemAction>(
                      value: MasterDataItemAction.edit,
                      child: _MenuItem(
                        icon: Icons.edit_outlined,
                        label: l10n.masterDataEditAction,
                      ),
                    ),
                  if (onHistory != null)
                    PopupMenuItem<MasterDataItemAction>(
                      value: MasterDataItemAction.history,
                      child: _MenuItem(
                        icon: Icons.history_rounded,
                        label: l10n.masterDataHistoryAction,
                      ),
                    ),
                  if (onDelete != null)
                    PopupMenuItem<MasterDataItemAction>(
                      value: MasterDataItemAction.delete,
                      child: _MenuItem(
                        icon: Icons.delete_outline,
                        label: l10n.masterDataDeleteAction,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: AppSpacing.md),
        Text(label),
      ],
    );
  }
}
