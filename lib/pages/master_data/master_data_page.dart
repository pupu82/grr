import 'dart:async';

import 'package:flutter/cupertino.dart'
    show
        CupertinoAlertDialog,
        CupertinoDialogAction,
        CupertinoSlidingSegmentedControl,
        showCupertinoDialog;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/buttons/app_button.dart';
import '../../components/dashboard/dashboard_section_header.dart';
import '../../components/dashboard/dashboard_state_card.dart';
import '../../components/dashboard/dashboard_status_chip.dart';
import '../../components/forms/app_text_field.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/master_data/line.dart';
import '../../model/master_data/part_type.dart';
import '../../model/master_data/plant.dart';
import '../../model/master_data/sample.dart';
import '../../model/master_data/team.dart';
import '../../store/master_data/master_data_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_exception.dart';
import '../../utils/error_message.dart';
import '../../utils/localized_labels.dart';
import 'master_data_form_sheet.dart';
import 'master_data_item_card.dart';
import 'master_data_labels.dart';
import 'sample_key_history_sheet.dart';

/// Screen for every master-data resource.
///
/// Reads and writes go through [MasterDataStore]; Laravel remains the
/// authority for validation, uniqueness and authorization. The screen never
/// derives business values, it only renders what the backend returned.
///
/// Callers pass [readOnly] for roles with read access (Manager). It hides write
/// actions; Laravel still enforces authorization on every request.
class MasterDataPage extends StatefulWidget {
  const MasterDataPage({super.key, this.readOnly = false});

  /// Hides add, edit and delete controls while keeping reads and history.
  final bool readOnly;

  @override
  State<MasterDataPage> createState() => _MasterDataPageState();
}

class _MasterDataPageState extends State<MasterDataPage> {
  static const Duration _searchDebounce = Duration(milliseconds: 350);

