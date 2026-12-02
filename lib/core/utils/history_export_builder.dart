import 'package:with_you/features/reader/domain/entities/reading.dart';
import 'package:with_you/l10n/app_locales.dart';
import 'package:with_you/l10n/gen/app_localizations.dart';

abstract final class HistoryExportBuilder {
  static String build(List<Reading> readings, {AppLocalizations? strings}) {
    final localized = strings ?? localizationsForCode(null);
    final buffer =
        StringBuffer()
          ..writeln(localized.historyExportTitle)
          ..writeln('=' * 24)
          ..writeln();

    final sorted = List<Reading>.of(readings)
      ..sort((a, b) => b.capturedAt.compareTo(a.capturedAt));

    for (var i = 0; i < sorted.length; i++) {
      final reading = sorted[i];
      final capturedAt = reading.capturedAt;

      buffer
        ..writeln(
          '${i + 1}) '
          '${capturedAt.year}-'
          '${capturedAt.month.toString().padLeft(2, '0')}-'
          '${capturedAt.day.toString().padLeft(2, '0')} '
          '${capturedAt.hour.toString().padLeft(2, '0')}:'
          '${capturedAt.minute.toString().padLeft(2, '0')}',
        )
        ..writeln(reading.text.trim());

      if (i < sorted.length - 1) {
        buffer
          ..writeln()
          ..writeln('-' * 24)
          ..writeln();
      }
    }

    return buffer.toString().trimRight();
  }
}
