import 'package:equatable/equatable.dart';


class SettingsState extends Equatable {
  const SettingsState({
    this.speechRate = 1.0,
    this.speechPitch = 1.0,
    this.isUpdating = false,
    this.error,
  });

  final double speechRate;

  final double speechPitch;

  final bool isUpdating;

  final String? error;

  SettingsState copyWith({
    double? speechRate,
    double? speechPitch,
    bool? isUpdating,
    String? error,
    bool clearError = false,
  }) {
    return SettingsState(
      speechRate: speechRate ?? this.speechRate,
      speechPitch: speechPitch ?? this.speechPitch,
      isUpdating: isUpdating ?? this.isUpdating,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [speechRate, speechPitch, isUpdating, error];
}
