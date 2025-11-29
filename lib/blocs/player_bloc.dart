import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/models/audio_item.dart';
import 'package:spooky_bloc/models/audio_track.dart';
import 'package:spooky_bloc/states/player_states.dart';

class PlayerBloc extends Bloc<PlayerEvents, PlayState> {
  final AudioPlayer audioPlayer;
  final List<dynamic> canciones;
  StreamSubscription? duracion, posicion, estado;
  bool _isUserSeeking = false;

  PlayerBloc({required this.audioPlayer, required this.canciones})
    : super(IniState()) {
    on<LoadingEvent>(loading);
    on<PlayingEvent>(playing);
    on<PlayingPauseEvent>(playingPause);
    on<NextEvent>(next);
    on<PreviousEvent>(previous);
    on<SeekEvent>(seek);
    on<PositionUpdateEvent>(positionUpdate);
    on<DurationUpdateEvent>(durationUpdate);
  }

  Future<void> loading(LoadingEvent event, Emitter<PlayState> emit) async {
    try {
      posicion?.cancel();
      duracion?.cancel();
      estado?.cancel();
      
      emit(LodingState());
      
      final cancion = canciones[event.index];
      
      if (cancion is AudioItem) {
        debugPrint('Intentando cargar canción local: ${cancion.assetPath}');
        await audioPlayer.stop();
        await audioPlayer.setSource(AssetSource(cancion.assetPath));
        debugPrint('Audio local cargado exitosamente');
      } else if (cancion is AudioTrack) {
        debugPrint('Intentando cargar canción online: ${cancion.url}');
        await audioPlayer.stop();
        final resolvedUrl = await _resolveFinalUrl(cancion.url);
        debugPrint('URL resuelta: $resolvedUrl');
        await audioPlayer.setSource(UrlSource(resolvedUrl));
        debugPrint('Audio online cargado exitosamente');
      }
      
      _setupListeners();
      
      await Future.delayed(Duration(milliseconds: 100));
      
      final audioDuration = await audioPlayer.getDuration();
      debugPrint('Duración obtenida: $audioDuration');

      emit(
        PlayingState(
          currentIndex: event.index,
          duration: audioDuration ?? Duration.zero,
          position: Duration.zero,
          isPlaying: false,
        ),
      );
      
      debugPrint('Indice cargado: ${event.index.toString()}');
      add(PlayingEvent());
    } catch (e) {
      debugPrint('ERROR al cargar audio: $e');
      emit(ErrorState(error: "Error: Audio no cargado - $e"));
    }
  }

  Future<void> playing(PlayingEvent event, Emitter<PlayState> emit) async {
     if (state is PlayingState){
       try {
          debugPrint('Intentando reproducir audio...');
          final PlayingState actual = state as PlayingState;
          
          if (actual.position >= actual.duration && actual.duration != Duration.zero) {
            await audioPlayer.seek(Duration.zero);
          }
          
          await audioPlayer.resume();
          debugPrint('Audio reproduciéndose');
         emit(actual.copy(isPlaying: true));

       }catch(e){
         debugPrint('ERROR al reproducir: $e');
         emit(ErrorState(error: "Error: Audio no se pudo reproducir"));
       }
     }
  }
  Future<void> playingPause(
    PlayingPauseEvent event,
    Emitter<PlayState> emit,
  ) async {
    if (state is PlayingState) {
      try {
        await audioPlayer.pause();
        final PlayingState actual = state as PlayingState;
        emit(actual.copy(isPlaying: false));
      } catch (e) {
        debugPrint(e.toString());
        emit(ErrorState(error: "Error: Audio no se pudo pausar"));
      }
    }
  }
  Future<void> next(NextEvent event, Emitter<PlayState> emit) async {
    if (state is PlayingState) {
      final PlayingState actual = state as PlayingState;
      int nextIndex = (actual.currentIndex + 1) % canciones.length;
      debugPrint('DEBUG next: currentIndex=${actual.currentIndex}, nextIndex=$nextIndex, total=${canciones.length}');
      add(LoadingEvent(index: nextIndex));
    }
  }

