import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_video_player_app/utils/format_utils.dart';

void main() {
  group('formatDuration', () {
    test('formats seconds and minutes', () {
      expect(formatDuration(Duration.zero), '0:00');
      expect(formatDuration(const Duration(seconds: 9)), '0:09');
      expect(formatDuration(const Duration(minutes: 9, seconds: 56)), '9:56');
    });

    test('formats hours', () {
      expect(
        formatDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03',
      );
    });

    test('clamps negative durations', () {
      expect(formatDuration(const Duration(seconds: -5)), '0:00');
    });
  });

  group('formatSpeed', () {
    test('labels whole and fractional speeds', () {
      expect(formatSpeed(1), '1×');
      expect(formatSpeed(2), '2×');
      expect(formatSpeed(1.5), '1.5×');
      expect(formatSpeed(1.25), '1.25×');
      expect(formatSpeed(0.25), '0.25×');
    });
  });

  group('clampSeek', () {
    const duration = Duration(minutes: 10);

    test('keeps targets inside the video', () {
      expect(
        clampSeek(const Duration(seconds: -10), duration),
        Duration.zero,
      );
      expect(
        clampSeek(const Duration(minutes: 12), duration),
        duration,
      );
      expect(
        clampSeek(const Duration(minutes: 3), duration),
        const Duration(minutes: 3),
      );
    });
  });
}
