
import 'package:flutter_test/flutter_test.dart';
import 'package:open_aamps/models/playback_source.dart';

void main() {
  group('PlaybackSource Tests', () {
    test('creates source with default values', () {
      final source = PlaybackSource(
        uri: Uri.parse('https://example.com/song.opus'),
      );

      expect(source.mimeType, 'audio/webm; codecs=opus');
      expect(source.codec, 'OPUS');
      expect(source.bitrate, 160000);
      expect(source.sampleRate, 48000);
      expect(source.channelCount, 2);
      expect(source.duration, Duration.zero);
      expect(source.headers, isEmpty);
      expect(source.isSeekable, true);
      expect(source.isLive, false);
      expect(source.expiresAt, isNull);
      expect(source.providerId, 'default');
    });

    test('creates source with custom values', () {
      final source = PlaybackSource(
        uri: Uri.parse('https://example.com/song.flac'),
        mimeType: 'audio/flac',
        codec: 'FLAC',
        bitrate: 900000,
        sampleRate: 96000,
        channelCount: 2,
        duration: const Duration(minutes: 4),
        headers: {'Authorization': 'Bearer test'},
        isSeekable: false,
        isLive: true,
        providerId: 'test-provider',
      );

      expect(source.mimeType, 'audio/flac');
      expect(source.codec, 'FLAC');
      expect(source.bitrate, 900000);
      expect(source.sampleRate, 96000);
      expect(source.channelCount, 2);
      expect(source.duration, const Duration(minutes: 4));
      expect(source.headers['Authorization'], 'Bearer test');
      expect(source.isSeekable, false);
      expect(source.isLive, true);
      expect(source.providerId, 'test-provider');
    });

    test('is not expired when expiresAt is null', () {
      final source = PlaybackSource(
        uri: Uri.parse('https://example.com/song.mp3'),
      );

      expect(source.isExpired, false);
    });

    test('is expired when expiration date is in the past', () {
      final source = PlaybackSource(
        uri: Uri.parse('https://example.com/song.mp3'),
        expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
      );

      expect(source.isExpired, true);
    });

    test('is not expired when expiration date is in the future', () {
      final source = PlaybackSource(
        uri: Uri.parse('https://example.com/song.mp3'),
        expiresAt: DateTime.now().add(const Duration(hours: 1)),
      );

      expect(source.isExpired, false);
    });

    test('returns lossless quality descriptor for FLAC', () {
      final source = PlaybackSource(
        uri: Uri.parse('https://example.com/song.flac'),
        codec: 'FLAC',
        bitrate: 900000,
      );

      expect(source.qualityDescriptor, 'Lossless 24-bit');
    });

    test('returns very high quality for bitrate of 256kbps or higher', () {
      final source = PlaybackSource(
        uri: Uri.parse('https://example.com/song.mp3'),
        codec: 'MP3',
        bitrate: 320000,
      );

      expect(source.qualityDescriptor, 'Very High (320kbps)');
    });

    test('returns high quality for bitrate of 160kbps or higher', () {
      final source = PlaybackSource(
        uri: Uri.parse('https://example.com/song.opus'),
        bitrate: 160000,
      );

      expect(source.qualityDescriptor, 'High (160kbps)');
    });

    test('returns standard quality for bitrate below 160kbps', () {
      final source = PlaybackSource(
        uri: Uri.parse('https://example.com/song.mp3'),
        codec: 'MP3',
        bitrate: 128000,
      );

      expect(source.qualityDescriptor, 'Standard (128kbps)');
    });
  });
}

