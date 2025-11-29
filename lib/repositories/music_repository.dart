import 'package:spooky_bloc/models/audio_item.dart';
import 'package:spooky_bloc/models/audio_track.dart';
import 'package:spooky_bloc/repositories/audio_database.dart';

class MusicRepository {
  static final List<AudioItem> _localSongs = [];
  static final List<AudioTrack> _onlineSongs = [];
  static bool _initialized = false;

  Future<void> init() async {
    if (_initialized) {
      print('[Repository] Ya inicializado, omitiendo...');
      return;
    }
    
    try {
      print('[Repository] Inicializando MusicRepository...');
      // Inicializar la base de datos
      await AudioDatabase.instance.getDatabase();
      print('[Repository] Base de datos inicializada');
    } catch (e, stackTrace) {
      print('[Repository ERROR] Error al inicializar DB: $e');
      print('[Repository ERROR] Stack trace: $stackTrace');
      rethrow;
    }
    
    // Cargar canciones locales
    final existing = await AudioDatabase.instance.readAudioItems();
    if (existing.isEmpty) {
      print('No hay canciones locales, insertando datos iniciales...');
      final seeds = [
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
        AudioItem(
          "custom/Level-One-DJ-Striden.mp3",
          "Level One",
          "DJ Striden",
          "assets/custom/Level one.jpeg",
        ),
        AudioItem(
          "custom/Nightmare-Machine-TheTrester.mp3",
          "Nightmare Machine",
          "TheTrester",
          "assets/custom/Nightmare machine.jpeg",
        ),
        AudioItem(
          "custom/One_s-Ending_-Other_s-Beginning-PinPinNeon.mp3",
          "One's Ending, Other's Beginning",
          "PinPinNeon",
          "assets/custom/One's ending.jpeg",
        ),
        AudioItem(
          "custom/Scars-of-Calamity-Pinpin-Neon.mp3",
          "Scars of Calamity",
          "Pinpin Neon",
          "assets/custom/Scars.jpeg",
        ),
        AudioItem(
          "custom/Servants-of-the-Scourge-Type-D-DM-DOKURO.mp3",
          "Servants of the Scourge Type D",
          "DM DOKURO",
          "assets/custom/servants.jpeg",
        ),
      ];
      await AudioDatabase.instance.seedAudioItems(seeds);
      _localSongs.addAll(await AudioDatabase.instance.readAudioItems());
      print('${_localSongs.length} canciones locales cargadas desde DB');
    } else {
      _localSongs.addAll(existing);
      print('${_localSongs.length} canciones locales ya existían en DB');
    }
    
    // Cargar canciones online desde la base de datos
    print('Cargando canciones online...');
    final onlineTracks = await AudioDatabase.instance.readAudioTracks();
    _onlineSongs.addAll(onlineTracks);
    print('${_onlineSongs.length} canciones online cargadas desde DB');
    
    _initialized = true;
    print('Inicialización completa');
  }

  List<AudioItem> getLocalSongs() => List.from(_localSongs);

  List<AudioTrack> getOnlineSongs() => List.from(_onlineSongs);

  Future<void> addOnlineSong(AudioTrack track) async {
    print('Agregando canción online: ${track.title}');
    // Agregar a la base de datos
    await AudioDatabase.instance.createAudioTrack(track);
    // Agregar a la lista en memoria
    _onlineSongs.add(track);
    print('Canción online agregada. Total online: ${_onlineSongs.length}');
  }

  Future<void> removeOnlineSong(String id) async {
    print('Eliminando canción online con ID: $id');
    // Eliminar de la base de datos
    await AudioDatabase.instance.deleteAudioTrack(id);
    // Eliminar de la lista en memoria
    _onlineSongs.removeWhere((track) => track.id == id);
    print('Canción online eliminada. Total online: ${_onlineSongs.length}');
  }

  int getTotalSongs() {
    return _localSongs.length + _onlineSongs.length;
  }

  dynamic getSongAt(int index) {
    if (index < _localSongs.length) {
      return _localSongs[index];
    } else {
      return _onlineSongs[index - _localSongs.length];
    }
  }

  bool isOnlineSong(int index) {
    return index >= _localSongs.length;
  }
}
