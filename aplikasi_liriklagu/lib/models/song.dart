class Song {
  String title;
  String artist;
  String album;
  String releaseYear;
  String genre;
  String lyrics;
  String imageAsset;
  bool isFavorite;

  Song({
    required this.title,
    required this.artist,
    required this.album,
    required this.releaseYear,
    required this.genre,
    required this.lyrics,
    required this.imageAsset,
    this.isFavorite = false,
  });
}
