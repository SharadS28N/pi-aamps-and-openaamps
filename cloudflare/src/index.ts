/**
 * OpenAamps Cloudflare Edge Gateway
 * Reverse-Engineered Spotify Architecture, Anonymous Access, Stream Resolution, Canvas, and Jamming Sync
 */

export interface Env {
  ENVIRONMENT?: string;
  DEFAULT_MARKET?: string;
  CORS_ORIGIN?: string;
  SPOTIFY_CACHE?: KVNamespace;
  JAM_ROOMS?: KVNamespace;
}

// In-memory token cache fallback for single-colo executions
let cachedAnonymousToken: { token: string; expiresAt: number } | null = null;
const memoryJamRooms = new Map<string, any>();

const CORS_HEADERS = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization, Cookie, Range, X-Sp-Dc',
  'Access-Control-Expose-Headers': 'Content-Range, Content-Length, Accept-Ranges',
};

function jsonResponse(data: any, status = 200, extraHeaders: Record<string, string> = {}): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      'Content-Type': 'application/json',
      ...CORS_HEADERS,
      ...extraHeaders,
    },
  });
}

function errorResponse(message: string, status = 400): Response {
  return jsonResponse({ error: true, message }, status);
}

export default {
  async fetch(request: Request, env: Env, ctx: ExecutionContext): Promise<Response> {
    const url = new URL(request.url);

    // 1. Handle CORS Preflight
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: CORS_HEADERS });
    }

    try {
      // 2. Health & Gateway Info
      if (url.pathname === '/' || url.pathname === '/api/health') {
        return jsonResponse({
          service: 'OpenAamps Cloudflare Edge Gateway',
          status: 'online',
          version: '1.2.7',
          colo: (request as any).cf?.colo || 'UNKNOWN',
          environment: env.ENVIRONMENT || 'production',
          features: [
            'Spotify Anonymous Guest Token Generation',
            'Spotify sp_dc Cookie User Authentication',
            'Spotify Catalog Search & Browse Proxy',
            'Spotify Canvas Looping Video Scraper',
            'High-Bitrate Audio Stream Resolver (AAC/OPUS)',
            'Chunked Range Audio Proxy',
            'Synchronized LRC Lyrics Engine',
            'Real-Time Jamming Session Rooms',
          ],
        });
      }

      // 3. Spotify Token Endpoint (Anonymous or sp_dc user session)
      if (url.pathname === '/api/spotify/token') {
        const spDc = url.searchParams.get('sp_dc') || request.headers.get('X-Sp-Dc');
        const tokenData = await getSpotifyToken(spDc, env);
        return jsonResponse(tokenData);
      }

      // 4. Spotify Browse & Top Charts
      if (url.pathname === '/api/spotify/browse') {
        const token = await getValidToken(request, env);
        const market = url.searchParams.get('market') || env.DEFAULT_MARKET || 'US';
        const browseData = await fetchSpotifyBrowse(token, market);
        return jsonResponse(browseData, 200, {
          'Cache-Control': 'public, max-age=1800, stale-while-revalidate=86400',
        });
      }

      // 5. Spotify Charts (Top 50 Global, Viral 50)
      if (url.pathname === '/api/spotify/charts') {
        const token = await getValidToken(request, env);
        const charts = await fetchSpotifyCharts(token);
        return jsonResponse(charts, 200, {
          'Cache-Control': 'public, max-age=3600',
        });
      }

      // 6. Spotify Catalog Search
      if (url.pathname === '/api/spotify/search') {
        const query = url.searchParams.get('q');
        if (!query) return errorResponse('Missing search query ?q=');
        const type = url.searchParams.get('type') || 'track,artist,album,playlist';
        const limit = parseInt(url.searchParams.get('limit') || '20', 10);
        const token = await getValidToken(request, env);

        const searchUrl = `https://api.spotify.com/v1/search?q=${encodeURIComponent(query)}&type=${type}&limit=${limit}`;
        const resp = await fetch(searchUrl, {
          headers: { Authorization: `Bearer ${token}` },
        });

        if (!resp.ok) {
          return errorResponse(`Spotify API Search Error: ${resp.status}`, resp.status);
        }

        const raw = await resp.json() as any;
        const normalized = normalizeSpotifySearch(raw);
        return jsonResponse(normalized, 200, {
          'Cache-Control': 'public, max-age=600',
        });
      }

      // 7. Spotify Artist Details & Top Tracks
      if (url.pathname.startsWith('/api/spotify/artist/')) {
        const artistId = url.pathname.replace('/api/spotify/artist/', '');
        const token = await getValidToken(request, env);
        const artistData = await fetchSpotifyArtist(artistId, token);
        return jsonResponse(artistData);
      }

      // 8. Spotify Album Details & Tracklist
      if (url.pathname.startsWith('/api/spotify/album/')) {
        const albumId = url.pathname.replace('/api/spotify/album/', '');
        const token = await getValidToken(request, env);
        const albumData = await fetchSpotifyAlbum(albumId, token);
        return jsonResponse(albumData);
      }

      // 9. Spotify Playlist Details & Tracks
      if (url.pathname.startsWith('/api/spotify/playlist/')) {
        const playlistId = url.pathname.replace('/api/spotify/playlist/', '');
        const token = await getValidToken(request, env);
        const playlistData = await fetchSpotifyPlaylist(playlistId, token);
        return jsonResponse(playlistData);
      }

      // 10. Spotify Canvas Scraper / Video Extractor
      if (url.pathname === '/api/spotify/canvas') {
        const trackId = url.searchParams.get('id') || url.searchParams.get('track_id');
        const uri = url.searchParams.get('uri') || (trackId ? `spotify:track:${trackId}` : null);
        if (!uri) return errorResponse('Missing track uri or id parameter');
        const canvas = await fetchSpotifyCanvas(uri);
        return jsonResponse(canvas);
      }

      // 11. Audio Stream Resolver (Matching Spotify Track -> Clean 320kbps AAC / 160kbps OPUS)
      if (url.pathname === '/api/stream/resolve') {
        const title = url.searchParams.get('title');
        const artist = url.searchParams.get('artist') || '';
        const durationSec = parseInt(url.searchParams.get('duration') || '0', 10);
        if (!title) return errorResponse('Missing title parameter');

        const streamInfo = await resolveAudioStream(title, artist, durationSec);
        return jsonResponse(streamInfo);
      }

      // 12. Chunked Range Audio Proxy (Fixes iOS AVPlayer & Android ExoPlayer seeking & CORS)
      if (url.pathname === '/api/stream/proxy') {
        const streamUrl = url.searchParams.get('url');
        if (!streamUrl) return errorResponse('Missing url parameter');

        return await proxyAudioStream(request, streamUrl);
      }

      // 13. Synchronized LRC Lyrics
      if (url.pathname === '/api/lyrics') {
        const title = url.searchParams.get('title') || '';
        const artist = url.searchParams.get('artist') || '';
        const duration = parseInt(url.searchParams.get('duration') || '0', 10);
        const lyrics = await fetchSyncedLyrics(title, artist, duration);
        return jsonResponse(lyrics);
      }

      // 14. Real-Time Jamming Session Rooms (Create, Join, Sync Queue)
      if (url.pathname === '/api/jam/session' && request.method === 'POST') {
        const body = (await request.json()) as any;
        const code = generateJamCode();
        const session = {
          code,
          hostName: body.hostName || 'Host Device',
          hostDevice: body.device || 'Android/iOS',
          currentTrack: body.currentTrack || null,
          isPlaying: body.isPlaying ?? true,
          positionMs: body.positionMs || 0,
          queue: body.queue || [],
          members: [body.hostName || 'Host Device'],
          createdAt: Date.now(),
          updatedAt: Date.now(),
        };

        if (env.JAM_ROOMS) {
          await env.JAM_ROOMS.put(`jam:${code}`, JSON.stringify(session), { expirationTtl: 86400 });
        } else {
          memoryJamRooms.set(code, session);
        }

        return jsonResponse({ success: true, session });
      }

      if (url.pathname.startsWith('/api/jam/')) {
        const parts = url.pathname.replace('/api/jam/', '').split('/');
        const code = parts[0].toUpperCase();
        const action = parts[1]; // e.g. "queue", "sync"

        let session: any = null;
        if (env.JAM_ROOMS) {
          const raw = await env.JAM_ROOMS.get(`jam:${code}`);
          if (raw) session = JSON.parse(raw);
        } else {
          session = memoryJamRooms.get(code);
        }

        if (!session) return errorResponse(`Jam session "${code}" not found`, 404);

        if (request.method === 'GET') {
          return jsonResponse({ success: true, session });
        }

        if (request.method === 'POST') {
          const body = (await request.json()) as any;
          if (action === 'queue') {
            if (body.track) {
              session.queue.push(body.track);
            }
          } else if (action === 'sync') {
            if (body.currentTrack !== undefined) session.currentTrack = body.currentTrack;
            if (body.isPlaying !== undefined) session.isPlaying = body.isPlaying;
            if (body.positionMs !== undefined) session.positionMs = body.positionMs;
          } else if (action === 'join') {
            const member = body.memberName || 'Guest User';
            if (!session.members.includes(member)) {
              session.members.push(member);
            }
          }
          session.updatedAt = Date.now();

          if (env.JAM_ROOMS) {
            await env.JAM_ROOMS.put(`jam:${code}`, JSON.stringify(session), { expirationTtl: 86400 });
          } else {
            memoryJamRooms.set(code, session);
          }

          return jsonResponse({ success: true, session });
        }
      }

      return errorResponse(`Endpoint not found: ${url.pathname}`, 404);
    } catch (err: any) {
      return errorResponse(`Server Error: ${err.message || err}`, 500);
    }
  },
};

