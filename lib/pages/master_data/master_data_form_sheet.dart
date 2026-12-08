import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/buttons/app_button.dart';
import '../../components/forms/app_text_field.dart';
import '../../components/forms/selection_picker.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/master_data/line.dart';
import '../../model/master_data/master_data_requests.dart';
import '../../model/master_data/part_type.dart';
import '../../model/master_data/plant.dart';
import '../../model/master_data/sample.dart';
import '../../model/master_data/team.dart';
import '../../store/master_data/master_data_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_exception.dart';
import '../../utils/error_message.dart';
import '../../utils/localized_labels.dart';
import 'master_data_labels.dart';

/// Opens the create/edit sheet for a plant. Returns `true` after a save.
Future<bool> showPlantFormSheet(BuildContext context, {Plant? plant}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => _PlantFormSheet(plant: plant),
  );
  return result ?? false;
}

/// Opens the create/edit sheet for a production line. Returns `true` after a
/// save.
Future<bool> showLineFormSheet(BuildContext context, {Line? line}) async {
  final store = context.read<MasterDataStore>();
  await store.ensureSectionLoaded(MasterDataSection.plants);
  if (!context.mounted) {
    return false;
  }

  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => _LineFormSheet(line: line),
  );
  return result ?? false;
}

/// Opens the create/edit sheet for a part type. Returns `true` after a save.
Future<bool> showPartTypeFormSheet(
  BuildContext context, {
  PartType? partType,
}) async {
  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => _PartTypeFormSheet(partType: partType),
  );
  return result ?? false;
}

/// Opens the create/edit sheet for a team. Returns `true` after a save.
Future<bool> showTeamFormSheet(BuildContext context, {Team? team}) async {
  final store = context.read<MasterDataStore>();
  await store.ensureSectionLoaded(MasterDataSection.plants);
  if (!context.mounted) {
    return false;
  }

  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => _TeamFormSheet(team: team),
  );
  return result ?? false;
}

/// Opens the create/edit sheet for a sample. Returns `true` after a save.
Future<bool> showSampleFormSheet(BuildContext context, {Sample? sample}) async {
  final store = context.read<MasterDataStore>();
  await store.ensureSectionLoaded(MasterDataSection.partTypes);
  if (!context.mounted) {
    return false;
  }

  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => _SampleFormSheet(sample: sample),
  );
  return result ?? false;
}

class _PlantFormSheet extends StatefulWidget {
  const _PlantFormSheet({this.plant});

  final Plant? plant;

  @override
  State<_PlantFormSheet> createState() => _PlantFormSheetState();
}

class _PlantFormSheetState extends State<_PlantFormSheet> {
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late bool _isActive;

  bool _isSaving = false;
  AppException? _error;
  String? _codeError;
  String? _nameError;

  bool get _isEditing => widget.plant != null;

  @override
  void initState() {
    super.initState();
    final plant = widget.plant;
    _codeController = TextEditingController(text: plant?.code ?? '');
    _nameController = TextEditingController(text: plant?.name ?? '');
    _isActive = plant?.isActive ?? true;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_isSaving || !_validate(l10n)) {
      return;
    }

