import 'package:flutter/cupertino.dart'
    show CupertinoAlertDialog, CupertinoDialogAction, showCupertinoDialog;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/buttons/app_button.dart';
import '../../components/dashboard/dashboard_status_chip.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/session/session_detail.dart';
import '../../router/app_routes.dart';
import '../../store/auth/auth_store.dart';
import '../../store/sessions/session_detail_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_exception.dart';
import '../../utils/error_message.dart';
import '../../utils/localized_labels.dart';
import '../../utils/metric_format.dart';
import 'session_create_form_sheet.dart';

/// Detail page for an inspection session.
///
/// Displays the session snapshot (samples and participants) and forwards the
/// admin lifecycle actions. Laravel remains the authority for status
/// transitions and authorization.
class SessionDetailPage extends StatefulWidget {
  const SessionDetailPage({super.key, required this.sessionId});

  final String sessionId;

  @override
  State<SessionDetailPage> createState() => _SessionDetailPageState();
}

class _SessionDetailPageState extends State<SessionDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SessionDetailStore>().loadSession(widget.sessionId);
    });
  }

  Future<bool> _confirm({
    required String title,
    required String message,
    required String actionLabel,
    bool destructive = false,
  }) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          CupertinoDialogAction(
            isDestructiveAction: destructive,
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(actionLabel),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _startSession() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.sessionsDetailStartTitle,
      message: l10n.sessionsDetailStartMessage,
      actionLabel: l10n.sessionsDetailStartAction,
    );
    if (!confirmed || !mounted) {
      return;
    }

    try {
      await context.read<SessionDetailStore>().startSession(widget.sessionId);
      if (!mounted) {
        return;
      }
      _showMessage(l10n.sessionsDetailStartSuccess);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(localizeAppException(l10n, error));
    }
  }

  Future<void> _closeSession() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.dashboardForceClose,
      message: l10n.forceCloseConfirmMessage,
      actionLabel: l10n.dashboardForceClose,
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }

    try {
      await context.read<SessionDetailStore>().closeSession(widget.sessionId);
      if (!mounted) {
        return;
      }
      _showMessage(l10n.dashboardForceCloseSuccess);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(localizeAppException(l10n, error));
    }
  }

  Future<void> _deleteSession() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await _confirm(
      title: l10n.sessionsDetailDeleteTitle,
      message: l10n.sessionsDetailDeleteMessage,
      actionLabel: l10n.sessionsDetailDeleteAction,
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }

    try {
      await context.read<SessionDetailStore>().deleteSession(widget.sessionId);
      if (!mounted) {
        return;
      }
      _showMessage(l10n.sessionsDetailDeleteSuccess);
      Navigator.of(context).pop(true);
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      _showMessage(localizeAppException(l10n, error));
    }
  }

  /// Opens the edit sheet for a draft. The store reloads the detail after a
  /// successful `PATCH`, so the page only needs to show the confirmation.
  Future<void> _editSession(SessionDetail session) async {
    final l10n = AppLocalizations.of(context);
    final saved = await showEditSessionSheet(context, session: session);
    if (!saved || !mounted) {
      return;
    }
    _showMessage(l10n.sessionsDetailEditSuccess);
  }

  /// Opens the inspector run and reloads the detail when it closes.
  Future<void> _openRun() async {
    await Navigator.of(context)
        .pushNamed(AppRoutes.sessionRun(widget.sessionId));
    if (!mounted) {
      return;
    }
    await context.read<SessionDetailStore>().loadSession(widget.sessionId);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = context.watch<SessionDetailStore>();
    final session = store.session;

    return Scaffold(
      appBar: AppBar(
        title: Text(session?.token ?? l10n.sessionsDetailTitle),
        actions: [
          IconButton(
            tooltip: l10n.dashboardRefresh,
            onPressed: store.status == SessionDetailStatus.loading
                ? null
                : () => store.loadSession(widget.sessionId),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: switch (store.status) {
        SessionDetailStatus.idle || SessionDetailStatus.loading => const Center(
          child: CircularProgressIndicator(),
        ),
        SessionDetailStatus.error => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  store.error == null
                      ? l10n.errorUnknown
                      : localizeAppException(l10n, store.error!),
                  style: AppTextStyles.body.copyWith(
                    color: AppPalette.of(context).danger,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                OutlinedButton.icon(
                  onPressed: () => store.loadSession(widget.sessionId),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: Text(l10n.actionRetry),
                ),
              ],
            ),
          ),
        ),
        SessionDetailStatus.success =>
          session == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Text(
                      l10n.sessionsDetailNotFound,
                      style: AppTextStyles.body.copyWith(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : _SessionDetailContent(
                  session: session,
                  store: store,
                  onStart: _startSession,
                  onEdit: () => _editSession(session),
                  onClose: _closeSession,
                  onDelete: _deleteSession,
                  onRun: _openRun,
                ),
      },
    );
  }
}

class _SessionDetailContent extends StatelessWidget {
  const _SessionDetailContent({
    required this.session,
    required this.store,
    required this.onStart,
    required this.onEdit,
    required this.onClose,
    required this.onDelete,
    required this.onRun,
  });

  final SessionDetail session;
  final SessionDetailStore store;
  final VoidCallback onStart;
  final VoidCallback onEdit;
  final VoidCallback onClose;
  final VoidCallback onDelete;
  final VoidCallback onRun;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final role = context.watch<AuthStore>().user?.role;
    final isAdmin = role == UserRole.admin;
    // The backend omits `answer_key` for inspectors. Gate it here as well so an
    // unexpected payload never reveals an answer key to an inspector.
    final showAnswerKey = isAdmin || role == UserRole.manager;
    final status = session.status;

    return RefreshIndicator(
      onRefresh: () => store.loadSession(session.id),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _SessionInfoCard(session: session),
                  _SessionActions(
                    session: session,
                    store: store,
                    role: role,
                    onStart: onStart,
                    onEdit: onEdit,
                    onClose: onClose,
                    onDelete: onDelete,
                    onRun: onRun,
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  _SectionHeader(
                    title: l10n.sessionsDetailSamples(
                      session.sessionSamples.length,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (session.sessionSamples.isEmpty)
                    _EmptyRow(message: l10n.sessionsDetailNoSamples)
                  else
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (
                            var index = 0;
                            index < session.sessionSamples.length;
                            index++
                          ) ...[
                            if (index > 0) const Divider(height: 1),
                            _SampleTile(
                              sample: session.sessionSamples[index],
                              showAnswerKey: showAnswerKey,
                            ),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xl),
                  _SectionHeader(
                    title: l10n.sessionsDetailParticipants(
                      session.participants.length,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (session.participants.isEmpty)
                    _EmptyRow(message: l10n.sessionsDetailNoParticipants)
                  else
                    Card(
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (
                            var index = 0;
                            index < session.participants.length;
                            index++
                          ) ...[
                            if (index > 0) const Divider(height: 1),
                            _ParticipantTile(
                              participant: session.participants[index],
                            ),
                          ],
                        ],
                      ),
                    ),
                  if (status == null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      l10n.sessionStatusUnknown,
                      style: AppTextStyles.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionInfoCard extends StatelessWidget {
  const _SessionInfoCard({required this.session});

  final SessionDetail session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final tint = _statusTint(palette, session.status);
    final limitMs = session.responseTimeLimitMs;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    session.token ?? session.id,
                    style: AppTextStyles.title.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                DashboardStatusChip(
                  label: localizeSessionStatus(l10n, session.status),
                  color: tint,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            _InfoRow(
              label: l10n.sessionsDetailDate,
              value: formatDate(context, session.sessionDate),
            ),
            _InfoRow(
              label: l10n.sessionsTeamLabel,
              value: session.team?.name ?? l10n.unknownValue,
            ),
            if (session.partTypes.length > 1)
              _InfoRow(
                label: l10n.sessionsDetailPartTypes,
                value: session.partTypes
                    .map((partType) => partType.name)
                    .join(', '),
              )
            else
              _InfoRow(
                label: l10n.sessionsPartTypeLabel,
                value: session.partType?.name ?? l10n.unknownValue,
              ),
            _InfoRow(
              label: l10n.sessionsDetailTimeLimit,
              value: limitMs == null
                  ? l10n.unknownValue
                  : l10n.sessionsDetailSeconds(limitMs ~/ 1000),
            ),
          ],
        ),
      ),
    );
  }

  static Color _statusTint(AppPalette palette, SessionStatus? status) {
    return switch (status) {
      SessionStatus.draft => palette.textSecondary,
      SessionStatus.inProgress => palette.warning,
      SessionStatus.completed => palette.success,
      null => palette.textSecondary,
    };
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.body.copyWith(color: palette.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionActions extends StatelessWidget {
  const _SessionActions({
    required this.session,
    required this.store,
    required this.role,
    required this.onStart,
    required this.onEdit,
    required this.onClose,
    required this.onDelete,
    required this.onRun,
  });

  final SessionDetail session;
  final SessionDetailStore store;
  final UserRole? role;
  final VoidCallback onStart;
  final VoidCallback onEdit;
  final VoidCallback onClose;
  final VoidCallback onDelete;
  final VoidCallback onRun;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status = session.status;
    final blocks = <Widget>[];

    if (status == SessionStatus.draft && role == UserRole.admin) {
      final busy = store.isStarting || store.isUpdating || store.isDeleting;
      blocks.add(
        AppButton(
          label: l10n.sessionsDetailEditAction,
          variant: AppButtonVariant.tonal,
          icon: Icons.edit_outlined,
          isLoading: store.isUpdating,
          onPressed: busy ? null : onEdit,
        ),
      );
      blocks.add(const SizedBox(height: AppSpacing.sm));
      blocks.add(
        Row(
          children: [
            Expanded(
              child: AppButton(
                label: l10n.sessionsDetailStartAction,
                icon: Icons.play_arrow_rounded,
                isLoading: store.isStarting,
                onPressed: busy ? null : onStart,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: AppButton(
                label: l10n.sessionsDetailDeleteAction,
                variant: AppButtonVariant.outline,
                icon: Icons.delete_outline,
                isLoading: store.isDeleting,
                onPressed: busy ? null : onDelete,
              ),
            ),
          ],
        ),
      );
    } else if (status == SessionStatus.inProgress && role == UserRole.admin) {
      blocks.add(
        AppButton(
          label: l10n.dashboardForceClose,
          variant: AppButtonVariant.tonal,
          icon: Icons.stop_circle_outlined,
          isLoading: store.isClosing,
          onPressed: store.isClosing ? null : onClose,
        ),
      );
    } else if (status == SessionStatus.inProgress &&
        role == UserRole.inspector) {
      // The backend returns only the next sample to answer, so the run screen
      // is safe to reopen; it resumes at the current position.
      blocks.add(
        AppButton(
          label: l10n.inspectionRunStartAction,
          icon: Icons.play_arrow_rounded,
          onPressed: onRun,
        ),
      );
    } else if (status == SessionStatus.completed &&
        (role == UserRole.admin || role == UserRole.manager)) {
      blocks.add(
        AppButton(
          label: l10n.dashboardOpenEvaluation,
          variant: AppButtonVariant.outline,
          icon: Icons.insights_outlined,
          onPressed: () =>
              Navigator.of(context)
                  .pushNamed(AppRoutes.sessionEvaluation(session.id)),
        ),
      );
    }

    // A draft has no stored outcomes yet. Every other status can show the
    // outcomes the backend already stored; an inspector only receives their own
    // participant row.
    if (status != SessionStatus.draft) {
      if (blocks.isNotEmpty) {
        blocks.add(const SizedBox(height: AppSpacing.md));
      }
      blocks.add(
        AppButton(
          label: l10n.resultsOpenAction,
          variant: AppButtonVariant.outline,
          icon: Icons.fact_check_outlined,
          onPressed: () =>
              Navigator.of(context)
                  .pushNamed(AppRoutes.sessionResults(session.id)),
        ),
      );
    }

    if (blocks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: blocks,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: AppTextStyles.sectionTitle.copyWith(
        color: AppPalette.of(context).textPrimary,
      ),
    );
  }
}

class _EmptyRow extends StatelessWidget {
  const _EmptyRow({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Text(
      message,
      style: AppTextStyles.body.copyWith(
        color: AppPalette.of(context).textSecondary,
      ),
    );
  }
}

class _SampleTile extends StatelessWidget {
  const _SampleTile({required this.sample, required this.showAnswerKey});

  final SessionSample sample;

  /// Only Admin and Manager may see the answer key; inspectors never do.
  final bool showAnswerKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final answerKey = sample.answerKey;

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: palette.accent.withValues(alpha: 0.12),
        child: Text(
          '${sample.position}',
          style: AppTextStyles.label.copyWith(color: palette.accent),
        ),
      ),
      title: Text(
        sample.code,
        style: AppTextStyles.label.copyWith(color: palette.textPrimary),
      ),
      subtitle: !showAnswerKey || answerKey == null
          ? null
          : Text(
              '${l10n.sessionsDetailAnswerKey}: '
              '${localizeVerdict(l10n, answerKey)}',
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
    );
  }
}

class _ParticipantTile extends StatelessWidget {
  const _ParticipantTile({required this.participant});

  final SessionParticipant participant;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final complete = participant.isComplete;

    return ListTile(
      leading: Icon(Icons.person_outline, color: palette.textSecondary),
      title: Text(
        participant.user?.name ?? l10n.unknownUser,
        style: AppTextStyles.label.copyWith(color: palette.textPrimary),
      ),
      subtitle: Text(
        '${l10n.employeeCodeLabel}: '
        '${participant.user?.employeeCode ?? l10n.unknownValue}',
        style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
      ),
      trailing: DashboardStatusChip(
        label: complete
            ? l10n.sessionsDetailComplete
            : l10n.sessionsDetailInProgress,
        color: complete ? palette.success : palette.warning,
      ),
    );
  }
}
