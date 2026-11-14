import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/forms/app_form_sheet.dart';
import '../../components/forms/app_text_field.dart';
import '../../components/forms/selection_picker.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/master_data/part_type.dart';
import '../../model/master_data/sample.dart';
import '../../model/master_data/team.dart';
import '../../model/session/session_requests.dart';
import '../../store/master_data/master_data_store.dart';
import '../../store/sessions/session_detail_store.dart';
import '../../store/users/users_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_exception.dart';
import '../../utils/error_message.dart';

/// Opens the create-session sheet and returns the created session UUID.
///
/// The caller decides what to do with the new session; the sheet never
/// navigates on its own.
Future<String?> showCreateSessionSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const _CreateSessionSheet(),
  );
}

class _CreateSessionSheet extends StatefulWidget {
  const _CreateSessionSheet();

  @override
  State<_CreateSessionSheet> createState() => _CreateSessionSheetState();
}

class _CreateSessionSheetState extends State<_CreateSessionSheet> {
  /// Backend contract range: 5000-600000 ms.
  static const int _minResponseTimeMs = 5000;
  static const int _maxResponseTimeMs = 600000;
  static const int _responseTimeStepMs = 5000;

  late final TextEditingController _dateController;

  Team? _team;
  PartType? _partType;
  int _responseTimeMs = 90000;
  List<int> _selectedSampleIds = const <int>[];

  bool _loadingReference = false;
  bool _referenceError = false;
  bool _isSaving = false;
  AppException? _error;

