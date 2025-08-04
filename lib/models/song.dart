class Song {
  final int? id;
  final String title;
  final String thumbnail;
  final String videoId;
  final int userId; // Cada canción está asociada a un usuario

  Song({this.id, required this.title, required this.thumbnail, required this.videoId, required this.userId});

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'thumbnail': thumbnail,
      'videoId': videoId,
      'userId': userId,
    };
  }
}
