import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../components/buttons/app_button.dart';
import '../../components/dashboard/dashboard_status_chip.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/report/session_report_summary.dart';
import '../../model/report/session_results.dart';
import '../../model/session/session_detail.dart';
import '../../store/auth/auth_store.dart';
import '../../store/sessions/session_results_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/error_message.dart';
import '../../utils/localized_labels.dart';
import '../../utils/metric_format.dart';

/// Read-only stored outcomes of an inspection session.
///
/// Admin and Manager see every participant; an inspector only receives their
/// own participant row from the backend. The page never evaluates a verdict or
/// derives a metric.
class SessionResultsPage extends StatefulWidget {
  const SessionResultsPage({super.key, required this.sessionId});

  /// Public session UUID.
  final String sessionId;

  @override
  State<SessionResultsPage> createState() => _SessionResultsPageState();
}

class _SessionResultsPageState extends State<SessionResultsPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      context.read<SessionResultsStore>().load(widget.sessionId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = context.watch<SessionResultsStore>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.resultsPageTitle)),
      body: SafeArea(
        child: switch (store.status) {
          SessionResultsStatus.idle || SessionResultsStatus.loading =>
            const Center(child: CircularProgressIndicator()),
          SessionResultsStatus.error => _MessageState(
            icon: Icons.error_outline,
            message: localizeAppException(l10n, store.error!),
            action: AppButton(
              label: l10n.actionRetry,
              icon: Icons.refresh,
              expand: false,
              onPressed: () => store.load(widget.sessionId),
            ),
          ),
          SessionResultsStatus.success => _ResultsContent(
            sessionId: widget.sessionId,
            results: store.results!,
            onRefresh: () => store.load(widget.sessionId),
          ),
        },
      ),
    );
  }
}

class _ResultsContent extends StatelessWidget {
  const _ResultsContent({
    required this.sessionId,
    required this.results,
    required this.onRefresh,
  });

  final String sessionId;
  final SessionResults results;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final role = context.watch<AuthStore>().user?.role;
    // The backend omits `answer_key` for inspectors. Gate it here as well so an
    // unexpected payload never reveals an answer key to an inspector.
    final showAnswerKey = role == UserRole.admin || role == UserRole.manager;
    final session = results.session;
    final participants = results.participants;