  Future<void> previous(PreviousEvent event, Emitter<PlayState> emit) async {
    if (state is PlayingState) {
      final PlayingState actual = state as PlayingState;
      int prevIndex = actual.currentIndex - 1;
      if (prevIndex < 0) {
        prevIndex = canciones.length - 1;
      }
      debugPrint('DEBUG previous: currentIndex=${actual.currentIndex}, prevIndex=$prevIndex, total=${canciones.length}');
      add(LoadingEvent(index: prevIndex));
    }
  }

  Future<void> seek(SeekEvent event, Emitter<PlayState> emit) async {
    if (state is PlayingState) {
      try {
        _isUserSeeking = true;
        await audioPlayer.seek(event.position);
        final PlayingState current = state as PlayingState;
        emit(current.copy(position: event.position));
      } catch (e) {
        debugPrint(e.toString());
        emit(ErrorState(error: "Error: No se pudo hacer seek"));
      }
    }
  }

  Future<void> positionUpdate(PositionUpdateEvent event, Emitter<PlayState> emit) async {
    if (state is PlayingState) {
      final PlayingState actual = state as PlayingState;
      final Duration incoming = event.position;
      final bool isDecrease = incoming < actual.position;
      final bool isSmallJitter = (actual.position - incoming).inMilliseconds.abs() <= 50;

      if (actual.isPlaying && isDecrease && !_isUserSeeking && !isSmallJitter) {
        emit(actual);
      } else {
        emit(actual.copy(position: incoming));
        if (_isUserSeeking) {
          _isUserSeeking = false;
        }
      }
    }
  }

  Future<void> durationUpdate(DurationUpdateEvent event, Emitter<PlayState> emit) async {
    if (state is PlayingState) {
      final PlayingState actual = state as PlayingState;
      final Duration newDuration = event.duration;
      if (newDuration == Duration.zero && actual.duration != Duration.zero) {
        emit(actual);
      } else {
        emit(actual.copy(duration: newDuration));
      }
    }
  }

  void _setupListeners() {
    Duration lastEmittedPosition = Duration.zero;
    
    estado = audioPlayer.onPlayerStateChanged.listen((event) {
      if (event == PlayerState.playing) {
        if (state is PlayingState) {
          final PlayingState actual = state as PlayingState;
          if (!actual.isPlaying) {
            add(PlayingEvent());
          }
        }
      } else if (event == PlayerState.paused) {
        if (state is PlayingState) {
          final PlayingState actual = state as PlayingState;
          if (actual.isPlaying) {
            add(PlayingPauseEvent());
          }
        }
      }
    });

    posicion = audioPlayer.onPositionChanged.listen((event) {
      if ((event - lastEmittedPosition).inMilliseconds.abs() > 100) {
        lastEmittedPosition = event;
        add(PositionUpdateEvent(position: event));
      }
    });

    duracion = audioPlayer.onDurationChanged.listen((event) {
      add(DurationUpdateEvent(duration: event));
    });
  }

  void setup() {
    estado = audioPlayer.onPlayerStateChanged.listen((event) {
      if (event == PlayerState.playing) {
        if (state is PlayingState) {
          final PlayingState actual = state as PlayingState;
          if (!actual.isPlaying) {
            add(PlayingEvent());
          }
        }
      } else if (event == PlayerState.paused) {
        if (state is PlayingState) {
          final PlayingState actual = state as PlayingState;
          if (actual.isPlaying) {
            add(PlayingPauseEvent());
          }
        }
      }
    });

    posicion = audioPlayer.onPositionChanged.listen((event) {
      if (state is PlayingState) {
        add(PositionUpdateEvent(position: event));
      }
    });

    duracion = audioPlayer.onDurationChanged.listen((event) {
      if (state is PlayingState) {
        add(DurationUpdateEvent(duration: event));
      }
    });
  }

  Future<String> _resolveFinalUrl(String originalUrl) async {
    try {
      final uri = Uri.parse(originalUrl);
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 10);
      final request = await client.openUrl('HEAD', uri);
      request.followRedirects = true;
      request.maxRedirects = 5;
      final response = await request.close();
        final finalUri = response.redirects.isNotEmpty
          ? response.redirects.last.location
          : uri;
      client.close(force: true);
      return finalUri.toString();
    } catch (e) {
      debugPrint('No se pudo resolver la URL final, usando original. Error: $e');
      return originalUrl;
    }
  }

  @override
  Future<void> close() {
    duracion?.cancel();
    posicion?.cancel();
    estado?.cancel();
    return super.close();
  }
}