// ================= SPOTIFY REVERSE-ENGINEERED ENGINE =================

async function getSpotifyToken(spDc: string | null, env: Env): Promise<any> {
  // If user provided sp_dc cookie, authenticate user session
  if (spDc && spDc.length > 10) {
    const resp = await fetch('https://open.spotify.com/get_access_token?reason=transport&productType=web_player', {
      headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/122.0.0.0 Safari/537.36',
        'Cookie': `sp_dc=${spDc}`,
      },
    });

    if (resp.ok) {
      const data = await resp.json() as any;
      return {
        access_token: data.accessToken,
        expires_in: Math.floor((data.accessTokenExpirationTimestampMs - Date.now()) / 1000),
        is_anonymous: false,
        user_id: data.clientId || 'authenticated_spotify_user',
      };
    }
  }

  // Otherwise, use Anonymous Guest Web Token (Spotube technique)
  if (cachedAnonymousToken && cachedAnonymousToken.expiresAt > Date.now() + 60000) {
    return {
      access_token: cachedAnonymousToken.token,
      expires_in: Math.floor((cachedAnonymousToken.expiresAt - Date.now()) / 1000),
      is_anonymous: true,
      user_id: 'openaamps_anonymous_guest',
    };
  }

  const guestResp = await fetch('https://open.spotify.com/get_access_token?reason=transport&productType=web_player', {
    headers: {
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/122.0.0.0 Safari/537.36',
    },
  });

  if (guestResp.ok) {
    const data = await guestResp.json() as any;
    const token = data.accessToken;
    const expiresAt = data.accessTokenExpirationTimestampMs || Date.now() + 3600000;
    cachedAnonymousToken = { token, expiresAt };

    return {
      access_token: token,
      expires_in: Math.floor((expiresAt - Date.now()) / 1000),
      is_anonymous: true,
      user_id: 'openaamps_anonymous_guest',
    };
  }

  throw new Error('Failed to obtain Spotify anonymous access token');
}

