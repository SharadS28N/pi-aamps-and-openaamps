
import 'package:flutter_test/flutter_test.dart';
import 'package:open_aamps/models/jam_session.dart';
import 'package:open_aamps/models/track.dart';

Track createTestTrack() {
  return Track(
    id: 'track-1',
    title: 'Test Song',
    artist: 'Test Artist',
    artworkUrl: 'https://example.com/art.jpg',
    streamUrl: 'https://example.com/audio.mp3',
  );
}

void main() {
  group('JamMember Tests', () {
    test('creates member with default values', () {
      final member = JamMember(
        uid: 'user-1',
        displayName: 'Deeparshan',
      );

      expect(member.uid, 'user-1');
      expect(member.displayName, 'Deeparshan');
      expect(member.avatarUrl, '');
      expect(member.isHost, false);
      expect(member.isDj, false);
    });

    test('converts member to JSON and back', () {
      final member = JamMember(
        uid: 'user-1',
        displayName: 'Alex',
        avatarUrl: 'avatar.png',
        isHost: true,
        isDj: true,
        joinedAt: DateTime.utc(2026, 12, 1),
      );

      final restored = JamMember.fromJson(member.toJson());

      expect(restored.uid, member.uid);
      expect(restored.displayName, member.displayName);
      expect(restored.avatarUrl, member.avatarUrl);
      expect(restored.isHost, true);
      expect(restored.isDj, true);
      expect(restored.joinedAt, member.joinedAt);
    });

    test('uses fallback values for missing JSON fields', () {
      final member = JamMember.fromJson({});

      expect(member.uid, 'guest');
      expect(member.displayName, 'Jammer');
      expect(member.avatarUrl, '');
      expect(member.isHost, false);
      expect(member.isDj, false);
    });
  });

  group('JamQueueItem Tests', () {
    test('creates queue item with default values', () {
      final item = JamQueueItem(
        id: 'queue-1',
        track: createTestTrack(),
        addedByUid: 'user-1',
        addedByName: 'Alex',
      );

      expect(item.id, 'queue-1');
      expect(item.votes, 1);
      expect(item.voterUids, isEmpty);
    });

    test('copyWith updates selected fields', () {
      final item = JamQueueItem(
        id: 'queue-1',
        track: createTestTrack(),
        addedByUid: 'user-1',
        addedByName: 'Alex',
      );

      final updated = item.copyWith(
        votes: 5,
        addedByName: 'Sam',
        voterUids: ['user-2', 'user-3'],
      );

      expect(updated.votes, 5);
      expect(updated.addedByName, 'Sam');
      expect(updated.voterUids, ['user-2', 'user-3']);
      expect(updated.id, item.id);
      expect(updated.track.id, item.track.id);
    });

    test('converts queue item to JSON and back', () {
      final item = JamQueueItem(
        id: 'queue-1',
        track: createTestTrack(),
        addedByUid: 'user-1',
        addedByName: 'Alex',
        votes: 4,
        voterUids: ['user-1', 'user-2'],
        addedAt: DateTime.utc(2026, 12, 1),
      );

      final restored = JamQueueItem.fromJson(item.toJson());

      expect(restored.id, item.id);
      expect(restored.track.id, item.track.id);
      expect(restored.addedByUid, item.addedByUid);
      expect(restored.addedByName, item.addedByName);
      expect(restored.votes, 4);
      expect(restored.voterUids, ['user-1', 'user-2']);
      expect(restored.addedAt, item.addedAt);
    });
  });

  group('JamRoom Tests', () {
    test('creates room with default values', () {
      final room = JamRoom(
        roomId: 'room-1',
        roomCode: 'JAM492',
        roomName: 'Friday Night Jam',
        hostUid: 'host-1',
        hostName: 'Alex',
      );

      expect(room.roomId, 'room-1');
      expect(room.roomCode, 'JAM492');
      expect(room.currentTrack, isNull);
      expect(room.currentPositionMs, 0);
      expect(room.isPlaying, false);
      expect(room.queue, isEmpty);
      expect(room.members, isEmpty);
    });

    test('converts room and nested objects to JSON and back', () {
      final room = JamRoom(
        roomId: 'room-1',
        roomCode: 'JAM492',
        roomName: 'Friday Night Jam',
        hostUid: 'host-1',
        hostName: 'Alex',
        currentTrack: createTestTrack(),
        currentPositionMs: 45000,
        isPlaying: true,
        queue: [
          JamQueueItem(
            id: 'queue-1',
            track: createTestTrack(),
            addedByUid: 'user-1',
            addedByName: 'Sam',
            votes: 3,
          ),
        ],
        members: [
          JamMember(
            uid: 'user-1',
            displayName: 'Sam',
            isDj: true,
          ),
        ],
        updatedAt: DateTime.utc(2026, 12, 1),
      );

      final restored = JamRoom.fromJson(room.toJson());

      expect(restored.roomId, room.roomId);
      expect(restored.roomCode, room.roomCode);
      expect(restored.roomName, room.roomName);
      expect(restored.hostUid, room.hostUid);
      expect(restored.currentTrack?.id, room.currentTrack?.id);
      expect(restored.currentPositionMs, 45000);
      expect(restored.isPlaying, true);
      expect(restored.queue.length, 1);
      expect(restored.queue.first.votes, 3);
      expect(restored.members.length, 1);
      expect(restored.members.first.displayName, 'Sam');
      expect(restored.updatedAt, room.updatedAt);
    });

    test('handles room without current track', () {
      final room = JamRoom(
        roomId: 'room-1',
        roomCode: 'JAM492',
        roomName: 'Test Room',
        hostUid: 'host-1',
        hostName: 'Alex',
      );

      final restored = JamRoom.fromJson(room.toJson());

      expect(restored.currentTrack, isNull);
    });
  });
}

