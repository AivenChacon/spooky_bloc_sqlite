
class AudioItem {
  final String assetPath;
  final String title;
  final String artist;
  final String imagePath;
  final int? id;

  AudioItem(this.assetPath, this.title, this.artist, this.imagePath, {this.id});

  Map<String, dynamic> toMap() => {
        'assetPath': assetPath,
        'title': title,
        'artist': artist,
        'imagePath': imagePath,
      };

  factory AudioItem.fromMap(Map<String, dynamic> map) => AudioItem(
        map['assetPath'] as String,
        map['title'] as String,
        map['artist'] as String,
        map['imagePath'] as String,
        id: map['id'] as int?,
      );
}