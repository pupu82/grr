import 'package:flutter/material.dart';

import '../../generated/localization/app_localizations.dart';
import '../../theme/app_theme.dart';
import 'session_create_form_sheet.dart';

/// Entry point for admin session creation.
///
/// Opens the create-session sheet immediately and pops with the new session
/// UUID. The caller opens the detail page, so this route never leaves the user
/// on a dead end. The sheet loads the reference data it needs and reports when
/// something is missing, so this page stays a thin launcher.
class SessionCreatePage extends StatefulWidget {
  const SessionCreatePage({super.key});

  @override
  State<SessionCreatePage> createState() => _SessionCreatePageState();
}

class _SessionCreatePageState extends State<SessionCreatePage> {
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openSheet());
  }

  Future<void> _openSheet() async {
    if (_sheetOpen) {
      return;
    }
    setState(() => _sheetOpen = true);

    final createdId = await showCreateSessionSheet(context);
    if (!mounted) {
      return;
    }
    if (createdId != null) {
      Navigator.of(context).pop(createdId);
      return;
    }
    setState(() => _sheetOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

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
                  onPressed: _sheetOpen ? null : _openSheet,
                  icon: _sheetOpen
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add_rounded, size: 18),
                  label: Text(
                    _sheetOpen
                        ? l10n.sessionsCreating
                        : l10n.sessionsCreateAction,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
