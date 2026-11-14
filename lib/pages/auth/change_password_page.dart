import 'package:flutter/cupertino.dart'
    show CupertinoAlertDialog, CupertinoDialogAction, showCupertinoDialog;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/buttons/app_button.dart';
import '../../components/forms/app_text_field.dart';
import '../../generated/localization/app_localizations.dart';
import '../../store/auth/auth_store.dart';
import '../../theme/app_theme.dart';
import '../../utils/error_message.dart';

/// Password change screen.
///
/// When [forced] is `true` the backend reported `must_change_password`, so the
/// screen is the only place the user may go until the change succeeds. Laravel
/// still rejects every other endpoint in that state.
class ChangePasswordPage extends StatefulWidget {
  const ChangePasswordPage({super.key, this.forced = false});

  final bool forced;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  /// Minimum length stated by the API contract. Laravel enforces it too.
  static const int _minimumPasswordLength = 8;

  final TextEditingController _currentController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmationController = TextEditingController();

  String? _currentError;
  String? _passwordError;
  String? _confirmationError;
  bool _obscureCurrent = true;
  bool _obscurePassword = true;
  bool _obscureConfirmation = true;

  @override
  void dispose() {
    _currentController.dispose();
    _passwordController.dispose();
    _confirmationController.dispose();
    super.dispose();
  }

  bool _validate(AppLocalizations l10n) {
    final current = _currentController.text;
    final password = _passwordController.text;
    final confirmation = _confirmationController.text;

    final currentError = current.isEmpty ? l10n.currentPasswordRequired : null;
    final passwordError = password.isEmpty
        ? l10n.passwordRequired
        : password.length < _minimumPasswordLength
        ? l10n.passwordMinLength
        : password == current
        ? l10n.passwordSameAsCurrent
        : null;
    final confirmationError = confirmation != password
        ? l10n.passwordMismatch
        : null;

    setState(() {
      _currentError = currentError;
      _passwordError = passwordError;
      _confirmationError = confirmationError;
    });

    return currentError == null &&
        passwordError == null &&
        confirmationError == null;
  }

  Future<void> _submit() async {
    final store = context.read<AuthStore>();
    final l10n = AppLocalizations.of(context);
    if (store.isSubmitting || !_validate(l10n)) {
      return;
    }

    FocusScope.of(context).unfocus();
    final success = await store.changePassword(
      currentPassword: _currentController.text,
      password: _passwordController.text,
      passwordConfirmation: _confirmationController.text,
    );

    if (!mounted) {
      return;
    }

    if (!success) {
      final error = store.error;
      if (error == null) {
        return;
      }
      setState(() {
        _currentError = error.fieldErrors['current_password'];
        _passwordError = error.fieldErrors['password'];
        _confirmationError = error.fieldErrors['password_confirmation'];
      });
      return;
    }

    await _showSuccessDialog(l10n);

    if (!mounted || widget.forced) {
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _showSuccessDialog(AppLocalizations l10n) {
    return showCupertinoDialog<void>(
      context: context,
      builder: (dialogContext) => CupertinoAlertDialog(
        title: Text(l10n.passwordChangedTitle),
        content: Text(l10n.passwordChangedMessage),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.actionOk),
          ),
        ],
      ),
    );
  }

  Future<void> _logout() => context.read<AuthStore>().logout();

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);
    final store = context.watch<AuthStore>();
    final error = store.error;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.changePasswordTitle),
        automaticallyImplyLeading: !widget.forced,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.xl,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.forced) ...[
                    _ForcedNotice(l10n: l10n),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  Text(
                    l10n.changePasswordSubtitle,
                    style: AppTextStyles.body.copyWith(
                      color: palette.textSecondary,
                    ),
                  ),
                  if (error != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    _FormErrorBanner(
                      message: localizeAppException(l10n, error),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  _FieldLabel(text: l10n.currentPasswordLabel),
                  const SizedBox(height: AppSpacing.xs),
                  AppTextField(
                    controller: _currentController,
                    placeholder: l10n.currentPasswordPlaceholder,
                    errorText: _currentError,
                    obscureText: _obscureCurrent,
                    prefixIcon: Icons.lock_outline,
                    textInputAction: TextInputAction.next,
                    enabled: !store.isSubmitting,
                    suffix: _VisibilityToggle(
                      obscured: _obscureCurrent,
                      onPressed: () =>
                          setState(() => _obscureCurrent = !_obscureCurrent),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _FieldLabel(text: l10n.newPasswordLabel),
                  const SizedBox(height: AppSpacing.xs),
                  AppTextField(
                    controller: _passwordController,
                    placeholder: l10n.newPasswordPlaceholder,
                    helperText: _passwordError == null
                        ? l10n.passwordMinLength
                        : null,
                    errorText: _passwordError,
                    obscureText: _obscurePassword,
                    prefixIcon: Icons.lock_reset,
                    textInputAction: TextInputAction.next,
                    enabled: !store.isSubmitting,
                    suffix: _VisibilityToggle(
                      obscured: _obscurePassword,
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _FieldLabel(text: l10n.confirmPasswordLabel),
                  const SizedBox(height: AppSpacing.xs),
                  AppTextField(
                    controller: _confirmationController,
                    placeholder: l10n.confirmPasswordPlaceholder,
                    errorText: _confirmationError,
                    obscureText: _obscureConfirmation,
                    prefixIcon: Icons.lock_reset,
                    textInputAction: TextInputAction.done,
                    enabled: !store.isSubmitting,
                    onSubmitted: (_) => _submit(),
                    suffix: _VisibilityToggle(
                      obscured: _obscureConfirmation,
                      onPressed: () => setState(
                        () => _obscureConfirmation = !_obscureConfirmation,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  AppButton(
                    label: l10n.changePasswordAction,
                    icon: Icons.password_outlined,
                    isLoading: store.isSubmitting,
                    onPressed: _submit,
                  ),
                  if (widget.forced) ...[
                    const SizedBox(height: AppSpacing.md),
                    TextButton.icon(
                      onPressed: store.isSubmitting ? null : _logout,
                      icon: const Icon(Icons.logout_outlined, size: 18),
                      label: Text(l10n.dashboardLogout),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.label.copyWith(
        color: AppPalette.of(context).textPrimary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _VisibilityToggle extends StatelessWidget {
  const _VisibilityToggle({required this.obscured, required this.onPressed});

  final bool obscured;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
        size: 20,
        color: AppPalette.of(context).textSecondary,
      ),
    );
  }
}

class _ForcedNotice extends StatelessWidget {
  const _ForcedNotice({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: palette.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: palette.accent.withValues(alpha: 0.30)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_clock_outlined, size: 20, color: palette.accent),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.changePasswordForcedTitle,
                  style: AppTextStyles.label.copyWith(
                    color: palette.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  l10n.changePasswordForcedMessage,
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

class _FormErrorBanner extends StatelessWidget {
  const _FormErrorBanner({required this.message});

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
