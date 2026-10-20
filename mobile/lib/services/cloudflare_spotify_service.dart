import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/track.dart';

class CloudflareSpotifyService {
  static final CloudflareSpotifyService instance = CloudflareSpotifyService._internal();
  CloudflareSpotifyService._internal();

  static const String _defaultEdgeUrl = 'https://openaamps-edge.workers.dev';
  static const String _edgeUrlKey = 'openaamps_cloudflare_edge_url';
  static const String _spDcKey = 'openaamps_spotify_sp_dc';

  String _edgeUrl = _defaultEdgeUrl;
  String? _spDcCookie;
  String? _cachedToken;
  DateTime? _tokenExpiry;
  bool _isAnonymous = true;
  String? _activeUserId;

  String get edgeUrl => _edgeUrl;
  bool get isAnonymous => _isAnonymous;
  String? get activeUserId => _activeUserId;
  bool get hasSpDcLogin => _spDcCookie != null && _spDcCookie!.isNotEmpty;

  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _edgeUrl = prefs.getString(_edgeUrlKey) ?? _defaultEdgeUrl;
      _spDcCookie = prefs.getString(_spDcKey);
      await getValidToken();
    } catch (e) {
      debugPrint('CloudflareSpotifyService init error: $e');
    }
  }

  Future<void> setEdgeUrl(String url) async {
    _edgeUrl = url.trim().replaceAll(RegExp(r'/$'), '');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_edgeUrlKey, _edgeUrl);
    _cachedToken = null; // Invalidate cached token to re-authenticate with new edge
    await getValidToken();
  }

  Future<void> setSpDcCookie(String? cookie) async {
    _spDcCookie = cookie?.trim();
    final prefs = await SharedPreferences.getInstance();
    if (_spDcCookie != null && _spDcCookie!.isNotEmpty) {
      await prefs.setString(_spDcKey, _spDcCookie!);
    } else {
      await prefs.remove(_spDcKey);
    }
    _cachedToken = null;
    await getValidToken();
  }

  /// Retrieves a valid Spotify token (anonymous guest token or user session)
  Future<String?> getValidToken() async {
    if (_cachedToken != null && _tokenExpiry != null && _tokenExpiry!.isAfter(DateTime.now())) {
      return _cachedToken;
    }

    // 1. Try Cloudflare Edge Worker
    try {
      final uri = Uri.parse('$_edgeUrl/api/spotify/token').replace(
        queryParameters: _spDcCookie != null && _spDcCookie!.isNotEmpty ? {'sp_dc': _spDcCookie!} : null,
      );

      final resp = await http.get(uri).timeout(const Duration(seconds: 4));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        _cachedToken = data['access_token'] as String?;
        final expiresIn = (data['expires_in'] as num?)?.toInt() ?? 3600;
        _tokenExpiry = DateTime.now().add(Duration(seconds: expiresIn - 60));
        _isAnonymous = (data['is_anonymous'] as bool?) ?? true;
        _activeUserId = data['user_id']?.toString();
        return _cachedToken;
      }
    } catch (e) {
      debugPrint('Cloudflare edge token fetch failed, falling back to direct Spotify web: $e');
    }

    // 2. Direct Fallback: Spotify Web Player anonymous token
    try {
      final headers = <String, String>{
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/122.0.0.0 Safari/537.36',
      };
      if (_spDcCookie != null && _spDcCookie!.isNotEmpty) {
        headers['Cookie'] = 'sp_dc=$_spDcCookie';
      }

      final resp = await http.get(
        Uri.parse('https://open.spotify.com/get_access_token?reason=transport&productType=web_player'),
        headers: headers,
      ).timeout(const Duration(seconds: 5));

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        _cachedToken = data['accessToken'] as String?;
        final expMs = (data['accessTokenExpirationTimestampMs'] as num?)?.toInt() ??
            (DateTime.now().millisecondsSinceEpoch + 3600000);
        _tokenExpiry = DateTime.fromMillisecondsSinceEpoch(expMs - 60000);
        _isAnonymous = _spDcCookie == null || _spDcCookie!.isEmpty;
        _activeUserId = data['clientId']?.toString() ?? 'anonymous_guest';
        return _cachedToken;
      }
    } catch (e) {
      debugPrint('Direct Spotify token error: $e');
    }

    return null;
  }

  /// Fetches Spotify Global Top 50, Viral 50, and Today's Top Hits
  Future<Map<String, dynamic>> fetchCharts() async {
    try {
      final resp = await http.get(Uri.parse('$_edgeUrl/api/spotify/charts')).timeout(const Duration(seconds: 5));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        return {
          'top50': _parsePlaylistDict(data['top50']),
          'viral50': _parsePlaylistDict(data['viral50']),
          'hits': _parsePlaylistDict(data['hits']),
        };
      }
    } catch (_) {}

    // Fallback: Query Spotify directly with cached token
    final token = await getValidToken();
    if (token != null) {
      final top50Tracks = await _fetchSpotifyPlaylistDirect('37i9dQZEVXbMDoHDwVN2tF', token);
      final viral50Tracks = await _fetchSpotifyPlaylistDirect('37i9dQZEVXbLiRSasKsNU9', token);
      return {
        'top50': {'title': 'Top 50 - Global', 'tracks': top50Tracks},
        'viral50': {'title': 'Viral 50 - Global', 'tracks': viral50Tracks},
        'hits': {'title': "Today's Top Hits", 'tracks': []},
      };
    }

    return {'top50': {'title': 'Top 50 - Global', 'tracks': <Track>[]}, 'viral50': {'title': 'Viral 50 - Global', 'tracks': <Track>[]}};
  }

  /// Fetches Spotify Browse Categories and New Releases
  Future<Map<String, dynamic>> fetchBrowse() async {
    try {
      final resp = await http.get(Uri.parse('$_edgeUrl/api/spotify/browse')).timeout(const Duration(seconds: 5));
      if (resp.statusCode == 200) {
        return jsonDecode(resp.body) as Map<String, dynamic>;
      }
    } catch (_) {}

    return {
      'categories': [
        {'id': 'pop', 'name': 'Pop', 'icon_url': 'https://t.scdn.co/images/0a74d96e091a495bb09c0d83210910c3'},
        {'id': 'rock', 'name': 'Rock', 'icon_url': 'https://t.scdn.co/images/e352b354e82b436e8b681835526d438f'},
        {'id': 'hiphop', 'name': 'Hip-Hop', 'icon_url': 'https://t.scdn.co/images/4364e1111a6740a3be351b0b6caa9d99'},
        {'id': 'chill', 'name': 'Chill', 'icon_url': 'https://t.scdn.co/images/b611cf5145734642bd54e5ca5f225eed'},
        {'id': 'focus', 'name': 'Focus', 'icon_url': 'https://t.scdn.co/images/5435667104b246a3bb5602e1b9b5f5f4'},
        {'id': 'gaming', 'name': 'Gaming', 'icon_url': 'https://t.scdn.co/images/0d39395309ba47888dd81297a4b13abc'},
      ],
      'new_releases': [],
      'featured_playlists': [],
    };
  }

  /// Searches Spotify catalog for tracks, albums, artists, and playlists
  Future<Map<String, dynamic>> search(String query, {int limit = 20}) async {
    if (query.trim().isEmpty) return {'tracks': <Track>[], 'albums': [], 'artists': [], 'playlists': []};

    // 1. Try Cloudflare Edge
    try {
      final uri = Uri.parse('$_edgeUrl/api/spotify/search').replace(queryParameters: {
        'q': query.trim(),
        'limit': limit.toString(),
      });
      final resp = await http.get(uri).timeout(const Duration(seconds: 4));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final rawTracks = (data['tracks'] as List<dynamic>?) ?? [];
        final tracks = rawTracks.map((t) => Track.fromJson(t)).toList();
        return {
          'tracks': tracks,
          'albums': data['albums'] ?? [],
          'artists': data['artists'] ?? [],
          'playlists': data['playlists'] ?? [],
        };
      }
    } catch (_) {}

    // 2. Direct Spotify API fallback
    final token = await getValidToken();
    if (token != null) {
      try {
        final searchUrl = 'https://api.spotify.com/v1/search?q=${Uri.encodeComponent(query)}&type=track,album,artist,playlist&limit=$limit';
        final resp = await http.get(
          Uri.parse(searchUrl),
          headers: {'Authorization': 'Bearer $token'},
        ).timeout(const Duration(seconds: 5));

        if (resp.statusCode == 200) {
          final data = jsonDecode(resp.body);
          final rawTracks = (data['tracks']?['items'] as List<dynamic>?) ?? [];
          final tracks = <Track>[];
          for (final item in rawTracks) {
            final track = _parseSpotifyTrackItem(item);
            if (track != null) tracks.add(track);
          }
          return {'tracks': tracks, 'albums': [], 'artists': [], 'playlists': []};
        }
      } catch (e) {
        debugPrint('Direct search error: $e');
      }
    }

    return {'tracks': <Track>[], 'albums': [], 'artists': [], 'playlists': []};
  }

  /// Fetches Spotify Canvas vertical looping MP4 video for a track
  Future<String?> fetchCanvas(String trackIdOrUri) async {
    try {
      final uri = Uri.parse('$_edgeUrl/api/spotify/canvas').replace(queryParameters: {
        'uri': trackIdOrUri.startsWith('spotify:track:') ? trackIdOrUri : 'spotify:track:$trackIdOrUri',
      });
      final resp = await http.get(uri).timeout(const Duration(seconds: 3));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        if (data['has_canvas'] == true && data['canvas_url'] != null) {
          return data['canvas_url'] as String;
        }
      }
    } catch (_) {}
    return null;
  }

  /// Resolves high-bitrate audio stream (320kbps AAC or 160kbps OPUS) through Cloudflare Edge
  Future<Map<String, String>?> resolveAudioStream(Track track) async {
    try {
      final uri = Uri.parse('$_edgeUrl/api/stream/resolve').replace(queryParameters: {
        'title': track.title,
        'artist': track.artist,
        'duration': track.duration.inSeconds.toString(),
        'track_id': track.id,
      });

      final resp = await http.get(uri).timeout(const Duration(seconds: 4));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final rawUrl = data['stream_url'] as String?;
        if (rawUrl != null && rawUrl.startsWith('http')) {
          // Wrap with range streaming proxy to ensure uninterrupted seeking and bypass CORS/ISP filters
          final proxyUrl = '$_edgeUrl/api/stream/proxy?url=${Uri.encodeComponent(rawUrl)}';
          return {
            'stream_url': proxyUrl,
            'direct_url': rawUrl,
            'codec': data['codec'] ?? 'AAC 320kbps',
            'container': data['container'] ?? 'mp4',
          };
        }
      }
    } catch (_) {}
    return null;
  }

  /// Fetches synchronized LRC lyrics via Cloudflare Edge / LRCLIB
  Future<List<String>?> fetchSyncedLyrics(Track track) async {
    try {
      final uri = Uri.parse('$_edgeUrl/api/lyrics').replace(queryParameters: {
        'title': track.title,
        'artist': track.artist,
        'duration': track.duration.inSeconds.toString(),
      });

      final resp = await http.get(uri).timeout(const Duration(seconds: 4));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        if (data['has_synced'] == true && data['synced_lyrics'] != null) {
          final rawLrc = data['synced_lyrics'] as String;
          return rawLrc.split('\n').where((l) => l.trim().isNotEmpty).toList();
        }
      }
    } catch (_) {}
    return null;
  }

  // ================= CLOUDFLARE EDGE JAMMING SESSIONS =================

  Future<String?> createEdgeJamSession({required String hostName, Track? initialTrack}) async {
    try {
      final resp = await http.post(
        Uri.parse('$_edgeUrl/api/jam/session'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'hostName': hostName,
          'currentTrack': initialTrack?.toJson(),
          'device': 'OpenAamps Flutter Client',
        }),
      ).timeout(const Duration(seconds: 4));

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        return data['session']?['code'] as String?;
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> getEdgeJamSession(String code) async {
    try {
      final resp = await http.get(Uri.parse('$_edgeUrl/api/jam/$code')).timeout(const Duration(seconds: 3));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        return data['session'] as Map<String, dynamic>?;
      }
    } catch (_) {}
    return null;
  }

  Future<bool> addTrackToEdgeJam(String code, Track track) async {
    try {
      final resp = await http.post(
        Uri.parse('$_edgeUrl/api/jam/$code/queue'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'track': track.toJson()}),
      ).timeout(const Duration(seconds: 3));
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<bool> syncEdgeJamPlayback(String code, {Track? currentTrack, bool? isPlaying, int? positionMs}) async {
    try {
      final body = <String, dynamic>{};
      if (currentTrack != null) body['currentTrack'] = currentTrack.toJson();
      if (isPlaying != null) body['isPlaying'] = isPlaying;
      if (positionMs != null) body['positionMs'] = positionMs;

      final resp = await http.post(
        Uri.parse('$_edgeUrl/api/jam/$code/sync'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 3));
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ================= HELPER PARSERS =================

  Map<String, dynamic> _parsePlaylistDict(dynamic dict) {
    if (dict == null || dict is! Map<String, dynamic>) {
      return {'title': 'Spotify Playlist', 'tracks': <Track>[]};
    }
    final rawTracks = (dict['tracks'] as List<dynamic>?) ?? [];
    final tracks = rawTracks.map((t) => Track.fromJson(t)).toList();
    return {
      'title': dict['title'] ?? 'Spotify Playlist',
      'description': dict['description'] ?? '',
      'artwork_url': dict['artwork_url'] ?? '',
      'tracks': tracks,
    };
  }

  Future<List<Track>> _fetchSpotifyPlaylistDirect(String playlistId, String token) async {
    try {
      final resp = await http.get(
        Uri.parse('https://api.spotify.com/v1/playlists/$playlistId/tracks?limit=30'),
        headers: {'Authorization': 'Bearer $token'},
      ).timeout(const Duration(seconds: 5));

      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body);
        final items = (data['items'] as List<dynamic>?) ?? [];
        final tracks = <Track>[];
        for (final item in items) {
          final t = _parseSpotifyTrackItem(item['track']);
          if (t != null) tracks.add(t);
        }
        return tracks;
      }
    } catch (_) {}
    return [];
  }

  Track? _parseSpotifyTrackItem(dynamic item) {
    if (item == null || item is! Map<String, dynamic>) return null;
    final id = item['id']?.toString() ?? '';
    final title = item['name']?.toString() ?? 'Track';
    final artists = (item['artists'] as List<dynamic>?) ?? [];
    final artistName = artists.isNotEmpty ? artists.first['name']?.toString() ?? 'Artist' : 'Artist';
    final album = item['album'] as Map<String, dynamic>?;
    final albumTitle = album?['name']?.toString() ?? 'Album';
    final images = (album?['images'] as List<dynamic>?) ?? [];
    final artworkUrl = images.isNotEmpty ? images.first['url']?.toString() ?? '' : '';
    final durationMs = (item['duration_ms'] as num?)?.toInt() ?? 210000;
    final uri = item['uri']?.toString() ?? '';

    return Track(
      id: id.isNotEmpty ? id : 'sp_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      artist: artistName,
      album: albumTitle,
      duration: Duration(milliseconds: durationMs),
      artworkUrl: artworkUrl,
      streamUrl: '',
      spotifyUri: uri,
      codec: 'AAC 320kbps',
    );
  }
}