  final TextEditingController _searchController = TextEditingController();
  Timer? _searchTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<MasterDataStore>().ensureLoaded();
      }
    });
  }

  @override
  void dispose() {
    _searchTimer?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<MasterDataStore>();
    final l10n = AppLocalizations.of(context);

    return RefreshIndicator(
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
                  _SectionSelector(
                    selected: store.section,
                    onChanged: _selectSection,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _SearchRow(
                          controller: _searchController,
                          onChanged: _onSearchChanged,
                          onSubmitted: _submitSearch,
                          onClear: _clearSearch,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      _FilterTrigger(
                        section: store.section,
                        activeFilterCount: _activeFilterCount(store),
                        onTap: () => showMasterDataFilterSheet(
                          context,
                          section: store.section,
                          buildControls: (nextStore, nextL10n) =>
                              _buildFilterControls(nextL10n, nextStore),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _ListHeader(
                    section: store.section,
                    count: store.totalCount,
                    onAdd: widget.readOnly ? null : _addItem,
                  ),
                  if (store.status == MasterDataStatus.loading &&
                      !_isEmpty(store)) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const LinearProgressIndicator(minHeight: 2),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  ..._buildContent(context, store, l10n),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Number of filter controls currently changing the request of [store].
  /// The filter trigger shows this so active filters stay visible while the
  /// bottom sheet is closed.
  int _activeFilterCount(MasterDataStore store) {
    return switch (store.section) {
      MasterDataSection.plants =>
        (store.plantCodeFilter == null ? 0 : 1) +
            (store.plantIsActiveFilter == null ? 0 : 1),
      MasterDataSection.lines =>
        (store.lineCodeFilter == null ? 0 : 1) +
            (store.lineIsActiveFilter == null ? 0 : 1) +
            (store.linePlantFilterIds.isEmpty ? 0 : 1),
      MasterDataSection.partTypes => store.partTypeNameFilter == null ? 0 : 1,
      MasterDataSection.teams =>
        (store.teamNameFilter == null ? 0 : 1) +
            (store.teamPlantFilterIds.isEmpty ? 0 : 1),
      MasterDataSection.samples =>
        (store.sampleCodeFilter == null ? 0 : 1) +
            (store.sampleAnswerKeyFilter == null ? 0 : 1) +
            (store.samplePartTypeFilterIds.isEmpty ? 0 : 1),
    };
  }

  /// Contract revision 22 exposes one or more values per list filter. Values
  /// inside a filter are ORed; different filters are ANDed by Laravel.
  List<Widget> _buildFilterControls(
    AppLocalizations l10n,
    MasterDataStore store,
  ) {
    final spacer = const SizedBox(height: AppSpacing.md);

    switch (store.section) {
      case MasterDataSection.plants:
        return [
          _FilterTextField(
            label: l10n.masterDataCodeLabel,
            hint: l10n.masterDataPlantCodeFilterHint,
            value: store.plantCodeFilter ?? '',
            onChanged: store.setPlantCodeFilter,
          ),
          spacer,
          _FilterChoices<bool>(
            label: l10n.masterDataActiveLabel,
            allLabel: l10n.masterDataFilterAll,
            selected: store.plantIsActiveFilters.toSet(),
            choices: [
              _FilterChoice<bool>(true, l10n.statusActive),
              _FilterChoice<bool>(false, l10n.statusInactive),
            ],
            onToggle: store.togglePlantIsActiveFilter,
            onClear: () => store.setPlantIsActiveFilter(null),
          ),
        ];
      case MasterDataSection.lines:
        return [
          _FilterTextField(
            label: l10n.masterDataCodeLabel,
            hint: l10n.masterDataLineCodeFilterHint,
            value: store.lineCodeFilter ?? '',
            onChanged: store.setLineCodeFilter,
          ),
          spacer,
          _FilterMultiSelectGroup<Plant>(
            label: l10n.masterDataPlantFilterLabel,
            allLabel: l10n.masterDataAllPlants,
            items: store.plants,
            selectedIds: store.linePlantFilterIds,
            idOf: (plant) => plant.id,
            labelOf: (plant) => plant.name,
            onToggle: store.toggleLinePlantFilter,
            onClear: store.clearLinePlantFilter,
          ),
          spacer,
          _FilterChoices<bool>(
            label: l10n.masterDataActiveLabel,
            allLabel: l10n.masterDataFilterAll,
            selected: store.lineIsActiveFilters.toSet(),
            choices: [
              _FilterChoice<bool>(true, l10n.statusActive),
              _FilterChoice<bool>(false, l10n.statusInactive),
            ],
            onToggle: store.toggleLineIsActiveFilter,
            onClear: () => store.setLineIsActiveFilter(null),
          ),
        ];
      case MasterDataSection.partTypes:
        return [
          _FilterTextField(
            label: l10n.masterDataNameLabel,
            hint: l10n.masterDataPartTypeNameFilterHint,
            value: store.partTypeNameFilter ?? '',
            onChanged: store.setPartTypeNameFilter,
          ),
        ];
      case MasterDataSection.teams:
        return [
          _FilterTextField(
            label: l10n.masterDataNameLabel,
            hint: l10n.masterDataTeamNameFilterHint,
            value: store.teamNameFilter ?? '',
            onChanged: store.setTeamNameFilter,
          ),
          spacer,
          _FilterMultiSelectGroup<Plant>(
            label: l10n.masterDataPlantFilterLabel,
            allLabel: l10n.masterDataAllPlants,
            items: store.plants,
            selectedIds: store.teamPlantFilterIds,
            idOf: (plant) => plant.id,
            labelOf: (plant) => plant.name,
            onToggle: store.toggleTeamPlantFilter,
            onClear: store.clearTeamPlantFilter,
          ),
        ];
      case MasterDataSection.samples:
        return [
          _FilterTextField(
            label: l10n.masterDataCodeLabel,
            hint: l10n.masterDataSampleCodeFilterHint,
            value: store.sampleCodeFilter ?? '',
            onChanged: store.setSampleCodeFilter,
          ),
          spacer,
          _FilterMultiSelectGroup<PartType>(
            label: l10n.masterDataPartTypeFilterLabel,
            allLabel: l10n.masterDataAllPartTypes,
            items: store.partTypes,
            selectedIds: store.samplePartTypeFilterIds,
            idOf: (partType) => partType.id,
            labelOf: (partType) => partType.name,
            onToggle: store.toggleSamplePartTypeFilter,
            onClear: store.clearSamplePartTypeFilter,
          ),
          spacer,
          _FilterChoices<Verdict>(
            label: l10n.masterDataAnswerKeyLabel,
            allLabel: l10n.masterDataFilterAll,
            selected: store.sampleAnswerKeyFilters.toSet(),
            choices: [
              for (final verdict in Verdict.values)
                _FilterChoice<Verdict>(verdict, localizeVerdict(l10n, verdict)),
            ],
            onToggle: store.toggleSampleAnswerKeyFilter,
            onClear: () => store.setSampleAnswerKeyFilter(null),
          ),
        ];
    }
  }

  List<Widget> _buildContent(
    BuildContext context,
    MasterDataStore store,
    AppLocalizations l10n,
  ) {
    final hasItems = !_isEmpty(store);

    if (store.status == MasterDataStatus.loading && !hasItems) {
      return [
        DashboardStateCard(
          icon: Icons.hourglass_empty,
          isLoading: true,
          title: l10n.masterDataLoading,
          message: l10n.masterDataLoadingHint,
        ),
      ];
    }

    if (store.status == MasterDataStatus.error && !hasItems) {
      return [
        DashboardStateCard(
          icon: Icons.cloud_off_outlined,
          tone: DashboardStateTone.error,
          title: l10n.masterDataLoadFailed,
          message: localizeAppException(l10n, store.error!),
          actionLabel: l10n.actionRetry,
          onAction: store.refresh,
        ),
      ];
    }

    if (!hasItems) {
      return [
        DashboardStateCard(
          icon: masterDataSectionIcon(store.section),
          title: l10n.masterDataEmptyTitle,
          message: _emptyMessage(l10n, store.section),
          actionLabel: widget.readOnly
              ? null
              : masterDataAddLabel(l10n, store.section),
          actionIcon: Icons.add_rounded,
          onAction: widget.readOnly ? null : _addItem,
        ),
      ];
    }

    return [
      for (final card in _buildCards(store, l10n)) ...[
        card,
        const SizedBox(height: AppSpacing.sm),
      ],
      if (store.hasMore && store.status == MasterDataStatus.success) ...[
        const SizedBox(height: AppSpacing.md),
        Center(
          child: AppButton(
            label: l10n.masterDataLoadMore,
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

  List<Widget> _buildCards(MasterDataStore store, AppLocalizations l10n) {
    final canWrite = !widget.readOnly;
    switch (store.section) {
      case MasterDataSection.plants:
        return [
          for (final plant in store.plants)
            _PlantCard(
              plant: plant,
              isBusy: store.isDeleting(MasterDataSection.plants, plant.id),
              onEdit: canWrite ? () => _editPlant(plant) : null,
              onDelete: canWrite
                  ? () => _confirmDelete(
                      section: MasterDataSection.plants,
                      id: plant.id,
                      name: plant.name,
                    )
                  : null,
            ),
        ];
      case MasterDataSection.lines:
        return [
          for (final line in store.lines)
            _LineCard(
              line: line,
              isBusy: store.isDeleting(MasterDataSection.lines, line.id),
              onEdit: canWrite ? () => _editLine(line) : null,
              onDelete: canWrite
                  ? () => _confirmDelete(
                      section: MasterDataSection.lines,
                      id: line.id,
                      name: line.name,
                    )
                  : null,
            ),
        ];
      case MasterDataSection.partTypes:
        return [
          for (final partType in store.partTypes)
            _PartTypeCard(
              partType: partType,
              isBusy: store.isDeleting(
                MasterDataSection.partTypes,
                partType.id,
              ),
              onEdit: canWrite ? () => _editPartType(partType) : null,
              onDelete: canWrite
                  ? () => _confirmDelete(
                      section: MasterDataSection.partTypes,
                      id: partType.id,
                      name: partType.name,
                    )
                  : null,
            ),
        ];
      case MasterDataSection.teams:
        return [
          for (final team in store.teams)
            _TeamCard(
              team: team,
              isBusy: store.isDeleting(MasterDataSection.teams, team.id),
              onEdit: canWrite ? () => _editTeam(team) : null,
              onDelete: canWrite
                  ? () => _confirmDelete(
                      section: MasterDataSection.teams,
                      id: team.id,
                      name: team.name,
                    )
                  : null,
            ),
        ];
      case MasterDataSection.samples:
        return [
          for (final sample in store.samples)
            _SampleCard(
              sample: sample,
              isBusy: store.isDeleting(MasterDataSection.samples, sample.id),
              onEdit: canWrite ? () => _editSample(sample) : null,
              onHistory: () => _openHistory(sample),
              onDelete: canWrite
                  ? () => _confirmDelete(
                      section: MasterDataSection.samples,
                      id: sample.id,
                      name: sample.code,
                    )
                  : null,
            ),
        ];
    }
  }

  int _itemCount(MasterDataStore store) {
    return switch (store.section) {
      MasterDataSection.plants => store.plants.length,
      MasterDataSection.lines => store.lines.length,
      MasterDataSection.partTypes => store.partTypes.length,
      MasterDataSection.teams => store.teams.length,
      MasterDataSection.samples => store.samples.length,
    };
  }

  bool _isEmpty(MasterDataStore store) => _itemCount(store) == 0;

  String _emptyMessage(AppLocalizations l10n, MasterDataSection section) {
    return switch (section) {
      MasterDataSection.plants => l10n.masterDataEmptyPlants,
      MasterDataSection.lines => l10n.masterDataEmptyLines,
      MasterDataSection.partTypes => l10n.masterDataEmptyPartTypes,
      MasterDataSection.teams => l10n.masterDataEmptyTeams,
      MasterDataSection.samples => l10n.masterDataEmptySamples,
    };
  }

  Future<void> _selectSection(MasterDataSection section) async {
    _searchTimer?.cancel();
    _searchController.clear();
    await context.read<MasterDataStore>().selectSection(section);
  }

  void _onSearchChanged(String value) {
    _searchTimer?.cancel();
    _searchTimer = Timer(_searchDebounce, () {
      if (mounted) {
        context.read<MasterDataStore>().setSearch(value);
      }
    });
  }

  void _submitSearch(String value) {
    _searchTimer?.cancel();
    context.read<MasterDataStore>().setSearch(value);
  }

  void _clearSearch() {
    _searchTimer?.cancel();
    _searchController.clear();
    context.read<MasterDataStore>().setSearch('');
  }

  Future<void> _addItem() async {
    if (widget.readOnly) {
      return;
    }
    final section = context.read<MasterDataStore>().section;
    final saved = switch (section) {
      MasterDataSection.plants => showPlantFormSheet(context),
      MasterDataSection.lines => showLineFormSheet(context),
      MasterDataSection.partTypes => showPartTypeFormSheet(context),
      MasterDataSection.teams => showTeamFormSheet(context),
      MasterDataSection.samples => showSampleFormSheet(context),
    };
    _handleSaved(await saved);
  }

  Future<void> _editPlant(Plant plant) async {
    if (widget.readOnly) {
      return;
    }
    _handleSaved(await showPlantFormSheet(context, plant: plant));
  }

  Future<void> _editLine(Line line) async {
    if (widget.readOnly) {
      return;
    }
    _handleSaved(await showLineFormSheet(context, line: line));
  }

  Future<void> _editPartType(PartType partType) async {
    if (widget.readOnly) {
      return;
    }
    _handleSaved(await showPartTypeFormSheet(context, partType: partType));
  }

  Future<void> _editTeam(Team team) async {
    if (widget.readOnly) {
      return;
    }
    _handleSaved(await showTeamFormSheet(context, team: team));
  }

  Future<void> _editSample(Sample sample) async {
    if (widget.readOnly) {
      return;
    }
    _handleSaved(await showSampleFormSheet(context, sample: sample));
  }

  void _handleSaved(bool saved) {
    if (!saved || !mounted) {
      return;
    }
    _showMessage(AppLocalizations.of(context).masterDataSaved);
  }

  Future<void> _openHistory(Sample sample) {
    return showSampleKeyHistorySheet(context, sample: sample);
  }

  Future<void> _loadMore() async {
    final l10n = AppLocalizations.of(context);
    try {
      await context.read<MasterDataStore>().loadMore();
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(localizeAppException(l10n, error));
    }
  }

  Future<void> _confirmDelete({
    required MasterDataSection section,
    required int id,
    required String name,
  }) async {
    if (widget.readOnly) {
      return;
    }
    final l10n = AppLocalizations.of(context);
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.masterDataDeleteTitle),
        content: Text(l10n.masterDataDeleteMessage(name)),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.masterDataDeleteAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    final store = context.read<MasterDataStore>();
    try {
      await switch (section) {
        MasterDataSection.plants => store.deletePlant(id),
        MasterDataSection.lines => store.deleteLine(id),
        MasterDataSection.partTypes => store.deletePartType(id),
        MasterDataSection.teams => store.deleteTeam(id),
        MasterDataSection.samples => store.deleteSample(id),
      };
      if (!mounted) {
        return;
      }
      _showMessage(l10n.masterDataDeleted);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(localizeAppException(l10n, error));
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _SectionSelector extends StatelessWidget {
  const _SectionSelector({required this.selected, required this.onChanged});

  final MasterDataSection selected;
  final ValueChanged<MasterDataSection> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);

    return CupertinoSlidingSegmentedControl<MasterDataSection>(
      groupValue: selected,
      backgroundColor: palette.surface,
      thumbColor: palette.accent,
      onValueChanged: (value) {
        if (value != null && value != selected) {
          onChanged(value);
        }
      },
      children: {
        for (final section in MasterDataSection.values)
          section: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.sm,
            ),
            child: Text(
              masterDataSectionLabel(l10n, section),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.label.copyWith(
                fontSize: 11,
                color: section == selected
                    ? Colors.white
                    : palette.textSecondary,
              ),
            ),
          ),
      },
    );
  }
}

class _SearchRow extends StatefulWidget {
  const _SearchRow({
    required this.controller,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;

  @override
  State<_SearchRow> createState() => _SearchRowState();
}

class _SearchRowState extends State<_SearchRow> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant _SearchRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final hasText = widget.controller.text.isNotEmpty;

    return AppTextField(
      controller: widget.controller,
      placeholder: l10n.masterDataSearchHint,
      prefixIcon: Icons.search_rounded,
      textInputAction: TextInputAction.search,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      suffix: hasText
          ? IconButton(
              tooltip: l10n.masterDataClearSearch,
              onPressed: widget.onClear,
              icon: Icon(
                Icons.close_rounded,
                size: 20,
                color: palette.textSecondary,
              ),
              visualDensity: VisualDensity.compact,
            )
          : null,
    );
  }
}

/// Opens the filter controls of one section in a Material bottom sheet.
///
/// Controls are built from the current store so a filter tapped in the sheet
/// updates both the list behind it and the widgets inside the sheet.
Future<void> showMasterDataFilterSheet(
  BuildContext context, {
  required MasterDataSection section,
  required List<Widget> Function(MasterDataStore store, AppLocalizations l10n)
  buildControls,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) =>
        _MasterDataFilterSheet(section: section, buildControls: buildControls),
  );
}

/// Compact trigger beside the search field. The active filter count stays
/// visible as a badge so a filtered list is never shown without a hint.
class _FilterTrigger extends StatelessWidget {
  const _FilterTrigger({
    required this.section,
    required this.activeFilterCount,
    required this.onTap,
  });

  final MasterDataSection section;
  final int activeFilterCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final hasActiveFilters = activeFilterCount > 0;
    final iconColor = hasActiveFilters ? palette.accent : palette.textSecondary;

    return Tooltip(
      message:
          '${l10n.masterDataFilterLabel} · '
          '${masterDataSectionLabel(l10n, section)}',
      child: Material(
        color: hasActiveFilters
            ? palette.accent.withValues(alpha: 0.12)
            : palette.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
          side: BorderSide(
            color: hasActiveFilters ? palette.accent : palette.border,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: AppSpacing.xl * 2,
            // Badge uses a Stack with Positioned.fill. Center keeps that Stack
            // sized to the icon; otherwise tight constraints put the icon at
            // the top-left and the badge at the top-right, looking detached.
            child: Center(
              child: hasActiveFilters
                  ? Semantics(
                      label: l10n.masterDataActiveFilterCount(
                        activeFilterCount,
                      ),
                      child: Badge(
                        label: Text('$activeFilterCount'),
                        child: Icon(Icons.tune_rounded, color: iconColor),
                      ),
                    )
                  : Icon(Icons.tune_rounded, color: iconColor),
            ),
          ),
        ),
      ),
    );
  }
}

class _MasterDataFilterSheet extends StatelessWidget {
  const _MasterDataFilterSheet({
    required this.section,
    required this.buildControls,
  });

  final MasterDataSection section;
  final List<Widget> Function(MasterDataStore store, AppLocalizations l10n)
  buildControls;

  @override
  Widget build(BuildContext context) {
    final store = context.watch<MasterDataStore>();
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.8,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.md,
          AppSpacing.xl,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${l10n.masterDataFilterLabel} · '
                    '${masterDataSectionLabel(l10n, section)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.title.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.masterDataCloseAction,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: buildControls(store, l10n),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: l10n.masterDataCloseAction,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// Debounced text input for a backend filter such as `code` or `name`.
class _FilterTextField extends StatefulWidget {
  const _FilterTextField({
    required this.label,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<_FilterTextField> createState() => _FilterTextFieldState();
}

class _FilterTextFieldState extends State<_FilterTextField> {
  static const Duration _debounce = Duration(milliseconds: 350);

  late final TextEditingController _controller;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void didUpdateWidget(covariant _FilterTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Only sync an external change (for example clearing all filters). An
    // unrelated rebuild must not discard text the user is still typing.
    if (widget.value != oldWidget.value && widget.value != _controller.text) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _submit(String value) {
    _timer?.cancel();
    widget.onChanged(value.trim());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTextStyles.label.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                controller: _controller,
                placeholder: widget.hint,
                prefixIcon: Icons.filter_alt_outlined,
                textInputAction: TextInputAction.search,
                onChanged: (value) {
                  _timer?.cancel();
                  _timer = Timer(_debounce, () => _submit(value));
                },
                onSubmitted: _submit,
              ),
            ),
            const SizedBox(width: AppSpacing.xs),
            IconButton(
              tooltip: l10n.masterDataClearFilter,
              onPressed: _controller.text.isEmpty && widget.value.isEmpty
                  ? null
                  : () {
                      _timer?.cancel();
                      _controller.clear();
                      widget.onChanged('');
                    },
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ],
    );
  }
}

class _FilterChoice<T> {
  const _FilterChoice(this.value, this.label);

  final T value;
  final String label;
}

/// Multi-select chip row used for `is_active` and `answer_key`.
///
/// Values inside one filter are ORed by Laravel, so both states or both
/// verdicts can be active at the same time. "All" clears the filter.
class _FilterChoices<T> extends StatelessWidget {
  const _FilterChoices({
    required this.label,
    required this.allLabel,
    required this.selected,
    required this.choices,
    required this.onToggle,
    required this.onClear,
  });

  final String label;
  final String allLabel;
  final Set<T> selected;
  final List<_FilterChoice<T>> choices;
  final ValueChanged<T> onToggle;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.label.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _filterOption(
              context,
              label: allLabel,
              checked: selected.isEmpty,
              onTap: onClear,
            ),
            for (final choice in choices)
              _filterOption(
                context,
                label: choice.label,
                checked: selected.contains(choice.value),
                onTap: () => onToggle(choice.value),
              ),
          ],
        ),
      ],
    );
  }
}

/// Multi-select chip row for a relation filter such as `plant_id`.
class _FilterMultiSelectGroup<T> extends StatelessWidget {
  const _FilterMultiSelectGroup({
    required this.label,
    required this.allLabel,
    required this.items,
    required this.selectedIds,
    required this.idOf,
    required this.labelOf,
    required this.onToggle,
    required this.onClear,
  });

  final String label;
  final String allLabel;
  final List<T> items;
  final Set<int> selectedIds;
  final int Function(T) idOf;
  final String Function(T) labelOf;
  final ValueChanged<int> onToggle;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.label.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            _filterOption(
              context,
              label: allLabel,
              checked: selectedIds.isEmpty,
              onTap: onClear,
            ),
            for (final item in items)
              _filterOption(
                context,
                label: labelOf(item),
                checked: selectedIds.contains(idOf(item)),
                onTap: () => onToggle(idOf(item)),
              ),
          ],
        ),
      ],
    );
  }
}