  String? _dateError;
  String? _teamError;
  String? _partTypeError;
  String? _sampleError;
  String? _participantError;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _dateController = TextEditingController(
      text:
          '${now.year.toString().padLeft(4, '0')}-'
          '${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}',
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadReference());
  }

  @override
  void dispose() {
    _dateController.dispose();
    super.dispose();
  }

  /// Loads the master data and users needed to offer valid choices.
  Future<void> _loadReference() async {
    setState(() {
      _loadingReference = true;
      _referenceError = false;
    });

    final masterData = context.read<MasterDataStore>();
    final users = context.read<UsersStore>();

    final results = await Future.wait<Object?>(<Future<Object?>>[
      masterData.ensureSectionLoaded(MasterDataSection.teams),
      masterData.ensureSectionLoaded(MasterDataSection.partTypes),
      _ensureUsersLoaded(users),
    ], eagerError: false);

    if (!mounted) {
      return;
    }

    setState(() {
      _loadingReference = false;
      _referenceError = results.any((result) => result is AppException);
    });
  }

  Future<Object?> _ensureUsersLoaded(UsersStore store) async {
    try {
      await store.ensureLoaded();
      return null;
    } on AppException catch (error) {
      return error;
    }
  }

  /// Samples that belong to the selected part type, in backend order.
  List<Sample> _samplesForSelectedPartType() {
    final partTypeId = _partType?.id;
    if (partTypeId == null) {
      return const <Sample>[];
    }
    return context
        .read<MasterDataStore>()
        .samples
        .where((sample) => sample.partTypeId == partTypeId)
        .toList(growable: false);
  }

  /// Active inspectors of the selected team, as the contract requires.
  List<String> _participantsForSelectedTeam() {
    final team = _team;
    if (team == null) {
      return const <String>[];
    }
    return context
        .read<UsersStore>()
        .users
        .where(
          (user) =>
              user.status == AccountStatus.active &&
              user.role == UserRole.inspector &&
              user.team?.id == team.id,
        )
        .map((user) => user.uuid)
        .toList(growable: false);
  }

  Future<void> _pickTeam() async {
    final teams = context.read<MasterDataStore>().teams;
    if (teams.isEmpty) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final picked = await showAppPicker<Team>(
      context: context,
      title: l10n.sessionsSelectTeam,
      items: teams,
      selected: _team,
      labelOf: (team) => team.name,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.actionSelect,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _team = picked;
      _teamError = null;
      _sampleError = null;
      _participantError = null;
    });
  }

  Future<void> _pickPartType() async {
    final partTypes = context.read<MasterDataStore>().partTypes;
    if (partTypes.isEmpty) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final picked = await showAppPicker<PartType>(
      context: context,
      title: l10n.sessionsSelectPartType,
      items: partTypes,
      selected: _partType,
      labelOf: (partType) => partType.name,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.actionSelect,
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() {
      _partType = picked;
      _partTypeError = null;
      _selectedSampleIds = const <int>[];
      _sampleError = null;
    });
  }

  bool _validate(AppLocalizations l10n) {
    final dateText = _dateController.text.trim();
    final dateError = _isDateValid(dateText) ? null : l10n.sessionsDateRequired;
    final teamError = _team == null ? l10n.sessionsTeamRequired : null;
    final partTypeError = _partType == null
        ? l10n.sessionsPartTypeRequired
        : null;
    final sampleError = _selectedSampleIds.isEmpty
        ? l10n.sessionsSampleRequired
        : null;

    setState(() {
      _dateError = dateError;
      _teamError = teamError;
      _partTypeError = partTypeError;
      _sampleError = sampleError;
    });

    return dateError == null &&
        teamError == null &&
        partTypeError == null &&
        sampleError == null;
  }

  /// Accepts only `YYYY-MM-DD` dates that exist on the calendar.
  bool _isDateValid(String value) {
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) {
      return false;
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    if (month < 1 || month > 12 || day < 1 || day > 31) {
      return false;
    }
    final date = DateTime.utc(year, month, day);
    return date.year == year && date.month == month && date.day == day;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_isSaving) {
      return;
    }
    if (!_validate(l10n)) {
      return;
    }

    final participantIds = _participantsForSelectedTeam();
    if (participantIds.isEmpty) {
      setState(() => _participantError = l10n.sessionsNoActiveInspectors);
      return;
    }

    setState(() {
      _participantError = null;
      _error = null;
      _isSaving = true;
    });

    try {
      final created = await context.read<SessionDetailStore>().createSession(
        CreateSessionRequest(
          teamId: _team!.id,
          partTypeId: _partType!.id,
          sessionDate: _dateController.text.trim(),
          sampleIds: _selectedSampleIds,
          participantIds: participantIds,
          responseTimeLimitMs: _responseTimeMs,
        ),
      );
      if (mounted) {
        Navigator.of(context).pop(created.id);
      }
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final teams = context.watch<MasterDataStore>().teams;
    final partTypes = context.watch<MasterDataStore>().partTypes;
    final samples = _samplesForSelectedPartType();
    final participantCount = _participantsForSelectedTeam().length;

    return AppFormSheet(
      title: l10n.sessionsCreateTitle,
      isSaving: _isSaving,
      onSubmit: _submit,
      submitLabel: l10n.actionSave,
      cancelLabel: l10n.actionCancel,
      closeTooltip: l10n.actionClose,
      errorMessage: _error == null ? null : localizeAppException(l10n, _error!),
      children: [
        if (_loadingReference) ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          ),
        ] else if (_referenceError) ...[
          AppFormErrorBanner(message: l10n.errorUnknown),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: _isSaving ? null : _loadReference,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: Text(l10n.actionRetry),
          ),
        ] else ...[
          AppTextField(
            controller: _dateController,
            label: l10n.sessionsDateLabel,
            placeholder: 'YYYY-MM-DD',
            errorText: _dateError,
            prefixIcon: Icons.calendar_today_outlined,
            enabled: !_isSaving,
            keyboardType: TextInputType.datetime,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.md),
          AppPickerField(
            label: l10n.sessionsTeamLabel,
            valueLabel: _team?.name,
            icon: Icons.groups_outlined,
            errorText: _teamError,
            enabled: !_isSaving && teams.isNotEmpty,
            onTap: _pickTeam,
          ),
          const SizedBox(height: AppSpacing.md),
          AppPickerField(
            label: l10n.sessionsPartTypeLabel,
            valueLabel: _partType?.name,
            icon: Icons.category_outlined,
            errorText: _partTypeError,
            enabled: !_isSaving && partTypes.isNotEmpty,
            onTap: _pickPartType,
          ),
          if (_partType != null) ...[
            const SizedBox(height: AppSpacing.lg),
            _SampleSelectionList(
              samples: samples,
              selectedIds: _selectedSampleIds,
              errorText: _sampleError,
              enabled: !_isSaving,
              onChanged: (ids) => setState(() {
                _selectedSampleIds = ids;
                _sampleError = null;
              }),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.sessionsParticipantsLabel(participantCount),
            style: AppTextStyles.caption.copyWith(
              color: _participantError == null
                  ? AppPalette.of(context).textSecondary
                  : AppPalette.of(context).danger,
            ),
          ),
          if (_participantError != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              _participantError!,
              style: AppTextStyles.caption.copyWith(
                color: AppPalette.of(context).danger,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.sessionsResponseTimeLabel(_responseTimeMs ~/ 1000),
            style: AppTextStyles.caption.copyWith(
              color: AppPalette.of(context).textSecondary,
            ),
          ),
          Slider(
            value: _responseTimeMs.toDouble(),
            min: _minResponseTimeMs.toDouble(),
            max: _maxResponseTimeMs.toDouble(),
            divisions:
                (_maxResponseTimeMs - _minResponseTimeMs) ~/
                _responseTimeStepMs,
            label: '${_responseTimeMs ~/ 1000}',
            onChanged: _isSaving
                ? null
                : (value) => setState(() {
                    _responseTimeMs = value.round();
                  }),
          ),
        ],
      ],
    );
  }
}

/// Filter chips that pick the samples, in selection order.
class _SampleSelectionList extends StatelessWidget {
  const _SampleSelectionList({
    required this.samples,
    required this.selectedIds,
    required this.errorText,
    required this.enabled,
    required this.onChanged,
  });

  final List<Sample> samples;
  final List<int> selectedIds;
  final String? errorText;
  final bool enabled;
  final ValueChanged<List<int>> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (samples.isEmpty) {
      return Text(
        l10n.sessionsNoSamples,
        style: AppTextStyles.caption.copyWith(
          color: AppPalette.of(context).textSecondary,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.sessionsSampleCount(samples.length),
          style: AppTextStyles.caption.copyWith(
            color: AppPalette.of(context).textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final sample in samples)
              FilterChip(
                label: Text(sample.code),
                selected: selectedIds.contains(sample.id),
                onSelected: enabled
                    ? (selected) {
                        final ids = List<int>.of(selectedIds);
                        if (selected) {
                          ids.add(sample.id);
                        } else {
                          ids.remove(sample.id);
                        }
                        onChanged(ids);
                      }
                    : null,
              ),
          ],
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            errorText!,
            style: AppTextStyles.caption.copyWith(
              color: AppPalette.of(context).danger,
            ),
          ),
        ],
      ],
    );
  }
}
