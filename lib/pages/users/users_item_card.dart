import 'package:flutter/material.dart';

import '../../components/dashboard/dashboard_status_chip.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/user/user.dart';
import '../../theme/app_theme.dart';
import '../../utils/localized_labels.dart';

/// Account actions offered by a user card.
enum UserItemAction {
  edit,
  approve,
  resetPassword,
  reactivate,
  deactivate,
  delete,
}

/// Card that summarizes one user account.
///
/// It only renders typed values and forwards the chosen action. Access rules
/// stay on the server; the page decides which actions to expose for usability.
class UserItemCard extends StatelessWidget {
  const UserItemCard({
    super.key,
    required this.user,
    required this.isSelf,
    this.isBusy = false,
    this.onEdit,
    this.onApprove,
    this.onResetPassword,
    this.onReactivate,
    this.onDeactivate,
    this.onDelete,
  });

  final User user;
  final bool isSelf;
  final bool isBusy;
  final VoidCallback? onEdit;
  final VoidCallback? onApprove;
  final VoidCallback? onResetPassword;
  final VoidCallback? onReactivate;
  final VoidCallback? onDeactivate;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final status = user.status;

    final hasActions =
        onEdit != null ||
        onApprove != null ||
        onResetPassword != null ||
        onReactivate != null ||
        onDeactivate != null ||
        onDelete != null;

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
              child: Icon(
                Icons.person_outline,
                size: 20,
                color: palette.accent,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.sectionTitle.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    '${user.employeeCode} · '
                    '${l10n.usersTeamValue(user.team?.name ?? l10n.usersNoTeam)}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  if (user.line != null) ...[
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.usersLineValue(user.line!.name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.sm),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      DashboardStatusChip(
                        icon: Icons.badge_outlined,
                        label: localizeRole(l10n, user.role),
                        color: palette.accent,
                      ),
                      DashboardStatusChip(
                        icon: _statusIcon(status),
                        label: localizeAccountStatus(l10n, status),
                        color: _statusColor(palette, status),
                      ),
                      if (isSelf)
                        DashboardStatusChip(
                          icon: Icons.person_pin_circle_outlined,
                          label: l10n.usersSelfBadge,
                          color: palette.warning,
                        ),
                      if (user.mustChangePassword)
                        DashboardStatusChip(
                          icon: Icons.key_outlined,
                          label: l10n.usersMustChangePassword,
                          color: palette.warning,
                        ),
                    ],
                  ),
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
            else if (hasActions)
              PopupMenuButton<UserItemAction>(
                tooltip: l10n.usersMoreActions,
                icon: const Icon(Icons.more_vert_rounded),
                onSelected: (action) {
                  switch (action) {
                    case UserItemAction.edit:
                      onEdit?.call();
                    case UserItemAction.approve:
                      onApprove?.call();
                    case UserItemAction.resetPassword:
                      onResetPassword?.call();
                    case UserItemAction.reactivate:
                      onReactivate?.call();
                    case UserItemAction.deactivate:
                      onDeactivate?.call();
                    case UserItemAction.delete:
                      onDelete?.call();
                  }
                },
                itemBuilder: (context) => [
                  if (onEdit != null)
                    PopupMenuItem<UserItemAction>(
                      value: UserItemAction.edit,
                      child: _MenuItem(
                        icon: Icons.edit_outlined,
                        label: l10n.usersEditAction,
                      ),
                    ),
                  if (onApprove != null)
                    PopupMenuItem<UserItemAction>(
                      value: UserItemAction.approve,
                      child: _MenuItem(
                        icon: Icons.verified_outlined,
                        label: l10n.usersApproveAction,
                      ),
                    ),
                  if (onResetPassword != null)
                    PopupMenuItem<UserItemAction>(
                      value: UserItemAction.resetPassword,
                      child: _MenuItem(
                        icon: Icons.password_outlined,
                        label: l10n.usersResetPasswordAction,
                      ),
                    ),
                  if (onReactivate != null)
                    PopupMenuItem<UserItemAction>(
                      value: UserItemAction.reactivate,
                      child: _MenuItem(
                        icon: Icons.restart_alt_rounded,
                        label: l10n.usersReactivateAction,
                      ),
                    ),
                  if (onDeactivate != null)
                    PopupMenuItem<UserItemAction>(
                      value: UserItemAction.deactivate,
                      child: _MenuItem(
                        icon: Icons.block_outlined,
                        label: l10n.usersDeactivateAction,
                      ),
                    ),
                  if (onDelete != null)
                    PopupMenuItem<UserItemAction>(
                      value: UserItemAction.delete,
                      child: _MenuItem(
                        icon: Icons.delete_outline,
                        label: l10n.usersDeleteAction,
                        color: palette.danger,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  IconData _statusIcon(AccountStatus? status) {
    return switch (status) {
      AccountStatus.pending => Icons.hourglass_empty,
      AccountStatus.active => Icons.check_circle_outline,
      AccountStatus.inactive => Icons.block,
      null => Icons.help_outline,
    };
  }

  Color _statusColor(AppPalette palette, AccountStatus? status) {
    return switch (status) {
      AccountStatus.pending => palette.warning,
      AccountStatus.active => palette.success,
      AccountStatus.inactive => palette.textSecondary,
      null => palette.textSecondary,
    };
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: AppSpacing.md),
        Text(label, style: color == null ? null : TextStyle(color: color)),
      ],
    );
  }
}
