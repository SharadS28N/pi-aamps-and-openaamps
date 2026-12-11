
import 'package:flutter_test/flutter_test.dart';
import 'package:open_aamps/models/track.dart';

void main() {
  group('Track Model Tests', () {
    test('creates a Track with the required fields', () {
      final track = Track(
        id: 'track_1',
        title: 'Test Song',
        artist: 'Test Artist',
        artworkUrl: 'https://example.com/art.jpg',
        streamUrl: 'https://example.com/audio.mp3',
      );

      expect(track.id, 'track_1');
      expect(track.title, 'Test Song');
      expect(track.artist, 'Test Artist');
      expect(track.artworkUrl, 'https://example.com/art.jpg');
      expect(track.streamUrl, 'https://example.com/audio.mp3');
    });

    test('uses the expected default values', () {
      final track = Track(
        id: 'track_2',
        title: 'Default Song',
        artist: 'Default Artist',
        artworkUrl: '',
        streamUrl: '',
      );

      expect(track.album, 'Single');
      expect(track.duration, Duration.zero);
      expect(track.codec, 'OPUS');
      expect(track.isDownloaded, false);
      expect(track.isLocal, false);
      expect(track.loudnessGain, 0.0);
    });

    test('converts Track to JSON and back', () {
      final original = Track(
        id: 'track_3',
        title: 'JSON Song',
        artist: 'JSON Artist',
        artworkUrl: 'artwork.jpg',
        streamUrl: 'audio.mp3',
        album: 'Test Album',
        duration: const Duration(seconds: 180),
        genre: 'Rock',
      );

      final json = original.toJson();
      final restored = Track.fromJson(json);

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.artist, original.artist);
      expect(restored.album, original.album);
      expect(restored.duration, original.duration);
      expect(restored.artworkUrl, original.artworkUrl);
      expect(restored.streamUrl, original.streamUrl);
      expect(restored.genre, original.genre);
    });

    test('copyWith updates selected fields', () {
      final original = Track(
        id: 'track_4',
        title: 'Original Song',
        artist: 'Original Artist',
        artworkUrl: '',
        streamUrl: '',
      );

      final updated = original.copyWith(
        title: 'Updated Song',
        artist: 'Updated Artist',
      );

      expect(updated.title, 'Updated Song');
      expect(updated.artist, 'Updated Artist');
      expect(updated.id, original.id);
      expect(updated.artworkUrl, original.artworkUrl);
    });

    test('uses fallback values when JSON fields are missing', () {
      final track = Track.fromJson({});

      expect(track.title, 'Unknown Track');
      expect(track.artist, 'Unknown Artist');
      expect(track.album, 'YouTube Stream');
      expect(track.artworkUrl, '');
      expect(track.streamUrl, '');
      expect(track.duration, Duration.zero);
      expect(track.codec, 'OPUS');
      expect(track.isDownloaded, false);
      expect(track.isLocal, false);
    });

    test('supports alternative JSON field names', () {
      final track = Track.fromJson({
        'youtube_id': 'youtube_123',
        'name': 'Alternative Song',
        'uploader': 'Alternative Artist',
        'thumbnail': 'thumbnail.jpg',
        'url': 'stream.mp3',
        'duration_seconds': 200,
      });

      expect(track.id, 'youtube_123');
      expect(track.title, 'Alternative Song');
      expect(track.artist, 'Alternative Artist');
      expect(track.artworkUrl, 'thumbnail.jpg');
      expect(track.streamUrl, 'stream.mp3');
      expect(track.duration, const Duration(seconds: 200));
    });

    test('converts integer and decimal JSON values to doubles', () {
      final track = Track.fromJson({
        'id': 'numeric_1',
        'title': 'Numeric Song',
        'artist': 'Test Artist',
        'artwork_url': '',
        'stream_url': '',
        'energy': 1,
        'valence': 0.75,
        'loudness_gain': 2,
        'ai_score': 0.85,
      });

      expect(track.energy, 1.0);
      expect(track.valence, 0.75);
      expect(track.loudnessGain, 2.0);
      expect(track.aiRecommendationScore, 0.85);
    });

    test('copyWith clears nullable fields when clear flags are enabled', () {
      final original = Track(
        id: 'track_5',
        title: 'Nullable Song',
        artist: 'Test Artist',
        artworkUrl: '',
        streamUrl: '',
        localPath: '/music/song.mp3',
        spotifyUri: 'spotify:track:123',
        syncedLyrics: ['First line'],
        romajiLyrics: ['Romaji line'],
        translatedLyrics: ['Translated line'],
        canvasUrl: 'https://example.com/canvas.mp4',
      );

      final updated = original.copyWith(
        clearLocalPath: true,
        clearSpotifyUri: true,
        clearSyncedLyrics: true,
        clearRomajiLyrics: true,
        clearTranslatedLyrics: true,
        clearCanvasUrl: true,
      );

      expect(updated.localPath, isNull);
      expect(updated.spotifyUri, isNull);
      expect(updated.syncedLyrics, isNull);
      expect(updated.romajiLyrics, isNull);
      expect(updated.translatedLyrics, isNull);
      expect(updated.canvasUrl, isNull);
    });

  });
}

