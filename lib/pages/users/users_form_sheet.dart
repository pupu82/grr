import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/forms/app_form_sheet.dart';
import '../../components/forms/app_text_field.dart';
import '../../components/forms/selection_picker.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/master_data/team.dart';
import '../../model/user/user.dart';
import '../../model/user/user_requests.dart';
import '../../model/user/user_with_temporary_password.dart';
import '../../store/master_data/master_data_store.dart';
import '../../store/users/users_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_exception.dart';
import '../../utils/error_message.dart';
import '../../utils/localized_labels.dart';

/// Opens the create-account sheet.
///
/// Returns the created user with its one-time temporary password, or `null`
/// when the sheet was dismissed.
Future<UserWithTemporaryPassword?> showCreateUserSheet(BuildContext context) {
  return showModalBottomSheet<UserWithTemporaryPassword>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _CreateUserSheet(),
  );
}

/// Opens the edit sheet for [user]. Returns `true` after a successful save.
///
/// [canChangeTeam] is `false` for the signed-in admin's own account: the
/// contract lets an account change only its name, and the team field is hidden
/// instead of being rejected by the backend.
Future<bool> showEditUserSheet(
  BuildContext context, {
  required User user,
  bool canChangeTeam = true,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _EditUserSheet(user: user, canChangeTeam: canChangeTeam),
  );
  return saved ?? false;
}

/// Asks for the team required by an approve or reactivate action.
Future<Team?> showTeamAssignmentSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String submitLabel,
}) {
  return showModalBottomSheet<Team>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _TeamAssignmentSheet(
      title: title,
      message: message,
      submitLabel: submitLabel,
    ),
  );
}

class _CreateUserSheet extends StatefulWidget {
  const _CreateUserSheet();

  @override
  State<_CreateUserSheet> createState() => _CreateUserSheetState();
}

class _CreateUserSheetState extends State<_CreateUserSheet> {
  final TextEditingController _employeeCodeController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  UserRole? _role;
  int? _teamId;
  String? _teamName;
  bool _teamsReady = false;

