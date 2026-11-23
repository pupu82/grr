import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../generated/localization/app_localizations.dart';

/// Formats a backend decimal rate as a percentage.
///
/// The backend sends rates already scaled to `0..100` with two decimals, so
/// this only formats the value; it never recalculates it. `null` means the rate
/// has no population to divide by and is rendered as "not available", never
/// as `0.00`.
String formatRate(BuildContext context, double? value) {
  if (value == null) {
    return AppLocalizations.of(context).evaluationNotAvailable;
  }
  final locale = Localizations.localeOf(context).toLanguageTag();
  return '${NumberFormat('0.00', locale).format(value)}%';
}

/// Formats a backend count with locale-aware grouping.
String formatCount(BuildContext context, int? value) {
  if (value == null) {
    return AppLocalizations.of(context).unknownValue;
  }
  final locale = Localizations.localeOf(context).toLanguageTag();
  return NumberFormat.decimalPattern(locale).format(value);
}

/// Formats a backend date for display in the current locale.
///
/// Timestamps are converted to local time for display only.
String formatDate(BuildContext context, DateTime? value) {
  if (value == null) {
    return AppLocalizations.of(context).unknownValue;
  }
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(locale).format(value.toLocal());
}

/// Formats a backend timestamp with date and time in the current locale.
///
/// Timestamps are converted to local time for display only.
String formatDateTime(BuildContext context, DateTime? value) {
  if (value == null) {
    return AppLocalizations.of(context).unknownValue;
  }
  final locale = Localizations.localeOf(context).toLanguageTag();
  return DateFormat.yMMMd(locale).add_Hm().format(value.toLocal());
}
