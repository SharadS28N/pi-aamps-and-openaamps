
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:open_aamps/models/track.dart';
import 'package:open_aamps/services/audio_player_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AudioPlayerService audioService;

  Track createTrack(String id) {
    return Track(
      id: id,
      title: 'Track $id',
      artist: 'Test Artist',
      artworkUrl: '',
      streamUrl: '',
    );
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    audioService = AudioPlayerService();
    audioService.clearQueue();
  });

  group('AudioPlayerService queue reordering', () {
    test('moves a track to a new position', () {
      audioService.setQueue(
        [createTrack('1'), createTrack('2'), createTrack('3')],
        autoPlay: false,
      );

      audioService.reorderQueue(0, 3);

      expect(
        audioService.queue.map((track) => track.id).toList(),
        ['2', '3', '1'],
      );
    });

    test('does not modify queue when old index is invalid', () {
      audioService.setQueue(
        [createTrack('1'), createTrack('2')],
        autoPlay: false,
      );

      audioService.reorderQueue(-1, 1);

      expect(
        audioService.queue.map((track) => track.id).toList(),
        ['1', '2'],
      );
    });

    test('does not modify queue when new index is invalid', () {
      audioService.setQueue(
        [createTrack('1'), createTrack('2')],
        autoPlay: false,
      );

      audioService.reorderQueue(0, 5);

      expect(
        audioService.queue.map((track) => track.id).toList(),
        ['1', '2'],
      );
    });

    test('preserves the current track when another track moves', () {
      audioService.setQueue(
        [createTrack('1'), createTrack('2'), createTrack('3')],
        startIndex: 1,
        autoPlay: false,
      );

      audioService.reorderQueue(0, 3);

      expect(audioService.queueIndex, 0);
      expect(audioService.queue[audioService.queueIndex].id, '2');
    });
  });
}

