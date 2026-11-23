import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../components/buttons/app_button.dart';
import '../../components/dashboard/dashboard_status_chip.dart';
import '../../components/forms/app_form_sheet.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../model/session/session_detail.dart';
import '../../model/session/session_requests.dart';
import '../../router/app_routes.dart';
import '../../store/sessions/inspection_run_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/app_exception.dart';
import '../../utils/error_message.dart';
import '../../utils/localized_labels.dart';

/// Inspector inspection run for one session.
///
/// The backend returns only the sample that may be answered next, so the page
/// never chooses the order. It runs the response stopwatch, submits the
/// outcome and records a timeout when the session limit is reached. It never
/// shows or derives an answer key.
class InspectionRunPage extends StatefulWidget {
  const InspectionRunPage({super.key, required this.sessionId});

  /// Public session UUID.
  final String sessionId;

  @override
  State<InspectionRunPage> createState() => _InspectionRunPageState();
}

class _InspectionRunPageState extends State<InspectionRunPage> {
  final Stopwatch _stopwatch = Stopwatch();
  Timer? _ticker;
  InspectionRunStore? _store;
  int? _activeSampleId;
  int _elapsedMs = 0;
  bool _resolving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      unawaited(context.read<InspectionRunStore>().startRun(widget.sessionId));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = context.read<InspectionRunStore>();
    if (!identical(store, _store)) {
      _store?.removeListener(_handleStoreChanged);
      _store = store;
      store.addListener(_handleStoreChanged);
    }
  }

  @override
  void dispose() {
    _store?.removeListener(_handleStoreChanged);
    _ticker?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  /// Restarts the stopwatch whenever the backend moves to another sample.
  void _handleStoreChanged() {
    final store = _store;
    if (store == null) {
      return;
    }

    final sample = store.currentSample;
    if (store.status == InspectionRunStatus.ready && sample != null) {
      if (_activeSampleId != sample.id) {
        _activeSampleId = sample.id;
        _elapsedMs = 0;
        _stopwatch
          ..reset()
          ..start();
        _startTicker();
      }
      return;
    }

    if (store.status == InspectionRunStatus.submitting) {
      return;
    }

    _stopTicker();
    if (store.status != InspectionRunStatus.ready) {
      _activeSampleId = null;
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 200), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final elapsed = _stopwatch.elapsedMilliseconds;
      setState(() => _elapsedMs = elapsed);
      final limit = _store?.responseTimeLimitMs;
      if (limit != null && elapsed >= limit && !_resolving) {
        unawaited(_submitTimeout(limit));
      }
    });
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
    _stopwatch.stop();
  }

  /// Captures the elapsed time and submits the inspector's verdict.
  ///
  /// The captured value is sent unchanged on retry, so an idempotent repeat
  /// stays valid even when the request is replayed later.
  Future<void> _answer(Verdict verdict) async {
    if (_resolving) {
      return;
    }
    final store = _store;
    final sample = store?.currentSample;
    if (store == null || sample == null) {
      return;
    }

    final limit = store.responseTimeLimitMs;
    final elapsed = _stopwatch.elapsedMilliseconds;
    if (limit != null && elapsed >= limit) {
      await _submitTimeout(limit);
      return;
    }

    _resolving = true;
    _stopTicker();
    final request = SubmitResultRequest(
      sessionSampleId: sample.id,
      outcome: SessionOutcome.answered,
      verdict: verdict,
      responseTimeMs: elapsed,
      answeredAt: DateTime.now(),
    );
    setState(() => _elapsedMs = elapsed);
    await store.submit(request);
    _resolving = false;
  }

  /// Records the current sample as timed out once the limit is reached.
  Future<void> _submitTimeout(int limitMs) async {
    if (_resolving) {
      return;
    }
    final store = _store;
    final sample = store?.currentSample;
    if (store == null || sample == null) {
      return;
    }

    _resolving = true;
    _stopTicker();
    final request = SubmitResultRequest(
      sessionSampleId: sample.id,
      outcome: SessionOutcome.timedOut,
      responseTimeMs: limitMs,
      answeredAt: DateTime.now(),
    );
    setState(() => _elapsedMs = limitMs);
    await store.submit(request);
    _resolving = false;
  }

  void _retrySubmission() {
    final store = _store;
    if (store != null) {
      unawaited(store.retrySubmission());
    }
  }

  void _reloadSample() {
    final store = _store;
    if (store != null) {
      // Restart the stopwatch for the sample the backend returns.
      _activeSampleId = null;
      unawaited(store.reloadCurrentSample(widget.sessionId));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = context.watch<InspectionRunStore>();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inspectionRunTitle)),
      body: SafeArea(
        child: switch (store.status) {
          InspectionRunStatus.idle ||
          InspectionRunStatus.loading => _RunMessage(
            icon: Icons.hourglass_empty,
            isLoading: true,
            title: l10n.inspectionRunPreparing,
          ),
          InspectionRunStatus.error => _RunMessage(
            icon: Icons.cloud_off_outlined,
            title: l10n.inspectionRunLoadFailed,
            message: store.loadError == null
                ? null
                : localizeAppException(l10n, store.loadError!),
            action: AppButton(
              label: l10n.actionRetry,
              icon: Icons.refresh,
              expand: false,
              onPressed: () => unawaited(store.startRun(widget.sessionId)),
            ),
          ),
          InspectionRunStatus.finished => _FinishedView(
            store: store,
            sessionId: widget.sessionId,
          ),
          InspectionRunStatus.ready ||
          InspectionRunStatus.submitting => _RunView(
            store: store,
            sample: store.currentSample!,
            elapsedMs: _elapsedMs,
            limitMs: store.responseTimeLimitMs,
            submitting: store.isSubmitting,
            submitError: store.submitError,
            onAnswer: (verdict) => unawaited(_answer(verdict)),
            onRetry: _retrySubmission,
            onReload: _reloadSample,
          ),
        },
      ),
    );
  }
}

