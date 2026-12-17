import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/video_item.dart';
import '../providers/app_state.dart';
import '../widgets/category_chips.dart';
import '../widgets/empty_state.dart';
import '../widgets/video_card.dart';
import 'player_screen.dart';

/// Catalogue home: brand header, search, category chips and the video feed.
/// Pull to refresh re-applies the current filters.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _open(BuildContext context, VideoItem video) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayerScreen(video: video),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final videos = state.visibleVideos;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFE53935),
                borderRadius: BorderRadius.circular(9),
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text('StreamPlay'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: state.themeMode == ThemeMode.dark
                ? 'Light theme'
                : 'Dark theme',
            icon: Icon(
              state.themeMode == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            onPressed: state.toggleTheme,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              onChanged: state.setQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search videos, channels, categories…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: state.query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => state.setQuery(''),
                      ),
              ),
            ),
          ),
          const CategoryChips(),
          const SizedBox(height: 6),
          Expanded(
            child: videos.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No videos found',
                    message:
                        'Nothing matches “${state.query}” in '
                        '${state.category}. Try another search.',
                    actionLabel: 'Show everything',
                    onAction: () {
                      state.setQuery('');
                      state.setCategory('All');
                    },
                  )
                : RefreshIndicator(
                    onRefresh: () async =>
                        Future<void>.delayed(const Duration(milliseconds: 400)),
                    child: ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: videos.length + 1,
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return Padding(
                            padding:
                                const EdgeInsets.fromLTRB(20, 10, 20, 2),
                            child: Text(
                              state.category == 'All'
                                  ? 'Trending now'
                                  : state.category,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          );
                        }
                        final video = videos[index - 1];
                        return VideoCard(
                          video: video,
                          onTap: () => _open(context, video),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
