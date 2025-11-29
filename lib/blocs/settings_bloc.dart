import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:spooky_bloc/events/settings_events.dart';
import 'package:spooky_bloc/states/settings_states.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final AudioPlayer audioPlayer;
  static const double defaultPitch = 1.0;
  static const double defaultVolume = 1.0;

  SettingsBloc({required this.audioPlayer})
      : super(const SettingsLoaded(pitch: defaultPitch, volume: defaultVolume)) {
    on<ChangePitchEvent>(changePitch);
    on<ChangeVolumeEvent>(changeVolume);
    on<ResetSettingsEvent>(resetSettings);
  }

  Future<void> changePitch(
    ChangePitchEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      if (state is SettingsLoaded) {
        final currentState = state as SettingsLoaded;
        try {
          await audioPlayer.setPlaybackRate(event.pitch);
        } catch (e) {
          print('setPlaybackRate no soportado: $e');
        }
        emit(currentState.copyWith(pitch: event.pitch));
      }
    } catch (e) {
      emit(SettingsError(message: 'Error al cambiar pitch: $e'));
    }
  }

  Future<void> changeVolume(
    ChangeVolumeEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      if (state is SettingsLoaded) {
        final currentState = state as SettingsLoaded;
        await audioPlayer.setVolume(event.volume);
        emit(currentState.copyWith(volume: event.volume));
      }
    } catch (e) {
      emit(SettingsError(message: 'Error al cambiar volumen: $e'));
    }
  }

  Future<void> resetSettings(
    ResetSettingsEvent event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      await audioPlayer.setVolume(defaultVolume);
      try {
        await audioPlayer.setPlaybackRate(defaultPitch);
      } catch (e) {
        print('setPlaybackRate no soportado: $e');
      }
      emit(const SettingsLoaded(pitch: defaultPitch, volume: defaultVolume));
    } catch (e) {
      emit(SettingsError(message: 'Error al resetear configuración: $e'));
    }
  }
}
