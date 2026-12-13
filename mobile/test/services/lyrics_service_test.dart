import 'package:flutter_test/flutter_test.dart';
import 'package:open_aamps/services/lyrics_service.dart';

void main() {
  group('LyricsService parseLrc', () {
    final service = LyricsService.instance;

    test('parses normal timestamped lyrics', () {
      final result = service.parseLrc(
        '[00:01.00]Hello there\n'
        '[00:03.50]How are you?',
      );

      expect(result.length, 2);
      expect(result[0].timestamp, const Duration(seconds: 1));
      expect(result[0].text, 'Hello there');
      expect(result[1].timestamp, const Duration(milliseconds: 3500));
      expect(result[1].text, 'How are you?');
    });

    test('parses timestamps with different millisecond precision', () {
      final result = service.parseLrc(
        '[00:01.25]First line\n'
        '[00:02.125]Second line',
      );

      expect(result[0].timestamp, const Duration(milliseconds: 1250));
      expect(result[1].timestamp, const Duration(milliseconds: 2125));
    });

    test('parses enhanced word-level timestamps', () {
      final result = service.parseLrc(
        '[00:01.00]<00:01.10>Hello <00:01.50>world',
      );

      expect(result.length, 1);
      expect(result[0].text, 'Hello world');
      expect(result[0].words.length, 2);
      expect(result[0].words[0].word.trim(), 'Hello');
      expect(result[0].words[0].offset, const Duration(milliseconds: 1100));
      expect(result[0].words[1].word.trim(), 'world');
      expect(result[0].words[1].offset, const Duration(milliseconds: 1500));
    });

    test('attaches a translation from the following translation line', () {
      final result = service.parseLrc(
        '[00:01.00]Hello\n'
        '[tr]Hola',
      );

      expect(result.length, 1);
      expect(result[0].text, 'Hello');
      expect(result[0].translation, 'Hola');
    });

    test('ignores malformed lines and sorts valid lines by timestamp', () {
      final result = service.parseLrc(
        'This is not a lyric line\n'
        '[00:03.00]Third\n'
        '[invalid]Bad timestamp\n'
        '[00:01.00]First\n'
        '[00:02.00]Second',
      );

      expect(result.length, 3);
      expect(result.map((line) => line.text).toList(), [
        'First',
        'Second',
        'Third',
      ]);
    });

    test('generates word tokens for ordinary lyric lines', () {
      final result = service.parseLrc('[00:02.00]one two three');

      expect(result.length, 1);
      expect(result[0].words.length, 3);
      expect(result[0].words.map((word) => word.word.trim()).toList(), [
        'one',
        'two',
        'three',
      ]);
    });

    test('returns an empty list for empty input', () {
      expect(service.parseLrc(''), isEmpty);
    });
  });
}
