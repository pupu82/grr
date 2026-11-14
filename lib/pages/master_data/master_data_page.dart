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
import '../../components/forms/selection_picker.dart';
import '../../generated/localization/app_localizations.dart';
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

/// Admin screen for every master-data resource.
///
/// Reads and writes go through [MasterDataStore]; Laravel remains the
/// authority for validation, uniqueness and authorization. The screen never
/// derives business values, it only renders what the backend returned.
class MasterDataPage extends StatefulWidget {
  const MasterDataPage({super.key});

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
                  _SearchRow(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    onSubmitted: _submitSearch,
                    onClear: _clearSearch,
                  ),
                  if (store.section == MasterDataSection.teams) ...[
                    const SizedBox(height: AppSpacing.md),
                    _TeamFilterField(onTap: _pickTeamFilter),
                  ],
                  if (store.section == MasterDataSection.samples) ...[
                    const SizedBox(height: AppSpacing.md),
                    _SampleFilterField(onTap: _pickPartTypeFilter),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  _ListHeader(
                    section: store.section,
                    count: store.totalCount,
                    onAdd: _addItem,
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
          actionLabel: masterDataAddLabel(l10n, store.section),
          actionIcon: Icons.add_rounded,
          onAction: _addItem,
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
    switch (store.section) {
      case MasterDataSection.plants:
        return [
          for (final plant in store.plants)
            _PlantCard(
              plant: plant,
              isBusy: store.isDeleting(MasterDataSection.plants, plant.id),
              onEdit: () => _editPlant(plant),
              onDelete: () => _confirmDelete(
                section: MasterDataSection.plants,
                id: plant.id,
                name: plant.name,
              ),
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
              onEdit: () => _editPartType(partType),
              onDelete: () => _confirmDelete(
                section: MasterDataSection.partTypes,
                id: partType.id,
                name: partType.name,
              ),
            ),
        ];
      case MasterDataSection.teams:
        return [
          for (final team in store.teams)
            _TeamCard(
              team: team,
              isBusy: store.isDeleting(MasterDataSection.teams, team.id),
              onEdit: () => _editTeam(team),
              onDelete: () => _confirmDelete(
                section: MasterDataSection.teams,
                id: team.id,
                name: team.name,
              ),
            ),
        ];
      case MasterDataSection.samples:
        return [
          for (final sample in store.samples)
            _SampleCard(
              sample: sample,
              isBusy: store.isDeleting(MasterDataSection.samples, sample.id),
              onEdit: () => _editSample(sample),
              onHistory: () => _openHistory(sample),
              onDelete: () => _confirmDelete(
                section: MasterDataSection.samples,
                id: sample.id,
                name: sample.code,
              ),
            ),
        ];
    }
  }

  int _itemCount(MasterDataStore store) {
    return switch (store.section) {
      MasterDataSection.plants => store.plants.length,
      MasterDataSection.partTypes => store.partTypes.length,
      MasterDataSection.teams => store.teams.length,
      MasterDataSection.samples => store.samples.length,
    };
  }

  bool _isEmpty(MasterDataStore store) => _itemCount(store) == 0;

  String _emptyMessage(AppLocalizations l10n, MasterDataSection section) {
    return switch (section) {
      MasterDataSection.plants => l10n.masterDataEmptyPlants,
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

  Future<void> _pickTeamFilter() async {
    final store = context.read<MasterDataStore>();
    final l10n = AppLocalizations.of(context);
    await store.ensureSectionLoaded(MasterDataSection.plants);
    if (!mounted) {
      return;
    }

    final selection = await showAppFilterPicker<Plant>(
      context: context,
      title: l10n.masterDataPlantFilterLabel,
      items: store.plants,
      selected: _selectedPlant(store),
      labelOf: (plant) => plant.name,
      allLabel: l10n.masterDataAllPlants,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.masterDataSelectAction,
    );
    if (selection == null || !mounted) {
      return;
    }
    await store.setTeamPlantFilter(selection.value?.id);
  }

  Plant? _selectedPlant(MasterDataStore store) {
    final id = store.teamPlantFilterId;
    if (id == null) {
      return null;
    }
    for (final plant in store.plants) {
      if (plant.id == id) {
        return plant;
      }
    }
    return null;
  }

  Future<void> _pickPartTypeFilter() async {
    final store = context.read<MasterDataStore>();
    final l10n = AppLocalizations.of(context);
    await store.ensureSectionLoaded(MasterDataSection.partTypes);
    if (!mounted) {
      return;
    }

    final selection = await showAppFilterPicker<PartType>(
      context: context,
      title: l10n.masterDataPartTypeFilterLabel,
      items: store.partTypes,
      selected: _selectedPartType(store),
      labelOf: (partType) => partType.name,
      allLabel: l10n.masterDataAllPartTypes,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.masterDataSelectAction,
    );
    if (selection == null || !mounted) {
      return;
    }
    await store.setSamplePartTypeFilter(selection.value?.id);
  }

  PartType? _selectedPartType(MasterDataStore store) {
    final id = store.samplePartTypeFilterId;
    if (id == null) {
      return null;
    }
    for (final partType in store.partTypes) {
      if (partType.id == id) {
        return partType;
      }
    }
    return null;
  }

  Future<void> _addItem() async {
    final section = context.read<MasterDataStore>().section;
    final saved = switch (section) {
      MasterDataSection.plants => showPlantFormSheet(context),
      MasterDataSection.partTypes => showPartTypeFormSheet(context),
      MasterDataSection.teams => showTeamFormSheet(context),
      MasterDataSection.samples => showSampleFormSheet(context),
    };
    _handleSaved(await saved);
  }

  Future<void> _editPlant(Plant plant) async {
    _handleSaved(await showPlantFormSheet(context, plant: plant));
  }

  Future<void> _editPartType(PartType partType) async {
    _handleSaved(await showPartTypeFormSheet(context, partType: partType));
  }

  Future<void> _editTeam(Team team) async {
    _handleSaved(await showTeamFormSheet(context, team: team));
  }

  Future<void> _editSample(Sample sample) async {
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

class _SearchRow extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        Expanded(
          child: AppTextField(
            controller: controller,
            placeholder: l10n.masterDataSearchHint,
            prefixIcon: Icons.search_rounded,
            textInputAction: TextInputAction.search,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        IconButton(
          tooltip: l10n.masterDataClearSearch,
          onPressed: onClear,
          icon: const Icon(Icons.filter_alt_off_outlined),
        ),
      ],
    );
  }
}

class _TeamFilterField extends StatelessWidget {
  const _TeamFilterField({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = context.watch<MasterDataStore>();

    return AppPickerField(
      label: l10n.masterDataPlantFilterLabel,
      valueLabel: _plantFilterValue(l10n, store),
      icon: masterDataSectionIcon(MasterDataSection.plants),
      onTap: onTap,
    );
  }
}

String _plantFilterValue(AppLocalizations l10n, MasterDataStore store) {
  final id = store.teamPlantFilterId;
  if (id == null) {
    return l10n.masterDataAllPlants;
  }
  for (final plant in store.plants) {
    if (plant.id == id) {
      return plant.name;
    }
  }
  return l10n.masterDataAllPlants;
}

class _SampleFilterField extends StatelessWidget {
  const _SampleFilterField({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = context.watch<MasterDataStore>();

    return AppPickerField(
      label: l10n.masterDataPartTypeFilterLabel,
      valueLabel: _partTypeFilterValue(l10n, store),
      icon: Icons.category_outlined,
      onTap: onTap,
    );
  }
}

String _partTypeFilterValue(AppLocalizations l10n, MasterDataStore store) {
  final id = store.samplePartTypeFilterId;
  if (id == null) {
    return l10n.masterDataAllPartTypes;
  }
  for (final partType in store.partTypes) {
    if (partType.id == id) {
      return partType.name;
    }
  }
  return l10n.masterDataAllPartTypes;
}

class _ListHeader extends StatelessWidget {
  const _ListHeader({
    required this.section,
    required this.count,
    required this.onAdd,
  });

  final MasterDataSection section;
  final int count;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return DashboardSectionHeader(
      title: masterDataSectionLabel(l10n, section),
      subtitle: l10n.masterDataRecordCount(count),
      trailing: AppButton(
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
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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

class _PartTypeCard extends StatelessWidget {
  const _PartTypeCard({
    required this.partType,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
  });

  final PartType partType;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
  final VoidCallback onEdit;
  final VoidCallback onHistory;
  final VoidCallback onDelete;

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
