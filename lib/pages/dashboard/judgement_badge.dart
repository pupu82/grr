import 'package:flutter/material.dart';

import '../../components/dashboard/dashboard_status_chip.dart';
import '../../constants/app_enums.dart';
import '../../generated/localization/app_localizations.dart';
import '../../theme/app_theme.dart';
import '../../utils/localized_labels.dart';

/// Color used for a backend judgement value.
Color judgementColor(AppPalette palette, Judgement? judgement) {
  return switch (judgement) {
    Judgement.acceptable => palette.success,
    Judgement.marginal => palette.warning,
    Judgement.unacceptable => palette.danger,
    null => palette.textSecondary,
  };
}

/// Badge that displays the backend judgement label and color.
///
/// The label is localized; the backend value is never changed.
class JudgementBadge extends StatelessWidget {
  const JudgementBadge({super.key, required this.judgement});

  final Judgement? judgement;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);

    return DashboardStatusChip(
      label: localizeJudgement(l10n, judgement),
      color: judgementColor(palette, judgement),
      icon: Icons.gavel_outlined,
    );
  }
}
