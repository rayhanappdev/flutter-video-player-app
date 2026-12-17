import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/video_item.dart';
import '../providers/app_state.dart';
import '../widgets/empty_state.dart';
import '../widgets/video_card.dart';
import 'player_screen.dart';

/// Favourites + watch history, in two tabs.
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  void _open(BuildContext context, VideoItem video) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => PlayerScreen(video: video)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Library'),
          bottom: TabBar(
            tabs: [
              Tab(
                icon: const Icon(Icons.favorite_rounded),
                text: 'Favourites (${state.favourites.length})',
              ),
              Tab(
                icon: const Icon(Icons.history_rounded),
                text: 'History (${state.history.length})',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _VideoList(
              videos: state.favourites,
              empty: const EmptyState(
                icon: Icons.favorite_border_rounded,
                title: 'No favourites yet',
                message:
                    'Tap the heart on any video and it will live here '
                    'for quick access.',
              ),
              onOpen: (v) => _open(context, v),
            ),
            Column(
              children: [
                if (state.history.isNotEmpty)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: state.clearHistory,
                      icon: const Icon(Icons.delete_sweep_rounded),
                      label: const Text('Clear history'),
                    ),
                  ),
                Expanded(
                  child: _VideoList(
                    videos: state.history,
                    empty: const EmptyState(
                      icon: Icons.history_rounded,
                      title: 'Nothing watched yet',
                      message:
                          'Videos you play will show up here, most '
                          'recent first.',
                    ),
                    onOpen: (v) => _open(context, v),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _VideoList extends StatelessWidget {
  const _VideoList({
    required this.videos,
    required this.empty,
    required this.onOpen,
  });

  final List<VideoItem> videos;
  final Widget empty;
  final ValueChanged<VideoItem> onOpen;

  @override
  Widget build(BuildContext context) {
    if (videos.isEmpty) return empty;
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: videos.length,
      itemBuilder: (context, index) => VideoCard(
        video: videos[index],
        onTap: () => onOpen(videos[index]),
      ),
    );
  }
}
