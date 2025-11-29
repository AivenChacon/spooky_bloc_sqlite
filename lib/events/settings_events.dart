import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object> get props => [];
}

class ChangePitchEvent extends SettingsEvent {
  final double pitch;

  const ChangePitchEvent({required this.pitch});

  @override
  List<Object> get props => [pitch];
}

class ChangeVolumeEvent extends SettingsEvent {
  final double volume;

  const ChangeVolumeEvent({required this.volume});

  @override
  List<Object> get props => [volume];
}

class ResetSettingsEvent extends SettingsEvent {
  const ResetSettingsEvent();

  @override
  List<Object> get props => [];
}
