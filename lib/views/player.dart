import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/views/swiper.dart';
import 'package:spooky_bloc/views/progress_slider.dart';
import 'package:spooky_bloc/views/botonera.dart';
import 'package:spooky_bloc/views/artist.dart';
import 'package:spooky_bloc/views/settings_sheet.dart';
import 'package:spooky_bloc/views/add_song_dialog.dart';
import '../blocs/player_bloc.dart';
import '../blocs/settings_bloc.dart';
import '../models/audio_item.dart';
import '../models/audio_track.dart';
import '../repositories/music_repository.dart';
import '../states/player_states.dart';

class Player extends StatefulWidget {
  final AudioPlayer audioPlayer;
  final bool showAppBar;
  final Function(VoidCallback)? onRegisterCallback;

  const Player({
    Key? key,
    required this.audioPlayer,
    this.showAppBar = true,
    this.onRegisterCallback,
  }) : super(key: key);

  @override
  State<Player> createState() => PlayerState();
}

class PlayerState extends State<Player> {
  final MusicRepository _repository = MusicRepository();
  List<dynamic> audioList = [];
  PlayerBloc? bloc;
  int? currentIndex;
  Color? wormColor;
  PageController? pageController;
  Duration? position, duration;
  bool _loading = true;

  double progressPorcent(Duration? position, Duration? duration) {
    if (position == null || duration == null || duration.inMilliseconds == 0) return 0;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0, 1);
  }

  void _updateAudioList() {
    audioList = [
      ..._repository.getLocalSongs(),
      ..._repository.getOnlineSongs(),
    ];
  }

  void showAddSongDialog() {
    showDialog(
      context: context,
      builder: (context) => AddSongDialog(
        onAdd: (track) async {
          print('Iniciando proceso de agregar canción: ${track.title}');
          await _repository.addOnlineSong(track);
          print('Canción agregada al repositorio, actualizando UI...');
          setState(() {
            _updateAudioList();
          });
          
          final currentState = bloc?.state;
          final currentIdx = currentState is PlayingState ? currentState.currentIndex : 0;
          
          bloc?.close();
          bloc = PlayerBloc(audioPlayer: widget.audioPlayer, canciones: audioList);
          bloc!.add(LoadingEvent(index: currentIdx));
          print('PlayerBloc actualizado con ${audioList.length} canciones');
          
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Canción agregada exitosamente'),
              backgroundColor: Color(0xff6a1b9a),
            ),
          );
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    if (widget.onRegisterCallback != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onRegisterCallback!(showAddSongDialog);
      });
    }
    wormColor = const Color(0xffda1cd2);
    pageController = PageController(viewportFraction: .8);
    position = const Duration(seconds: 0);
    duration = const Duration(seconds: 0);
    _initRepository();
  }

  Future<void> _initRepository() async {
    try {
      print('[Player] Iniciando repositorio...');
      await _repository.init();
      print('[Player] Repositorio inicializado');
      _updateAudioList();
      print('[Player] AudioList actualizado con ${audioList.length} canciones');
      bloc = PlayerBloc(audioPlayer: widget.audioPlayer, canciones: audioList);
      bloc!.add(LoadingEvent(index: 0));
      setState(() {
        _loading = false;
        currentIndex = 0;
      });
      print('[Player] Inicialización completa');
    } catch (e, stackTrace) {
      print('[Player ERROR] Error en _initRepository: $e');
      print('[Player ERROR] Stack trace: $stackTrace');
      // Mostrar error al usuario
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || bloc == null || audioList.isEmpty) {
      return Scaffold(
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final content = SafeArea(
      child: BlocListener<PlayerBloc, PlayState>(
              listener: (context, state) {
                if (state is PlayingState && pageController != null && pageController!.hasClients) {
                  final currentPage = pageController!.page?.round() ?? 0;
                  if (currentPage != state.currentIndex) {
                    pageController!.animateToPage(
                      state.currentIndex,
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.easeOut,
                    );
                  }
                }
              },
        child: BlocBuilder<PlayerBloc, PlayState>(
          builder: (context, state) {
            if (state is PlayingState) {
              position = state.position;
              duration = state.duration;
            }

            return Column(
              children: [
                Swiper(
                  pageController: pageController!,
                  audioList: audioList,
                  color: wormColor!,
                  bloc: bloc!,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (state is PlayingState)
                          Builder(
                            builder: (context) {
                              final item = audioList[state.currentIndex];
                              String artist, title;
                              
                              if (item is AudioItem) {
                                artist = item.artist;
                                title = item.title;
                              } else if (item is AudioTrack) {
                                artist = item.artist;
                                title = item.title;
                              } else {
                                artist = 'Desconocido';
                                title = 'Sin título';
                              }
                              
                              return Artist(artist: artist, name: title);
                            },
                          ),
                        ProgressSlider(
                          position: position ?? Duration.zero,
                          duration: duration ?? Duration.zero,
                          seek: (pos) => bloc!.add(SeekEvent(position: pos)),
                          color: wormColor!,
                        ),
                      Botonera(
                        play: () => bloc!.add(
                          state is PlayingState && state.isPlaying
                              ? PlayingPauseEvent()
                              : PlayingEvent(),
                        ),
                        next: () => bloc!.add(NextEvent()),
                        previous: () => bloc!.add(PreviousEvent()),
                        playing: state is PlayingState ? state.isPlaying : false,
                        position: position ?? Duration.zero,
                        duration: duration ?? Duration.zero,
                        progressPorcent: progressPorcent(position, duration),
                        color: wormColor!,
                      ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );

    return BlocProvider.value(
      value: bloc!,
      child: widget.showAppBar
          ? Scaffold(
              appBar: AppBar(
                elevation: 0,
                centerTitle: true,
                title: const Text('Spooky Music'),
                // Leading menu button is only meaningful when a Drawer exists
                leading: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Scaffold.of(context).openDrawer();
                    },
                    borderRadius: BorderRadius.circular(50),
                    child: const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Icon(Icons.menu_rounded, size: 28),
                    ),
                  ),
                ),
                actions: [
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: showAddSongDialog,
                      borderRadius: BorderRadius.circular(50),
                      child: const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Tooltip(
                          message: 'Agregar canción',
                          child: Icon(Icons.add_circle_outline, size: 28),
                        ),
                      ),
                    ),
                  ),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: const Color(0xff1e1e2c),
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          builder: (_) => BlocProvider.value(
                            value: context.read<SettingsBloc>(),
                            child: SettingsSheet(
                              onAddSongPressed: showAddSongDialog,
                            ),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(50),
                      child: const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Tooltip(
                          message: 'Configuración',
                          child: Icon(Icons.settings, size: 28),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              body: content,
            )
          : content,
    );
  }

  @override
  void dispose() {
    pageController?.dispose();
    bloc?.close();
    super.dispose();
  }
}
