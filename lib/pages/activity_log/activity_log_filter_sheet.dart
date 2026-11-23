import 'package:flutter/cupertino.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode;
import 'package:flutter/material.dart';

import '../../components/buttons/app_button.dart';
import '../../components/forms/selection_picker.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../utils/localized_labels.dart';

/// Values edited by [showActivityLogFilterSheet].
@immutable
class ActivityLogFilterValues {
  const ActivityLogFilterValues({
    required this.actions,
    required this.actorIds,
    required this.subjectType,
    required this.subjectIds,
    required this.dateFrom,
    required this.dateTo,
  });

  final List<ActivityLogAction> actions;
  final List<String> actorIds;
  final ActivityLogSubjectType? subjectType;
  final List<String> subjectIds;
  final String? dateFrom;
  final String? dateTo;
}

/// Shows Admin activity log filters in a Material modal bottom sheet.
///
/// Returns `null` when dismissed, so the caller can distinguish dismissal from
/// applying an empty filter set.
Future<ActivityLogFilterValues?> showActivityLogFilterSheet({
  required BuildContext context,
  required ActivityLogFilterValues initial,
}) {
  return showModalBottomSheet<ActivityLogFilterValues>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ActivityLogFilterSheet(initial: initial),
  );
}

class _ActivityLogFilterSheet extends StatefulWidget {
  const _ActivityLogFilterSheet({required this.initial});

  final ActivityLogFilterValues initial;

  @override
  State<_ActivityLogFilterSheet> createState() =>
      _ActivityLogFilterSheetState();
}

class _ActivityLogFilterSheetState extends State<_ActivityLogFilterSheet> {
  late final TextEditingController _actorController;
  late final TextEditingController _subjectController;
  late final TextEditingController _dateFromController;
  late final TextEditingController _dateToController;
  late Set<ActivityLogAction> _selectedActions;
  ActivityLogSubjectType? _subjectType;

  @override
  void initState() {
    super.initState();
    _actorController = TextEditingController(
      text: widget.initial.actorIds.join(', '),
    );
    _subjectController = TextEditingController(
      text: widget.initial.subjectIds.join(', '),
    );
    _dateFromController = TextEditingController(text: widget.initial.dateFrom);
    _dateToController = TextEditingController(text: widget.initial.dateTo);
    _selectedActions = widget.initial.actions.toSet();
    _subjectType = widget.initial.subjectType;
  }