Widget _filterOption(
  BuildContext context, {
  required String label,
  required bool checked,
  required VoidCallback onTap,
}) {
  final palette = AppPalette.of(context);

  return Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: checked
              ? palette.accent.withValues(alpha: 0.12)
              : palette.surface,
          border: Border.all(color: checked ? palette.accent : palette.border),
          borderRadius: BorderRadius.circular(AppRadius.sm),
        ),
        child: Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: checked ? palette.accent : palette.textSecondary,
            fontWeight: checked ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    ),
  );
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({
    required this.section,
    required this.count,
    required this.onAdd,
  });

  final MasterDataSection section;
  final int count;
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DashboardSectionHeader(
      title: masterDataSectionLabel(l10n, section),
      subtitle: l10n.masterDataRecordCount(count),
      trailing: onAdd == null
          ? null
          : AppButton(
              label: masterDataAddLabel(l10n, section),
              icon: Icons.add_rounded,
              expand: false,
              onPressed: onAdd,
            ),
    );
  }
}

class _PlantCard extends StatelessWidget {
  const _PlantCard({
    required this.plant,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
  });

  final Plant plant;
  final bool isBusy;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);

    return MasterDataItemCard(
      icon: masterDataSectionIcon(MasterDataSection.plants),
      title: plant.name,
      subtitle: plant.code,
      isBusy: isBusy,
      onEdit: onEdit,
      onDelete: onDelete,
      chips: [
        DashboardStatusChip(
          icon: plant.isActive ? Icons.check_circle_outline : Icons.block,
          label: plant.isActive ? l10n.statusActive : l10n.statusInactive,
          color: plant.isActive ? palette.success : palette.textSecondary,
        ),
      ],
    );
  }
}

