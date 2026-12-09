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
import '../../model/session/session_detail.dart';
import '../../model/session/session_requests.dart';
import '../../model/user/user.dart';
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
    builder: (_) => const _SessionFormSheet(),
  );
}

/// Opens the edit sheet for a `draft` session. Returns `true` after a save.
///
/// Team and the primary part type are immutable in the contract, so the sheet
/// only edits the date, time limit, samples and participants of the draft.
/// Adding or removing additional part types happens through `sample_ids`.
Future<bool> showEditSessionSheet(
  BuildContext context, {
  required SessionDetail session,
}) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _SessionFormSheet(session: session),
  );
  return saved ?? false;
}

class _SessionFormSheet extends StatefulWidget {
  const _SessionFormSheet({this.session});

  /// Non-null when editing an existing draft.
  final SessionDetail? session;

  @override
  State<_SessionFormSheet> createState() => _SessionFormSheetState();
}

class _SessionFormSheetState extends State<_SessionFormSheet> {
  /// Backend contract range: 5000-600000 ms.
  static const int _minResponseTimeMs = 5000;
  static const int _maxResponseTimeMs = 600000;
  static const int _responseTimeStepMs = 5000;

  late final TextEditingController _dateController;
  late final TextEditingController _sampleSearchController;
  late final TextEditingController _inspectorSearchController;

  bool get _isEditing => widget.session != null;

  Team? _team;

  /// Immutable relation ids of an existing draft, used to scope the choices.
  int? _teamId;
  int? _partTypeId;

  int _responseTimeMs = 90000;
  List<int> _selectedPartTypeIds = const <int>[];
  List<int> _selectedSampleIds = const <int>[];
  List<String> _selectedParticipantIds = const <String>[];
  String _searchSampleCode = '';
  String _searchInspector = '';

