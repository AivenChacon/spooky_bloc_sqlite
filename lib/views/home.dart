import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spooky_bloc/views/slider_shell.dart';
import 'package:spooky_bloc/blocs/settings_bloc.dart';
import 'package:spooky_bloc/blocs/player_bloc.dart';

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  AudioPlayer? audioPlayer;
  late PlayerBloc playerBloc;

  @override
  void initState() {
    super.initState();
    audioPlayer = AudioPlayer();
    audioPlayer!.setReleaseMode(ReleaseMode.stop);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SettingsBloc(audioPlayer: audioPlayer!),
      child: SliderShell(audioPlayer: audioPlayer!),
    );
  }

  @override
  void dispose() {
    audioPlayer!.dispose();
    super.dispose();
  }
}