class _LineCard extends StatelessWidget {
  const _LineCard({
    required this.line,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
  });

  final Line line;
  final bool isBusy;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);

    return MasterDataItemCard(
      icon: masterDataSectionIcon(MasterDataSection.lines),
      title: line.name,
      subtitle: line.code,
      isBusy: isBusy,
      onEdit: onEdit,
      onDelete: onDelete,
      chips: [
        DashboardStatusChip(
          icon: Icons.factory_outlined,
          label: line.plant?.name ?? l10n.unknownValue,
          color: palette.textSecondary,
        ),
        DashboardStatusChip(
          icon: line.isActive ? Icons.check_circle_outline : Icons.block,
          label: line.isActive ? l10n.statusActive : l10n.statusInactive,
          color: line.isActive ? palette.success : palette.textSecondary,
        ),
      ],
    );
  }
}

class _PartTypeCard extends StatelessWidget {
  const _PartTypeCard({
    required this.partType,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
  });

  final PartType partType;
  final bool isBusy;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final count = partType.samplesCount;

    return MasterDataItemCard(
      icon: masterDataSectionIcon(MasterDataSection.partTypes),
      title: partType.name,
      subtitle: count == null ? null : l10n.masterDataSamplesCount(count),
      isBusy: isBusy,
      onEdit: onEdit,
      onDelete: onDelete,
    );
  }
}

