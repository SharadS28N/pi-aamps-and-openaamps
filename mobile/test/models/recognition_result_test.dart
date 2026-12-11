
import 'package:flutter_test/flutter_test.dart';
import 'package:open_aamps/models/recognition_result.dart';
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
  group('RecognitionSourceType Tests', () {
    test('contains expected source types', () {
      expect(RecognitionSourceType.values, [
        RecognitionSourceType.microphone,
        RecognitionSourceType.audioFile,
        RecognitionSourceType.systemAudio,
      ]);
    });
  });

  group('RecognitionMethod Tests', () {
    test('contains expected recognition methods', () {
      expect(RecognitionMethod.values, [
        RecognitionMethod.hummingMelody,
        RecognitionMethod.voiceSpeech,
        RecognitionMethod.acousticFingerprint,
      ]);
    });
  });

  group('MelodicContour Tests', () {
    test('creates contour with default values', () {
      final contour = MelodicContour(
        pitchFrequencies: [440.0, 493.88, 523.25],
        intervals: [2, 1],
        parsonCode: 'UUD',
      );

      expect(contour.pitchFrequencies, [440.0, 493.88, 523.25]);
      expect(contour.intervals, [2, 1]);
      expect(contour.parsonCode, 'UUD');
      expect(contour.estimatedBpm, 120.0);
      expect(contour.meanEnergy, 0.5);
    });

    test('converts contour to JSON', () {
      final contour = MelodicContour(
        pitchFrequencies: [440.0, 523.25],
        intervals: [3],
        parsonCode: 'U',
        estimatedBpm: 100.0,
        meanEnergy: 0.8,
      );

      final json = contour.toJson();

      expect(json['pitchFrequencies'], [440.0, 523.25]);
      expect(json['intervals'], [3]);
      expect(json['parsonCode'], 'U');
      expect(json['estimatedBpm'], 100.0);
      expect(json['meanEnergy'], 0.8);
    });
  });

  group('AcousticFingerprint Tests', () {
    test('creates fingerprint with default signal-to-noise ratio', () {
      final fingerprint = AcousticFingerprint(
        hash: 'abc123',
        peakFrequencies: [440, 880, 1320],
        durationSeconds: 30.0,
      );

      expect(fingerprint.hash, 'abc123');
      expect(fingerprint.peakFrequencies, [440, 880, 1320]);
      expect(fingerprint.durationSeconds, 30.0);
      expect(fingerprint.signalToNoiseRatio, 18.5);
    });

    test('converts fingerprint to JSON', () {
      final fingerprint = AcousticFingerprint(
        hash: 'xyz789',
        peakFrequencies: [500, 1000],
        durationSeconds: 45.5,
        signalToNoiseRatio: 22.0,
      );

      final json = fingerprint.toJson();

      expect(json['hash'], 'xyz789');
      expect(json['peakFrequencies'], [500, 1000]);
      expect(json['durationSeconds'], 45.5);
      expect(json['signalToNoiseRatio'], 22.0);
    });
  });

  group('RecognitionResult Tests', () {
    test('creates result with default values', () {
      final result = RecognitionResult(
        track: createTestTrack(),
        confidence: 0.9,
        method: RecognitionMethod.hummingMelody,
      );

      expect(result.track.id, 'track-1');
      expect(result.confidence, 0.9);
      expect(result.method, RecognitionMethod.hummingMelody);
      expect(result.sourceType, RecognitionSourceType.microphone);
      expect(result.providerName, 'OpenAAMPS Acoustic Core');
      expect(result.matchedAtOffset, isNull);
      expect(result.contour, isNull);
      expect(result.fingerprint, isNull);
      expect(result.recognizedTranscript, isNull);
      expect(result.metadata, isEmpty);
    });

    test('creates result with custom values', () {
      final contour = MelodicContour(
        pitchFrequencies: [440.0],
        intervals: [],
        parsonCode: 'S',
      );

      final fingerprint = AcousticFingerprint(
        hash: 'hash123',
        peakFrequencies: [440],
        durationSeconds: 10.0,
      );

      final result = RecognitionResult(
        track: createTestTrack(),
        confidence: 0.85,
        method: RecognitionMethod.acousticFingerprint,
        sourceType: RecognitionSourceType.audioFile,
        matchedAtOffset: const Duration(seconds: 12),
        providerName: 'Test Provider',
        contour: contour,
        fingerprint: fingerprint,
        recognizedTranscript: 'Test transcript',
        metadata: {'language': 'English'},
      );

      expect(result.sourceType, RecognitionSourceType.audioFile);
      expect(result.matchedAtOffset, const Duration(seconds: 12));
      expect(result.providerName, 'Test Provider');
      expect(result.contour, same(contour));
      expect(result.fingerprint, same(fingerprint));
      expect(result.recognizedTranscript, 'Test transcript');
      expect(result.metadata['language'], 'English');
    });

    test('formats confidence percentage correctly', () {
      final result = RecognitionResult(
        track: createTestTrack(),
        confidence: 0.876,
        method: RecognitionMethod.voiceSpeech,
      );

      expect(result.confidencePercentage, '88%');
    });

    test('identifies high confidence results', () {
      final result = RecognitionResult(
        track: createTestTrack(),
        confidence: 0.75,
        method: RecognitionMethod.hummingMelody,
      );

      expect(result.isHighConfidence, true);
    });

    test('identifies low confidence results', () {
      final result = RecognitionResult(
        track: createTestTrack(),
        confidence: 0.74,
        method: RecognitionMethod.hummingMelody,
      );

      expect(result.isHighConfidence, false);
    });
  });
}


