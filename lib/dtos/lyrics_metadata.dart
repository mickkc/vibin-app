class LyricsMetadata {
  final String title;
  final String? artistName;
  final String? albumName;
  String? content;
  final String? id;
  final bool synced;
  final int? duration;

  LyricsMetadata({
    required this.title,
    this.artistName,
    this.albumName,
    this.content,
    this.id,
    required this.synced,
    this.duration,
  });

  factory LyricsMetadata.fromJson(Map<String, dynamic> json) {
    return LyricsMetadata(
      title: json['title'],
      artistName: json['artistName'],
      albumName: json['albumName'],
      content: json['content'],
      id: json['id'],
      synced: json['synced'],
      duration: json['duration'],
    );
  }
}