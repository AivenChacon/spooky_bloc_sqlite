
// Modelo para canciones desde internet
class AudioTrack {
  final String id;
  final String title;
  final String artist;
  final String album;
  final String url;
  final Duration duration;
  final String? imagePath;

  AudioTrack({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.url,
    required this.duration,
    this.imagePath,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'url': url,
      'durationSeconds': duration.inSeconds,
      'imagePath': imagePath,
    };
  }

  factory AudioTrack.fromMap(Map<String, dynamic> map) {
    return AudioTrack(
      id: map['id'] as String,
      title: map['title'] as String,
      artist: map['artist'] as String,
      album: map['album'] as String,
      url: map['url'] as String,
      duration: Duration(seconds: map['durationSeconds'] as int),
      imagePath: map['imagePath'] as String?,
    );
  }
}