    final store = context.read<MasterDataStore>();
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final request = _isEditing
          ? PlantRequest.update(
              code: _codeController.text.trim(),
              name: _nameController.text.trim(),
              isActive: _isActive,
            )
          : PlantRequest.create(
              code: _codeController.text.trim(),
              name: _nameController.text.trim(),
              isActive: _isActive,
            );
      if (_isEditing) {
        await store.updatePlant(widget.plant!.id, request);
      } else {
        await store.createPlant(request);
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _error = error;
        _codeError = error.fieldErrors['code'];
        _nameError = error.fieldErrors['name'];
      });
    }
  }

  bool _validate(AppLocalizations l10n) {
    final code = _codeController.text.trim();
    final name = _nameController.text.trim();

    final codeError = code.isEmpty
        ? l10n.masterDataCodeRequired
        : code.length > 30
        ? l10n.masterDataCodeTooLong(30)
        : null;
    final nameError = name.isEmpty
        ? l10n.masterDataNameRequired
        : name.length > 100
        ? l10n.masterDataNameTooLong(100)
        : null;

    setState(() {
      _codeError = codeError;
      _nameError = nameError;
    });
    return codeError == null && nameError == null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _FormSheet(
      title: _isEditing ? l10n.masterDataEditPlant : l10n.masterDataAddPlant,
      error: _error,
      isSaving: _isSaving,
      onSubmit: _submit,
      children: [
        AppTextField(
          controller: _codeController,
          label: l10n.masterDataCodeLabel,
          placeholder: l10n.masterDataCodePlaceholder,
          errorText: _codeError,
          prefixIcon: Icons.tag,
          enabled: !_isSaving,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          controller: _nameController,
          label: l10n.masterDataNameLabel,
          placeholder: l10n.masterDataNamePlaceholder,
          errorText: _nameError,
          prefixIcon: Icons.label_outline,
          enabled: !_isSaving,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: AppSpacing.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.masterDataActiveLabel),
          subtitle: Text(l10n.masterDataActiveHint),
          value: _isActive,
          activeThumbColor: AppPalette.of(context).accent,
          onChanged: _isSaving
              ? null
              : (value) => setState(() => _isActive = value),
        ),
      ],
    );
  }
}

class _LineFormSheet extends StatefulWidget {
  const _LineFormSheet({this.line});

  final Line? line;

  @override
  State<_LineFormSheet> createState() => _LineFormSheetState();
}

class _LineFormSheetState extends State<_LineFormSheet> {
  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  Plant? _selectedPlant;
  late bool _isActive;

  bool _isSaving = false;
  AppException? _error;
  String? _codeError;
  String? _nameError;
  String? _plantError;

  bool get _isEditing => widget.line != null;

