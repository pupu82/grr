import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/buttons/app_button.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/report/report_export.dart';
import '../../store/reports/report_export_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/error_message.dart';

/// Opens the reusable export sheet for one session.
///
/// The caller is responsible for role gating: report exports are Admin and
/// Manager only and must never be offered to an inspector.
Future<void> showReportExportSheet(
  BuildContext context, {
  required String sessionId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ReportExportSheet(sessionId: sessionId),
  );
}

/// Material bottom sheet that queues and monitors one evaluation export.
///
/// Reads the [ReportExportStore] from Provider. The UI never builds a download
/// URL and never derives a status: it only displays the backend response and
/// downloads through the authenticated Dio client after the backend reports
/// `completed`.
class ReportExportSheet extends StatefulWidget {
  const ReportExportSheet({super.key, required this.sessionId});

  /// Public session UUID.
  final String sessionId;

  @override
  State<ReportExportSheet> createState() => _ReportExportSheetState();
}

class _ReportExportSheetState extends State<ReportExportSheet> {
  ReportExportFormat _selectedFormat = ReportExportFormat.xlsx;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final store = context.watch<ReportExportStore>();
    final export = store.export;
    final canDownload = store.canDownload;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.reportExportTitle,
                    style: AppTextStyles.title.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close, color: palette.textPrimary),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.reportExportFormatLabel,
              style: AppTextStyles.label.copyWith(color: palette.textPrimary),
            ),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<ReportExportFormat>(
              segments: <ButtonSegment<ReportExportFormat>>[
                ButtonSegment<ReportExportFormat>(
                  value: ReportExportFormat.xlsx,
                  label: Text(l10n.reportExportFormatXlsx),
                  icon: const Icon(Icons.table_view_outlined),
                ),
                ButtonSegment<ReportExportFormat>(
                  value: ReportExportFormat.csv,
                  label: Text(l10n.reportExportFormatCsv),
                  icon: const Icon(Icons.description_outlined),
                ),
              ],
              selected: <ReportExportFormat>{_selectedFormat},
              onSelectionChanged: store.isBusy
                  ? null
                  : (selection) {
                      if (selection.isEmpty) {
                        return;
                      }
                      setState(() => _selectedFormat = selection.first);
                    },
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: store.isQueueing
                  ? l10n.reportExportQueueing
                  : l10n.reportExportQueue,
              icon: Icons.file_download_outlined,
              isLoading: store.isQueueing,
              onPressed: store.isBusy
                  ? null
                  : () => store.queue(widget.sessionId, _selectedFormat),
            ),
            const SizedBox(height: AppSpacing.lg),
            _StatusCard(
              statusLabel: _statusLabel(l10n, store, export),
              message: _statusMessage(l10n, store),
              fileName: export?.fileName,
              fileNameLabel: l10n.reportExportFileName,
              showFileName: export != null,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: l10n.reportExportRefresh,
                    icon: Icons.refresh,
                    variant: AppButtonVariant.outline,
                    isLoading: store.isPolling,
                    onPressed: store.exportId == null || store.isBusy
                        ? null
                        : () => store.refresh(store.exportId!),
                  ),
                ),
                if (canDownload) ...[
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: AppButton(
                      label: l10n.reportExportOpen,
                      icon: Icons.open_in_new,
                      variant: AppButtonVariant.tonal,
                      isLoading: store.isDownloading,
                      onPressed: store.isDownloading ? null : _openFile,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(
    AppLocalizations l10n,
    ReportExportStore store,
    ReportExport? export,
  ) {
    if (store.error != null) {
      return l10n.reportExportFailed;
    }
    if (export == null) {
      return store.isQueueing
          ? l10n.reportExportQueueing
          : l10n.reportExportUnavailable;
    }

    return switch (export.status) {
      ReportExportStatus.pending => l10n.reportExportStatusPending,
      ReportExportStatus.processing => l10n.reportExportStatusProcessing,
      ReportExportStatus.completed => l10n.reportExportStatusCompleted,
      ReportExportStatus.failed => l10n.reportExportStatusFailed,
      null => l10n.reportExportUnknownStatus,
    };
  }

  String? _statusMessage(AppLocalizations l10n, ReportExportStore store) {
    final error = store.error;
    if (error != null) {
      return localizeAppException(l10n, error);
    }
    if (store.pollLimitReached) {
      return l10n.reportExportPollingStopped;
    }
    if (store.export?.status == ReportExportStatus.failed) {
      return l10n.reportExportFailed;
    }
    return null;
  }

  Future<void> _openFile() async {
    final opened = await context.read<ReportExportStore>().downloadAndOpen();
    if (opened || !mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).reportExportUnavailable),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.statusLabel,
    required this.showFileName,
    this.message,
    this.fileName,
    required this.fileNameLabel,
  });

  final String statusLabel;
  final String? message;
  final bool showFileName;
  final String? fileName;
  final String Function(String fileName) fileNameLabel;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            statusLabel,
            style: AppTextStyles.sectionTitle.copyWith(
              color: palette.textPrimary,
            ),
          ),
          if (message != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              message!,
              style: AppTextStyles.caption.copyWith(color: palette.danger),
            ),
          ],
          if (showFileName) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              fileNameLabel(fileName ?? ''),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
