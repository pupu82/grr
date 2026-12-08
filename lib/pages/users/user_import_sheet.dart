import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart'
    show
        CupertinoAlertDialog,
        CupertinoDialogAction,
        CupertinoSlidingSegmentedControl,
        showCupertinoDialog;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:provider/provider.dart';

import '../../generated/localization/app_localizations.dart';
import '../../model/user/user_import.dart';
import '../../store/users/user_import_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_exception.dart';
import '../../utils/error_message.dart';
import '../../utils/metric_format.dart';

/// Opens the spreadsheet import sheet.
///
/// The store is cleared when the route closes so one-time passwords are never
/// left in memory. Callers may pass an explicit store or provide one above this
/// route with `Provider<UserImportStore>.value`.
Future<void> showUserImportSheet(
  BuildContext context, {
  UserImportStore? store,
}) async {
  final targetStore = store ?? context.read<UserImportStore>();
  try {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => UserImportSheet(store: targetStore),
    );
  } finally {
    targetStore.clear();
  }
}

/// Material modal bottom sheet for the two-step spreadsheet import.
///
/// It only uploads a file selected by the user, renders the backend preview and
/// applies it after a Cupertino confirmation. All business rules and evaluation
/// stay in Laravel; this widget performs no navigation into other features.
class UserImportSheet extends StatefulWidget {
  const UserImportSheet({super.key, this.store});

  /// Explicit store from the caller. When omitted it is read from Provider.
  final UserImportStore? store;

  @override
  State<UserImportSheet> createState() => _UserImportSheetState();
}

class _UserImportSheetState extends State<UserImportSheet> {
  PlatformFile? _pickedFile;
  String? _fileError;
  ImportTemplateFormat _templateFormat = ImportTemplateFormat.xlsx;

  UserImportStore _storeOf(BuildContext context) {
    final store = widget.store;
    return store ?? context.read<UserImportStore>();
  }

