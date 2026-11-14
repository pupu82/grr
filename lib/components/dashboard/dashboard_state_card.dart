import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../buttons/app_button.dart';

/// Visual tone of a [DashboardStateCard].
enum DashboardStateTone { neutral, error }

/// Shared loading, empty and error card for the dashboards.
class DashboardStateCard extends StatelessWidget {
  const DashboardStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.tone = DashboardStateTone.neutral,
    this.actionLabel,
    this.onAction,
    this.actionIcon = Icons.refresh,
    this.isLoading = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final DashboardStateTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData actionIcon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final tint = tone == DashboardStateTone.error
        ? palette.danger
        : palette.accent;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: isLoading
                  ? Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation<Color>(tint),
                      ),
                    )
                  : Icon(icon, size: 26, color: tint),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTextStyles.sectionTitle.copyWith(
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(color: palette.textSecondary),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: actionLabel!,
                variant: AppButtonVariant.tonal,
                icon: actionIcon,
                expand: false,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
