import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../generated/localization/app_localizations.dart';
import '../../store/theme/theme_store.dart';

/// Icon button that switches between light and dark themes.
///
/// The icon reflects the theme currently applied, including the resolved
/// system theme when [ThemeStore.mode] is [ThemeMode.system]. The tooltip still
/// describes the action performed by the tap.
///
/// Used on the branded top bar, where the surrounding backdrop is always dark.
class ThemeToggle extends StatelessWidget {
  const ThemeToggle({super.key, this.isDarkBackground = true});

  final bool isDarkBackground;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final themeStore = context.watch<ThemeStore>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDarkBackground
        ? Colors.white
        : Theme.of(context).colorScheme.onSurface;

    return IconButton(
      tooltip: isDark ? l10n.themeToggleToLight : l10n.themeToggleToDark,
      onPressed: () =>
          themeStore.setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
      icon: Icon(
        isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
        color: color,
      ),
    );
  }
}
