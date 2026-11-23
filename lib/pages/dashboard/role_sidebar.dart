import 'package:flutter/material.dart';

import '../../constants/app_enums.dart';
import '../../generated/assets/assets.gen.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/user/user.dart';
import '../../store/master_data/master_data_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/localized_labels.dart';
import '../master_data/master_data_labels.dart';

/// Role-aware drawer shown from the dashboard top bar.
///
/// Core navigation stays in the bottom [GNav]; this drawer holds the secondary
/// menus. Admins get the master-data quick links, every role gets the settings,
/// refresh and logout actions. It only forwards callbacks and never requests
/// data or decides authorization.
class RoleSidebar extends StatelessWidget {
  const RoleSidebar({
    super.key,
    required this.user,
    required this.selectedSection,
    required this.onSelectMasterData,
    required this.onOpenUsers,
    required this.onOpenActivityLogs,
    required this.onCreateSession,
    required this.onOpenSettings,
    required this.onRefresh,
    required this.onLogout,
  });

  final User? user;

  /// Master-data section currently visible, or `null` when another tab is open.
  final MasterDataSection? selectedSection;

  /// `null` for roles without access to master data.
  final ValueChanged<MasterDataSection>? onSelectMasterData;

  /// `null` for roles without access to user management.
  final VoidCallback? onOpenUsers;

  /// `null` for roles without access to the activity log.
  final VoidCallback? onOpenActivityLogs;

  /// `null` for roles without access to session creation.
  final VoidCallback? onCreateSession;

  final VoidCallback onOpenSettings;
  final VoidCallback onRefresh;
  final VoidCallback? onLogout;

  bool get _isAdmin => user?.role == UserRole.admin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final isLight = Theme.of(context).brightness == Brightness.light;

    Widget sidebarTile({
      required IconData icon,
      required String label,
      required VoidCallback? onTap,
      bool selected = false,
      bool danger = false,
      Widget? trailing,
    }) {
      final enabled = onTap != null;
      final iconColor = !enabled
          ? palette.textSecondary
          : selected
          ? palette.accent
          : danger
          ? palette.danger
          : palette.accent;
      final textColor = !enabled
          ? palette.textSecondary
          : selected
          ? palette.accent
          : danger
          ? palette.danger
          : palette.textPrimary;

      return Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xxs,
        ),
        child: ListTile(
          enabled: enabled,
          selected: selected,
          selectedTileColor: palette.accent.withValues(alpha: 0.10),
          leading: Container(
            width: AppSpacing.xl + AppSpacing.md,
            height: AppSpacing.xl + AppSpacing.md,
            decoration: BoxDecoration(
              color: selected
                  ? palette.accent.withValues(alpha: 0.16)
                  : isLight
                  ? palette.surface
                  : palette.surfaceRaised.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: AppSpacing.xl, color: iconColor),
          ),
          title: Text(
            label,
            style: AppTextStyles.label.copyWith(color: textColor),
          ),
          trailing:
              trailing ??
              (enabled
                  ? Icon(
                      Icons.chevron_right_rounded,
                      size: AppSpacing.xl,
                      color: palette.textSecondary,
                    )
                  : null),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xxs,
          ),
          horizontalTitleGap: AppSpacing.sm,
          minLeadingWidth: 0,
          visualDensity: VisualDensity.compact,
          onTap: enabled
              ? () {
                  Navigator.of(context).pop();
                  onTap();
                }
              : null,
        ),
      );
    }

    return Drawer(
      backgroundColor: isLight ? palette.surfaceRaised : null,
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _SidebarHeader(user: user),
            if (_isAdmin &&
                (onOpenUsers != null ||
                    onOpenActivityLogs != null ||
                    onCreateSession != null)) ...[
              _SectionLabel(label: l10n.sidebarAdministration),
              if (onOpenUsers != null)
                sidebarTile(
                  icon: Icons.manage_accounts_outlined,
                  label: l10n.sidebarUsers,
                  onTap: onOpenUsers,
                ),
              if (onOpenActivityLogs != null)
                sidebarTile(
                  icon: Icons.history,
                  label: l10n.sidebarActivityLogs,
                  onTap: onOpenActivityLogs,
                ),
              if (onCreateSession != null)
                sidebarTile(
                  icon: Icons.add_circle_outline,
                  label: l10n.sessionsCreateAction,
                  onTap: onCreateSession,
                ),
              const _SidebarDivider(),
            ],
            if (_isAdmin && onSelectMasterData != null) ...[
              _SectionLabel(label: l10n.sidebarMasterData),
              for (final section in MasterDataSection.values)
                sidebarTile(
                  icon: masterDataSectionIcon(section),
                  label: masterDataSectionLabel(l10n, section),
                  onTap: () => onSelectMasterData!(section),
                  selected: selectedSection == section,
                  trailing: selectedSection == section
                      ? Icon(
                          Icons.check_rounded,
                          size: AppSpacing.xl,
                          color: palette.accent,
                        )
                      : null,
                ),
              const _SidebarDivider(),
            ],
            _SectionLabel(label: l10n.sidebarGeneral),
            sidebarTile(
              icon: Icons.settings_outlined,
              label: l10n.settingsAction,
              onTap: onOpenSettings,
            ),
            sidebarTile(
              icon: Icons.refresh_rounded,
              label: l10n.dashboardRefresh,
              onTap: onRefresh,
            ),
            sidebarTile(
              icon: Icons.logout_outlined,
              label: l10n.dashboardLogout,
              onTap: onLogout,
              danger: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarHeader extends StatelessWidget {
  const _SidebarHeader({required this.user});

  final User? user;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final name = user?.name.trim() ?? '';
    final displayName = name.isEmpty ? l10n.unknownUser : name;
    final initial = name.isEmpty ? '?' : name.substring(0, 1).toUpperCase();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xl,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[palette.darkTeal, palette.teal],
        ),
        borderRadius: const BorderRadius.only(
          bottomRight: Radius.circular(AppRadius.xl),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Assets.images.logo.tkg.tkgWhite.image(
                height: AppSpacing.xl,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.companyName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.digitalGrrSystem,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.lightTeal,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: AppSpacing.lg,
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  child: Text(
                    initial,
                    style: AppTextStyles.label.copyWith(color: Colors.white),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        displayName,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.label.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        '${localizeRole(l10n, user?.role)} · '
                        '${user?.employeeCode ?? l10n.unknownValue}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.caption.copyWith(
                          color: palette.lightTeal,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xs,
      ),
      child: Text(
        label,
        style: AppTextStyles.label.copyWith(
          color: palette.textSecondary,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _SidebarDivider extends StatelessWidget {
  const _SidebarDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.xs,
      ),
      child: Divider(height: AppSpacing.sm),
    );
  }
}