    return RefreshIndicator(
      onRefresh: onRefresh,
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
                  if (session != null) _SessionCard(session: session),
                  if (session != null) const SizedBox(height: AppSpacing.lg),
                  if (!results.hasResults)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          l10n.resultsEmpty,
                          style: AppTextStyles.body.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    for (
                      var index = 0;
                      index < participants.length;
                      index++
                    ) ...[
                      if (index > 0) const SizedBox(height: AppSpacing.lg),
                      _ParticipantCard(
                        participant: participants[index],
                        results: results,
                        showAnswerKey: showAnswerKey,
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

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session});

  final SessionReportSummary session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final status = session.status;
    final tint = switch (status) {
      SessionStatus.draft => palette.textSecondary,
      SessionStatus.inProgress => palette.warning,
      SessionStatus.completed => palette.success,
      null => palette.textSecondary,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    session.token ?? l10n.unknownValue,
                    style: AppTextStyles.title.copyWith(
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                DashboardStatusChip(
                  label: localizeSessionStatus(l10n, status),
                  color: tint,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.xl,
              runSpacing: AppSpacing.md,
              children: [
                _MetaItem(
                  label: l10n.evaluationSessionDate,
                  value: formatDate(context, session.sessionDate),
                ),
                _MetaItem(
                  label: l10n.evaluationSamplesCount,
                  value: formatCount(context, session.samplesCount),
                ),
                _MetaItem(
                  label: l10n.evaluationParticipantsCount,
                  value: formatCount(context, session.participantsCount),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ParticipantCard extends StatelessWidget {
  const _ParticipantCard({
    required this.participant,
    required this.results,
    required this.showAnswerKey,
  });

  final SessionResultsParticipant participant;
  final SessionResults results;
  final bool showAnswerKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final name = participant.user?.name ?? l10n.unknownUser;
    final employeeCode = participant.user?.employeeCode ?? l10n.unknownValue;
    final complete = participant.isComplete;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.person_outline, color: palette.textSecondary),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: AppTextStyles.title.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                          Text(
                            '${l10n.employeeCodeLabel}: $employeeCode',
                            style: AppTextStyles.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    DashboardStatusChip(
                      label: complete
                          ? l10n.sessionStatusCompleted
                          : l10n.statusIncomplete,
                      color: complete ? palette.success : palette.warning,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    DashboardStatusChip(
                      label: l10n.resultsStoredCount(
                        participant.resultsCount ?? participant.results.length,
                      ),
                      color: palette.accent,
                    ),
                    if (participant.timedOutCount != null)
                      DashboardStatusChip(
                        label: l10n.resultsTimedOutCount(
                          participant.timedOutCount!,
                        ),
                        color: palette.warning,
                      ),
                  ],
                ),
              ],
            ),
          ),
          if (participant.results.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Text(
                l10n.resultsNoResults,
                style: AppTextStyles.body.copyWith(
                  color: palette.textSecondary,
                ),
              ),
            )
          else ...[
            const Divider(height: 1),
            for (
              var index = 0;
              index < participant.results.length;
              index++
            ) ...[
              if (index > 0) const Divider(height: 1),
              _ResultTile(
                result: participant.results[index],
                sample: results.sampleFor(participant.results[index]),
                showAnswerKey: showAnswerKey,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  const _ResultTile({
    required this.result,
    required this.sample,
    required this.showAnswerKey,
  });

  final SessionResult result;
  final SessionSample? sample;
  final bool showAnswerKey;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final position = result.position ?? sample?.position;
    final outcome = result.outcome;
    final verdict = result.verdict;
    final answerKey = sample?.answerKey;
    final answeredAt = result.answeredAt;

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: palette.accent.withValues(alpha: 0.12),
            child: Text(
              position == null ? l10n.unknownValue : '$position',
              style: AppTextStyles.caption.copyWith(
                color: palette.accent,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sample?.code ?? l10n.unknownValue,
                  style: AppTextStyles.label.copyWith(
                    color: palette.textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    DashboardStatusChip(
                      label: localizeOutcome(l10n, outcome),
                      color: outcome == SessionOutcome.timedOut
                          ? palette.warning
                          : palette.accent,
                    ),
                    if (outcome != SessionOutcome.timedOut)
                      Text(
                        '${l10n.resultsVerdict}: '
                        '${verdict == null ? l10n.unknownValue : localizeVerdict(l10n, verdict)}',
                        style: AppTextStyles.caption.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                    if (showAnswerKey && answerKey != null)
                      Text(
                        '${l10n.sessionsDetailAnswerKey}: '
                        '${localizeVerdict(l10n, answerKey)}',
                        style: AppTextStyles.caption.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${l10n.resultsResponseTime}: '
                  '${_formatSeconds(context, result.responseTimeMs)}'
                  '${answeredAt == null ? '' : '  ·  ${l10n.resultsAnsweredAt}: ${formatDateTime(context, answeredAt)}'}',
                  style: AppTextStyles.caption.copyWith(
                    color: palette.textSecondary,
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

class _MetaItem extends StatelessWidget {
  const _MetaItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          value,
          style: AppTextStyles.label.copyWith(color: palette.textPrimary),
        ),
      ],
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({required this.icon, required this.message, this.action});

  final IconData icon;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: palette.textSecondary),
              const SizedBox(height: AppSpacing.lg),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppTextStyles.body.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              if (action != null) ...[
                const SizedBox(height: AppSpacing.xl),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _formatSeconds(BuildContext context, int? milliseconds) {
  final l10n = AppLocalizations.of(context);
  if (milliseconds == null) {
    return l10n.unknownValue;
  }
  final locale = Localizations.localeOf(context).toLanguageTag();
  return l10n.resultsResponseTimeValue(
    NumberFormat('0.0', locale).format(milliseconds / 1000),
  );
}
