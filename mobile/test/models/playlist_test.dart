import 'package:flutter_test/flutter_test.dart';
import 'package:open_aamps/models/playlist.dart';
import 'package:open_aamps/models/track.dart';

void main() {
  group('Playlist Model Tests', () {
    test('creates a playlist with required fields and default values', () {
      final playlist = Playlist(
        id: 'playlist_1',
        title: 'My Favourite Songs',
      );

      expect(playlist.id, 'playlist_1');
      expect(playlist.title, 'My Favourite Songs');
      expect(playlist.description, '');
      expect(playlist.coverUrl, '');
      expect(playlist.tracks, isEmpty);
      expect(playlist.isAiGenerated, false);
      expect(playlist.aiPrompt, '');
      expect(playlist.mood, 'General');
      expect(playlist.ownerUid, 'current_user');
      expect(playlist.isCollaborative, false);
      expect(playlist.likesCount, 0);
    });

    test('calculates track count correctly', () {
      final tracks = [
        Track(
          id: '1',
          title: 'Song One',
          artist: 'Artist One',
          artworkUrl: '',
          streamUrl: '',
        ),
        Track(
          id: '2',
          title: 'Song Two',
          artist: 'Artist Two',
          artworkUrl: '',
          streamUrl: '',
        ),
      ];

      final playlist = Playlist(
        id: 'playlist_2',
        title: 'Test Playlist',
        tracks: tracks,
      );

      expect(playlist.trackCount, 2);
    });

    test('calculates total duration correctly', () {
      final tracks = [
        Track(
          id: '1',
          title: 'Song One',
          artist: 'Artist One',
          artworkUrl: '',
          streamUrl: '',
          duration: const Duration(minutes: 3),
        ),
        Track(
          id: '2',
          title: 'Song Two',
          artist: 'Artist Two',
          artworkUrl: '',
          streamUrl: '',
          duration: const Duration(minutes: 4),
        ),
      ];

      final playlist = Playlist(
        id: 'playlist_3',
        title: 'Duration Test',
        tracks: tracks,
      );

      expect(playlist.totalDuration, const Duration(minutes: 7));
    });

    test('converts playlist to JSON correctly', () {
      final playlist = Playlist(
        id: 'playlist_4',
        title: 'JSON Test',
        description: 'Testing serialization',
        ownerUid: 'user_123',
        isCollaborative: true,
        likesCount: 25,
      );

      final json = playlist.toJson();

      expect(json['id'], 'playlist_4');
      expect(json['title'], 'JSON Test');
      expect(json['description'], 'Testing serialization');
      expect(json['owner_uid'], 'user_123');
      expect(json['is_collaborative'], true);
      expect(json['likes_count'], 25);
      expect(json['tracks'], isEmpty);
    });

    test('creates playlist from JSON correctly', () {
      final json = {
        'id': 'playlist_5',
        'title': 'Imported Playlist',
        'description': 'Imported from JSON',
        'cover_url': 'https://example.com/cover.jpg',
        'is_ai_generated': true,
        'ai_prompt': 'Relaxing music',
        'mood': 'Chill',
        'created_at': '2026-01-15T10:00:00.000',
        'owner_uid': 'user_456',
        'is_collaborative': true,
        'likes_count': 15,
        'tracks': [],
      };

      final playlist = Playlist.fromJson(json);

      expect(playlist.id, 'playlist_5');
      expect(playlist.title, 'Imported Playlist');
      expect(playlist.description, 'Imported from JSON');
      expect(playlist.coverUrl, 'https://example.com/cover.jpg');
      expect(playlist.isAiGenerated, true);
      expect(playlist.aiPrompt, 'Relaxing music');
      expect(playlist.mood, 'Chill');
      expect(playlist.ownerUid, 'user_456');
      expect(playlist.isCollaborative, true);
      expect(playlist.likesCount, 15);
      expect(playlist.createdAt, DateTime(2026, 1, 15, 10));
    });

    test('copyWith updates selected fields and preserves others', () {
      final original = Playlist(
        id: 'playlist_6',
        title: 'Original Playlist',
        description: 'Original description',
        likesCount: 10,
      );

      final updated = original.copyWith(
        title: 'Updated Playlist',
        likesCount: 20,
      );

      expect(updated.title, 'Updated Playlist');
      expect(updated.likesCount, 20);
      expect(updated.id, original.id);
      expect(updated.description, original.description);
    });

    test('JSON round-trip preserves playlist data', () {
      final original = Playlist(
        id: 'playlist_7',
        title: 'Round Trip Playlist',
        description: 'Testing JSON round trip',
        mood: 'Happy',
        ownerUid: 'user_789',
        likesCount: 30,
      );

      final restored = Playlist.fromJson(original.toJson());

      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.description, original.description);
      expect(restored.mood, original.mood);
      expect(restored.ownerUid, original.ownerUid);
      expect(restored.likesCount, original.likesCount);
    });
  });
  test('fromJson handles invalid field types safely', () {
    final playlist = Playlist.fromJson({
      'id': 123,
      'title': 456,
      'description': false,
      'cover_url': null,
      'is_ai_generated': 'yes',
      'ai_prompt': 123,
      'mood': false,
      'owner_uid': 123,
      'is_collaborative': 'true',
      'likes_count': 'invalid',
      'tracks': 'invalid',
    });

    expect(playlist.title, 'Untitled Playlist');
    expect(playlist.description, '');
    expect(playlist.coverUrl, '');
    expect(playlist.isAiGenerated, false);
    expect(playlist.aiPrompt, '');
    expect(playlist.mood, 'General');
    expect(playlist.ownerUid, 'current_user');
    expect(playlist.isCollaborative, false);
    expect(playlist.likesCount, 0);
    expect(playlist.tracks, isEmpty);
  });

  test('fromJson parses likesCount from a numeric string', () {
    final playlist = Playlist.fromJson({
      'id': '1',
      'title': 'Test',
      'likes_count': '25',
    });

    expect(playlist.likesCount, 25);
  });

  test('fromJson skips invalid track entries', () {
    final playlist = Playlist.fromJson({
      'id': '1',
      'title': 'Test',
      'tracks': [
        'invalid track',
        123,
        {'id': 'track-1', 'title': 'Valid Track'},
      ],
    });

    expect(playlist.tracks.length, 1);
  });
}

