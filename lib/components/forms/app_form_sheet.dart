import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

/// Shared bottom-sheet scaffold for create and edit forms.
///
/// Business-agnostic: it renders a title, the caller's fields, an optional
/// localized error banner, and the save/cancel actions. It never validates or
/// requests data.
class AppFormSheet extends StatelessWidget {
  const AppFormSheet({
    super.key,
    required this.title,
    required this.children,
    required this.isSaving,
    required this.onSubmit,
    required this.submitLabel,
    required this.cancelLabel,
    required this.closeTooltip,
    this.errorMessage,
  });

  final String title;
  final List<Widget> children;
  final bool isSaving;
  final VoidCallback onSubmit;
  final String submitLabel;
  final String cancelLabel;
  final String closeTooltip;

  /// Localized error already resolved by the caller.
  final String? errorMessage;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.lg,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.title.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: closeTooltip,
                    onPressed: isSaving
                        ? null
                        : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (errorMessage != null) ...[
                AppFormErrorBanner(message: errorMessage!),
                const SizedBox(height: AppSpacing.lg),
              ],
              ...children,
              const SizedBox(height: AppSpacing.xl),
              FilledButton.icon(
                onPressed: isSaving ? null : onSubmit,
                icon: isSaving
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined, size: 18),
                label: Text(submitLabel),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: isSaving ? null : () => Navigator.of(context).pop(),
                child: Text(cancelLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Localized error banner used inside [AppFormSheet].
class AppFormErrorBanner extends StatelessWidget {
  const AppFormErrorBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.danger.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: palette.danger.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 18, color: palette.danger),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.caption.copyWith(color: palette.danger),
            ),
          ),
        ],
      ),
    );
  }
}