  @override
  void initState() {
    super.initState();
    final line = widget.line;
    _codeController = TextEditingController(text: line?.code ?? '');
    _nameController = TextEditingController(text: line?.name ?? '');
    _selectedPlant = line?.plant;
    _isActive = line?.isActive ?? true;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickPlant() async {
    final l10n = AppLocalizations.of(context);
    final store = context.read<MasterDataStore>();
    final plant = await showAppPicker<Plant>(
      context: context,
      title: l10n.masterDataSelectPlant,
      items: store.plants,
      selected: _selectedPlant,
      labelOf: (item) => item.name,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.masterDataSelectAction,
    );
    if (plant != null && mounted) {
      setState(() {
        _selectedPlant = plant;
        _plantError = null;
      });
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_isSaving || !_validate(l10n)) {
      return;
    }

    final store = context.read<MasterDataStore>();
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final code = _codeController.text.trim();
      final name = _nameController.text.trim();
      final plantId = _selectedPlant!.id;
      final request = _isEditing
          ? LineRequest.update(
              plantId: plantId,
              code: code,
              name: name,
              isActive: _isActive,
            )
          : LineRequest.create(
              plantId: plantId,
              code: code,
              name: name,
              isActive: _isActive,
            );
      if (_isEditing) {
        await store.updateLine(widget.line!.id, request);
      } else {
        await store.createLine(request);
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _error = error;
        _codeError = error.fieldErrors['code'];
        _nameError = error.fieldErrors['name'];
        _plantError = error.fieldErrors['plant_id'];
      });
    }
  }

  bool _validate(AppLocalizations l10n) {
    final code = _codeController.text.trim();
    final name = _nameController.text.trim();

    final codeError = code.isEmpty
        ? l10n.masterDataCodeRequired
        : code.length > 30
        ? l10n.masterDataCodeTooLong(30)
        : null;
    final nameError = name.isEmpty
        ? l10n.masterDataNameRequired
        : name.length > 100
        ? l10n.masterDataNameTooLong(100)
        : null;
    final plantError = _selectedPlant == null
        ? l10n.masterDataPlantRequired
        : null;

    setState(() {
      _codeError = codeError;
      _nameError = nameError;
      _plantError = plantError;
    });
    return codeError == null && nameError == null && plantError == null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = context.watch<MasterDataStore>();

    return _FormSheet(
      title: _isEditing ? l10n.masterDataEditLine : l10n.masterDataAddLine,
      error: _error,
      isSaving: _isSaving,
      onSubmit: _submit,
      children: [
        AppTextField(
          controller: _codeController,
          label: l10n.masterDataCodeLabel,
          placeholder: l10n.masterDataCodePlaceholder,
          errorText: _codeError,
          prefixIcon: Icons.tag,
          enabled: !_isSaving,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppTextField(
          controller: _nameController,
          label: l10n.masterDataNameLabel,
          placeholder: l10n.masterDataNamePlaceholder,
          errorText: _nameError,
          prefixIcon: Icons.label_outline,
          enabled: !_isSaving,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPickerField(
          label: l10n.masterDataPlantLabel,
          valueLabel: _selectedPlant?.name,
          icon: masterDataSectionIcon(MasterDataSection.plants),
          errorText: _plantError,
          enabled: !_isSaving && store.plants.isNotEmpty,
          onTap: _pickPlant,
        ),
        if (store.plants.isEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.masterDataNoPlantsAvailable,
            style: AppTextStyles.caption.copyWith(
              color: AppPalette.of(context).danger,
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.masterDataActiveLabel),
          subtitle: Text(l10n.masterDataActiveHint),
          value: _isActive,
          activeThumbColor: AppPalette.of(context).accent,
          onChanged: _isSaving
              ? null
              : (value) => setState(() => _isActive = value),
        ),
      ],
    );
  }
}

class _PartTypeFormSheet extends StatefulWidget {
  const _PartTypeFormSheet({this.partType});

  final PartType? partType;

  @override
  State<_PartTypeFormSheet> createState() => _PartTypeFormSheetState();
}

class _PartTypeFormSheetState extends State<_PartTypeFormSheet> {
  late final TextEditingController _nameController;

  bool _isSaving = false;
  AppException? _error;
  String? _nameError;

  bool get _isEditing => widget.partType != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.partType?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_isSaving || !_validate(l10n)) {
      return;
    }

    final store = context.read<MasterDataStore>();
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final name = _nameController.text.trim();
      final request = _isEditing
          ? PartTypeRequest.update(name: name)
          : PartTypeRequest.create(name: name);
      if (_isEditing) {
        await store.updatePartType(widget.partType!.id, request);
      } else {
        await store.createPartType(request);
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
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

  bool _validate(AppLocalizations l10n) {
    final name = _nameController.text.trim();
    final nameError = name.isEmpty
        ? l10n.masterDataNameRequired
        : name.length > 50
        ? l10n.masterDataNameTooLong(50)
        : null;

    setState(() => _nameError = nameError);
    return nameError == null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return _FormSheet(
      title: _isEditing
          ? l10n.masterDataEditPartType
          : l10n.masterDataAddPartType,
      error: _error,
      isSaving: _isSaving,
      onSubmit: _submit,
      children: [
        AppTextField(
          controller: _nameController,
          label: l10n.masterDataNameLabel,
          placeholder: l10n.masterDataNamePlaceholder,
          errorText: _nameError,
          prefixIcon: Icons.label_outline,
          enabled: !_isSaving,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
      ],
    );
  }
}

class _TeamFormSheet extends StatefulWidget {
  const _TeamFormSheet({this.team});

  final Team? team;

  @override
  State<_TeamFormSheet> createState() => _TeamFormSheetState();
}

class _TeamFormSheetState extends State<_TeamFormSheet> {
  late final TextEditingController _nameController;
  Plant? _selectedPlant;

  bool _isSaving = false;
  AppException? _error;
  String? _nameError;
  String? _plantError;

  bool get _isEditing => widget.team != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.team?.name ?? '');
    _selectedPlant = widget.team?.plant;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickPlant() async {
    final l10n = AppLocalizations.of(context);
    final store = context.read<MasterDataStore>();
    final plant = await showAppPicker<Plant>(
      context: context,
      title: l10n.masterDataSelectPlant,
      items: store.plants,
      selected: _selectedPlant,
      labelOf: (item) => item.name,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.masterDataSelectAction,
    );
    if (plant != null && mounted) {
      setState(() {
        _selectedPlant = plant;
        _plantError = null;
      });
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_isSaving || !_validate(l10n)) {
      return;
    }

    final store = context.read<MasterDataStore>();
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final name = _nameController.text.trim();
      final plantId = _selectedPlant!.id;
      final request = _isEditing
          ? TeamRequest.update(name: name, plantId: plantId)
          : TeamRequest.create(name: name, plantId: plantId);
      if (_isEditing) {
        await store.updateTeam(widget.team!.id, request);
      } else {
        await store.createTeam(request);
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _error = error;
        _nameError = error.fieldErrors['name'];
        _plantError = error.fieldErrors['plant_id'];
      });
    }
  }

  bool _validate(AppLocalizations l10n) {
    final name = _nameController.text.trim();
    final nameError = name.isEmpty
        ? l10n.masterDataNameRequired
        : name.length > 100
        ? l10n.masterDataNameTooLong(100)
        : null;
    final plantError = _selectedPlant == null
        ? l10n.masterDataPlantRequired
        : null;

    setState(() {
      _nameError = nameError;
      _plantError = plantError;
    });
    return nameError == null && plantError == null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = context.watch<MasterDataStore>();

    return _FormSheet(
      title: _isEditing ? l10n.masterDataEditTeam : l10n.masterDataAddTeam,
      error: _error,
      isSaving: _isSaving,
      onSubmit: _submit,
      children: [
        AppTextField(
          controller: _nameController,
          label: l10n.masterDataNameLabel,
          placeholder: l10n.masterDataNamePlaceholder,
          errorText: _nameError,
          prefixIcon: Icons.label_outline,
          enabled: !_isSaving,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPickerField(
          label: l10n.masterDataPlantLabel,
          valueLabel: _selectedPlant?.name,
          icon: masterDataSectionIcon(MasterDataSection.plants),
          errorText: _plantError,
          enabled: !_isSaving && store.plants.isNotEmpty,
          onTap: _pickPlant,
        ),
        if (store.plants.isEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.masterDataNoPlantsAvailable,
            style: AppTextStyles.caption.copyWith(
              color: AppPalette.of(context).danger,
            ),
          ),
        ],
      ],
    );
  }
}

