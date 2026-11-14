import 'package:flutter/material.dart';

import '../../generated/assets/assets.gen.dart';
import '../../generated/localization/app_localizations.dart';
import 'language_dropdown.dart';

/// Branded top bar with the white TKG logo, the company identity and the
/// language selector.
///
/// Used by every screen that sits on the dark [BrandBackdrop]. Screens can add
/// their own actions through [trailing] and a navigation trigger through
/// [leading].
class BrandTopBar extends StatelessWidget {
  const BrandTopBar({
    super.key,
    this.leading,
    this.trailing = const <Widget>[],
  });

  final Widget? leading;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 4)],
        Assets.images.logo.tkg.tkgWhite.image(height: 24, fit: BoxFit.contain),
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
                l10n.digitalGrrSystem,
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
        const LanguageDropdown(isDarkBackground: true),
        for (final action in trailing) ...[const SizedBox(width: 4), action],
      ],
    );
  }
}