class _RunView extends StatelessWidget {
  const _RunView({
    required this.store,
    required this.sample,
    required this.elapsedMs,
    required this.limitMs,
    required this.submitting,
    required this.submitError,
    required this.onAnswer,
    required this.onRetry,
    required this.onReload,
  });

  final InspectionRunStore store;
  final SessionSample sample;
  final int elapsedMs;
  final int? limitMs;
  final bool submitting;
  final AppException? submitError;
  final ValueChanged<Verdict> onAnswer;
  final VoidCallback onRetry;
  final VoidCallback onReload;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final progress = store.progress;
    final participant = progress?.participant;
    final total = participant?.samplesCount;
    final answered = participant?.answeredCount;
    final limit = limitMs;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _RunHeader(
                  token: progress?.session?.token,
                  status: progress?.session?.status,
                  answered: answered,
                  total: total,
                ),
                const SizedBox(height: AppSpacing.lg),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          total == null
                              ? l10n.inspectionRunSamplePositionOnly(
                                  sample.position,
                                )
                              : l10n.inspectionRunSamplePosition(
                                  sample.position,
                                  total,
                                ),
                          style: AppTextStyles.label.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          sample.code,
                          style: AppTextStyles.display.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        _TimerBlock(elapsedMs: elapsedMs, limitMs: limit),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          l10n.inspectionRunAnswerPrompt,
                          style: AppTextStyles.body.copyWith(
                            color: palette.textPrimary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        if (submitting)
                          _SavingIndicator(label: l10n.inspectionRunSaving)
                        else if (submitError != null) ...[
                          AppFormErrorBanner(
                            message: l10n.inspectionRunSubmitFailed,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          AppButton(
                            label: l10n.inspectionRunRetrySubmit,
                            icon: Icons.refresh,
                            onPressed: onRetry,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          AppButton(
                            label: l10n.inspectionRunReload,
                            variant: AppButtonVariant.outline,
                            icon: Icons.sync,
                            onPressed: onReload,
                          ),
                        ] else
                          _AnswerControl(
                            goodLabel: l10n.verdictGood,
                            defectLabel: l10n.verdictDefect,
                            onAnswer: onAnswer,
                          ),
                        if (limit != null && submitError == null) ...[
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            l10n.inspectionRunTimeLimitNote,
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
          ),
        ),
      ],
    );
  }
}

class _RunHeader extends StatelessWidget {
  const _RunHeader({
    required this.token,
    required this.status,
    required this.answered,
    required this.total,
  });