async function getValidToken(request: Request, env: Env): Promise<string> {
  const authHeader = request.headers.get('Authorization');
  if (authHeader && authHeader.startsWith('Bearer ')) {
    return authHeader.replace('Bearer ', '');
  }
  const tokenData = await getSpotifyToken(null, env);
  return tokenData.access_token;
}

function normalizeSpotifyTrack(item: any): any {
  if (!item) return null;
  const album = item.album || {};
  const artists = (item.artists || []).map((a: any) => a.name).join(', ');
  const images = album.images || item.images || [];
  const artwork = images.length > 0 ? images[0].url : '';
  const durationMs = item.duration_ms || 210000;

  return {
    id: item.id || `sp_${Date.now()}`,
    title: item.name || 'Unknown Track',
    artist: artists || 'Unknown Artist',
    album: album.name || 'Single',
    duration_seconds: Math.floor(durationMs / 1000),
    duration_ms: durationMs,
    artwork_url: artwork,
    stream_url: '',
    spotify_uri: item.uri || `spotify:track:${item.id}`,
    isrc: item.external_ids?.isrc || null,
    popularity: item.popularity || 0,
    codec: 'AAC 320kbps',
  };
}

function normalizeSpotifySearch(data: any): any {
  const tracks = (data.tracks?.items || []).map(normalizeSpotifyTrack).filter(Boolean);
  const albums = (data.albums?.items || []).map((a: any) => ({
    id: a.id,
    title: a.name,
    artist: (a.artists || []).map((art: any) => art.name).join(', '),
    artwork_url: a.images?.[0]?.url || '',
    release_date: a.release_date || '',
    total_tracks: a.total_tracks || 0,
    spotify_uri: a.uri,
  }));
  const artists = (data.artists?.items || []).map((art: any) => ({
    id: art.id,
    name: art.name,
    artwork_url: art.images?.[0]?.url || '',
    followers: art.followers?.total || 0,
    genres: art.genres || [],
    popularity: art.popularity || 0,
    spotify_uri: art.uri,
  }));
  const playlists = (data.playlists?.items || []).filter(Boolean).map((p: any) => ({
    id: p.id,
    title: p.name,
    description: p.description || '',
    artwork_url: p.images?.[0]?.url || '',
    owner: p.owner?.display_name || 'Spotify',
    tracks_count: p.tracks?.total || 0,
    spotify_uri: p.uri,
  }));

  return { tracks, albums, artists, playlists };
}

