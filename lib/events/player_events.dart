import 'package:equatable/equatable.dart';

abstract class PlayerEvents extends Equatable {
  const PlayerEvents();

  @override
  List<Object> get props => [];
}

class LoadingEvent extends PlayerEvents {
  final int index;

  const LoadingEvent({required this.index});

  @override
  List<Object> get props => [index];
}

class PlayingEvent extends PlayerEvents {}

class PlayingPauseEvent extends PlayerEvents {}

class NextEvent extends PlayerEvents {}

class PreviousEvent extends PlayerEvents {}

class SeekEvent extends PlayerEvents {
  final Duration position;

  const SeekEvent({required this.position});
  @override
  List<Object> get props => [position];
}

class PositionUpdateEvent extends PlayerEvents {
  final Duration position;

  const PositionUpdateEvent({required this.position});
  @override
  List<Object> get props => [position];
}

class DurationUpdateEvent extends PlayerEvents {
  final Duration duration;

  const DurationUpdateEvent({required this.duration});
  @override
  List<Object> get props => [duration];
}