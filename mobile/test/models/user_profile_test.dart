
import 'package:flutter_test/flutter_test.dart';
import 'package:open_aamps/models/user_profile.dart';

void main() {
  group('AcousticTasteVector Tests', () {
    test('creates vector with default values', () {
      const vector = AcousticTasteVector();

      expect(vector.energy, 0.65);
      expect(vector.valence, 0.60);
      expect(vector.danceability, 0.62);
      expect(vector.acousticness, 0.35);
      expect(vector.tempo, 118.0);
    });

    test('converts vector to JSON and back', () {
      const original = AcousticTasteVector(
        energy: 0.8,
        valence: 0.7,
        danceability: 0.9,
        acousticness: 0.2,
        tempo: 140.0,
      );

      final restored = AcousticTasteVector.fromJson(original.toJson());

      expect(restored.energy, original.energy);
      expect(restored.valence, original.valence);
      expect(restored.danceability, original.danceability);
      expect(restored.acousticness, original.acousticness);
      expect(restored.tempo, original.tempo);
    });

    test('uses default values for missing JSON fields', () {
      final vector = AcousticTasteVector.fromJson({});

      expect(vector.energy, 0.65);
      expect(vector.valence, 0.60);
      expect(vector.danceability, 0.62);
      expect(vector.acousticness, 0.35);
      expect(vector.tempo, 118.0);
    });
  });

  group('UserProfile Tests', () {
    test('creates profile with default values', () {
      final profile = UserProfile(
        uid: 'user-1',
        email: 'user@example.com',
        displayName: 'Alex',
      );

      expect(profile.uid, 'user-1');
      expect(profile.email, 'user@example.com');
      expect(profile.displayName, 'Alex');
      expect(profile.photoUrl, '');
      expect(profile.preferredGenres, ['Rock', 'Pop', 'Indie', 'Lo-Fi']);
      expect(profile.topArtists, ['Coldplay', 'Queen', 'The Weeknd']);
      expect(profile.totalListeningTimeSeconds, 0);
      expect(profile.totalTracksPlayed, 0);
      expect(profile.isGuest, false);
    });

    test('creates default guest profile', () {
      final profile = UserProfile.defaultProfile(
        uid: 'guest-1',
        name: 'Music Fan',
      );

      expect(profile.uid, 'guest-1');
      expect(profile.email, 'user@openaamps.ai');
      expect(profile.displayName, 'Music Fan');
      expect(profile.isGuest, true);
      expect(profile.totalListeningTimeSeconds, 4320);
      expect(profile.totalTracksPlayed, 18);
      expect(profile.preferredGenres, contains('Synthwave'));
      expect(profile.topArtists, contains('Dua Lipa'));
      expect(profile.photoUrl, contains('Music%20Fan'));
    });

    test('detects linked music services correctly', () {
      final profile = UserProfile(
        uid: 'user-1',
        email: 'user@example.com',
        displayName: 'Alex',
        linkedServices: {
          'youtube_music': true,
          'spotify': false,
        },
      );

      expect(profile.isYouTubeMusicSynced, true);
      expect(profile.isSpotifySynced, false);
    });

    test('converts profile to JSON and back', () {
      final original = UserProfile(
        uid: 'user-2',
        email: 'alex@example.com',
        displayName: 'Alex',
        photoUrl: 'avatar.png',
        preferredGenres: ['Rock', 'Jazz'],
        topArtists: ['Queen', 'Coldplay'],
        totalListeningTimeSeconds: 5000,
        totalTracksPlayed: 100,
        tasteVector: const AcousticTasteVector(
          energy: 0.9,
          valence: 0.8,
          danceability: 0.7,
          acousticness: 0.3,
          tempo: 130,
        ),
        createdAt: DateTime.utc(2026, 12, 1),
        linkedServices: {
          'youtube_music': false,
          'spotify': true,
        },
        isGuest: true,
      );

      final restored = UserProfile.fromJson(original.toJson());

      expect(restored.uid, original.uid);
      expect(restored.email, original.email);
      expect(restored.displayName, original.displayName);
      expect(restored.photoUrl, original.photoUrl);
      expect(restored.preferredGenres, original.preferredGenres);
      expect(restored.topArtists, original.topArtists);
      expect(restored.totalListeningTimeSeconds, 5000);
      expect(restored.totalTracksPlayed, 100);
      expect(restored.tasteVector.energy, 0.9);
      expect(restored.tasteVector.tempo, 130);
      expect(restored.createdAt, original.createdAt);
      expect(restored.isYouTubeMusicSynced, false);
      expect(restored.isSpotifySynced, true);
      expect(restored.isGuest, true);
    });

    test('uses fallback values for missing JSON fields', () {
      final profile = UserProfile.fromJson({});

      expect(profile.uid, 'guest');
      expect(profile.email, '');
      expect(profile.displayName, 'Music Enthusiast');
      expect(profile.photoUrl, '');
      expect(profile.preferredGenres, ['Rock', 'Pop']);
      expect(profile.topArtists, ['Coldplay']);
      expect(profile.totalListeningTimeSeconds, 0);
      expect(profile.totalTracksPlayed, 0);
      expect(profile.isGuest, false);
      expect(profile.isYouTubeMusicSynced, true);
      expect(profile.isSpotifySynced, false);
    });

    test('copyWith updates selected properties', () {
      final original = UserProfile(
        uid: 'user-1',
        email: 'old@example.com',
        displayName: 'Alex',
      );

      final updated = original.copyWith(
        displayName: 'Jordan',
        email: 'jordan@example.com',
        totalTracksPlayed: 50,
        isGuest: true,
      );

      expect(updated.displayName, 'Jordan');
      expect(updated.email, 'jordan@example.com');
      expect(updated.totalTracksPlayed, 50);
      expect(updated.isGuest, true);

      expect(updated.uid, original.uid);
      expect(updated.photoUrl, original.photoUrl);
    });

    test('copyWith preserves original profile', () {
      final original = UserProfile(
        uid: 'user-1',
        email: 'user@example.com',
        displayName: 'Alex',
      );

      final updated = original.copyWith(displayName: 'Sam');

      expect(original.displayName, 'Alex');
      expect(updated.displayName, 'Sam');
    });
  });
}

