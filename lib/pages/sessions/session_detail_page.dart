import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../generated/localization/app_localizations.dart';
import '../../model/session/session_detail.dart';
import '../../store/sessions/session_detail_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/error_message.dart';

/// Detail page for an inspection session.
///
/// Displays session info, samples, participants, and admin actions
/// (start session, force close, delete).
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = context.watch<SessionDetailStore>();
    final session = store.session;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sessionsTabTitle)),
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
              ? const Center(child: Text('Session not found'))
              : _SessionDetailContent(session: session),
      },
    );
  }
}

class _SessionDetailContent extends StatelessWidget {
  const _SessionDetailContent({required this.session});

  final SessionDetail session;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      session.token ?? session.id,
                      style: AppTextStyles.title.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    if (session.status != null)
                      Chip(label: Text(session.status!.apiValue)),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  session.sessionDate?.toIso8601String().substring(0, 10) ?? '',
                ),
                Text(session.team?.name ?? ''),
                Text(session.partType?.name ?? ''),
                Text('${session.responseTimeLimitMs! ~/ 1000}s'),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Samples (${session.sessionSamples.length})',
          style: AppTextStyles.sectionTitle.copyWith(
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final sample in session.sessionSamples)
          ListTile(
            title: Text('Position ${sample.position}: ${sample.code}'),
            subtitle: sample.answerKey != null
                ? Text('Answer Key: ${sample.answerKey!.apiValue}')
                : null,
          ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Participants (${session.participants.length})',
          style: AppTextStyles.sectionTitle.copyWith(
            color: palette.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final p in session.participants)
          ListTile(
            title: Text(p.user?.name ?? p.id.toString()),
            subtitle: Text('Employee: ${p.user?.employeeCode ?? 'N/A'}'),
            trailing: Chip(
              label: Text(p.isComplete ? 'Complete' : 'In Progress'),
            ),
          ),
      ],
    );
  }
}
