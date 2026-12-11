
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
  });
}
