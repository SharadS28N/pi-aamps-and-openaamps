
import 'dart:developer' as developer;

import '../models/track.dart';
import '../models/playback_source.dart';
import '../providers/provider_manager.dart';
import '../providers/music_provider.dart';

class TrackRepository {
  static final TrackRepository instance = TrackRepository._internal();

  TrackRepository._internal();

  final ProviderManager _providerManager = ProviderManager.instance;
  final Map<String, Track> _inMemoryCache = {};

  Future<List<Track>> search(String query, {int limit = 20}) async {
    if (query.trim().isEmpty || limit <= 0) {
      return [];
    }

    final searchProviders = _providerManager
        .getProvidersWithCapability(ProviderCapability.searchTracks);

    final results = <Track>[];
    final seenIds = <String>{};

    for (final provider in searchProviders) {
      try {
        final found = await provider.search(query.trim(), limit: limit);

        for (final track in found) {
          if (seenIds.add(track.id)) {
            _inMemoryCache[track.id] = track;
            results.add(track);

            if (results.length >= limit) {
              return results;
            }
          }
        }
      } catch (error, stackTrace) {
        developer.log(
          'Track search failed for provider ${provider.id}',
          name: 'TrackRepository',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }

    return results;
  }

  Future<Track?> getTrack(String id) async {
    if (id.trim().isEmpty) {
      return null;
    }

    final cachedTrack = _inMemoryCache[id];

    if (cachedTrack != null) {
      return cachedTrack;
    }

    for (final provider in _providerManager.providers) {
      if (!provider.hasCapability(ProviderCapability.trackLookup)) {
        continue;
      }

      try {
        final track = await provider.getTrack(id);

        if (track != null) {
          _inMemoryCache[id] = track;
          return track;
        }
      } catch (error, stackTrace) {
        developer.log(
          'Track lookup failed for provider ${provider.id}',
          name: 'TrackRepository',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }

    return null;
  }

  Future<PlaybackSource?> resolveSource(Track track) async {
    return _providerManager.resolveSourceWithFallback(track);
  }

  void cacheTrack(Track track) {
    _inMemoryCache[track.id] = track;
  }
}
