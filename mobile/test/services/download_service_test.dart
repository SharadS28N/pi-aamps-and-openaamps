import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:open_aamps/models/track.dart';
import 'package:open_aamps/services/download_service.dart';
import 'package:open_aamps/services/youtube_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDirectory;
  late DownloadService downloadService;
  late Track track;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    tempDirectory = await Directory.systemTemp.createTemp(
      'download_service_test_',
    );

    track = Track(
      id: 'test-track',
      title: 'Test Song',
      artist: 'Test Artist',
      artworkUrl: '',
      streamUrl: 'https://test.example/audio',
    );

    downloadService = DownloadService(
      httpClientFactory: () => _FakeHttpClient(),
      documentsDirectoryProvider: () async => tempDirectory,
      loadSavedDownloads: false,
    );
  });

  tearDown(() async {
    downloadService.dispose();

    if (await tempDirectory.exists()) {
      await tempDirectory.delete(recursive: true);
    }
  });

  group('DownloadService Tests', () {
    test('successfully downloads and saves a track', () async {
      await downloadService.downloadTrack(track, YoutubeService());

      expect(downloadService.isDownloaded(track.id), true);
      expect(downloadService.downloadedTracks.length, 1);

      final downloadedTrack = downloadService.downloadedTracks.first;

      expect(downloadedTrack.isDownloaded, true);
      expect(downloadedTrack.isLocal, true);
      expect(downloadedTrack.localPath, isNotNull);
      expect(File(downloadedTrack.localPath!).existsSync(), true);
      expect(File(downloadedTrack.localPath!).lengthSync(), 12000);
      expect(downloadService.isDownloading(track.id), false);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('saved_downloaded_tracks'), isNotEmpty);
    });

    test(
      'does not save a track when the server returns an HTTP error',
      () async {
        final errorTrack = track.copyWith(
          streamUrl: 'https://test.example/error',
        );

        await downloadService.downloadTrack(errorTrack, YoutubeService());

        expect(downloadService.isDownloaded(errorTrack.id), false);
        expect(downloadService.downloadedTracks, isEmpty);
        expect(downloadService.isDownloading(errorTrack.id), false);
      },
    );

    test('rejects downloaded files smaller than 10 KB', () async {
      final smallTrack = track.copyWith(
        streamUrl: 'https://test.example/small',
      );

      await downloadService.downloadTrack(smallTrack, YoutubeService());

      expect(downloadService.isDownloaded(smallTrack.id), false);
      expect(downloadService.downloadedTracks, isEmpty);
      expect(downloadService.isDownloading(smallTrack.id), false);
    });

    test('does not download an already downloaded track again', () async {
      await downloadService.downloadTrack(track, YoutubeService());

      final originalPath = downloadService.downloadedTracks.first.localPath!;

      await downloadService.downloadTrack(track, YoutubeService());

      expect(downloadService.downloadedTracks.length, 1);
      expect(downloadService.downloadedTracks.first.localPath, originalPath);
      expect(File(originalPath).existsSync(), true);
    });

    test('deletes a downloaded track and its audio file', () async {
      await downloadService.downloadTrack(track, YoutubeService());

      final downloadedPath = downloadService.downloadedTracks.first.localPath!;

      expect(File(downloadedPath).existsSync(), true);

      await downloadService.deleteDownloadedTrack(track.id);

      expect(downloadService.isDownloaded(track.id), false);
      expect(downloadService.downloadedTracks, isEmpty);
      expect(File(downloadedPath).existsSync(), false);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getStringList('saved_downloaded_tracks'), isEmpty);
    });
  });
  test('restores valid downloads and skips corrupted entries', () async {
    final audioFile = File('${tempDirectory.path}/saved_song.m4a');
    await audioFile.writeAsBytes(Uint8List(12000));

    final savedTrack = track.copyWith(
      localPath: audioFile.path,
      isDownloaded: true,
      isLocal: true,
      streamUrl: audioFile.path,
    );

    final missingTrack = track.copyWith(
      id: 'missing-track',
      localPath: '${tempDirectory.path}/missing.m4a',
      isDownloaded: true,
      isLocal: true,
    );

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList('saved_downloaded_tracks', [
      'invalid json',
      jsonEncode(missingTrack.toJson()),
      jsonEncode(savedTrack.toJson()),
    ]);

    final restoringService = DownloadService(
      documentsDirectoryProvider: () async => tempDirectory,
      loadSavedDownloads: true,
    );

    await restoringService.ready;

    expect(restoringService.downloadedTracks.length, 1);
    expect(restoringService.downloadedTracks.first.id, savedTrack.id);
    expect(restoringService.isDownloaded(savedTrack.id), true);
    expect(restoringService.isDownloaded(missingTrack.id), false);

    final cleanedEntries = prefs.getStringList('saved_downloaded_tracks');

    expect(cleanedEntries, [jsonEncode(savedTrack.toJson())]);

    restoringService.dispose();
  });
}

class _FakeHttpClient implements HttpClient {
  @override
  Future<HttpClientRequest> getUrl(Uri url) async {
    final statusCode = url.path == '/error' ? 500 : 200;

    final bytes = url.path == '/small' ? Uint8List(500) : Uint8List(12000);

    return _FakeHttpClientRequest(_FakeHttpClientResponse(statusCode, bytes));
  }

  @override
  void close({bool force = false}) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientRequest implements HttpClientRequest {
  final HttpClientResponse _response;

  _FakeHttpClientRequest(this._response);

  @override
  Future<HttpClientResponse> close() async => _response;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeHttpClientResponse extends Stream<List<int>>
    implements HttpClientResponse {
  final int _statusCode;
  final Uint8List _bytes;

  _FakeHttpClientResponse(this._statusCode, this._bytes);

  @override
  int get statusCode => _statusCode;

  @override
  int get contentLength => _bytes.length;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int>)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    return Stream<List<int>>.value(_bytes).listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