  final String? token;
  final SessionStatus? status;
  final int? answered;
  final int? total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final tint = switch (status) {
      SessionStatus.draft => palette.textSecondary,
      SessionStatus.inProgress => palette.warning,
      SessionStatus.completed => palette.success,
      null => palette.textSecondary,
    };
    final value = answered == null || total == null || total == 0
        ? null
        : (answered! / total!).clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    token ?? l10n.unknownValue,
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
            const SizedBox(height: AppSpacing.md),
            if (answered != null && total != null) ...[
              Text(
                l10n.inspectionRunProgress(answered!, total!),
                style: AppTextStyles.caption.copyWith(
                  color: palette.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              LinearProgressIndicator(
                value: value,
                minHeight: 6,
                borderRadius: BorderRadius.circular(AppRadius.sm),
                backgroundColor: palette.border,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TimerBlock extends StatelessWidget {
  const _TimerBlock({required this.elapsedMs, required this.limitMs});

  final int elapsedMs;
  final int? limitMs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = AppPalette.of(context);
    final limit = limitMs;
    final value = limit == null ? null : (elapsedMs / limit).clamp(0.0, 1.0);
    final remainingMs = limit == null
        ? null
        : (limit - elapsedMs).clamp(0, limit);
    final urgent = value != null && value >= 0.8;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (value != null) ...[
          LinearProgressIndicator(
            value: value,
            minHeight: 8,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            backgroundColor: palette.border,
            color: urgent ? palette.danger : palette.accent,
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Text(
          remainingMs == null
              ? l10n.inspectionRunElapsed(_formatSeconds(context, elapsedMs))
              : l10n.inspectionRunRemaining(
                  _formatSeconds(context, remainingMs),
                ),
          style: AppTextStyles.caption.copyWith(
            color: urgent ? palette.danger : palette.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _AnswerControl extends StatelessWidget {
  const _AnswerControl({
    required this.goodLabel,
    required this.defectLabel,
    required this.onAnswer,
  });

  final String goodLabel;
  final String defectLabel;
  final ValueChanged<Verdict> onAnswer;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return CupertinoSlidingSegmentedControl<Verdict>(
      groupValue: null,
      backgroundColor: palette.surfaceRaised,
      thumbColor: palette.accent.withValues(alpha: 0.16),
      onValueChanged: (verdict) {
        if (verdict != null) {
          onAnswer(verdict);
        }
      },
      children: <Verdict, Widget>{
        Verdict.good: _AnswerSegment(
          label: goodLabel,
          color: palette.success,
          icon: Icons.check_circle_outline,
        ),
        Verdict.defect: _AnswerSegment(
          label: defectLabel,
          color: palette.danger,
          icon: Icons.cancel_outlined,
        ),
      },
    );
  }
}

class _AnswerSegment extends StatelessWidget {
  const _AnswerSegment({
    required this.label,
    required this.color,
    required this.icon,
  });

  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.label.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SavingIndicator extends StatelessWidget {
  const _SavingIndicator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Row(
      children: [
        const SizedBox(
          height: 18,
          width: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.body.copyWith(color: palette.textSecondary),
          ),
        ),
      ],
    );
  }
}

class _FinishedView extends StatelessWidget {
  const _FinishedView({required this.store, required this.sessionId});

  final InspectionRunStore store;
  final String sessionId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final complete = store.progress?.participant?.isComplete ?? false;

    return _RunMessage(
      icon: complete ? Icons.task_alt : Icons.lock_clock,
      title: complete
          ? l10n.inspectionRunFinishedTitle
          : l10n.inspectionRunClosedTitle,
      message: complete
          ? l10n.inspectionRunFinishedMessage
          : l10n.inspectionRunClosedMessage,
      action: AppButton(
        label: l10n.inspectionRunOpenResults,
        icon: Icons.fact_check_outlined,
        expand: false,
        onPressed: () =>
            Navigator.of(context)
                .pushNamed(AppRoutes.sessionResults(sessionId)),
      ),
    );
  }
}

class _RunMessage extends StatelessWidget {
  const _RunMessage({
    required this.icon,
    required this.title,
    this.message,
    this.isLoading = false,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final bool isLoading;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isLoading)
                const CircularProgressIndicator()
              else
                Icon(icon, size: 40, color: palette.textSecondary),
              const SizedBox(height: AppSpacing.lg),
              Text(
                title,
                textAlign: TextAlign.center,
                style: AppTextStyles.title.copyWith(color: palette.textPrimary),
              ),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.body.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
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

String _formatSeconds(BuildContext context, int milliseconds) {
  final locale = Localizations.localeOf(context).toLanguageTag();
  return NumberFormat('0.0', locale).format(milliseconds / 1000);
}
