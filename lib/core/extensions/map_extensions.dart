extension MapExtensions on Map<String, dynamic> {
  String getString(String key, [String fallback = '']) {
    final value = this[key];
    return value is String ? value : fallback;
  }

  int getInt(String key, [int fallback = 0]) {
    final value = this[key];
    return value is int ? value : fallback;
  }

  double getDouble(String key, [double fallback = 0]) {
    final value = this[key];
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return fallback;
  }

  bool getBool(String key, [bool fallback = false]) {
    final value = this[key];
    return value is bool ? value : fallback;
  }

  DateTime? getDateTime(String key) {
    final value = this[key];
    if (value is String) return DateTime.tryParse(value);
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }
    return null;
  }
}

extension StringExtensions on String? {
  DateTime? get dateTime => this == null ? null : DateTime.tryParse(this!);

  String? emptyToNull() {
    if (this == null || this!.isEmpty) return null;
    return this;
  }
}

extension DateTimeExtensions on DateTime {
  String get isoString => toIso8601String();
}
