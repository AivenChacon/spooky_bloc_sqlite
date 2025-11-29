import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_slider_drawer/flutter_slider_drawer.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:spooky_bloc/views/player.dart' as player_widget;
import 'package:spooky_bloc/blocs/settings_bloc.dart';
import 'package:spooky_bloc/views/settings_sheet.dart';

class SliderShell extends StatefulWidget {
  final AudioPlayer audioPlayer;
  const SliderShell({super.key, required this.audioPlayer});

  @override
  State<SliderShell> createState() => _SliderShellState();
}

class _SliderShellState extends State<SliderShell> {
  final GlobalKey<SliderDrawerState> _drawerKey = GlobalKey<SliderDrawerState>();
  VoidCallback? _showDialogCallback;

  void _registerShowDialogCallback(VoidCallback callback) {
    setState(() {
      _showDialogCallback = callback;
    });
  }

  void _showAddSongDialog() {
    print('DEBUG: _showAddSongDialog llamado');
    print('DEBUG: _showDialogCallback es null? ${_showDialogCallback == null}');
    if (_showDialogCallback != null) {
      _showDialogCallback!();
    } else {
      print('DEBUG: ERROR - callback es null');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SliderDrawer(
        key: _drawerKey,
        appBar: SliderAppBar(
          appBarHeight: 56,
          appBarColor: const Color(0xff21176e),
          title: const Text(
            'Spooky Music',
            style: TextStyle(fontFamily: 'DMSerif', fontSize: 22),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.add_circle_outline, size: 24),
                tooltip: 'Agregar canción',
                onPressed: _showAddSongDialog,
              ),
              IconButton(
                icon: const Icon(Icons.settings, size: 24),
                tooltip: 'Configuración',
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: const Color(0xff1e1e2c),
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    ),
                    builder: (sheetContext) => BlocProvider.value(
                      value: context.read<SettingsBloc>(),
                      child: SettingsSheet(
                        onAddSongPressed: () {
                          Navigator.of(sheetContext).pop();
                          // Esperar a que el sheet se cierre completamente
                          Future.delayed(const Duration(milliseconds: 300), () {
                            _showAddSongDialog();
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        slider: _SliderMenu(drawerKey: _drawerKey),
        child: player_widget.Player(
          audioPlayer: widget.audioPlayer,
          showAppBar: false,
          onRegisterCallback: _registerShowDialogCallback,
        ),
      ),
    );
  }
}

class _SliderMenu extends StatelessWidget {
  final GlobalKey<SliderDrawerState> drawerKey;
  const _SliderMenu({required this.drawerKey});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xff1e1e2c),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header with image
            SizedBox(
              height: 180,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset('assets/allthat_colored.jpg', fit: BoxFit.cover),
                  Container(color: const Color(0x661e1e2c)),
                  Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text('Spooky Music',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold)),
                          SizedBox(height: 4),
                          Text('v1.0.0',
                              style: TextStyle(color: Colors.grey, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _item(context, Icons.home_rounded, 'Inicio'),
                  _item(context, Icons.music_note_rounded, 'Playlist'),
                  _item(context, Icons.favorite_rounded, 'Favoritos'),
                  _item(context, Icons.settings_rounded, 'Configuracion'),
                  _item(context, Icons.info_rounded, 'Acerca de'),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('Spooky Music Player',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(BuildContext context, IconData icon, String title) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => drawerKey.currentState?.closeSlider(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xffda1cd2), size: 24),
              const SizedBox(width: 20),
              Text(title,
                  style: const TextStyle(color: Colors.white, fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }
}
