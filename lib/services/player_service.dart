import 'package:video_player/video_player.dart';

import '../models/video_item.dart';
import '../utils/format_utils.dart';

/// Thin wrapper around [VideoPlayerController] so screens never touch the
/// plugin directly. Handles creation, safe seeks and disposal.
class PlayerService {
  VideoPlayerController? _controller;

  VideoPlayerController? get controller => _controller;

  bool get isReady => _controller?.value.isInitialized ?? false;
  bool get isPlaying => _controller?.value.isPlaying ?? false;
  bool get isBuffering => _controller?.value.isBuffering ?? false;
  bool get hasError => _controller?.value.hasError ?? false;
  String? get errorDescription => _controller?.value.errorDescription;
  Duration get position => _controller?.value.position ?? Duration.zero;
  Duration get duration => _controller?.value.duration ?? Duration.zero;
  double get speed => _controller?.value.playbackSpeed ?? 1.0;
  double get volume => _controller?.value.volume ?? 1.0;
  bool get isLooping => _controller?.value.isLooping ?? false;

  bool get isCompleted =>
      isReady && duration > Duration.zero && position >= duration;

  /// Creates a fresh controller for [video] and starts playback.
  Future<VideoPlayerController> load(
    VideoItem video, {
    double speed = 1.0,
    double volume = 1.0,
    bool looping = false,
  }) async {
    await dispose();
    final controller = VideoPlayerController.networkUrl(video.uri);
    _controller = controller;
    await controller.initialize();
    await controller.setPlaybackSpeed(speed);
    await controller.setVolume(volume);
    await controller.setLooping(looping);
    await controller.play();
    return controller;
  }

  Future<void> togglePlay() async {
    final c = _controller;
    if (c == null) return;
    if (c.value.isPlaying) {
      await c.pause();
    } else {
      if (isCompleted) await c.seekTo(Duration.zero);
      await c.play();
    }
  }

  Future<void> seekBy(Duration delta) async {
    final c = _controller;
    if (c == null) return;
    await c.seekTo(clampSeek(position + delta, duration));
  }

  Future<void> seekToFraction(double fraction) async {
    final c = _controller;
    if (c == null || duration == Duration.zero) return;
    final target = duration * fraction.clamp(0.0, 1.0);
    await c.seekTo(target);
  }

  Future<void> setSpeed(double value) async =>
      _controller?.setPlaybackSpeed(value);

  Future<void> setVolume(double value) async =>
      _controller?.setVolume(value.clamp(0.0, 1.0));

  Future<void> setLooping(bool value) async =>
      _controller?.setLooping(value);

  Future<void> dispose() async {
    final c = _controller;
    _controller = null;
    await c?.dispose();
  }
}
