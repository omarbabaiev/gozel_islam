class Video {
  final String id;
  final String title;
  final String thumbnailUrl;
  final String channelTitle;

  Video({
    required this.id,
    required this.title,
    required this.thumbnailUrl,
    required this.channelTitle,
  });

  factory Video.fromMap(Map<String, dynamic> snippet) {
    // Null-safe parsing
    final resourceId = snippet['resourceId'] as Map<String, dynamic>?;
    final thumbnails = snippet['thumbnails'] as Map<String, dynamic>?;
    final maxres = thumbnails?['maxres'] as Map<String, dynamic>?;
    
    return Video(
      id: resourceId?['videoId'] ?? '',
      title: snippet['title'] ?? '',
      thumbnailUrl: maxres?['url'] ?? thumbnails?['high']?['url'] ?? thumbnails?['medium']?['url'] ?? '',
      channelTitle: snippet['channelTitle'] ?? '',
    );
  }
}