  bool _isSaving = false;
  AppException? _error;
  String? _employeeCodeError;
  String? _nameError;
  String? _roleError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTeams());
  }

  @override
  void dispose() {
    _employeeCodeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadTeams() async {
    await context.read<MasterDataStore>().ensureSectionLoaded(
      MasterDataSection.teams,
    );
    if (mounted) {
      setState(() => _teamsReady = true);
    }
  }

  Future<void> _pickRole() async {
    final l10n = AppLocalizations.of(context);
    final role = await showAppPicker<UserRole>(
      context: context,
      title: l10n.usersRoleLabel,
      items: UserRole.values,
      selected: _role,
      labelOf: (value) => localizeRole(l10n, value),
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.actionSelect,
    );
    if (role != null && mounted) {
      setState(() {
        _role = role;
        _roleError = null;
      });
    }
  }

  Future<void> _pickTeam() async {
    final l10n = AppLocalizations.of(context);
    final teams = context.read<MasterDataStore>().teams;
    final selection = await showAppFilterPicker<Team>(
      context: context,
      title: l10n.usersSelectTeamTitle,
      items: teams,
      selected: _selectedTeam(teams),
      labelOf: (team) => team.name,
      allLabel: l10n.usersNoTeam,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.actionSelect,
    );
    if (selection != null && mounted) {
      setState(() {
        _teamId = selection.value?.id;
        _teamName = selection.value?.name;
      });
    }
  }

  Team? _selectedTeam(List<Team> teams) {
    for (final team in teams) {
      if (team.id == _teamId) {
        return team;
      }
    }
    return null;
  }

  bool _validate(AppLocalizations l10n) {
    final employeeCode = _employeeCodeController.text.trim();
    final name = _nameController.text.trim();

    final employeeCodeError = employeeCode.isEmpty
        ? l10n.usersEmployeeCodeRequired
        : employeeCode.length > 30
        ? l10n.usersEmployeeCodeTooLong(30)
        : null;
    final nameError = name.isEmpty
        ? l10n.usersNameRequired
        : name.length > 100
        ? l10n.usersNameTooLong(100)
        : null;
    final roleError = _role == null ? l10n.usersRoleRequired : null;

    setState(() {
      _employeeCodeError = employeeCodeError;
      _nameError = nameError;
      _roleError = roleError;
    });
    return employeeCodeError == null && nameError == null && roleError == null;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_isSaving || !_validate(l10n)) {
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final result = await context.read<UsersStore>().createUser(
        CreateUserRequest(
          employeeCode: _employeeCodeController.text.trim(),
          name: _nameController.text.trim(),
          role: _role!,
          teamId: _teamId,
        ),
      );
      if (mounted) {
        Navigator.of(context).pop(result);
      }
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _error = error;
        _employeeCodeError = error.fieldErrors['employee_code'];
        _nameError = error.fieldErrors['name'];
        _roleError = error.fieldErrors['role'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final teams = context.watch<MasterDataStore>().teams;

    return AppFormSheet(
      title: l10n.usersCreateTitle,
      isSaving: _isSaving,
      onSubmit: _submit,
      submitLabel: l10n.actionSave,
      cancelLabel: l10n.actionCancel,
      closeTooltip: l10n.actionClose,
      errorMessage: _error == null ? null : localizeAppException(l10n, _error!),
      children: [
        AppTextField(
          controller: _employeeCodeController,
          label: l10n.usersEmployeeCodeLabel,
          placeholder: l10n.usersEmployeeCodePlaceholder,
          errorText: _employeeCodeError,
          prefixIcon: Icons.badge_outlined,
          enabled: !_isSaving,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          controller: _nameController,
          label: l10n.usersNameLabel,
          placeholder: l10n.usersNamePlaceholder,
          errorText: _nameError,
          prefixIcon: Icons.person_outline,
          enabled: !_isSaving,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPickerField(
          label: l10n.usersRoleLabel,
          valueLabel: _role == null ? null : localizeRole(l10n, _role),
          icon: Icons.badge_outlined,
          errorText: _roleError,
          enabled: !_isSaving,
          onTap: _pickRole,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPickerField(
          label: l10n.usersTeamLabel,
          valueLabel: _teamName ?? l10n.usersNoTeam,
          icon: Icons.groups_outlined,
          enabled: !_isSaving && teams.isNotEmpty,
          onTap: _pickTeam,
        ),
        if (_teamsReady && teams.isEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.usersNoTeamsAvailable,
            style: AppTextStyles.caption.copyWith(
              color: AppPalette.of(context).danger,
            ),
          ),
        ],
      ],
    );
  }
}

class _EditUserSheet extends StatefulWidget {
  const _EditUserSheet({required this.user, required this.canChangeTeam});

  final User user;
  final bool canChangeTeam;

  @override
  State<_EditUserSheet> createState() => _EditUserSheetState();
}

class _EditUserSheetState extends State<_EditUserSheet> {
  late final TextEditingController _nameController;
  late int? _teamId;
  late String? _teamName;
  bool _teamsReady = false;

  bool _isSaving = false;
  AppException? _error;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _teamId = widget.user.team?.id;
    _teamName = widget.user.team?.name;
    if (widget.canChangeTeam) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadTeams());
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadTeams() async {
    await context.read<MasterDataStore>().ensureSectionLoaded(
      MasterDataSection.teams,
    );
    if (mounted) {
      setState(() => _teamsReady = true);
    }
  }

  Future<void> _pickTeam() async {
    final l10n = AppLocalizations.of(context);
    final teams = context.read<MasterDataStore>().teams;
    final selection = await showAppFilterPicker<Team>(
      context: context,
      title: l10n.usersSelectTeamTitle,
      items: teams,
      selected: _selectedTeam(teams),
      labelOf: (team) => team.name,
      allLabel: l10n.usersNoTeam,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.actionSelect,
    );
    if (selection != null && mounted) {
      setState(() {
        _teamId = selection.value?.id;
        _teamName = selection.value?.name;
      });
    }
  }

  Team? _selectedTeam(List<Team> teams) {
    for (final team in teams) {
      if (team.id == _teamId) {
        return team;
      }
    }
    return null;
  }

  bool _validate(AppLocalizations l10n) {
    final name = _nameController.text.trim();
    final nameError = name.isEmpty
        ? l10n.usersNameRequired
        : name.length > 100
        ? l10n.usersNameTooLong(100)
        : null;

    setState(() => _nameError = nameError);
    return nameError == null;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_isSaving || !_validate(l10n)) {
      return;
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    final originalTeamId = widget.user.team?.id;
    final teamChanged = widget.canChangeTeam && _teamId != originalTeamId;

    try {
      await context.read<UsersStore>().updateUser(
        widget.user.uuid,
        UpdateUserRequest(
          name: _nameController.text.trim(),
          teamId: teamChanged ? _teamId : null,
          clearTeam: teamChanged && _teamId == null,
        ),
      );
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _error = error;
        _nameError = error.fieldErrors['name'];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final teams = context.watch<MasterDataStore>().teams;

    return AppFormSheet(
      title: l10n.usersEditTitle,
      isSaving: _isSaving,
      onSubmit: _submit,
      submitLabel: l10n.actionSave,
      cancelLabel: l10n.actionCancel,
      closeTooltip: l10n.actionClose,
      errorMessage: _error == null ? null : localizeAppException(l10n, _error!),
      children: [
        AppTextField(
          controller: _nameController,
          label: l10n.usersNameLabel,
          placeholder: l10n.usersNamePlaceholder,
          errorText: _nameError,
          prefixIcon: Icons.person_outline,
          enabled: !_isSaving,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (widget.canChangeTeam) ...[
          AppPickerField(
            label: l10n.usersTeamLabel,
            valueLabel: _teamName ?? l10n.usersNoTeam,
            icon: Icons.groups_outlined,
            enabled: !_isSaving && teams.isNotEmpty,
            onTap: _pickTeam,
          ),
          if (_teamsReady && teams.isEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.usersNoTeamsAvailable,
              style: AppTextStyles.caption.copyWith(
                color: AppPalette.of(context).danger,
              ),
            ),
          ],
        ],
      ],
    );
  }
}

class _TeamAssignmentSheet extends StatefulWidget {
  const _TeamAssignmentSheet({
    required this.title,
    required this.message,
    required this.submitLabel,
  });

  final String title;
  final String message;
  final String submitLabel;

  @override
  State<_TeamAssignmentSheet> createState() => _TeamAssignmentSheetState();
}

class _TeamAssignmentSheetState extends State<_TeamAssignmentSheet> {
  Team? _team;
  bool _teamsReady = false;
  String? _teamError;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTeams());
  }

  Future<void> _loadTeams() async {
    await context.read<MasterDataStore>().ensureSectionLoaded(
      MasterDataSection.teams,
    );
    if (mounted) {
      setState(() => _teamsReady = true);
    }
  }

  Future<void> _pickTeam() async {
    final l10n = AppLocalizations.of(context);
    final teams = context.read<MasterDataStore>().teams;
    final selection = await showAppFilterPicker<Team>(
      context: context,
      title: l10n.usersSelectTeamTitle,
      items: teams,
      selected: _team,
      labelOf: (team) => team.name,
      allLabel: l10n.usersNoTeam,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.actionSelect,
    );
    if (selection != null && mounted) {
      setState(() {
        _team = selection.value;
        _teamError = selection.value == null ? l10n.usersTeamRequired : null;
      });
    }
  }

  void _submit() {
    final l10n = AppLocalizations.of(context);
    if (_team == null) {
      setState(() => _teamError = l10n.usersTeamRequired);
      return;
    }
    Navigator.of(context).pop(_team);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final teams = context.watch<MasterDataStore>().teams;

    return AppFormSheet(
      title: widget.title,
      isSaving: false,
      onSubmit: _submit,
      submitLabel: widget.submitLabel,
      cancelLabel: l10n.actionCancel,
      closeTooltip: l10n.actionClose,
      children: [
        Text(
          widget.message,
          style: AppTextStyles.body.copyWith(
            color: AppPalette.of(context).textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPickerField(
          label: l10n.usersTeamLabel,
          valueLabel: _team?.name ?? l10n.usersNoTeam,
          icon: Icons.groups_outlined,
          errorText: _teamError,
          enabled: teams.isNotEmpty,
          onTap: _pickTeam,
        ),
        if (_teamsReady && teams.isEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.usersNoTeamsAvailable,
            style: AppTextStyles.caption.copyWith(
              color: AppPalette.of(context).danger,
            ),
          ),
        ],
      ],
    );
  }
}
