import 'package:flutter/material.dart';

import '../../generated/assets/assets.gen.dart';
import '../../generated/localization/app_localizations.dart';
import 'language_dropdown.dart';

/// Top bar for screens that sit on the dark [BrandBackdrop].
///
/// Screens can add their own actions through [trailing] and a navigation
/// trigger through [leading]. Login and register show the full brand identity;
/// the dashboard hides it because its identity is already shown elsewhere.
class BrandTopBar extends StatelessWidget {
  const BrandTopBar({
    super.key,
    this.leading,
    this.trailing = const <Widget>[],
    this.showBrandIdentity = true,
    this.showLanguageSelector = true,
  });

  final Widget? leading;
  final List<Widget> trailing;

  /// Login and register show the logo and the company identity. The dashboard
  /// hides them and keeps only its navigation and controls.
  final bool showBrandIdentity;

  /// Login and register keep the language dropdown. The dashboard replaces it
  /// with a theme toggle through [trailing].
  final bool showLanguageSelector;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 4)],
        if (showBrandIdentity) ...[
          Assets.images.logo.tkg.tkgWhite.image(
            height: 24,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.companyName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.digitalAaaSystem,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 10,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
        ] else
          const Spacer(),
        if (showLanguageSelector)
          const LanguageDropdown(isDarkBackground: true),
        for (final action in trailing) ...[const SizedBox(width: 4), action],
      ],
    );
  }
}
