import 'dart:async';

import 'package:flutter/cupertino.dart'
    show CupertinoAlertDialog, CupertinoDialogAction, showCupertinoDialog;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:collection/collection.dart';
import 'package:provider/provider.dart';

import '../../components/buttons/app_button.dart';
import '../../components/dashboard/dashboard_section_header.dart';
import '../../components/dashboard/dashboard_state_card.dart';
import '../../components/forms/selection_picker.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/master_data/team.dart';
import '../../model/user/user.dart';
import '../../model/user/user_requests.dart';
import '../../model/user/user_with_temporary_password.dart';
import '../../store/auth/auth_store.dart';
import '../../store/master_data/master_data_store.dart';
import '../../store/users/users_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_exception.dart';
import '../../utils/error_message.dart';
import '../../utils/localized_labels.dart';
import 'user_import_sheet.dart';
import 'users_form_sheet.dart';
import 'users_item_card.dart';

/// Admin-only user management.
///
/// Lists accounts with server-side status and role filters, and forwards every
/// action to [UsersStore]. The backend remains the authority: the page only
/// hides self-targeting actions that the contract refuses, and every error is
/// reported from its backend `code`.
class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<UsersStore>().ensureLoaded();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<UsersStore>();
    final currentUser = context.watch<AuthStore>().user;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.usersTitle)),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: store.refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
            ),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.usersSubtitle,
                        style: AppTextStyles.body.copyWith(
                          color: AppPalette.of(context).textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _SearchField(
                        onChanged: (value) => store.setSearchTerm(
                          value.trim().isEmpty ? null : value.trim(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _FiltersRow(
                        statusLabel: store.statusFilter == null
                            ? l10n.usersAllStatuses
                            : localizeAccountStatus(l10n, store.statusFilter),
                        roleLabel: store.roleFilter == null
                            ? l10n.usersAllRoles
                            : localizeRole(l10n, store.roleFilter),
                        teamLabel: store.teamIdFilter == null
                            ? l10n.usersAllTeams
                            : (context
                                      .read<MasterDataStore>()
                                      .teams
                                      .firstWhereOrNull(
                                        (t) => t.id == store.teamIdFilter,
                                      )
                                      ?.name ??
                                  l10n.usersAllTeams),
                        onPickStatus: _pickStatusFilter,
                        onPickRole: _pickRoleFilter,
                        onPickTeam: _pickTeamFilter,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      DashboardSectionHeader(
                        title: l10n.usersTitle,
                        subtitle: l10n.usersRecordCount(store.totalCount),
                        trailing: Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: [
                            AppButton(
                              label: l10n.usersImportAction,
                              icon: Icons.file_upload_outlined,
                              variant: AppButtonVariant.outline,
                              expand: false,
                              onPressed: _importUsers,
                            ),
                            AppButton(
                              label: l10n.usersAddAction,
                              icon: Icons.person_add_alt_1_outlined,
                              expand: false,
                              onPressed: _createUser,
                            ),
                          ],
                        ),
                      ),
                      if (store.status == UsersStatus.loading &&
                          store.users.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        const LinearProgressIndicator(minHeight: 2),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      ..._buildContent(store, currentUser, l10n),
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

  List<Widget> _buildContent(
    UsersStore store,
    User? currentUser,
    AppLocalizations l10n,
  ) {
    if (store.status == UsersStatus.loading && store.users.isEmpty) {
      return [
        DashboardStateCard(
          icon: Icons.hourglass_empty,
          isLoading: true,
          title: l10n.usersLoading,
          message: l10n.usersLoadingHint,
        ),
      ];
    }

    if (store.status == UsersStatus.error && store.users.isEmpty) {
      return [
        DashboardStateCard(
          icon: Icons.cloud_off_outlined,
          tone: DashboardStateTone.error,
          title: l10n.usersLoadFailed,
          message: localizeAppException(l10n, store.error!),
          actionLabel: l10n.actionRetry,
          onAction: store.refresh,
        ),
      ];
    }

    if (store.users.isEmpty) {
      return [
        DashboardStateCard(
          icon: Icons.group_outlined,
          title: l10n.usersEmptyTitle,
          message: l10n.usersEmptyMessage,
          actionLabel: l10n.usersAddAction,
          actionIcon: Icons.person_add_alt_1_outlined,
          onAction: _createUser,
        ),
      ];
    }

    return [
      for (final user in store.users) ...[
        _buildCard(store, user, currentUser),
        const SizedBox(height: AppSpacing.sm),
      ],
      if (store.hasMore && store.status == UsersStatus.success) ...[
        const SizedBox(height: AppSpacing.md),
        Center(
          child: AppButton(
            label: l10n.usersLoadMore,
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

  Widget _buildCard(UsersStore store, User user, User? currentUser) {
    final isSelf = currentUser?.uuid == user.uuid;

    return UserItemCard(
      user: user,
      isSelf: isSelf,
      isBusy: store.isBusy(user.uuid),
      onEdit: () => _editUser(user, isSelf: isSelf),
      onApprove: !isSelf && user.status == AccountStatus.pending
          ? () => _approveUser(user)
          : null,
      onResetPassword: isSelf ? null : () => _resetPassword(user),
      onReactivate: !isSelf && user.status == AccountStatus.inactive
          ? () => _reactivateUser(user)
          : null,
      onDeactivate: !isSelf && user.status == AccountStatus.active
          ? () => _deactivateUser(user)
          : null,
      onDelete: isSelf ? null : () => _deleteUser(user),
    );
  }

  Future<void> _pickStatusFilter() async {
    final l10n = AppLocalizations.of(context);
    final store = context.read<UsersStore>();
    final selection = await showAppFilterPicker<AccountStatus>(
      context: context,
      title: l10n.usersFilterStatus,
      items: AccountStatus.values,
      selected: store.statusFilter,
      labelOf: (status) => localizeAccountStatus(l10n, status),
      allLabel: l10n.usersAllStatuses,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.actionSelect,
    );
    if (selection == null || !mounted) {
      return;
    }
    await store.setStatusFilter(selection.value);
  }

  Future<void> _pickRoleFilter() async {
    final l10n = AppLocalizations.of(context);
    final store = context.read<UsersStore>();
    final selection = await showAppFilterPicker<UserRole>(
      context: context,
      title: l10n.usersFilterRole,
      items: UserRole.values,
      selected: store.roleFilter,
      labelOf: (role) => localizeRole(l10n, role),
      allLabel: l10n.usersAllRoles,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.actionSelect,
    );
    if (selection == null || !mounted) {
      return;
    }
    await store.setRoleFilter(selection.value);
  }

  Future<void> _pickTeamFilter() async {
    final l10n = AppLocalizations.of(context);
    final masterData = context.read<MasterDataStore>();
    final store = context.read<UsersStore>();
    final teams = List<Team>.from(masterData.teams)
      ..sort((a, b) => a.name.compareTo(b.name));

    final selection = await showAppFilterPicker<Team>(
      context: context,
      title: l10n.usersFilterTeam,
      items: teams,
      selected: teams.firstWhereOrNull((t) => t.id == store.teamIdFilter),
      labelOf: (team) => team.name,
      allLabel: l10n.usersAllTeams,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.actionSelect,
    );
    if (selection == null || !mounted) {
      return;
    }
    await store.setTeamIdFilter(selection.value?.id);
  }

  Future<void> _importUsers() async {
    await showUserImportSheet(context);
    // A confirmed import may create or update accounts, so refresh the list.
    if (mounted) {
      await context.read<UsersStore>().refresh();
    }
  }

  Future<void> _createUser() async {
    final l10n = AppLocalizations.of(context);
    final result = await showCreateUserSheet(context);
    if (result == null || !mounted) {
      return;
    }
    await _showTemporaryPassword(result);
    if (mounted) {
      _showMessage(l10n.usersCreated);
    }
  }

  Future<void> _editUser(User user, {required bool isSelf}) async {
    final l10n = AppLocalizations.of(context);
    final saved = await showEditUserSheet(
      context,
      user: user,
      canChangeTeam: !isSelf,
    );
    if (saved && mounted) {
      _showMessage(l10n.usersUpdated);
    }
  }

  Future<void> _approveUser(User user) async {
    final l10n = AppLocalizations.of(context);
    final team = await showTeamAssignmentSheet(
      context,
      title: l10n.usersApproveTitle,
      message: l10n.usersApproveMessage(user.name),
      submitLabel: l10n.usersApproveAction,
    );
    if (team == null || !mounted) {
      return;
    }

    await _runAction(
      () => context.read<UsersStore>().approveUser(
        user.uuid,
        ApproveUserRequest(teamId: team.id),
      ),
      l10n.usersApproved,
    );
  }

  Future<void> _reactivateUser(User user) async {
    final l10n = AppLocalizations.of(context);
    Team? team;
    if (user.team == null) {
      team = await showTeamAssignmentSheet(
        context,
        title: l10n.usersReactivateTitle,
        message: l10n.usersReactivateMessage(user.name),
        submitLabel: l10n.usersReactivateAction,
      );
      if (team == null || !mounted) {
        return;
      }
    }

    await _runAction(
      () => context.read<UsersStore>().reactivateUser(
        user.uuid,
        ReactivateUserRequest(teamId: team?.id),
      ),
      l10n.usersReactivated,
    );
  }

  Future<void> _deactivateUser(User user) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.usersDeactivateTitle,
      message: l10n.usersDeactivateMessage(user.name),
      actionLabel: l10n.usersDeactivateAction,
    );
    if (!confirmed || !mounted) {
      return;
    }

    await _runAction(
      () => context.read<UsersStore>().deactivateUser(user.uuid),
      l10n.usersDeactivated,
    );
  }

  Future<void> _deleteUser(User user) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.usersDeleteTitle,
      message: l10n.usersDeleteMessage(user.name),
      actionLabel: l10n.usersDeleteAction,
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }

    await _runAction(
      () => context.read<UsersStore>().deleteUser(user.uuid),
      l10n.usersDeleted,
    );
  }

  Future<void> _resetPassword(User user) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.usersResetPasswordTitle,
      message: l10n.usersResetPasswordMessage(user.name),
      actionLabel: l10n.usersResetPasswordAction,
    );
    if (!confirmed || !mounted) {
      return;
    }

    try {
      final result = await context.read<UsersStore>().resetPassword(user.uuid);
      if (!mounted) {
        return;
      }
      await _showTemporaryPassword(result);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(localizeAppException(l10n, error));
    }
  }

  Future<void> _loadMore() async {
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<UsersStore>().loadMore();
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(localizeAppException(l10n, error));
    }
  }

  Future<void> _runAction(
    Future<void> Function() action,
    String successMessage,
  ) async {
    final l10n = AppLocalizations.of(context);
    try {
      await action();
      if (!mounted) {
        return;
      }
      _showMessage(successMessage);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(localizeAppException(l10n, error));
    }
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String actionLabel,
    bool destructive = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: destructive,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  /// Shows the one-time temporary password exactly once.
  ///
  /// The value is never stored, logged or sent anywhere else; it lives only in
  /// this dialog and the clipboard action the admin chooses to use.
  Future<void> _showTemporaryPassword(UserWithTemporaryPassword result) async {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    var copied = false;

    await showCupertinoDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.usersTemporaryPasswordTitle),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.usersTemporaryPasswordMessage(result.user.name)),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: palette.surface,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                border: Border.all(color: palette.border),
              ),
              child: SelectableText(
                result.temporaryPassword,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  color: palette.textPrimary,
                  fontFamily: 'monospace',
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              unawaited(
                Clipboard.setData(
                  ClipboardData(text: result.temporaryPassword),
                ),
              );
              copied = true;
              Navigator.of(dialogContext).pop();
            },
            child: Text(l10n.actionCopy),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.actionClose),
          ),
        ],
      ),
    );

    if (copied && mounted) {
      _showMessage(l10n.usersPasswordCopied);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _FiltersRow extends StatelessWidget {
  const _FiltersRow({
    required this.statusLabel,
    required this.roleLabel,
    required this.teamLabel,
    required this.onPickStatus,
    required this.onPickRole,
    required this.onPickTeam,
  });

  final String statusLabel;
  final String roleLabel;
  final String teamLabel;
  final VoidCallback onPickStatus;
  final VoidCallback onPickRole;
  final VoidCallback onPickTeam;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final statusField = AppPickerField(
      label: l10n.usersFilterStatus,
      valueLabel: statusLabel,
      icon: Icons.verified_outlined,
      onTap: onPickStatus,
    );
    final roleField = AppPickerField(
      label: l10n.usersFilterRole,
      valueLabel: roleLabel,
      icon: Icons.badge_outlined,
      onTap: onPickRole,
    );
    final teamField = AppPickerField(
      label: l10n.usersFilterTeam,
      valueLabel: teamLabel,
      icon: Icons.group_work_outlined,
      onTap: onPickTeam,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 680) {
          return Column(
            children: [
              statusField,
              const SizedBox(height: AppSpacing.md),
              roleField,
              const SizedBox(height: AppSpacing.md),
              teamField,
            ],
          );
        }
        return Row(
          children: [
            Expanded(child: statusField),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: roleField),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: teamField),
          ],
        );
      },
    );
  }
}

class _SearchField extends StatefulWidget {
  const _SearchField({required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      widget.onChanged(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      controller: _controller,
      decoration: InputDecoration(
        hintText: l10n.usersSearchHint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _controller.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _controller.clear();
                  widget.onChanged('');
                },
              )
            : null,
      ),
      onChanged: _onChanged,
    );
  }
}
