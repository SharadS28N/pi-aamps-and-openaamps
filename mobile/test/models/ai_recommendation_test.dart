
import 'package:flutter_test/flutter_test.dart';
import 'package:open_aamps/models/ai_recommendation.dart';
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
  group('MoodCategory Tests', () {
    test('contains all six default moods', () {
      expect(MoodCategory.defaultMoods.length, 6);

      expect(
        MoodCategory.defaultMoods.map((mood) => mood.id).toList(),
        ['energize', 'relax', 'focus', 'party', 'melancholy', 'workout'],
      );
    });

    test('energize mood has correct properties', () {
      final mood = MoodCategory.defaultMoods.firstWhere(
            (mood) => mood.id == 'energize',
      );

      expect(mood.title, 'Energize');
      expect(mood.targetEnergy, 0.90);
      expect(mood.targetValence, 0.82);
      expect(mood.targetAcousticness, 0.15);
      expect(mood.targetTempo, 130.0);
      expect(mood.gradientColors.length, 2);
    });

    test('relax mood has lower energy and higher acousticness', () {
      final mood = MoodCategory.defaultMoods.firstWhere(
            (mood) => mood.id == 'relax',
      );

      expect(mood.title, 'Relax');
      expect(mood.targetEnergy, 0.28);
      expect(mood.targetAcousticness, 0.75);
      expect(mood.targetTempo, 85.0);
    });

    test('party mood has three gradient colors', () {
      final mood = MoodCategory.defaultMoods.firstWhere(
            (mood) => mood.id == 'party',
      );

      expect(mood.gradientColors.length, 3);
      expect(mood.targetEnergy, 0.95);
      expect(mood.targetValence, 0.90);
      expect(mood.targetTempo, 128.0);
    });

    test('workout mood has the highest target energy', () {
      final mood = MoodCategory.defaultMoods.firstWhere(
            (mood) => mood.id == 'workout',
      );

      expect(mood.targetEnergy, 0.96);
      expect(mood.targetTempo, 142.0);
    });

    test('focus and melancholy moods exist', () {
      final focus = MoodCategory.defaultMoods.firstWhere(
            (mood) => mood.id == 'focus',
      );

      final melancholy = MoodCategory.defaultMoods.firstWhere(
            (mood) => mood.id == 'melancholy',
      );

      expect(focus.targetAcousticness, 0.80);
      expect(melancholy.targetValence, 0.20);
      expect(melancholy.gradientColors.length, 2);
    });
  });

  group('AiRecommendationResult Tests', () {
    test('creates recommendation with default values', () {
      final result = AiRecommendationResult(
        track: createTestTrack(),
        matchPercentage: 95.0,
        primaryReason: 'Matches your listening taste',
      );

      expect(result.track.id, 'track-1');
      expect(result.matchPercentage, 95.0);
      expect(result.primaryReason, 'Matches your listening taste');
      expect(result.detailedReasons, isEmpty);
      expect(result.targetMood, 'Personalized');
      expect(result.acousticMatches, isEmpty);
    });

    test('creates recommendation with custom values', () {
      final result = AiRecommendationResult(
        track: createTestTrack(),
        matchPercentage: 88.5,
        primaryReason: 'Similar to your favorite songs',
        detailedReasons: [
          'Matches your preferred energy',
          'Similar tempo',
        ],
        targetMood: 'Workout',
        acousticMatches: {
          'energy': 0.95,
          'valence': 0.88,
          'tempo': 0.92,
        },
      );

      expect(result.matchPercentage, 88.5);
      expect(result.detailedReasons.length, 2);
      expect(result.detailedReasons.first, 'Matches your preferred energy');
      expect(result.targetMood, 'Workout');
      expect(result.acousticMatches['energy'], 0.95);
      expect(result.acousticMatches['tempo'], 0.92);
    });

    test('preserves the recommended track', () {
      final track = createTestTrack();

      final result = AiRecommendationResult(
        track: track,
        matchPercentage: 90.0,
        primaryReason: 'Recommended for you',
      );

      expect(result.track, same(track));
      expect(result.track.title, 'Test Song');
      expect(result.track.artist, 'Test Artist');
    });
  });
}