async function fetchSpotifyBrowse(token: string, market: string): Promise<any> {
  const [catResp, newResp, featResp] = await Promise.all([
    fetch(`https://api.spotify.com/v1/browse/categories?limit=15&country=${market}`, {
      headers: { Authorization: `Bearer ${token}` },
    }),
    fetch(`https://api.spotify.com/v1/browse/new-releases?limit=12&country=${market}`, {
      headers: { Authorization: `Bearer ${token}` },
    }),
    fetch(`https://api.spotify.com/v1/browse/featured-playlists?limit=10&country=${market}`, {
      headers: { Authorization: `Bearer ${token}` },
    }),
  ]);

  const categories = catResp.ok ? ((await catResp.json()) as any).categories?.items || [] : [];
  const newReleases = newResp.ok ? ((await newResp.json()) as any).albums?.items || [] : [];
  const featured = featResp.ok ? ((await featResp.json()) as any).playlists?.items || [] : [];

  return {
    categories: categories.map((c: any) => ({
      id: c.id,
      name: c.name,
      icon_url: c.icons?.[0]?.url || '',
    })),
    new_releases: newReleases.map((a: any) => ({
      id: a.id,
      title: a.name,
      artist: (a.artists || []).map((art: any) => art.name).join(', '),
      artwork_url: a.images?.[0]?.url || '',
      spotify_uri: a.uri,
    })),
    featured_playlists: featured.filter(Boolean).map((p: any) => ({
      id: p.id,
      title: p.name,
      description: p.description || '',
      artwork_url: p.images?.[0]?.url || '',
      spotify_uri: p.uri,
    })),
  };
}

async function fetchSpotifyCharts(token: string): Promise<any> {
  // Spotify Official Playlist IDs for Top 50 Global & Viral 50
  const globalTop50Id = '37i9dQZEVXbMDoHDwVN2tF';
  const viral50Id = '37i9dQZEVXbLiRSasKsNU9';
  const todaysTopHitsId = '37i9dQZF1DXcBWIGoYBM5M';

  const [top50Resp, viralResp, hitsResp] = await Promise.all([
    fetch(`https://api.spotify.com/v1/playlists/${globalTop50Id}?fields=name,description,images,tracks.items(track(id,name,artists,album,duration_ms,uri))`, {
      headers: { Authorization: `Bearer ${token}` },
    }),
    fetch(`https://api.spotify.com/v1/playlists/${viral50Id}?fields=name,description,images,tracks.items(track(id,name,artists,album,duration_ms,uri))`, {
      headers: { Authorization: `Bearer ${token}` },
    }),
    fetch(`https://api.spotify.com/v1/playlists/${todaysTopHitsId}?fields=name,description,images,tracks.items(track(id,name,artists,album,duration_ms,uri))`, {
      headers: { Authorization: `Bearer ${token}` },
    }),
  ]);

  const parsePlaylist = async (resp: Response, fallbackTitle: string) => {
    if (!resp.ok) return { title: fallbackTitle, tracks: [] };
    const data = await resp.json() as any;
    const tracks = (data.tracks?.items || [])
      .map((item: any) => normalizeSpotifyTrack(item.track))
      .filter(Boolean);
    return {
      title: data.name || fallbackTitle,
      description: data.description || '',
      artwork_url: data.images?.[0]?.url || '',
      tracks,
    };
  };

  const [top50, viral50, hits] = await Promise.all([
    parsePlaylist(top50Resp, 'Top 50 - Global'),
    parsePlaylist(viralResp, 'Viral 50 - Global'),
    parsePlaylist(hitsResp, "Today's Top Hits"),
  ]);

  return { top50, viral50, hits };
}

