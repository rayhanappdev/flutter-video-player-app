import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/sample_videos.dart';
import '../providers/app_state.dart';

/// Appearance, playback preferences and app info.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final theme = Theme.of(context);
    final dark = state.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _SectionTitle('Appearance', theme),
          Card(
            child: SwitchListTile(
              secondary: Icon(
                dark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              ),
              title: const Text('Dark theme'),
              subtitle: Text(
                dark ? 'Easy on the eyes at night' : 'Bright and clean',
              ),
              value: dark,
              onChanged: (_) => state.toggleTheme(),
            ),
          ),
          const SizedBox(height: 22),
          _SectionTitle('Playback', theme),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.playlist_play_rounded),
                  title: const Text('Autoplay next video'),
                  subtitle: const Text(
                    'Keep watching when a video finishes',
                  ),
                  value: state.autoplayNext,
                  onChanged: state.setAutoplayNext,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.speed_rounded),
                  title: const Text('Playback speed'),
                  subtitle: const Text(
                    '0.25× – 2×, from the player settings sheet',
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.fullscreen_rounded),
                  title: const Text('Fullscreen'),
                  subtitle: const Text(
                    'Landscape + immersive mode from the player',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _SectionTitle('About', theme),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE53935),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  title: const Text('StreamPlay'),
                  subtitle: const Text('Version 1.0.0'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.movie_rounded),
                  title: Text('${sampleVideos.length} videos in catalogue'),
                  subtitle: const Text(
                    'Open sample streams — no account or API key needed',
                  ),
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.code_rounded),
                  title: Text('Built with Flutter'),
                  subtitle: Text(
                    'Material 3 • video_player • Provider\n'
                    'Author: Md Rabbi Rayhan',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, this.theme);

  final String text;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 10),
      child: Text(
        text.toUpperCase(),
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}
