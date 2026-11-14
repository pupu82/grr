import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../pages/sessions/session_create_form_sheet.dart';
import '../../store/master_data/master_data_store.dart';
import '../../store/sessions/session_detail_store.dart';
import '../../store/users/users_store.dart';
import '../../theme/app_theme.dart';

/// Entry point for admin session creation.
///
/// Opens the create-session sheet. The detail/results view for the created
/// session is opened from the dashboard sessions tab after creation.
class SessionCreatePage extends StatefulWidget {
  const SessionCreatePage({super.key});

  @override
  State<SessionCreatePage> createState() => _SessionCreatePageState();
}

class _SessionCreatePageState extends State<SessionCreatePage> {
  bool _creating = false;

  Future<void> _openSheet() async {
    final createdId = await showCreateSessionSheet(context);
    if (!mounted || createdId == null) {
      return;
    }
    setState(() => _creating = true);
    try {
      await context.read<SessionDetailStore>().loadSession(createdId);
    } finally {
      if (mounted) {
        setState(() => _creating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hasRefData =
        context.watch<MasterDataStore>().teams.isNotEmpty &&
        context.watch<MasterDataStore>().partTypes.isNotEmpty &&
        context
            .watch<UsersStore>()
            .users
            .where(
              (user) =>
                  user.status == AccountStatus.active &&
                  user.role == UserRole.inspector,
            )
            .isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sessionsCreateTitle)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSpacing.maxFormWidth),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.sessionsCreateTitle,
                  style: AppTextStyles.title.copyWith(
                    color: AppPalette.of(context).textPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.sessionsCreateDescription,
                  style: AppTextStyles.body.copyWith(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton.icon(
                  onPressed: _creating || !hasRefData ? null : _openSheet,
                  icon: _creating
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_rounded, size: 18),
                  label: Text(
                    _creating
                        ? l10n.sessionsCreating
                        : l10n.sessionsCreateAction,
                  ),
                ),
                if (!hasRefData) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.sessionsNoReferenceData,
                    style: AppTextStyles.caption.copyWith(
                      color: AppPalette.of(context).textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