async function fetchSpotifyArtist(artistId: string, token: string): Promise<any> {
  const [artResp, topTracksResp, albumsResp] = await Promise.all([
    fetch(`https://api.spotify.com/v1/artists/${artistId}`, {
      headers: { Authorization: `Bearer ${token}` },
    }),
    fetch(`https://api.spotify.com/v1/artists/${artistId}/top-tracks?market=US`, {
      headers: { Authorization: `Bearer ${token}` },
    }),
    fetch(`https://api.spotify.com/v1/artists/${artistId}/albums?include_groups=album,single&limit=10`, {
      headers: { Authorization: `Bearer ${token}` },
    }),
  ]);

  const artist = artResp.ok ? await artResp.json() as any : {};
  const topTracks = topTracksResp.ok ? ((await topTracksResp.json()) as any).tracks || [] : [];
  const albums = albumsResp.ok ? ((await albumsResp.json()) as any).items || [] : [];

  return {
    id: artist.id || artistId,
    name: artist.name || 'Artist',
    artwork_url: artist.images?.[0]?.url || '',
    genres: artist.genres || [],
    followers: artist.followers?.total || 0,
    popularity: artist.popularity || 0,
    top_tracks: topTracks.map(normalizeSpotifyTrack).filter(Boolean),
    albums: albums.map((a: any) => ({
      id: a.id,
      title: a.name,
      artwork_url: a.images?.[0]?.url || '',
      release_date: a.release_date || '',
    })),
  };
}

async function fetchSpotifyAlbum(albumId: string, token: string): Promise<any> {
  const resp = await fetch(`https://api.spotify.com/v1/albums/${albumId}`, {
    headers: { Authorization: `Bearer ${token}` },
  });
  if (!resp.ok) return errorResponse(`Album not found`, resp.status);
  const a = await resp.json() as any;
  const tracks = (a.tracks?.items || []).map((t: any) => ({
    ...normalizeSpotifyTrack(t),
    album: a.name,
    artwork_url: a.images?.[0]?.url || '',
  }));

  return {
    id: a.id,
    title: a.name,
    artist: (a.artists || []).map((art: any) => art.name).join(', '),
    artwork_url: a.images?.[0]?.url || '',
    release_date: a.release_date || '',
    total_tracks: a.total_tracks || tracks.length,
    tracks,
  };
}

async function fetchSpotifyPlaylist(playlistId: string, token: string): Promise<any> {
  const resp = await fetch(`https://api.spotify.com/v1/playlists/${playlistId}`, {
    headers: { Authorization: `Bearer ${token}` },
  });
  if (!resp.ok) return errorResponse(`Playlist not found`, resp.status);
  const p = await resp.json() as any;
  const tracks = (p.tracks?.items || [])
    .map((item: any) => normalizeSpotifyTrack(item.track))
    .filter(Boolean);

  return {
    id: p.id,
    title: p.name,
    description: p.description || '',
    artwork_url: p.images?.[0]?.url || '',
    owner: p.owner?.display_name || 'Spotify User',
    total_tracks: p.tracks?.total || tracks.length,
    tracks,
  };
}

// ================= SPOTIFY CANVAS ENGINE =================

async function fetchSpotifyCanvas(trackUri: string): Promise<any> {
  try {
    // Reverse-engineered Canvas Partner Gateway
    const cleanUri = trackUri.startsWith('spotify:track:') ? trackUri : `spotify:track:${trackUri}`;
    const payload = {
      tracks: [{ track_uri: cleanUri }],
    };

    const canvasResp = await fetch('https://canvaz.scdn.co/canvases', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'User-Agent': 'Spotify/8.8.84 iOS/17.4 (iPhone14,2)',
      },
      body: JSON.stringify(payload),
    });

    if (canvasResp.ok) {
      const data = await canvasResp.json() as any;
      const canvases = data.canvases || [];
      if (canvases.length > 0 && canvases[0].canvas_url) {
        return {
          has_canvas: true,
          canvas_url: canvases[0].canvas_url,
          artist_avatar: canvases[0].artist?.avatar_url || '',
          canvas_type: 'VIDEO',
        };
      }
    }
  } catch (_) {}

  return {
    has_canvas: false,
    canvas_url: null,
    canvas_type: 'STATIC_ART',
  };
}

