import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../services/player_service.dart';
import '../utils/format_utils.dart';

/// YouTube-style overlay controls: seek bar, ±10s, play/pause, next/previous,
/// speed/volume/loop settings and fullscreen.
class PlayerControls extends StatelessWidget {
  const PlayerControls({
    super.key,
    required this.service,
    required this.isFullscreen,
    required this.onToggleFullscreen,
    required this.onNext,
    required this.onPrevious,
    required this.onOpenSettings,
  });

  final PlayerService service;
  final bool isFullscreen;
  final VoidCallback onToggleFullscreen;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final controller = service.controller;
    if (controller == null) return const SizedBox.shrink();

    return ValueListenableBuilder<VideoPlayerValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final duration = value.duration;
        final position = value.position;
        final fraction = duration.inMilliseconds == 0
            ? 0.0
            : (position.inMilliseconds / duration.inMilliseconds)
                .clamp(0.0, 1.0);

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.35),
                Colors.transparent,
                Colors.black.withValues(alpha: 0.65),
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
          child: Column(
            children: [
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _RoundButton(
                    icon: Icons.skip_previous_rounded,
                    tooltip: 'Previous video',
                    onPressed: onPrevious,
                  ),
                  const SizedBox(width: 10),
                  _RoundButton(
                    icon: Icons.replay_10_rounded,
                    tooltip: 'Back 10 seconds',
                    onPressed: () =>
                        service.seekBy(const Duration(seconds: -10)),
                  ),
                  const SizedBox(width: 14),
                  Material(
                    color: const Color(0xFFE53935),
                    shape: const CircleBorder(),
                    child: IconButton(
                      iconSize: 40,
                      padding: const EdgeInsets.all(14),
                      tooltip: value.isPlaying ? 'Pause' : 'Play',
                      icon: Icon(
                        value.isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: Colors.white,
                      ),
                      onPressed: service.togglePlay,
                    ),
                  ),
                  const SizedBox(width: 14),
                  _RoundButton(
                    icon: Icons.forward_10_rounded,
                    tooltip: 'Forward 10 seconds',
                    onPressed: () =>
                        service.seekBy(const Duration(seconds: 10)),
                  ),
                  const SizedBox(width: 10),
                  _RoundButton(
                    icon: Icons.skip_next_rounded,
                    tooltip: 'Next video',
                    onPressed: onNext,
                  ),
                ],
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 6, 4),
                child: Row(
                  children: [
                    Text(
                      '${formatDuration(position)} / '
                      '${formatDuration(duration)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (value.playbackSpeed != 1.0) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          formatSpeed(value.playbackSpeed),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    IconButton(
                      tooltip: 'Playback settings',
                      icon: const Icon(
                        Icons.settings_rounded,
                        color: Colors.white,
                      ),
                      onPressed: onOpenSettings,
                    ),
                    IconButton(
                      tooltip:
                          isFullscreen ? 'Exit fullscreen' : 'Fullscreen',
                      icon: Icon(
                        isFullscreen
                            ? Icons.fullscreen_exit_rounded
                            : Icons.fullscreen_rounded,
                        color: Colors.white,
                      ),
                      onPressed: onToggleFullscreen,
                    ),
                  ],
                ),
              ),
              Slider(
                value: fraction,
                onChanged: service.seekToFraction,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      child: IconButton(
        tooltip: tooltip,
        icon: Icon(icon, color: Colors.white, size: 26),
        onPressed: onPressed,
      ),
    );
  }
}