class _SampleFormSheet extends StatefulWidget {
  const _SampleFormSheet({this.sample});

  final Sample? sample;

  @override
  State<_SampleFormSheet> createState() => _SampleFormSheetState();
}

class _SampleFormSheetState extends State<_SampleFormSheet> {
  late final TextEditingController _codeController;
  PartType? _selectedPartType;
  Verdict? _answerKey;

  bool _isSaving = false;
  AppException? _error;
  String? _codeError;
  String? _partTypeError;
  String? _answerKeyError;

  bool get _isEditing => widget.sample != null;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.sample?.code ?? '');
    _selectedPartType = widget.sample?.partType;
    _answerKey = widget.sample?.answerKey;
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _pickPartType() async {
    final l10n = AppLocalizations.of(context);
    final store = context.read<MasterDataStore>();
    final partType = await showAppPicker<PartType>(
      context: context,
      title: l10n.masterDataSelectPartType,
      items: store.partTypes,
      selected: _selectedPartType,
      labelOf: (item) => item.name,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.masterDataSelectAction,
    );
    if (partType != null && mounted) {
      setState(() {
        _selectedPartType = partType;
        _partTypeError = null;
      });
    }
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_isSaving || !_validate(l10n)) {
      return;
    }

    final store = context.read<MasterDataStore>();
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final code = _codeController.text.trim();
      final partTypeId = _selectedPartType!.id;
      final answerKey = _answerKey!;
      final request = _isEditing
          ? SampleRequest.update(
              code: code,
              partTypeId: partTypeId,
              answerKey: answerKey,
            )
          : SampleRequest.create(
              code: code,
              partTypeId: partTypeId,
              answerKey: answerKey,
            );
      if (_isEditing) {
        await store.updateSample(widget.sample!.id, request);
      } else {
        await store.createSample(request);
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSaving = false;
        _error = error;
        _codeError = error.fieldErrors['code'];
        _partTypeError = error.fieldErrors['part_type_id'];
        _answerKeyError = error.fieldErrors['answer_key'];
      });
    }
  }

  bool _validate(AppLocalizations l10n) {
    final code = _codeController.text.trim();
    final codeError = code.isEmpty
        ? l10n.masterDataCodeRequired
        : code.length > 30
        ? l10n.masterDataCodeTooLong(30)
        : null;
    final partTypeError = _selectedPartType == null
        ? l10n.masterDataPartTypeRequired
        : null;
    final answerKeyError = _answerKey == null
        ? l10n.masterDataAnswerKeyRequired
        : null;

    setState(() {
      _codeError = codeError;
      _partTypeError = partTypeError;
      _answerKeyError = answerKeyError;
    });
    return codeError == null && partTypeError == null && answerKeyError == null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final store = context.watch<MasterDataStore>();

    return _FormSheet(
      title: _isEditing ? l10n.masterDataEditSample : l10n.masterDataAddSample,
      error: _error,
      isSaving: _isSaving,
      onSubmit: _submit,
      children: [
        AppTextField(
          controller: _codeController,
          label: l10n.masterDataCodeLabel,
          placeholder: l10n.masterDataCodePlaceholder,
          errorText: _codeError,
          prefixIcon: Icons.tag,
          enabled: !_isSaving,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.lg),
        AppPickerField(
          label: l10n.masterDataPartTypeLabel,
          valueLabel: _selectedPartType?.name,
          icon: Icons.category_outlined,
          errorText: _partTypeError,
          enabled: !_isSaving && store.partTypes.isNotEmpty,
          onTap: _pickPartType,
        ),
        if (store.partTypes.isEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.masterDataNoPartTypesAvailable,
            style: AppTextStyles.caption.copyWith(color: palette.danger),
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.masterDataAnswerKeyLabel,
          style: AppTextStyles.label.copyWith(color: palette.textPrimary),
        ),
        const SizedBox(height: AppSpacing.sm),
        CupertinoSlidingSegmentedControl<Verdict>(
          groupValue: _answerKey,
          onValueChanged: (value) {
            if (_isSaving) {
              return;
            }
            setState(() {
              _answerKey = value;
              _answerKeyError = null;
            });
          },
          children: {
            Verdict.good: _AnswerKeySegment(
              label: localizeVerdict(l10n, Verdict.good),
            ),
            Verdict.defect: _AnswerKeySegment(
              label: localizeVerdict(l10n, Verdict.defect),
            ),
          },
        ),
        if (_answerKeyError != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            _answerKeyError!,
            style: AppTextStyles.caption.copyWith(color: palette.danger),
          ),
        ],
      ],
    );
  }
}

class _AnswerKeySegment extends StatelessWidget {
  const _AnswerKeySegment({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppTextStyles.label,
      ),
    );
  }
}

class _FormSheet extends StatelessWidget {
  const _FormSheet({
    required this.title,
    required this.children,
    required this.isSaving,
    required this.onSubmit,
    this.error,
  });

  final String title;
  final List<Widget> children;
  final bool isSaving;
  final VoidCallback onSubmit;
  final AppException? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.masterDataCloseAction,
                    onPressed: isSaving
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (error != null) ...[
                _FormErrorBanner(message: localizeAppException(l10n, error!)),
                const SizedBox(height: AppSpacing.lg),
              ],
              ...children,
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: l10n.masterDataSaveAction,
                icon: Icons.save_outlined,
                isLoading: isSaving,
                onPressed: onSubmit,
              ),
              const SizedBox(height: AppSpacing.sm),
              AppButton(
                label: l10n.actionCancel,
                variant: AppButtonVariant.text,
                onPressed: isSaving ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FormErrorBanner extends StatelessWidget {
  const _FormErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.danger.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: palette.danger.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 18, color: palette.danger),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.caption.copyWith(color: palette.danger),
            ),
          ),
        ],
      ),
    );
  }
}
