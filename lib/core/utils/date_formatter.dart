import 'package:flutter/material.dart';

abstract final class AppDateFormatter {
  static String shortDate(BuildContext context, DateTime date) {
    final localizations = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );

    if (localizations == null) return isoDate(date);

    return localizations.formatShortDate(date);
  }

  static String isoDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${date.year}-$month-$day';
  }

  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