  Future<void> _pickFile() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const <String>['xlsx', 'csv'],
    );
    if (!mounted || picked == null) {
      return;
    }

    final extension = picked.extension?.toLowerCase();
    if (picked.path == null || (extension != 'xlsx' && extension != 'csv')) {
      setState(() {
        _fileError = AppLocalizations.of(context).usersImportInvalidFile;
      });
      return;
    }

    setState(() {
      _pickedFile = picked;
      _fileError = null;
    });
  }

  Future<void> _downloadTemplate() async {
    try {
      await _storeOf(context).downloadTemplate(_templateFormat);
    } on AppException {
      // The store exposes the error; the sheet renders it from the state.
    }
  }

  Future<void> _requestPreview() async {
    final picked = _pickedFile;
    if (picked == null || picked.path == null) {
      setState(() {
        _fileError = AppLocalizations.of(context).usersImportInvalidFile;
      });
      return;
    }

    try {
      await _storeOf(context).preview(picked.xFile);
    } on AppException {
      // The store exposes the error; the sheet renders it from the state.
    }
  }

  Future<void> _confirm() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.usersImportConfirmTitle),
        actions: <Widget>[
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.usersImportConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }

    try {
      await _storeOf(context).confirm();
    } on AppException {
      // The store exposes the error; the sheet renders it from the state.
    }
  }

  void _close() {
    _storeOf(context).clear();
    Navigator.of(context).pop();
  }

  void _copyPassword(String password) {
    Clipboard.setData(ClipboardData(text: password));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final store = widget.store ?? context.watch<UserImportStore>();

    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        return PopScope(
          onPopInvokedWithResult: (didPop, _) {
            if (didPop) {
              store.clear();
            }
          },
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSpacing.maxFormWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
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
                    Text(
                      l10n.usersImportTitle,
                      style: AppTextStyles.title.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.usersImportSubtitle,
                      style: AppTextStyles.body.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (store.error != null)
                      _errorMessage(l10n, store.error!, palette),
                    if (store.confirmation != null)
                      ..._confirmationSection(context, l10n, store, palette)
                    else if (store.previewResult != null)
                      ..._previewSection(context, l10n, store, palette)
                    else
                      ..._fileSection(context, l10n, store, palette),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _errorMessage(
    AppLocalizations l10n,
    AppException error,
    AppPalette palette,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(
        localizeAppException(l10n, error),
        style: AppTextStyles.caption.copyWith(color: palette.danger),
      ),
    );
  }

  List<Widget> _fileSection(
    BuildContext context,
    AppLocalizations l10n,
    UserImportStore store,
    AppPalette palette,
  ) {
    final selectedName = _pickedFile?.name ?? store.selectedFileName;
    final disabled = store.isPreviewing || store.isDownloadingTemplate;
    return <Widget>[
      _templateSection(l10n, store, palette),
      const SizedBox(height: AppSpacing.lg),
      FilledButton.tonalIcon(
        onPressed: disabled ? null : _pickFile,
        icon: const Icon(Icons.upload_file_outlined),
        label: Text(l10n.usersImportPickFile),
      ),
      if (selectedName != null) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.usersImportSelectedFile(selectedName),
          style: AppTextStyles.body.copyWith(color: palette.textPrimary),
        ),
      ],
      if (_fileError != null) ...<Widget>[
        const SizedBox(height: AppSpacing.xs),
        Text(
          _fileError!,
          style: AppTextStyles.caption.copyWith(color: palette.danger),
        ),
      ],
      if (store.isPreviewing) ...<Widget>[
        const SizedBox(height: AppSpacing.md),
        const LinearProgressIndicator(),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.usersImportPreviewLoading,
          style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        ),
      ],
      const SizedBox(height: AppSpacing.lg),
      FilledButton.icon(
        onPressed: _pickedFile == null || disabled ? null : _requestPreview,
        icon: const Icon(Icons.fact_check_outlined),
        label: Text(l10n.usersImportPreviewAction),
      ),
    ];
  }

  Widget _templateSection(
    AppLocalizations l10n,
    UserImportStore store,
    AppPalette palette,
  ) {
    final isBusy = store.isDownloadingTemplate;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.usersImportTemplateTitle,
          style: AppTextStyles.sectionTitle.copyWith(
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          l10n.usersImportTemplateSubtitle,
          style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppSpacing.sm),
        AbsorbPointer(
          absorbing: isBusy,
          child: CupertinoSlidingSegmentedControl<ImportTemplateFormat>(
            groupValue: _templateFormat,
            backgroundColor: palette.surface,
            thumbColor: palette.accent,
            onValueChanged: (value) {
              if (!isBusy && value != null && value != _templateFormat) {
                setState(() => _templateFormat = value);
              }
            },
            children: <ImportTemplateFormat, Widget>{
              for (final format in ImportTemplateFormat.values)
                format: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xs,
                    vertical: AppSpacing.sm,
                  ),
                  child: Text(
                    _templateFormatLabel(l10n, format),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.label.copyWith(
                      fontSize: 11,
                      color: format == _templateFormat
                          ? Colors.white
                          : palette.textSecondary,
                    ),
                  ),
                ),
            },
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        FilledButton.tonalIcon(
          onPressed: isBusy ? null : _downloadTemplate,
          icon: const Icon(Icons.download_outlined),
          label: Text(l10n.usersImportTemplateDownload),
        ),
        if (isBusy) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          const LinearProgressIndicator(),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.usersImportTemplateLoading,
            style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
          ),
        ],
        if (store.templateFileName != null) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.usersImportTemplateOpened(store.templateFileName!),
            style: AppTextStyles.caption.copyWith(color: palette.success),
          ),
        ],
      ],
    );
  }

  String _templateFormatLabel(
    AppLocalizations l10n,
    ImportTemplateFormat format,
  ) {
    return switch (format) {
      ImportTemplateFormat.xlsx => l10n.usersImportTemplateFormatXlsx,
      ImportTemplateFormat.csv => l10n.usersImportTemplateFormatCsv,
    };
  }

  List<Widget> _previewSection(
    BuildContext context,
    AppLocalizations l10n,
    UserImportStore store,
    AppPalette palette,
  ) {
    final preview = store.previewResult!;
    final rows = <Widget>[];
    for (final row in preview.rows) {
      rows.add(_previewRowCard(context, l10n, row, palette));
    }

    return <Widget>[
      Text(
        l10n.usersImportPreviewTitle,
        style: AppTextStyles.sectionTitle.copyWith(color: palette.textPrimary),
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(
        l10n.usersImportSelectedFile(preview.filename),
        style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
      ),
      if (preview.expiresAt != null) ...<Widget>[
        const SizedBox(height: AppSpacing.xxs),
        Text(
          l10n.usersImportExpiresAt(formatDateTime(context, preview.expiresAt)),
          style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        ),
      ],
      const SizedBox(height: AppSpacing.sm),
      _summaryLine(
        l10n.usersImportCounts(
          preview.counts.create,
          preview.counts.update,
          preview.counts.skip,
        ),
        palette,
      ),
      const SizedBox(height: AppSpacing.md),
      ...rows,
      const SizedBox(height: AppSpacing.sm),
      if (store.isConfirming) ...<Widget>[
        const LinearProgressIndicator(),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.usersImportConfirming,
          style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        ),
      ] else
        FilledButton.icon(
          onPressed: _confirm,
          icon: const Icon(Icons.check_circle_outlined),
          label: Text(l10n.usersImportConfirm),
        ),
    ];
  }

  Widget _previewRowCard(
    BuildContext context,
    AppLocalizations l10n,
    UserImportPreviewRow row,
    AppPalette palette,
  ) {
    return Card(
      color: palette.surfaceRaised,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  l10n.usersImportRow(row.row),
                  style: AppTextStyles.label.copyWith(color: palette.accent),
                ),
                const Spacer(),
                _tag(_previewActionLabel(l10n, row.action), palette),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              row.employeeCode,
              style: AppTextStyles.body.copyWith(color: palette.textPrimary),
            ),
            if (row.name.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                row.name,
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
            if (row.teamName != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                row.teamName!,
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
            if (row.lineCode != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                l10n.usersLineValue(row.lineCode!),
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
            if (row.issues.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  for (final issue in row.issues)
                    _tag(_issueLabel(l10n, issue), palette, danger: true),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _confirmationSection(
    BuildContext context,
    AppLocalizations l10n,
    UserImportStore store,
    AppPalette palette,
  ) {
    final confirmation = store.confirmation!;
    final results = <Widget>[];
    for (final result in confirmation.results) {
      results.add(_confirmationResultCard(context, l10n, result, palette));
    }

    return <Widget>[
      Text(
        l10n.usersImportSuccess,
        style: AppTextStyles.sectionTitle.copyWith(color: palette.success),
      ),
      const SizedBox(height: AppSpacing.xs),
      Text(
        l10n.usersImportConfirmTitle,
        style: AppTextStyles.body.copyWith(color: palette.textPrimary),
      ),
      const SizedBox(height: AppSpacing.sm),
      _summaryLine(
        l10n.usersImportConfirmCounts(
          confirmation.counts.created,
          confirmation.counts.updated,
          confirmation.counts.reset,
          confirmation.counts.skipped,
        ),
        palette,
      ),
      const SizedBox(height: AppSpacing.md),
      ...results,
      const SizedBox(height: AppSpacing.sm),
      Text(
        l10n.usersImportPasswordNotice,
        style: AppTextStyles.caption.copyWith(color: palette.warning),
      ),
      const SizedBox(height: AppSpacing.lg),
      FilledButton.icon(
        onPressed: _close,
        icon: const Icon(Icons.close),
        label: Text(l10n.usersImportClose),
      ),
    ];
  }

  Widget _confirmationResultCard(
    BuildContext context,
    AppLocalizations l10n,
    UserImportConfirmResult result,
    AppPalette palette,
  ) {
    return Card(
      color: palette.surfaceRaised,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Text(
                  l10n.usersImportRow(result.row),
                  style: AppTextStyles.label.copyWith(color: palette.accent),
                ),
                const Spacer(),
                _tag(_confirmActionLabel(l10n, result.action), palette),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              result.employeeCode,
              style: AppTextStyles.body.copyWith(color: palette.textPrimary),
            ),
            if (result.user != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                result.user!.name,
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            ],
            if (result.issues.isNotEmpty) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: <Widget>[
                  for (final issue in result.issues)
                    _tag(_issueLabel(l10n, issue), palette, danger: true),
                ],
              ),
            ],
            if (result.temporaryPassword != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: <Widget>[
                  Expanded(
                    child: SelectableText(
                      l10n.usersImportTemporaryPassword(
                        result.temporaryPassword!,
                      ),
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.usersImportCopyPassword,
                    icon: const Icon(Icons.copy_outlined),
                    color: palette.accent,
                    onPressed: () => _copyPassword(result.temporaryPassword!),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _summaryLine(String text, AppPalette palette) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        border: Border.all(color: palette.border),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Text(
        text,
        style: AppTextStyles.label.copyWith(color: palette.textPrimary),
      ),
    );
  }

  Widget _tag(String label, AppPalette palette, {bool danger = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border.all(color: danger ? palette.danger : palette.border),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(
          color: danger ? palette.danger : palette.accent,
        ),
      ),
    );
  }

  String _previewActionLabel(
    AppLocalizations l10n,
    UserImportPreviewAction? action,
  ) {
    return switch (action) {
      UserImportPreviewAction.create => l10n.usersImportActionCreate,
      UserImportPreviewAction.update => l10n.usersImportActionUpdate,
      UserImportPreviewAction.skip => l10n.usersImportActionSkip,
      null => l10n.unknownValue,
    };
  }

  String _confirmActionLabel(
    AppLocalizations l10n,
    UserImportConfirmAction? action,
  ) {
    return switch (action) {
      UserImportConfirmAction.created => l10n.usersImportActionCreated,
      UserImportConfirmAction.updated => l10n.usersImportActionUpdated,
      UserImportConfirmAction.reset => l10n.usersImportActionReset,
      UserImportConfirmAction.skipped => l10n.usersImportActionSkipped,
      null => l10n.unknownValue,
    };
  }

  String _issueLabel(AppLocalizations l10n, UserImportIssueCode issue) {
    return switch (issue) {
      UserImportIssueCode.employeeCodeRequired =>
        l10n.usersImportIssueEmployeeCodeRequired,
      UserImportIssueCode.employeeCodeTooLong =>
        l10n.usersImportIssueEmployeeCodeTooLong,
      UserImportIssueCode.nameRequired => l10n.usersImportIssueNameRequired,
      UserImportIssueCode.nameTooLong => l10n.usersImportIssueNameTooLong,
      UserImportIssueCode.resetPasswordInvalid =>
        l10n.usersImportIssueResetPasswordInvalid,
      UserImportIssueCode.teamNotFound => l10n.usersImportIssueTeamNotFound,
      UserImportIssueCode.teamNameAmbiguous =>
        l10n.usersImportIssueTeamNameAmbiguous,
      UserImportIssueCode.lineNotFound => l10n.usersImportIssueLineNotFound,
      UserImportIssueCode.duplicateInFile =>
        l10n.usersImportIssueDuplicateInFile,
      UserImportIssueCode.employeeCodeDeleted =>
        l10n.usersImportIssueEmployeeCodeDeleted,
    };
  }
}
