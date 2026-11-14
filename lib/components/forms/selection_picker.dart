import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Tappable field that opens a Cupertino single-selection picker.
class AppPickerField extends StatelessWidget {
  const AppPickerField({
    super.key,
    required this.label,
    required this.valueLabel,
    required this.onTap,
    this.icon,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final String? valueLabel;
  final VoidCallback onTap;
  final IconData? icon;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InputDecorator(
        isEmpty: valueLabel == null,
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          prefixIcon: icon == null ? null : Icon(icon, size: 20),
          suffixIcon: Icon(
            Icons.expand_more_rounded,
            color: enabled ? palette.textSecondary : palette.border,
          ),
        ),
        child: Text(
          valueLabel ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.body.copyWith(
            color: enabled ? palette.textPrimary : palette.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// Shows a Cupertino single-selection sheet and returns the chosen item.
///
/// Returns `null` when the sheet is dismissed or [items] is empty, so callers
/// must treat `null` as "no change".
Future<T?> showAppPicker<T>({
  required BuildContext context,
  required String title,
  required List<T> items,
  required T? selected,
  required String Function(T) labelOf,
  required String cancelLabel,
  required String doneLabel,
}) async {
  if (items.isEmpty) {
    return null;
  }

  var initialIndex = selected == null ? 0 : items.indexOf(selected);
  if (initialIndex < 0) {
    initialIndex = 0;
  }

  final index = await showModalBottomSheet<int>(
    context: context,
    useSafeArea: true,
    builder: (sheetContext) => _PickerSheet<T>(
      title: title,
      items: items,
      initialIndex: initialIndex,
      labelOf: labelOf,
      cancelLabel: cancelLabel,
      doneLabel: doneLabel,
    ),
  );

  if (index == null || index < 0 || index >= items.length) {
    return null;
  }
  return items[index];
}

/// Outcome of a filter picker.
///
/// A `null` [value] means "all records", while a `null` selection result from
/// [showAppFilterPicker] means the sheet was dismissed.
@immutable
class AppFilterSelection<T> {
  const AppFilterSelection(this.value);

  final T? value;
}

/// Shows a Cupertino picker that also offers an "all records" choice.
///
/// Returns `null` when the sheet is dismissed, so callers can distinguish a
/// dismissal from choosing "all".
Future<AppFilterSelection<T>?> showAppFilterPicker<T>({
  required BuildContext context,
  required String title,
  required List<T> items,
  required T? selected,
  required String Function(T) labelOf,
  required String allLabel,
  required String cancelLabel,
  required String doneLabel,
}) async {
  final choices = <_FilterChoice<T>>[
    _FilterChoice<T>(null, allLabel),
    for (final item in items) _FilterChoice<T>(item, labelOf(item)),
  ];

  var initialIndex = 0;
  if (selected != null) {
    final match = choices.indexWhere((choice) => choice.value == selected);
    if (match > 0) {
      initialIndex = match;
    }
  }

  final index = await showModalBottomSheet<int>(
    context: context,
    useSafeArea: true,
    builder: (sheetContext) => _FilterPickerSheet<T>(
      title: title,
      choices: choices,
      initialIndex: initialIndex,
      cancelLabel: cancelLabel,
      doneLabel: doneLabel,
    ),
  );

  if (index == null || index < 0 || index >= choices.length) {
    return null;
  }
  return AppFilterSelection<T>(choices[index].value);
}

class _FilterChoice<T> {
  const _FilterChoice(this.value, this.label);

  final T? value;
  final String label;
}

class _FilterPickerSheet<T> extends StatefulWidget {
  const _FilterPickerSheet({
    required this.title,
    required this.choices,
    required this.initialIndex,
    required this.cancelLabel,
    required this.doneLabel,
  });

  final String title;
  final List<_FilterChoice<T>> choices;
  final int initialIndex;
  final String cancelLabel;
  final String doneLabel;

  @override
  State<_FilterPickerSheet<T>> createState() => _FilterPickerSheetState<T>();
}

class _FilterPickerSheetState<T> extends State<_FilterPickerSheet<T>> {
  late final FixedExtentScrollController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = FixedExtentScrollController(initialItem: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
                Expanded(
                  child: Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(_index),
                  child: Text(widget.doneLabel),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 216,
            child: CupertinoPicker(
              scrollController: _controller,
              itemExtent: 40,
              onSelectedItemChanged: (index) => _index = index,
              children: [
                for (final choice in widget.choices)
                  Center(
                    child: Text(
                      choice.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        color: palette.textPrimary,
                      ),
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

class _PickerSheet<T> extends StatefulWidget {
  const _PickerSheet({
    required this.title,
    required this.items,
    required this.initialIndex,
    required this.labelOf,
    required this.cancelLabel,
    required this.doneLabel,
  });

  final String title;
  final List<T> items;
  final int initialIndex;
  final String Function(T) labelOf;
  final String cancelLabel;
  final String doneLabel;

  @override
  State<_PickerSheet<T>> createState() => _PickerSheetState<T>();
}

class _PickerSheetState<T> extends State<_PickerSheet<T>> {
  late final FixedExtentScrollController _controller;
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
    _controller = FixedExtentScrollController(initialItem: _index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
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
                Expanded(
                  child: Text(
                    widget.title,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(_index),
                  child: Text(widget.doneLabel),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 216,
            child: CupertinoPicker(
              scrollController: _controller,
              itemExtent: 40,
              onSelectedItemChanged: (index) => _index = index,
              children: [
                for (final item in widget.items)
                  Center(
                    child: Text(
                      widget.labelOf(item),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.body.copyWith(
                        color: palette.textPrimary,
                      ),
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
