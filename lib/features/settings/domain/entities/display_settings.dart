import 'package:equatable/equatable.dart';

class DisplaySettings extends Equatable {
  const DisplaySettings({
    this.languageCode = '',
    this.largeFont = false,
    this.highContrast = false,
    this.highlightColorIndex = 0,
  });

  final String languageCode;

  final bool largeFont;

  final bool highContrast;

  final int highlightColorIndex;

  DisplaySettings copyWith({
    String? languageCode,
    bool? largeFont,
    bool? highContrast,
    int? highlightColorIndex,
  }) {
    return DisplaySettings(
      languageCode: languageCode ?? this.languageCode,
      largeFont: largeFont ?? this.largeFont,
      highContrast: highContrast ?? this.highContrast,
      highlightColorIndex: highlightColorIndex ?? this.highlightColorIndex,
    );
  }

  @override
  List<Object?> get props => [
    languageCode,
    largeFont,
    highContrast,
    highlightColorIndex,
  ];
}
