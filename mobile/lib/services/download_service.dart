import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/track.dart';
import 'youtube_service.dart';

class DownloadService extends ChangeNotifier {
  static final DownloadService instance = DownloadService();

  final Map<String, double> _downloadProgress = {};
  final List<Track> _downloadedTracks = [];

  late final Future<void> _initialization;

  Future<void> get ready => _initialization;

  final HttpClient Function() _httpClientFactory;
  final Future<Directory> Function() _documentsDirectoryProvider;

  Map<String, double> get downloadProgress =>
      Map.unmodifiable(_downloadProgress);
  List<Track> get downloadedTracks => List.unmodifiable(_downloadedTracks);

  bool isDownloaded(String trackId) {
    return _downloadedTracks.any((t) => t.id == trackId);
  }

  bool isDownloading(String trackId) {
    return _downloadProgress.containsKey(trackId);
  }

  double? getProgress(String trackId) {
    return _downloadProgress[trackId];
  }

  DownloadService({
    HttpClient Function()? httpClientFactory,
    Future<Directory> Function()? documentsDirectoryProvider,
    bool loadSavedDownloads = true,
  }) : _httpClientFactory = httpClientFactory ?? HttpClient.new,
       _documentsDirectoryProvider =
           documentsDirectoryProvider ?? getApplicationDocumentsDirectory {
    _initialization = loadSavedDownloads
        ? _loadSavedDownloads()
        : Future<void>.value();
  }

  Future<void> _loadSavedDownloads() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = prefs.getStringList('saved_downloaded_tracks') ?? [];

      _downloadedTracks.clear();

      final validEntries = <String>[];

      for (final str in jsonList) {
        try {
          final decoded = jsonDecode(str);

          if (decoded is! Map<String, dynamic>) {
            continue;
          }

          final track = Track.fromJson(decoded);

          if (track.localPath != null &&
              await File(track.localPath!).exists()) {
            _downloadedTracks.add(track);
            validEntries.add(str);
          }
        } catch (e) {
          debugPrint('Skipping invalid saved download: $e');
        }
      }

      if (validEntries.length != jsonList.length) {
        await prefs.setStringList('saved_downloaded_tracks', validEntries);
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading saved downloads: $e');
    }
  }

  Future<void> _saveDownloads() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _downloadedTracks
          .map((t) => jsonEncode(t.toJson()))
          .toList();
      await prefs.setStringList('saved_downloaded_tracks', jsonList);
    } catch (e) {
      debugPrint('Error saving downloads to preferences: $e');
    }
  }

  Future<void> downloadTrack(Track track, YoutubeService ytService) async {
    final trackId = track.id;
    if (isDownloaded(trackId) || isDownloading(trackId)) return;

    _downloadProgress[trackId] = 0.02;
    notifyListeners();

    final client = _httpClientFactory();
    File? targetFile;
    IOSink? fileSink;

    try {
      String? streamUrl = track.streamUrl;

      if (streamUrl.isEmpty || streamUrl.startsWith('/storage')) {
        streamUrl = await ytService.getAudioStreamUrl(
          track.id,
          queryFallback: '${track.title} ${track.artist}',
        );
      }

      if (streamUrl == null || streamUrl.isEmpty) {
        throw Exception('Could not resolve audio stream URL for download');
      }

      final docDir = await _documentsDirectoryProvider();
      final musicDir = Directory('${docDir.path}/offline_music');

      if (!await musicDir.exists()) {
        await musicDir.create(recursive: true);
      }

      final sanitizedTitle = track.title.replaceAll(
        RegExp(r'[\\/:*?"<>|]'),
        '_',
      );

      targetFile = File('${musicDir.path}/${track.id}_$sanitizedTitle.m4a');

      if (await targetFile.exists()) {
        await targetFile.delete();
      }

      final request = await client.getUrl(Uri.parse(streamUrl));
      final response = await request.close();

      if (response.statusCode != HttpStatus.ok) {
        await response.drain();
        throw HttpException(
          'Download failed with HTTP status ${response.statusCode}',
        );
      }

      final totalBytes = response.contentLength;
      var downloadedBytes = 0;

      fileSink = targetFile.openWrite();

      await for (final chunk in response) {
        fileSink.add(chunk);
        downloadedBytes += chunk.length;

        if (totalBytes > 0) {
          _downloadProgress[trackId] = (downloadedBytes / totalBytes)
              .clamp(0.05, 0.99)
              .toDouble();
          notifyListeners();
        }
      }

      await fileSink.flush();
      await fileSink.close();
      fileSink = null;

      if (totalBytes > 0 && downloadedBytes != totalBytes) {
        throw Exception('Download was incomplete');
      }

      if (!await targetFile.exists() || await targetFile.length() <= 10000) {
        throw Exception('Downloaded file was incomplete or corrupted');
      }

      final downloadedTrack = track.copyWith(
        localPath: targetFile.path,
        isDownloaded: true,
        isLocal: true,
        streamUrl: targetFile.path,
      );

      _downloadedTracks.removeWhere((t) => t.id == downloadedTrack.id);
      _downloadedTracks.insert(0, downloadedTrack);

      await _saveDownloads();

      _downloadProgress[trackId] = 1.0;
      notifyListeners();
    } catch (e) {
      debugPrint('Download error for ${track.title}: $e');

      if (fileSink != null) {
        try {
          await fileSink.close();
        } catch (_) {}
      }

      if (targetFile != null && await targetFile.exists()) {
        try {
          await targetFile.delete();
        } catch (cleanupError) {
          debugPrint('Error cleaning up incomplete download: $cleanupError');
        }
      }
    } finally {
      client.close();
      _downloadProgress.remove(trackId);
      notifyListeners();
    }
  }

  Future<void> deleteDownloadedTrack(String trackId) async {
    try {
      final idx = _downloadedTracks.indexWhere((t) => t.id == trackId);
      if (idx != -1) {
        final track = _downloadedTracks[idx];
        if (track.localPath != null) {
          final file = File(track.localPath!);
          if (file.existsSync()) {
            file.deleteSync();
          }
        }
        _downloadedTracks.removeAt(idx);
        await _saveDownloads();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error deleting download: $e');
    }
  }
}
