import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/views/swiper.dart';
import 'package:spooky_bloc/views/progress_slider.dart';
import 'package:spooky_bloc/views/botonera.dart';
import 'package:spooky_bloc/views/artist.dart';
import '../blocs/player_bloc.dart';
import '../models/audio_item.dart';
import '../states/player_states.dart';

class Player extends StatefulWidget {
  final AudioPlayer audioPlayer;

  const Player({Key? key, required this.audioPlayer}) : super(key: key);

  @override
  State<Player> createState() => _PlayerState();
}

class _PlayerState extends State<Player> {
  final List<AudioItem> audioList = [
    AudioItem(
      "allthat.mp3",
      "All that",
      "Mayelo",
      "assets/allthat_colored.jpg",
    ),
    AudioItem("love.mp3", "Love", "Diego", "assets/love_colored.jpg"),
    AudioItem(
      "thejazzpiano.mp3",
      "Jazz Piano",
      "Jazira",
      "assets/thejazzpiano_colored.jpg",
    ),
  ];
  
  PlayerBloc? bloc;
  int? currentIndex;
  Color? wormColor;
  PageController? pageController;
  Duration? position, duration;

  double progressPorcent(Duration? position, Duration? duration) {
    if (position == null || duration == null || duration.inMilliseconds == 0) return 0;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0, 1);
  }

  @override
  void initState() {
    super.initState();
    bloc = PlayerBloc(audioPlayer: widget.audioPlayer, canciones: audioList);
    bloc?.add(LoadingEvent(index: 0));
    currentIndex = 0;
    wormColor = Color(0xffda1cd2);
    pageController = PageController(viewportFraction: .8);
    position = Duration(seconds: 0);
    duration = Duration(seconds: 0);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: bloc!,
      child: Scaffold(
        appBar: AppBar(),
        body: SafeArea(
          child: BlocBuilder<PlayerBloc, PlayState>(
            builder: (context, state) {
              if (state is PlayingState) {
                position = state.position;
                duration = state.duration;
              }
              
              return Column(
                children: [
                  // Swiper con imágenes
                  Swiper(
                    pageController: pageController!,
                    audioList: audioList,
                    color: wormColor!,
                    bloc: bloc!,
                  ),
                  // Contenido expandible
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Artist info
                        if (state is PlayingState)
                          Artist(
                            artist: audioList[state.currentIndex].artist,
                            name: audioList[state.currentIndex].title,
                          ),
                        // Progress slider
                        ProgressSlider(
                          position: position ?? Duration.zero,
                          duration: duration ?? Duration.zero,
                          seek: (pos) => bloc?.add(SeekEvent(position: pos)),
                          color: wormColor!,
                        ),
                        // Botones y circular progress
                        Botonera(
                          play: () => bloc?.add(
                            state is PlayingState && state.isPlaying
                                ? PlayingPauseEvent()
                                : PlayingEvent(),
                          ),
                          next: () => bloc?.add(NextEvent()),
                          previous: () => bloc?.add(PreviousEvent()),
                          playing: state is PlayingState ? state.isPlaying : false,
                          position: position ?? Duration.zero,
                          duration: duration ?? Duration.zero,
                          progressPorcent: progressPorcent(position, duration),
                          color: wormColor!,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    pageController?.dispose();
    bloc?.close();
    super.dispose();
  }
}
