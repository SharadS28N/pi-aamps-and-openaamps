
import 'package:flutter_test/flutter_test.dart';
import 'package:open_aamps/models/listening_history.dart';
import 'package:open_aamps/models/track.dart';

Track createTestTrack() {
  return Track(
    id: 'track-1',
    title: 'Test Song',
    artist: 'Test Artist',
    artworkUrl: 'cover.png',
    streamUrl: 'song.mp3',
  );
}

void main() {
  group('ListeningSession Tests', () {
    test('creates session with default values', () {
      final session = ListeningSession(
        id: 'session-1',
        track: createTestTrack(),
      );

      expect(session.id, 'session-1');
      expect(session.track.title, 'Test Song');
      expect(session.durationPlayedSeconds, 0);
      expect(session.completedRate, 0.0);
      expect(session.wasSkippedEarly, false);
      expect(session.wasLiked, false);
      expect(session.contextSource, 'home');
    });

    test('creates session with custom values', () {
      final session = ListeningSession(
        id: 'session-2',
        track: createTestTrack(),
        playedAt: DateTime.utc(2026, 12, 1),
        durationPlayedSeconds: 180,
        completedRate: 0.85,
        wasSkippedEarly: true,
        wasLiked: true,
        contextSource: 'playlist',
      );

      expect(session.durationPlayedSeconds, 180);
      expect(session.completedRate, 0.85);
      expect(session.wasSkippedEarly, true);
      expect(session.wasLiked, true);
      expect(session.contextSource, 'playlist');
      expect(session.playedAt, DateTime.utc(2026, 12, 1));
    });

    test('converts session to JSON correctly', () {
      final session = ListeningSession(
        id: 'session-3',
        track: createTestTrack(),
        playedAt: DateTime.utc(2026, 12, 1),
        durationPlayedSeconds: 120,
        completedRate: 0.75,
        wasSkippedEarly: false,
        wasLiked: true,
        contextSource: 'search',
      );

      final json = session.toJson();

      expect(json['id'], 'session-3');
      expect(json['track']['id'], 'track-1');
      expect(json['played_at'], '2026-12-01T00:00:00.000Z');
      expect(json['duration_played_seconds'], 120);
      expect(json['completed_rate'], 0.75);
      expect(json['was_skipped_early'], false);
      expect(json['was_liked'], true);
      expect(json['context_source'], 'search');
    });

    test('creates session from JSON correctly', () {
      final session = ListeningSession.fromJson({
        'id': 'session-4',
        'track': createTestTrack().toJson(),
        'played_at': '2026-12-01T00:00:00.000Z',
        'duration_played_seconds': 200,
        'completed_rate': 0.95,
        'was_skipped_early': false,
        'was_liked': true,
        'context_source': 'album',
      });

      expect(session.id, 'session-4');
      expect(session.track.id, 'track-1');
      expect(session.track.title, 'Test Song');
      expect(session.durationPlayedSeconds, 200);
      expect(session.completedRate, 0.95);
      expect(session.wasSkippedEarly, false);
      expect(session.wasLiked, true);
      expect(session.contextSource, 'album');
    });

    test('uses fallback values for missing JSON fields', () {
      final session = ListeningSession.fromJson({
        'track': createTestTrack().toJson(),
      });

      expect(session.track.id, 'track-1');
      expect(session.durationPlayedSeconds, 0);
      expect(session.completedRate, 0.0);
      expect(session.wasSkippedEarly, false);
      expect(session.wasLiked, false);
      expect(session.contextSource, 'home');
    });

    test('supports JSON round-trip', () {
      final original = ListeningSession(
        id: 'session-5',
        track: createTestTrack(),
        playedAt: DateTime.utc(2026, 12, 5),
        durationPlayedSeconds: 240,
        completedRate: 1.0,
        wasSkippedEarly: false,
        wasLiked: true,
        contextSource: 'radio',
      );

      final restored = ListeningSession.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.track.id, original.track.id);
      expect(restored.playedAt, original.playedAt);
      expect(restored.durationPlayedSeconds, original.durationPlayedSeconds);
      expect(restored.completedRate, original.completedRate);
      expect(restored.wasSkippedEarly, original.wasSkippedEarly);
      expect(restored.wasLiked, original.wasLiked);
      expect(restored.contextSource, original.contextSource);
    });
  });
}