  /// Original draft values, kept so a PATCH only sends what actually changed.
  String? _originalSessionDate;
  int? _originalResponseTimeMs;
  List<int> _originalSampleIds = const <int>[];
  List<String> _originalParticipantIds = const <String>[];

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
    final editing = widget.session;
    if (editing == null) {
      _dateController = TextEditingController(
        text: _formatDate(DateTime.now()),
      );
    } else {
      _teamId = editing.teamId ?? editing.team?.id;
      _partTypeId = editing.partTypeId ?? editing.partType?.id;
      final partTypeIds = <int>[];
      void addPartType(int? id) {
        if (id != null && !partTypeIds.contains(id)) {
          partTypeIds.add(id);
        }
      }

      addPartType(_partTypeId);
      for (final partType in editing.partTypes) {
        addPartType(partType.id);
      }
      for (final sample in editing.sessionSamples) {
        addPartType(sample.partTypeId);
      }
      _selectedPartTypeIds = partTypeIds;
      _selectedSampleIds = editing.sessionSamples
          .map((sample) => sample.sampleId)
          .toList(growable: false);
      _selectedParticipantIds = editing.participants
          .map((participant) => participant.user?.uuid)
          .whereType<String>()
          .toList(growable: false);
      _responseTimeMs = editing.responseTimeLimitMs ?? _responseTimeMs;
      _originalSessionDate = _formatDate(editing.sessionDate ?? DateTime.now());
      _originalResponseTimeMs = _responseTimeMs;
      _originalSampleIds = _selectedSampleIds;
      _originalParticipantIds = _selectedParticipantIds;
      _dateController = TextEditingController(text: _originalSessionDate);
    }
    _sampleSearchController = TextEditingController(text: _searchSampleCode);
    _inspectorSearchController = TextEditingController(text: _searchInspector);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadReference());
  }

  static String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  /// Sample order is semantic, so equality is order-sensitive.
  static bool _sameIds<T>(List<T> current, List<T> original) {
    if (current.length != original.length) {
      return false;
    }
    for (var index = 0; index < current.length; index++) {
      if (current[index] != original[index]) {
        return false;
      }
    }
    return true;
  }

  @override
  void dispose() {
    _dateController.dispose();
    _sampleSearchController.dispose();
    _inspectorSearchController.dispose();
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
      masterData.ensureSectionLoaded(MasterDataSection.samples),
      _ensureInspectorsLoaded(users),
    ], eagerError: false);

    if (!mounted) {
      return;
    }

    setState(() {
      _loadingReference = false;
      _referenceError = results.any((result) => result is AppException);
    });
  }

  Future<Object?> _ensureInspectorsLoaded(UsersStore store) async {
    try {
      await store.ensureInspectorsLoaded();
      return null;
    } on AppException catch (error) {
      return error;
    }
  }

  int? get _effectiveTeamId => _isEditing ? _teamId : _team?.id;

  /// `ensureSectionLoaded` supplies every sample, including other part types,
  /// without the search or filters left on the Master Data screen.
  List<Sample> _availableSamples() {
    return context.read<MasterDataStore>().samples;
  }

  /// Samples of the selected part types that match the sample search box.
  /// Selected samples stay visible so the inspection order can be reviewed.
  List<Sample> _visibleSamples() {
    final selectedPartTypes = _selectedPartTypeIds.toSet();
    final query = _searchSampleCode.toLowerCase();
    return _availableSamples()
        .where(
          (sample) =>
              selectedPartTypes.contains(sample.partTypeId) &&
              (query.isEmpty ||
                  _selectedSampleIds.contains(sample.id) ||
                  sample.code.toLowerCase().contains(query)),
        )
        .toList(growable: false);
  }

  /// Adds or removes one part type. Removing a part type also removes its
  /// samples from the selection, so a hidden sample never reaches the request.
  void _togglePartType(int partTypeId) {
    setState(() {
      final ids = List<int>.of(_selectedPartTypeIds);
      if (ids.remove(partTypeId)) {
        final partTypeBySample = _partTypeIdsBySampleId();
        _selectedSampleIds = _selectedSampleIds
            .where((sampleId) => partTypeBySample[sampleId] != partTypeId)
            .toList(growable: false);
      } else {
        ids.add(partTypeId);
      }
      _selectedPartTypeIds = ids;
      _partTypeError = null;
      _sampleError = null;
    });
  }

  /// Current part type of each sample, with the session snapshot as a fallback
  /// for a stored sample that is no longer in the master-data list.
  Map<int, int> _partTypeIdsBySampleId() {
    final ids = <int, int>{
      for (final sample in _availableSamples()) sample.id: sample.partTypeId,
    };
    final editing = widget.session;
    if (editing != null) {
      for (final sample in editing.sessionSamples) {
        final partTypeId = sample.partTypeId;
        if (partTypeId != null) {
          ids.putIfAbsent(sample.sampleId, () => partTypeId);
        }
      }
    }
    return ids;
  }

  /// The contract still stores one `part_type_id` per session. It is the first
  /// selected part type that actually has a selected sample, which satisfies
  /// the rule that at least one sample belongs to that part type.
  int? _partTypeIdForRequest() {
    if (_isEditing) {
      return _partTypeId;
    }
    final partTypeBySample = _partTypeIdsBySampleId();
    for (final partTypeId in _selectedPartTypeIds) {
      final hasSample = _selectedSampleIds.any(
        (sampleId) => partTypeBySample[sampleId] == partTypeId,
      );
      if (hasSample) {
        return partTypeId;
      }
    }
    return null;
  }

  /// A draft keeps its original part type, so at least one of its samples must
  /// remain selected when the samples are replaced.
  bool _hasOriginalPartTypeSample() {
    final originalId = _partTypeId;
    if (originalId == null) {
      return true;
    }
    final partTypeIds = _partTypeIdsBySampleId();
    return _selectedSampleIds.any((id) => partTypeIds[id] == originalId);
  }

  /// Active inspectors of the session's team, as the contract requires.
  /// The inspector search only filters this list on screen; it never changes
  /// which participants are submitted.
  List<User> _teamInspectors() {
    final teamId = _effectiveTeamId;
    if (teamId == null) {
      return const <User>[];
    }
    return context
        .read<UsersStore>()
        .activeInspectors
        .where(
          (user) =>
              user.status == AccountStatus.active &&
              user.role == UserRole.inspector &&
              user.team?.id == teamId,
        )
        .toList(growable: false);
  }

  /// Team inspectors matching the inspector search box.
  List<User> _availableParticipants() {
    final query = _searchInspector.toLowerCase();
    return _teamInspectors()
        .where(
          (user) =>
              query.isEmpty ||
              user.name.toLowerCase().contains(query) ||
              user.employeeCode.toLowerCase().contains(query),
        )
        .toList(growable: false);
  }

  /// Every inspector in the request; create pre-selects them but the admin can
  /// uncheck any inspector before saving.
  List<String> _participantIdsForRequest() => _selectedParticipantIds;

  /// Choice list for both sheets. In edit mode participants already stored in
  /// the draft stay visible even when they are no longer active, so their UUID
  /// is not silently dropped from the update payload.
  List<User> _participantChoices() {
    final choices = <String, User>{
      for (final user in _availableParticipants()) user.uuid: user,
    };
    if (_isEditing) {
      for (final participant in widget.session!.participants) {
        final user = participant.user;
        if (user != null && user.uuid.isNotEmpty) {
          choices.putIfAbsent(user.uuid, () => user);
        }
      }
    }
    return choices.values.toList(growable: false);
  }

  String? _teamValueLabel(List<Team> teams) {
    final picked = _team;
    if (picked != null) {
      return picked.name;
    }
    final id = _effectiveTeamId;
    if (id == null) {
      return null;
    }
    for (final team in teams) {
      if (team.id == id) {
        return team.name;
      }
    }
    return widget.session?.team?.name;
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
      // Create starts with every active inspector of the team selected; the
      // admin can still uncheck individual inspectors.
      _selectedParticipantIds = _teamInspectors()
          .map((user) => user.uuid)
          .toList(growable: false);
      _teamError = null;
      _sampleError = null;
      _participantError = null;
    });
  }

  bool _validate(AppLocalizations l10n) {
    final dateText = _dateController.text.trim();
    final dateError = _isDateValid(dateText) ? null : l10n.sessionsDateRequired;
    final teamError = !_isEditing && _team == null
        ? l10n.sessionsTeamRequired
        : null;
    final partTypeError = _selectedPartTypeIds.isEmpty
        ? l10n.sessionsPartTypeRequired
        : null;
    final sampleError = _selectedSampleIds.isEmpty
        ? l10n.sessionsSampleRequired
        : _isEditing && !_hasOriginalPartTypeSample()
        ? l10n.sessionsPrimarySampleRequired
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

    final participantIds = _participantIdsForRequest();
    if (participantIds.isEmpty) {
      setState(() {
        _participantError = _teamInspectors().isEmpty
            ? l10n.sessionsNoActiveInspectors
            : l10n.sessionsParticipantRequired;
      });
      return;
    }

    setState(() {
      _participantError = null;
      _error = null;
      _isSaving = true;
    });

    try {
      final store = context.read<SessionDetailStore>();
      if (_isEditing) {
        final date = _dateController.text.trim();
        final changedDate = date == _originalSessionDate ? null : date;
        final changedResponseTime = _responseTimeMs == _originalResponseTimeMs
            ? null
            : _responseTimeMs;
        final changedSamples = _sameIds(_selectedSampleIds, _originalSampleIds)
            ? null
            : _selectedSampleIds;
        final changedParticipants =
            _sameIds(participantIds, _originalParticipantIds)
            ? null
            : participantIds;

        // The contract requires at least one field. Re-sending unchanged
        // participants could resurrect an account that became inactive after
        // the draft was created, so the sheet sends a minimal payload.
        if (changedDate == null &&
            changedResponseTime == null &&
            changedSamples == null &&
            changedParticipants == null) {
          if (mounted) {
            Navigator.of(context).pop(false);
          }
          return;
        }

        await store.updateSession(
          widget.session!.id,
          UpdateSessionRequest(
            sessionDate: changedDate,
            responseTimeLimitMs: changedResponseTime,
            sampleIds: changedSamples,
            participantIds: changedParticipants,
          ),
        );
        if (mounted) {
          Navigator.of(context).pop(true);
        }
        return;
      }

      final partTypeId = _partTypeIdForRequest();
      if (partTypeId == null) {
        setState(() {
          _isSaving = false;
          _partTypeError = l10n.sessionsPartTypeRequired;
        });
        return;
      }

      final created = await store.createSession(
        CreateSessionRequest(
          teamId: _team!.id,
          partTypeId: partTypeId,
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
    final masterData = context.watch<MasterDataStore>();
    final teams = masterData.teams;
    final partTypes = masterData.partTypes;
    final samples = _visibleSamples();
    final participantChoices = _participantChoices();
    final teamInspectors = _teamInspectors();
    final participantCount = _selectedParticipantIds.length;

    return AppFormSheet(
      title: _isEditing ? l10n.sessionsEditTitle : l10n.sessionsCreateTitle,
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
          if (teams.isEmpty || partTypes.isEmpty) ...[
            AppFormErrorBanner(message: l10n.sessionsNoReferenceData),
            const SizedBox(height: AppSpacing.md),
          ],
          if (_isEditing) ...[
            Text(
              l10n.sessionsImmutableHint,
              style: AppTextStyles.caption.copyWith(
                color: AppPalette.of(context).textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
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
            valueLabel: _teamValueLabel(teams),
            icon: Icons.groups_outlined,
            errorText: _isEditing ? null : _teamError,
            enabled: !_isSaving && !_isEditing && teams.isNotEmpty,
            onTap: _isEditing ? () {} : _pickTeam,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            l10n.sessionsPartTypeLabel,
            style: AppTextStyles.label.copyWith(
              color: AppPalette.of(context).textPrimary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final partType in partTypes)
                FilterChip(
                  label: Text(partType.name),
                  selected: _selectedPartTypeIds.contains(partType.id),
                  onSelected:
                      _isSaving || (_isEditing && partType.id == _partTypeId)
                      ? null
                      : (_) => _togglePartType(partType.id),
                ),
            ],
          ),
          if (_partTypeError != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              _partTypeError!,
              style: AppTextStyles.caption.copyWith(
                color: AppPalette.of(context).danger,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.sessionsPartTypeHint,
            style: AppTextStyles.caption.copyWith(
              color: AppPalette.of(context).textSecondary,
            ),
          ),
          if (_selectedPartTypeIds.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _sampleSearchController,
              label: l10n.sessionsSampleSearchLabel,
              placeholder: l10n.sessionsSampleSearchHint,
              errorText: null,
              prefixIcon: Icons.search,
              enabled: !_isSaving,
              keyboardType: TextInputType.text,
              textInputAction: TextInputAction.done,
              onChanged: (value) {
                setState(() => _searchSampleCode = value.trim());
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            _SampleSelectionList(
              samples: samples,
              partTypes: partTypes,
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
          if (_effectiveTeamId != null) ...[
            const SizedBox(height: AppSpacing.sm),
            if (teamInspectors.isEmpty)
              Text(
                l10n.sessionsNoActiveInspectors,
                style: AppTextStyles.caption.copyWith(
                  color: AppPalette.of(context).danger,
                ),
              )
            else ...[
              AppTextField(
                controller: _inspectorSearchController,
                label: l10n.sessionsInspectorSearchLabel,
                placeholder: l10n.sessionsInspectorSearchHint,
                errorText: null,
                prefixIcon: Icons.search,
                enabled: !_isSaving,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.done,
                onChanged: (value) {
                  setState(() => _searchInspector = value.trim());
                },
              ),
              const SizedBox(height: AppSpacing.md),
              _ParticipantSelectionList(
                participants: participantChoices,
                selectedIds: _selectedParticipantIds,
                enabled: !_isSaving,
                onChanged: (ids) => setState(() {
                  _selectedParticipantIds = ids;
                  _participantError = null;
                }),
              ),
            ],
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

/// Filter chips that pick samples from every part type, in selection order.
class _SampleSelectionList extends StatelessWidget {
  const _SampleSelectionList({
    required this.samples,
    required this.partTypes,
    required this.selectedIds,
    required this.errorText,
    required this.enabled,
    required this.onChanged,
  });

  final List<Sample> samples;
  final List<PartType> partTypes;
  final List<int> selectedIds;
  final String? errorText;
  final bool enabled;
  final ValueChanged<List<int>> onChanged;

  /// Master-data order, then any part type id that is missing from the list.
  List<int> _orderedPartTypeIds(Set<int> present) {
    final ordered = <int>[];
    for (final partType in partTypes) {
      if (present.contains(partType.id)) {
        ordered.add(partType.id);
      }
    }
    final remaining = present.where((id) => !ordered.contains(id)).toList()
      ..sort();
    return <int>[...ordered, ...remaining];
  }

  String _partTypeName(BuildContext context, int id) {
    for (final partType in partTypes) {
      if (partType.id == id) {
        return partType.name;
      }
    }
    return AppLocalizations.of(context).unknownValue;
  }

  Widget _chips(Iterable<Sample> options) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final sample in options)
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);

    if (samples.isEmpty) {
      return Text(
        l10n.sessionsNoSamples,
        style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
      );
    }

    final partTypeIds = _orderedPartTypeIds(
      samples.map((sample) => sample.partTypeId).toSet(),
    );
    final grouped = partTypeIds.length > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.sessionsSampleCount(samples.length),
          style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        ),
        if (grouped) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.sessionsSampleOrderHint,
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        if (grouped)
          for (final id in partTypeIds) ...[
            Text(
              _partTypeName(context, id),
              style: AppTextStyles.label.copyWith(color: palette.textPrimary),
            ),
            const SizedBox(height: AppSpacing.xs),
            _chips(samples.where((sample) => sample.partTypeId == id)),
            const SizedBox(height: AppSpacing.md),
          ]
        else
          _chips(samples),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            errorText!,
            style: AppTextStyles.caption.copyWith(color: palette.danger),
          ),
        ],
      ],
    );
  }
}

/// Filter chips that pick the inspectors of a session.
///
/// Creation pre-selects every eligible inspector of the chosen team, and the
/// admin can uncheck any of them. Edit starts from the draft's participants.
class _ParticipantSelectionList extends StatelessWidget {
  const _ParticipantSelectionList({
    required this.participants,
    required this.selectedIds,
    required this.enabled,
    required this.onChanged,
  });

  final List<User> participants;
  final List<String> selectedIds;
  final bool enabled;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    if (participants.isEmpty) {
      return const SizedBox.shrink();
    }

    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final participant in participants)
          FilterChip(
            label: Text(participant.name),
            selected: selectedIds.contains(participant.uuid),
            onSelected: enabled
                ? (selected) {
                    final ids = List<String>.of(selectedIds);
                    if (selected) {
                      ids.add(participant.uuid);
                    } else {
                      ids.remove(participant.uuid);
                    }
                    onChanged(ids);
                  }
                : null,
          ),
      ],
    );
  }
}
