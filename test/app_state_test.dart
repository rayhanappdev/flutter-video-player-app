import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_video_player_app/data/sample_videos.dart';
import 'package:flutter_video_player_app/providers/app_state.dart';

void main() {
  group('AppState', () {
    test('catalogue has unique ids and https streams', () {
      final ids = sampleVideos.map((v) => v.id).toSet();
      expect(ids.length, sampleVideos.length);
      for (final video in sampleVideos) {
        expect(video.url, startsWith('https://'));
        expect(video.url, endsWith('.mp4'));
      }
    });

    test('search and category filters narrow the feed', () {
      final state = AppState();
      expect(state.visibleVideos.length, sampleVideos.length);

      state.setCategory('Shorts');
      expect(
        state.visibleVideos.every((v) => v.category == 'Shorts'),
        isTrue,
      );

      state.setCategory('All');
      state.setQuery('bunny');
      expect(state.visibleVideos.single.title, 'Big Buck Bunny');
    });

    test('favourites toggle on and off', () {
      final state = AppState();
      final video = sampleVideos.first;
      expect(state.isFavourite(video), isFalse);
      state.toggleFavourite(video);
      expect(state.favourites, [video]);
      state.toggleFavourite(video);
      expect(state.favourites, isEmpty);
    });

    test('history is most-recent-first without duplicates', () {
      final state = AppState();
      state.markWatched(sampleVideos[0]);
      state.markWatched(sampleVideos[1]);
      state.markWatched(sampleVideos[0]);
      expect(state.history.map((v) => v.id), [
        sampleVideos[0].id,
        sampleVideos[1].id,
      ]);
    });

    test('next and previous wrap around the catalogue', () {
      final state = AppState();
      expect(state.nextAfter(sampleVideos.last), sampleVideos.first);
      expect(state.previousBefore(sampleVideos.first), sampleVideos.last);
    });

    test('video JSON round-trips', () {
      final video = sampleVideos.first;
      final restored = video.toJson();
      expect(restored['id'], video.id);
      expect(restored['url'], video.url);
    });
  });
}