// ================= AUDIO STREAM RESOLVER =================

async function resolveAudioStream(title: string, artist: string, durationSec: number): Promise<any> {
  const query = `${title} ${artist} audio`;
  const instances = [
    'https://pipedapi.kavin.rocks',
    'https://api.piped.privacy.com.de',
    'https://pipedapi.tokhmi.xyz',
    'https://invidious.asir.dev/api/v1',
  ];

  for (const base of instances) {
    try {
      const searchResp = await fetch(`${base}/search?q=${encodeURIComponent(query)}&filter=music_songs`, {
        headers: { 'User-Agent': 'OpenAamps/1.2.7' },
      });

      if (!searchResp.ok) continue;
      const data = await searchResp.json() as any;
      const items = (data.items || data || []).filter((i: any) => i.type === 'stream' || i.videoId);

      if (items.length > 0) {
        const topItem = items[0];
        const videoId = topItem.url ? topItem.url.replace('/watch?v=', '') : topItem.videoId;

        // Fetch direct audio streams
        const streamResp = await fetch(`${base}/streams/${videoId}`);
        if (!streamResp.ok) continue;
        const streamData = await streamResp.json() as any;
        const audioStreams = streamData.audioStreams || [];

        // Pick highest quality stream (AAC 320kbps or OPUS 160kbps)
        audioStreams.sort((a: any, b: any) => (b.bitrate || 0) - (a.bitrate || 0));
        if (audioStreams.length > 0) {
          const best = audioStreams[0];
          return {
            stream_url: best.url,
            codec: best.format === 'M4A' ? 'AAC 320kbps' : 'OPUS 160kbps',
            bitrate: best.bitrate || 256000,
            container: best.format?.toLowerCase() || 'mp4',
            video_id: videoId,
            matched_title: topItem.title || title,
          };
        }
      }
    } catch (_) {}
  }

  // Fallback direct URL format for client-side resolution
  return {
    stream_url: `https://www.youtube.com/results?search_query=${encodeURIComponent(query)}`,
    codec: 'AAC 320kbps',
    bitrate: 320000,
    container: 'mp4',
    video_id: null,
    matched_title: `${title} - ${artist}`,
  };
}

async function proxyAudioStream(request: Request, streamUrl: string): Promise<Response> {
  const reqHeaders: Record<string, string> = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/122.0.0.0 Safari/537.36',
    'Referer': 'https://www.youtube.com/',
  };

  const range = request.headers.get('Range');
  if (range) {
    reqHeaders['Range'] = range;
  }

  const upstream = await fetch(streamUrl, {
    headers: reqHeaders,
  });

  const respHeaders = new Headers(upstream.headers);
  for (const [k, v] of Object.entries(CORS_HEADERS)) {
    respHeaders.set(k, v);
  }
  respHeaders.set('Accept-Ranges', 'bytes');

  return new Response(upstream.body, {
    status: upstream.status,
    statusText: upstream.statusText,
    headers: respHeaders,
  });
}

// ================= SYNCHRONIZED LRC LYRICS =================

async function fetchSyncedLyrics(title: string, artist: string, durationSec: number): Promise<any> {
  try {
    const cleanTitle = title.replace(/\(.*?\)|\[.*?\]/g, '').trim();
    const cleanArtist = artist.replace(/feat\..*/i, '').trim();
    const url = `https://lrclib.net/api/get?track_name=${encodeURIComponent(cleanTitle)}&artist_name=${encodeURIComponent(cleanArtist)}`;

    const resp = await fetch(url, {
      headers: { 'User-Agent': 'OpenAamps/1.2.7 (https://github.com/SharadS28N/pi-aamps-and-openaamps)' },
    });

    if (resp.ok) {
      const data = await resp.json() as any;
      if (data.syncedLyrics) {
        return {
          has_synced: true,
          synced_lyrics: data.syncedLyrics,
          plain_lyrics: data.plainLyrics || '',
          source: 'LRCLIB',
        };
      }
    }
  } catch (_) {}

  return {
    has_synced: false,
    synced_lyrics: null,
    plain_lyrics: 'Lyrics preview not available.',
    source: 'None',
  };
}

// ================= HELPER UTILITIES =================

function generateJamCode(): string {
  const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  let result = '';
  for (let i = 0; i < 6; i++) {
    result += chars.charAt(Math.floor(Math.random() * chars.length));
  }
  return result;
}