  @override
  void dispose() {
    _actorController.dispose();
    _subjectController.dispose();
    _dateFromController.dispose();
    _dateToController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.xl,
          right: AppSpacing.xl,
          top: AppSpacing.lg,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.activityLogsFilter,
                style: AppTextStyles.sectionTitle.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                l10n.activityLogsFilterAction,
                style: AppTextStyles.label.copyWith(color: palette.textPrimary),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xxs,
                children: [
                  for (final action in ActivityLogAction.values)
                    FilterChip(
                      label: Text(
                        localizeActivityLogAction(l10n, action),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      selected: _selectedActions.contains(action),
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedActions.add(action);
                          } else {
                            _selectedActions.remove(action);
                          }
                        });
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              AppPickerField(
                label: l10n.activityLogsFilterSubjectType,
                valueLabel: _subjectType == null
                    ? l10n.activityLogsAllSubjectTypes
                    : localizeActivityLogSubjectType(l10n, _subjectType),
                icon: Icons.category_outlined,
                onTap: _pickSubjectType,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _actorController,
                decoration: InputDecoration(
                  labelText: l10n.activityLogsFilterActor,
                  hintText: l10n.activityLogsFilterActorHint,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _subjectController,
                decoration: InputDecoration(
                  labelText: l10n.activityLogsFilterSubject,
                  hintText: l10n.activityLogsFilterSubjectHint,
                  prefixIcon: const Icon(Icons.label_outline),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: _DateField(
                      label: l10n.activityLogsFilterDateFrom,
                      value: _dateFromController.text,
                      onTap: () => _pickDate(_dateFromController),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _DateField(
                      label: l10n.activityLogsFilterDateTo,
                      value: _dateToController.text,
                      onTap: () => _pickDate(_dateToController),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: l10n.activityLogsClearFilters,
                      variant: AppButtonVariant.outline,
                      onPressed: _clear,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: AppButton(
                      label: l10n.activityLogsApplyFilters,
                      onPressed: _apply,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickSubjectType() async {
    final l10n = AppLocalizations.of(context);
    final selection = await showAppFilterPicker<ActivityLogSubjectType>(
      context: context,
      title: l10n.activityLogsFilterSubjectType,
      items: ActivityLogSubjectType.values,
      selected: _subjectType,
      labelOf: (type) => localizeActivityLogSubjectType(l10n, type),
      allLabel: l10n.activityLogsAllSubjectTypes,
      cancelLabel: l10n.actionCancel,
      doneLabel: l10n.actionSelect,
    );
    if (selection == null || !mounted) {
      return;
    }
    setState(() => _subjectType = selection.value);
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final l10n = AppLocalizations.of(context);
    final initial = DateTime.tryParse(controller.text) ?? DateTime.now();
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      useSafeArea: true,
      builder: (_) => _DatePickerSheet(
        initial: initial,
        cancelLabel: l10n.actionCancel,
        doneLabel: l10n.actionSelect,
      ),
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => controller.text = _formatDate(picked));
  }

  /// Sends the date in the contract's `YYYY-MM-DD` form.
  String _formatDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  void _clear() {
    setState(() {
      _selectedActions = <ActivityLogAction>{};
      _subjectType = null;
      _actorController.clear();
      _subjectController.clear();
      _dateFromController.clear();
      _dateToController.clear();
    });
  }

  void _apply() {
    final values = ActivityLogFilterValues(
      actions: ActivityLogAction.values
          .where(_selectedActions.contains)
          .toList(growable: false),
      actorIds: _splitIds(_actorController.text),
      subjectType: _subjectType,
      subjectIds: _splitIds(_subjectController.text),
      dateFrom: _dateFromController.text.trim(),
      dateTo: _dateToController.text.trim(),
    );
    Navigator.of(context).pop<ActivityLogFilterValues>(values);
  }

  /// Splits comma-separated identifiers on both commas and whitespace.
  List<String> _splitIds(String text) {
    return text
        .split(RegExp(r'[,;\s]+'))
        .map((value) => value.trim())
        .where((value) => value.isNotEmpty)
        .toList(growable: false);
  }
}

/// Tappable Material field that opens the Cupertino date picker.
class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InputDecorator(
        isEmpty: value.isEmpty,
        decoration: InputDecoration(
          labelText: label,
          hintText: l10n.activityLogsDateHint,
          prefixIcon: const Icon(Icons.calendar_today_outlined),
          suffixIcon: const Icon(Icons.expand_more),
        ),
        child: Text(
          value,
          style: AppTextStyles.body.copyWith(
            color: AppPalette.of(context).textPrimary,
          ),
        ),
      ),
    );
  }
}

/// Cupertino wheel used for both inclusive date bounds.
class _DatePickerSheet extends StatefulWidget {
  const _DatePickerSheet({
    required this.initial,
    required this.cancelLabel,
    required this.doneLabel,
  });

  final DateTime initial;
  final String cancelLabel;
  final String doneLabel;

  @override
  State<_DatePickerSheet> createState() => _DatePickerSheetState();
}

class _DatePickerSheetState extends State<_DatePickerSheet> {
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.initial;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.sm,
              vertical: AppSpacing.xs,
            ),
            child: Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(widget.cancelLabel),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(_selected),
                  child: Text(widget.doneLabel),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 216,
            child: CupertinoDatePicker(
              mode: CupertinoDatePickerMode.date,
              initialDateTime: widget.initial,
              minimumDate: DateTime(2000),
              maximumDate: DateTime(2100),
              onDateTimeChanged: (date) => _selected = date,
            ),
          ),
          SizedBox(height: AppSpacing.sm),
          Text(
            '${_selected.year}-${_selected.month.toString().padLeft(2, '0')}-'
            '${_selected.day.toString().padLeft(2, '0')}',
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
        ],
      ),
    );
  }
}
