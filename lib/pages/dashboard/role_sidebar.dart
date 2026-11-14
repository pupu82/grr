import 'package:flutter/material.dart';

import '../../constants/app_enums.dart';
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

  final VoidCallback onOpenSettings;
  final VoidCallback onRefresh;
  final VoidCallback? onLogout;

  bool get _isAdmin => user?.role == UserRole.admin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _SidebarHeader(user: user),
            if (_isAdmin && onOpenUsers != null) ...[
              _SectionLabel(label: l10n.sidebarAdministration),
              ListTile(
                leading: const Icon(Icons.manage_accounts_outlined),
                title: Text(l10n.sidebarUsers),
                onTap: () {
                  Navigator.of(context).pop();
                  onOpenUsers!();
                },
              ),
              const Divider(),
            ],
            if (_isAdmin && onSelectMasterData != null) ...[
              _SectionLabel(label: l10n.sidebarMasterData),
              for (final section in MasterDataSection.values)
                ListTile(
                  leading: Icon(masterDataSectionIcon(section)),
                  title: Text(masterDataSectionLabel(l10n, section)),
                  selected: selectedSection == section,
                  selectedColor: palette.accent,
                  selectedTileColor: palette.accent.withValues(alpha: 0.08),
                  onTap: () {
                    Navigator.of(context).pop();
                    onSelectMasterData!(section);
                  },
                ),
              const Divider(),
            ],
            _SectionLabel(label: l10n.sidebarGeneral),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: Text(l10n.settingsAction),
              onTap: () {
                Navigator.of(context).pop();
                onOpenSettings();
              },
            ),
            ListTile(
              leading: const Icon(Icons.refresh_rounded),
              title: Text(l10n.dashboardRefresh),
              onTap: () {
                Navigator.of(context).pop();
                onRefresh();
              },
            ),
            ListTile(
              leading: Icon(Icons.logout_outlined, color: palette.danger),
              title: Text(
                l10n.dashboardLogout,
                style: TextStyle(color: palette.danger),
              ),
              enabled: onLogout != null,
              onTap: onLogout == null
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      onLogout!();
                    },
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

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.xl,
        AppSpacing.lg,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.darkTeal, AppColors.teal],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.digitalGrrSystem,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.8),
              fontSize: 10,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            user?.name ?? l10n.unknownUser,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.sectionTitle.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            '${localizeRole(l10n, user?.role)} · '
            '${user?.employeeCode ?? l10n.unknownValue}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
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
        label.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          color: palette.textSecondary,
          letterSpacing: 0.8,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
