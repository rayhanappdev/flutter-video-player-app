/// A single playable video in the StreamPlay catalogue.
class VideoItem {
  const VideoItem({
    required this.id,
    required this.title,
    required this.channel,
    required this.description,
    required this.url,
    required this.thumbnailUrl,
    required this.category,
    required this.durationLabel,
    required this.viewsLabel,
    required this.accentSeed,
  });

  final String id;
  final String title;
  final String channel;
  final String description;

  /// Direct MP4 stream URL handed to the video_player plugin.
  final String url;
  final String thumbnailUrl;
  final String category;

  /// Human readable duration shown before playback starts, e.g. `9:56`.
  final String durationLabel;
  final String viewsLabel;

  /// Seed used to derive the card gradient when a thumbnail fails to load.
  final int accentSeed;

  Uri get uri => Uri.parse(url);

  bool matches(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        channel.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q);
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'title': title,
        'channel': channel,
        'description': description,
        'url': url,
        'thumbnailUrl': thumbnailUrl,
        'category': category,
        'durationLabel': durationLabel,
        'viewsLabel': viewsLabel,
        'accentSeed': accentSeed,
      };

  factory VideoItem.fromJson(Map<String, Object?> json) => VideoItem(
        id: json['id']! as String,
        title: json['title']! as String,
        channel: json['channel']! as String,
        description: json['description']! as String,
        url: json['url']! as String,
        thumbnailUrl: json['thumbnailUrl']! as String,
        category: json['category']! as String,
        durationLabel: json['durationLabel']! as String,
        viewsLabel: json['viewsLabel']! as String,
        accentSeed: json['accentSeed']! as int,
      );

  @override
  bool operator ==(Object other) => other is VideoItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
