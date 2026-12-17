import '../models/video_item.dart';

/// Open sample streams (Google's public GTV sample bucket) so the app plays
/// real video out of the box — no API key or backend required.
const String _base =
    'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample';

const List<VideoItem> sampleVideos = [
  VideoItem(
    id: 'big-buck-bunny',
    title: 'Big Buck Bunny',
    channel: 'Blender Foundation',
    description:
        'A giant rabbit takes revenge on three bullying rodents in this '
        'beloved open-source animated short film.',
    url: '$_base/BigBuckBunny.mp4',
    thumbnailUrl: 'https://picsum.photos/seed/bunny/640/360',
    category: 'Animation',
    durationLabel: '9:56',
    viewsLabel: '12M views',
    accentSeed: 0xFF2E7D32,
  ),
  VideoItem(
    id: 'sintel',
    title: 'Sintel',
    channel: 'Blender Foundation',
    description:
        'A lonely young woman searches for the dragon she once rescued in '
        'this emotional fantasy short.',
    url: '$_base/Sintel.mp4',
    thumbnailUrl: 'https://picsum.photos/seed/sintel/640/360',
    category: 'Fantasy',
    durationLabel: '14:48',
    viewsLabel: '8.4M views',
    accentSeed: 0xFF6A1B9A,
  ),
  VideoItem(
    id: 'tears-of-steel',
    title: 'Tears of Steel',
    channel: 'Blender Institute',
    description:
        'Scientists in Amsterdam recreate a moment from the past to save '
        'the future from rampaging robots.',
    url: '$_base/TearsOfSteel.mp4',
    thumbnailUrl: 'https://picsum.photos/seed/steel/640/360',
    category: 'Sci-Fi',
    durationLabel: '12:14',
    viewsLabel: '6.1M views',
    accentSeed: 0xFF1565C0,
  ),
  VideoItem(
    id: 'elephants-dream',
    title: 'Elephants Dream',
    channel: 'Orange Studio',
    description:
        'The first open-source animated film ever made — a surreal journey '
        'through an infinite machine.',
    url: '$_base/ElephantsDream.mp4',
    thumbnailUrl: 'https://picsum.photos/seed/elephant/640/360',
    category: 'Animation',
    durationLabel: '10:53',
    viewsLabel: '3.9M views',
    accentSeed: 0xFFEF6C00,
  ),
  VideoItem(
    id: 'for-bigger-fun',
    title: 'For Bigger Fun',
    channel: 'Chromecast',
    description: 'A one-minute burst of colour, music and pure fun.',
    url: '$_base/ForBiggerFun.mp4',
    thumbnailUrl: 'https://picsum.photos/seed/fun/640/360',
    category: 'Shorts',
    durationLabel: '1:00',
    viewsLabel: '21M views',
    accentSeed: 0xFFC62828,
  ),
  VideoItem(
    id: 'for-bigger-blazes',
    title: 'For Bigger Blazes',
    channel: 'Chromecast',
    description: 'Firefighters, action and a very big blaze — in 15 seconds.',
    url: '$_base/ForBiggerBlazes.mp4',
    thumbnailUrl: 'https://picsum.photos/seed/blaze/640/360',
    category: 'Shorts',
    durationLabel: '0:15',
    viewsLabel: '9.7M views',
    accentSeed: 0xFFAD1457,
  ),
  VideoItem(
    id: 'for-bigger-escapes',
    title: 'For Bigger Escapes',
    channel: 'Chromecast',
    description: 'A daring escape packed into a fifteen-second short.',
    url: '$_base/ForBiggerEscapes.mp4',
    thumbnailUrl: 'https://picsum.photos/seed/escape/640/360',
    category: 'Shorts',
    durationLabel: '0:15',
    viewsLabel: '7.2M views',
    accentSeed: 0xFF00838F,
  ),
  VideoItem(
    id: 'for-bigger-joyrides',
    title: 'For Bigger Joyrides',
    channel: 'Chromecast',
    description: 'Buckle up — the happiest joyride on the internet.',
    url: '$_base/ForBiggerJoyrides.mp4',
    thumbnailUrl: 'https://picsum.photos/seed/joyride/640/360',
    category: 'Shorts',
    durationLabel: '0:15',
    viewsLabel: '5.5M views',
    accentSeed: 0xFF4527A0,
  ),
  VideoItem(
    id: 'for-bigger-meltdowns',
    title: 'For Bigger Meltdowns',
    channel: 'Chromecast',
    description: 'When the meltdown is bigger than the screen.',
    url: '$_base/ForBiggerMeltdowns.mp4',
    thumbnailUrl: 'https://picsum.photos/seed/meltdown/640/360',
    category: 'Shorts',
    durationLabel: '0:15',
    viewsLabel: '4.8M views',
    accentSeed: 0xFF283593,
  ),
];

/// All categories present in the catalogue, in display order.
List<String> get videoCategories {
  final seen = <String>{};
  return [
    for (final video in sampleVideos)
      if (seen.add(video.category)) video.category,
  ];
}
