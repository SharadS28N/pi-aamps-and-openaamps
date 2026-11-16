import 'package:flutter_test/flutter_test.dart';

int computeElapsed(bool isPlaying, int currentClientTimeMs, int serverTimestampMs) =>
    isPlaying ? (currentClientTimeMs - serverTimestampMs) : 0;

void main() {
  group('Music Party Timestamp Sync Calculations', () {
    test('Calculates target playback position accurately given epoch timestamp', () {
      // Host reported position 45,000ms at server_timestamp_ms 1,000,000
      const hostPositionMs = 45000;
      const serverTimestampMs = 1000000;

      // Local time has advanced by 1,250ms since the server broadcast
      const currentClientTimeMs = 1001250;

      final elapsedMs = computeElapsed(true, currentClientTimeMs, serverTimestampMs);
      final targetPositionMs = hostPositionMs + elapsedMs;

      expect(targetPositionMs, equals(46250));
    });

    test('Drift within deadband tolerance (<200ms) requires no seek adjustment', () {
      const targetPositionMs = 46250;
      const localPlayerPositionMs = 46150; // 100ms drift

      final driftMs = targetPositionMs - localPlayerPositionMs;
      final requiresSeek = driftMs.abs() > 450;
      final inDeadband = driftMs.abs() < 200;

      expect(driftMs, equals(100));
      expect(inDeadband, isTrue);
      expect(requiresSeek, isFalse);
    });

    test('Drift exceeding 450ms triggers smooth seek alignment', () {
      const targetPositionMs = 46250;
      const localPlayerPositionMs = 45500; // 750ms drift

      final driftMs = targetPositionMs - localPlayerPositionMs;
      final requiresSeek = driftMs.abs() > 450;

      expect(driftMs, equals(750));
      expect(requiresSeek, isTrue);
    });

    test('Queue upvoting correctly ranks higher-voted tracks to play next', () {
      final queue = [
        {'id': 'track_1', 'title': 'Yellow', 'votes': 1},
        {'id': 'track_2', 'title': 'Starboy', 'votes': 0},
        {'id': 'track_3', 'title': 'Blinding Lights', 'votes': 3},
      ];

      // Sort queue descending by votes
      queue.sort((a, b) => (b['votes'] as int).compareTo(a['votes'] as int));

      expect(queue[0]['title'], equals('Blinding Lights'));
      expect(queue[1]['title'], equals('Yellow'));
      expect(queue[2]['title'], equals('Starboy'));
    });

    test('Paused state ignores elapsed time so all devices pause at exact spot', () {
      const hostPositionMs = 30000;
      const serverTimestampMs = 1000000;

      const currentClientTimeMs = 1005000; // 5 seconds later
      final elapsedMs = computeElapsed(false, currentClientTimeMs, serverTimestampMs);
      final targetPositionMs = hostPositionMs + elapsedMs;

      expect(targetPositionMs, equals(30000));
    });

    test('IP and Octet room code resolution regex matches correctly', () {
      final ipRegex = RegExp(r'^(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})(?::(\d+))?$');
      expect(ipRegex.hasMatch('192.168.18.251'), isTrue);
      expect(ipRegex.hasMatch('192.168.18.251:8765'), isTrue);

      final octetRegex = RegExp(r'^(?:JAM-)?(\d{1,3})$', caseSensitive: false);
      expect(octetRegex.firstMatch('JAM-251')?.group(1), equals('251'));
      expect(octetRegex.firstMatch('251')?.group(1), equals('251'));
      expect(octetRegex.firstMatch('jam-16')?.group(1), equals('16'));
    });
  });
}
