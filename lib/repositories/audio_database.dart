import 'dart:async';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:spooky_bloc/models/audio_item.dart';
import 'package:spooky_bloc/models/audio_track.dart';

class AudioDatabase {
  static final AudioDatabase instance = AudioDatabase._init();
  static Database? database;
  
  AudioDatabase._init();

  Future<Database?> getDatabase() async {
    if (database != null) {
      print('[DB] Base de datos ya inicializada, retornando instancia existente');
      return database!;
    } else {
      try {
        print('[DB] Inicializando base de datos...');
        database = await initializeDatabase("playoor.db");
        if (database != null) {
          await database!.execute('PRAGMA synchronous = FULL');
          print('[DB] Base de datos configurada para escritura síncrona');
        } else {
          print('[DB ERROR] database es null después de initializeDatabase');
        }
        return database;
      } catch (e, stackTrace) {
        print('[DB ERROR] Error al inicializar base de datos: $e');
        print('[DB ERROR] Stack trace: $stackTrace');
        rethrow;
      }
    }
  }

  Future<Database?> initializeDatabase(String fileName) async {
    try {
      print('[DB] Inicializando base de datos...');
      final databasePath = await getDatabasesPath();
      final path = join(databasePath, fileName);
      print('[DB] Path: $path');
      
      final db = await openDatabase(
        path, 
        version: 1, 
        onCreate: _createTables
      );
      
      print('[DB] Base de datos abierta exitosamente');
      return db;
    } catch (e, stackTrace) {
      print('[DB ERROR] Error en initializeDatabase: $e');
      print('[DB ERROR] Stack trace: $stackTrace');
      rethrow;
    }
  }

  FutureOr<void> _createTables(Database database, int version) async {
    print('Creando tablas en la base de datos...');
    // Tabla para canciones locales
    await database.execute(
      '''
        CREATE TABLE audioitem (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          assetPath TEXT NOT NULL,
          title TEXT NOT NULL,
          artist TEXT NOT NULL,
          imagePath TEXT NOT NULL
        )
      ''',
    );
    print('Tabla audioitem creada');

    // Tabla para canciones online
    await database.execute(
      '''
        CREATE TABLE audiotrack (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          artist TEXT NOT NULL,
          album TEXT NOT NULL,
          url TEXT NOT NULL,
          durationSeconds INTEGER NOT NULL,
          imagePath TEXT
        )
      ''',
    );
    print('Tabla audiotrack creada');
  }

  // ==================== CRUD para AudioItem (canciones locales) ====================
  
  Future<AudioItem> createAudioItem(AudioItem audioItem) async {
    print('Insertando canción local: ${audioItem.title}');
    final dataBase = await instance.getDatabase();
    final id = await dataBase?.insert("audioitem", audioItem.toMap());
    print('Canción local guardada con ID: $id');
    return AudioItem(
      audioItem.assetPath,
      audioItem.title,
      audioItem.artist,
      audioItem.imagePath,
      id: id,
    );
  }

  Future<List<AudioItem>> readAudioItems() async {
    print('Leyendo canciones locales...');
    final dataBase = await instance.getDatabase();
    final result = await dataBase?.query('audioitem');
    final items = result!.map((json) => AudioItem.fromMap(json)).toList();
    print('${items.length} canciones locales leídas');
    return items;
  }

  Future<int?> updateAudioItem(AudioItem audioItem) async {
    final dataBase = await instance.getDatabase();
    return await dataBase?.update(
      'audioitem',
      audioItem.toMap(),
      where: 'id=?',
      whereArgs: [audioItem.id],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int?> deleteAudioItem(int id) async {
    final dataBase = await instance.getDatabase();
    return await dataBase?.delete(
      'audioitem',
      where: 'id=?',
      whereArgs: [id],
    );
  }

  Future<void> seedAudioItems(List<AudioItem> items) async {
    print('Insertando ${items.length} canciones locales iniciales...');
    final dataBase = await instance.getDatabase();
    final batch = dataBase?.batch();
    for (final item in items) {
      batch?.insert('audioitem', item.toMap());
    }
    await batch?.commit(noResult: true);
    print('Canciones locales iniciales insertadas');
  }

  // ==================== CRUD para AudioTrack (canciones online) ====================
  
  Future<AudioTrack> createAudioTrack(AudioTrack audioTrack) async {
    print('Insertando canción online: ${audioTrack.title} (ID: ${audioTrack.id})');
    final dataBase = await instance.getDatabase();
    
    await dataBase?.transaction((txn) async {
      await txn.insert("audiotrack", audioTrack.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
      print('Insert ejecutado en transacción');
    });
    
    print('Canción online guardada y confirmada en disco');
    return audioTrack;
  }

  Future<List<AudioTrack>> readAudioTracks() async {
    print('Leyendo canciones online...');
    final dataBase = await instance.getDatabase();
    final result = await dataBase?.query('audiotrack');
    final tracks = result!.map((json) => AudioTrack.fromMap(json)).toList();
    print('${tracks.length} canciones online leídas');
    return tracks;
  }

  Future<int?> updateAudioTrack(AudioTrack audioTrack) async {
    final dataBase = await instance.getDatabase();
    return await dataBase?.update(
      'audiotrack',
      audioTrack.toMap(),
      where: 'id=?',
      whereArgs: [audioTrack.id],
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int?> deleteAudioTrack(String id) async {
    print('Eliminando canción online con ID: $id');
    final dataBase = await instance.getDatabase();
    
    int? result;
    await dataBase?.transaction((txn) async {
      result = await txn.delete(
        'audiotrack',
        where: 'id=?',
        whereArgs: [id],
      );
    });
    
    print('Canción online eliminada y confirmada (filas afectadas: $result)');
    return result;
  }

  void close() async {
    final dataBase = await instance.getDatabase();
    dataBase?.close();
  }
}
