import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

import '../models/video_item.dart';
import '../providers/app_state.dart';
import '../services/player_service.dart';
import '../utils/format_utils.dart';
import '../widgets/player_controls.dart';
import '../widgets/video_card.dart';

/// Full playback experience: streaming player with overlay controls,
/// double-tap seek, buffering/error states, fullscreen, settings sheet
/// (speed, volume, loop), description and an up-next rail.
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key, required this.video});

  final VideoItem video;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final PlayerService _service = PlayerService();
  late VideoItem _current;
  bool _loading = true;
  String? _error;
  bool _controlsVisible = true;
  bool _fullscreen = false;
  double _speed = 1.0;
  double _volume = 1.0;
  bool _looping = false;
  Timer? _hideTimer;
  bool _advancing = false;

  @override
  void initState() {
    super.initState();
    _current = widget.video;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load(_current));
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _restoreChrome();
    unawaited(_service.dispose());
    super.dispose();
  }

  Future<void> _load(VideoItem video) async {
    setState(() {
      _current = video;
      _loading = true;
      _error = null;
      _controlsVisible = true;
      _advancing = false;
    });
    context.read<AppState>().markWatched(video);
    try {
      final controller = await _service.load(
        video,
        speed: _speed,
        volume: _volume,
        looping: _looping,
      );
      controller.addListener(_onTick);
      if (!mounted) return;
      setState(() => _loading = false);
      _scheduleHide();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Could not load this video. Check your connection '
            'and try again.';
      });
    }
  }

  void _onTick() {
    if (!mounted || _advancing) return;
    final autoplay = context.read<AppState>().autoplayNext;
    if (autoplay && !_looping && _service.isCompleted) {
      _advancing = true;
      final next = context.read<AppState>().nextAfter(_current);
      unawaited(_load(next));
    }
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _service.isPlaying) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  void _toggleControls() {
    setState(() => _controlsVisible = !_controlsVisible);
    if (_controlsVisible) _scheduleHide();
  }

  Future<void> _toggleFullscreen() async {
    setState(() => _fullscreen = !_fullscreen);
    if (_fullscreen) {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      await _restoreChrome();
    }
  }

  Future<void> _restoreChrome() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  void _playNext() =>
      unawaited(_load(context.read<AppState>().nextAfter(_current)));

  void _playPrevious() =>
      unawaited(_load(context.read<AppState>().previousBefore(_current)));

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Playback settings',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Speed',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final speed in playbackSpeeds)
                        ChoiceChip(
                          label: Text(formatSpeed(speed)),
                          selected: _speed == speed,
                          showCheckmark: false,
                          onSelected: (_) {
                            setState(() => _speed = speed);
                            setSheetState(() {});
                            unawaited(_service.setSpeed(speed));
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Icon(
                        _volume == 0
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                      ),
                      Expanded(
                        child: Slider(
                          value: _volume,
                          onChanged: (value) {
                            setState(() => _volume = value);
                            setSheetState(() {});
                            unawaited(_service.setVolume(value));
                          },
                        ),
                      ),
                      Text('${(_volume * 100).round()}%'),
                    ],
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    secondary: const Icon(Icons.repeat_rounded),
                    title: const Text('Loop this video'),
                    value: _looping,
                    onChanged: (value) {
                      setState(() => _looping = value);
                      setSheetState(() {});
                      unawaited(_service.setLooping(value));
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _playerArea() {
    final controller = _service.controller;
    return AspectRatio(
      aspectRatio: _fullscreen
          ? MediaQuery.sizeOf(context).aspectRatio
          : 16 / 9,
      child: ColoredBox(
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (controller != null && _service.isReady)
              Center(
                child: AspectRatio(
                  aspectRatio: controller.value.aspectRatio,
                  child: VideoPlayer(controller),
                ),
              ),
            if (_loading || _service.isBuffering)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            if (_error != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        color: Colors.white70,
                        size: 44,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => unawaited(_load(_current)),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            Positioned.fill(
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: _toggleControls,
                      onDoubleTap: () => unawaited(
                        _service.seekBy(const Duration(seconds: -10)),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: _toggleControls,
                      onDoubleTap: () => unawaited(
                        _service.seekBy(const Duration(seconds: 10)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (_controlsVisible && _error == null)
              Positioned.fill(
                child: PlayerControls(
                  service: _service,
                  isFullscreen: _fullscreen,
                  onToggleFullscreen: () => unawaited(_toggleFullscreen()),
                  onNext: _playNext,
                  onPrevious: _playPrevious,
                  onOpenSettings: _openSettings,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    final isFavourite = state.isFavourite(_current);
    final upNext = state.upNext(_current);

    if (_fullscreen) {
      return Scaffold(body: _playerArea());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Now playing'),
        actions: [
          IconButton(
            tooltip: isFavourite
                ? 'Remove from favourites'
                : 'Add to favourites',
            icon: Icon(
              isFavourite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavourite ? const Color(0xFFE53935) : null,
            ),
            onPressed: () => state.toggleFavourite(_current),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          _playerArea(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _current.title,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_current.viewsLabel} • ${_current.category} • '
                  '${_current.durationLabel}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    CircleAvatar(
                      backgroundColor:
                          Color(_current.accentSeed).withValues(alpha: 0.18),
                      child: Text(
                        _current.channel.characters.first,
                        style: TextStyle(
                          color: Color(_current.accentSeed),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _current.channel,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Verified channel',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: _playNext,
                      icon: const Icon(Icons.skip_next_rounded),
                      label: const Text('Next'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest
                        .withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    _current.description,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
                  ),
                ),
                const SizedBox(height: 26),
                Text(
                  'Up next',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          for (final video in upNext)
            VideoCard(video: video, onTap: () => unawaited(_load(video))),
        ],
      ),
    );
  }
}
