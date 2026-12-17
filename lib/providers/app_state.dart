import 'package:material_ui/material_ui.dart';

import '../data/sample_videos.dart';
import '../models/video_item.dart';

/// App-wide state: theme, search, category filter, favourites and history.
///
/// Kept in memory with [ChangeNotifier] + Provider so the app runs with zero
/// backend. Swap the lists for a repository (Hive / SharedPreferences /
/// Firebase) without touching the UI.
class AppState extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  String _query = '';
  String _category = 'All';
  bool _autoplayNext = true;
  final Set<String> _favouriteIds = {};
  final List<String> _historyIds = [];

  ThemeMode get themeMode => _themeMode;
  String get query => _query;
  String get category => _category;
  bool get autoplayNext => _autoplayNext;

  List<String> get categories => ['All', ...videoCategories];

  /// Catalogue after search + category filters are applied.
  List<VideoItem> get visibleVideos => sampleVideos
      .where((v) => _category == 'All' || v.category == _category)
      .where((v) => v.matches(_query))
      .toList(growable: false);

  List<VideoItem> get favourites => sampleVideos
      .where((v) => _favouriteIds.contains(v.id))
      .toList(growable: false);

  /// Most recently watched first, without duplicates.
  List<VideoItem> get history => [
        for (final id in _historyIds)
          ...sampleVideos.where((v) => v.id == id),
      ];

  bool isFavourite(VideoItem video) => _favouriteIds.contains(video.id);

  void toggleTheme() {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setCategory(String value) {
    if (_category == value) return;
    _category = value;
    notifyListeners();
  }

  void setAutoplayNext(bool value) {
    _autoplayNext = value;
    notifyListeners();
  }

  void toggleFavourite(VideoItem video) {
    if (!_favouriteIds.remove(video.id)) {
      _favouriteIds.add(video.id);
    }
    notifyListeners();
  }

  void markWatched(VideoItem video) {
    _historyIds
      ..remove(video.id)
      ..insert(0, video.id);
    notifyListeners();
  }

  void clearHistory() {
    _historyIds.clear();
    notifyListeners();
  }

  /// The video after [current] in the full catalogue, wrapping around.
  VideoItem nextAfter(VideoItem current) {
    final index = sampleVideos.indexWhere((v) => v.id == current.id);
    return sampleVideos[(index + 1) % sampleVideos.length];
  }

  VideoItem previousBefore(VideoItem current) {
    final index = sampleVideos.indexWhere((v) => v.id == current.id);
    return sampleVideos[
        (index - 1 + sampleVideos.length) % sampleVideos.length];
  }

  /// Up-next rail: same category first, then everything else.
  List<VideoItem> upNext(VideoItem current) {
    final same = sampleVideos
        .where((v) => v.id != current.id && v.category == current.category);
    final rest = sampleVideos
        .where((v) => v.id != current.id && v.category != current.category);
    return [...same, ...rest];
  }
}
