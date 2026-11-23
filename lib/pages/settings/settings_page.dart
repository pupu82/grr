import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../generated/localization/app_localizations.dart';
import '../../router/app_routes.dart';
import '../../store/locale/locale_store.dart';
import '../../store/theme/theme_store.dart';
import '../../theme/app_theme.dart';

/// Application settings. Currently exposes the language preference.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsPageTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.xl,
          ),
          child: const SettingsContent(),
        ),
      ),
    );
  }
}

/// Language preference content, embeddable in the dashboard settings tab.
class SettingsContent extends StatelessWidget {
  const SettingsContent({super.key});

  static const List<_LanguageOption> _options = <_LanguageOption>[
    _LanguageOption(code: 'id'),
    _LanguageOption(code: 'en'),
    _LanguageOption(code: 'ko'),
  ];

  static const List<ThemeMode> _themeOptions = <ThemeMode>[
    ThemeMode.system,
    ThemeMode.light,
    ThemeMode.dark,
  ];

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final l10n = AppLocalizations.of(context);
    final localeStore = context.watch<LocaleStore>();
    final themeStore = context.watch<ThemeStore>();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.settingsLanguageSection,
              style: AppTextStyles.sectionTitle.copyWith(
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.settingsLanguageDescription,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (var index = 0; index < _options.length; index++) ...[
                    if (index > 0) const Divider(height: 1),
                    _LanguageTile(
                      option: _options[index],
                      isSelected:
                          localeStore.locale.languageCode ==
                          _options[index].code,
                      onSelected: () =>
                          localeStore.setLocale(Locale(_options[index].code)),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              l10n.settingsThemeSection,
              style: AppTextStyles.sectionTitle.copyWith(
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.settingsThemeDescription,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (
                    var index = 0;
                    index < _themeOptions.length;
                    index++
                  ) ...[
                    if (index > 0) const Divider(height: 1),
                    _ThemeTile(
                      label: _themeLabel(l10n, _themeOptions[index]),
                      isSelected: themeStore.mode == _themeOptions[index],
                      onSelected: () =>
                          themeStore.setThemeMode(_themeOptions[index]),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              l10n.settingsSecuritySection,
              style: AppTextStyles.sectionTitle.copyWith(
                color: palette.textPrimary,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.settingsChangePasswordDescription,
              style: AppTextStyles.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Card(
              clipBehavior: Clip.antiAlias,
              child: ListTile(
                leading: const Icon(Icons.password_outlined),
                title: Text(l10n.changePasswordTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    Navigator.of(context).pushNamed(AppRoutes.changePassword),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _themeLabel(AppLocalizations l10n, ThemeMode mode) {
  return switch (mode) {
    ThemeMode.system => l10n.themeModeSystem,
    ThemeMode.light => l10n.themeModeLight,
    ThemeMode.dark => l10n.themeModeDark,
  };
}

class _LanguageOption {
  const _LanguageOption({required this.code});

  final String code;

  String label(AppLocalizations l10n) {
    return switch (code) {
      'id' => l10n.languageIndonesian,
      'en' => l10n.languageEnglish,
      'ko' => l10n.languageKorean,
      _ => code,
    };
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.option,
    required this.isSelected,
    required this.onSelected,
  });

  final _LanguageOption option;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onSelected,
      title: Text(
        option.label(l10n),
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check, color: colorScheme.primary)
          : null,
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onSelected,
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check, color: colorScheme.primary)
          : null,
    );
  }
}