class _TeamCard extends StatelessWidget {
  const _TeamCard({
    required this.team,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
  });

  final Team team;
  final bool isBusy;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return MasterDataItemCard(
      icon: masterDataSectionIcon(MasterDataSection.teams),
      title: team.name,
      subtitle: l10n.masterDataTeamPlant(team.plant?.name ?? l10n.unknownValue),
      isBusy: isBusy,
      onEdit: onEdit,
      onDelete: onDelete,
    );
  }
}

class _SampleCard extends StatelessWidget {
  const _SampleCard({
    required this.sample,
    required this.isBusy,
    required this.onEdit,
    required this.onHistory,
    required this.onDelete,
  });

  final Sample sample;
  final bool isBusy;
  final VoidCallback? onEdit;
  final VoidCallback onHistory;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final answerKey = sample.answerKey;

    return MasterDataItemCard(
      icon: masterDataSectionIcon(MasterDataSection.samples),
      title: sample.code,
      subtitle: l10n.masterDataSamplePartType(
        sample.partType?.name ?? l10n.unknownValue,
      ),
      isBusy: isBusy,
      onEdit: onEdit,
      onHistory: onHistory,
      onDelete: onDelete,
      chips: [
        DashboardStatusChip(
          icon: Icons.key_outlined,
          label: answerKey == null
              ? l10n.unknownValue
              : localizeVerdict(l10n, answerKey),
          color: answerKey == null ? palette.textSecondary : palette.accent,
        ),
      ],
    );
  }
}
