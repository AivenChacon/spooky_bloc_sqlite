import 'package:equatable/equatable.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object> get props => [];
}

class SettingsInitial extends SettingsState {
  const SettingsInitial();
}

class SettingsLoaded extends SettingsState {
  final double pitch;
  final double volume;

  const SettingsLoaded({
    required this.pitch,
    required this.volume,
  });

  @override
  List<Object> get props => [pitch, volume];

  SettingsLoaded copyWith({
    double? pitch,
    double? volume,
  }) {
    return SettingsLoaded(
      pitch: pitch ?? this.pitch,
      volume: volume ?? this.volume,
    );
  }
}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError({required this.message});

  @override
  List<Object> get props => [message];
}
