# OpenAamps Cloudflare Edge Gateway

A dedicated global Cloudflare Workers edge backend reverse-engineering Spotify's architecture (Spotube design) to deliver high-bitrate, DRM-free audio, Spotify Anonymous Access, Spotify Canvas video backgrounds, and multi-device Jam synchronization across Android and iOS.

---

## Features

1. **Spotify Anonymous Guest Token Engine**:
   - Zero login required. Users get an edge-cached Spotify bearer token directly from Cloudflare edge nodes (<20ms latency), allowing search, browse, recommendations, and album/artist queries without an official Spotify developer account.
2. **Spotify `sp_dc` User Login**:
   - Allows users to link their actual Spotify account with their `sp_dc` cookie, fetching private playlists, liked tracks, daily mixes, and top artists.
3. **Spotify Canvas Looping Video Extraction**:
   - Scrapes and extracts vertical looping MP4 Canvas videos for any Spotify track URI (`spotify:track:...`).
4. **Clean 320kbps AAC / 160kbps OPUS Stream Resolver**:
   - Matches Spotify metadata to high-bitrate audio streams (using Piped/Invidious/InnerTube) and selects the best audio format.
5. **Chunked Range Streaming Proxy (`206 Partial Content`)**:
   - Forwards audio with HTTP Range support to eliminate iOS AVPlayer and Android ExoPlayer CORS / seeking issues and ISP IP throttling.
6. **Synchronized LRC Lyrics Engine**:
   - Millisecond-accurate timestamped lyrics integration from LRCLIB and NetEase.
7. **Edge Jamming & Party Sessions**:
   - Real-time multi-device playback synchronization and collaborative queueing across iOS and Android with 6-digit room codes.

---

## Deployment Instructions

### 1. Prerequisites
Ensure you have Node.js 18+ and `npm` installed.

### 2. Install Dependencies
```bash
cd cloudflare
npm install
```

### 3. Test Locally with Wrangler
```bash
npx wrangler dev
```
The local server will start on `http://localhost:8787`. You can test endpoints:
- `http://localhost:8787/api/health`
- `http://localhost:8787/api/spotify/token`
- `http://localhost:8787/api/spotify/charts`
- `http://localhost:8787/api/spotify/search?q=Blinding%20Lights`
- `http://localhost:8787/api/spotify/canvas?id=4NRXx6U8ABQ`

### 4. Deploy to Cloudflare Edge
```bash
npx wrangler login
npx wrangler deploy
```

Once deployed, you will get a production URL like:
`https://openaamps-edge.<your-subdomain>.workers.dev`

Enter this URL in **OpenAamps Settings -> Cloudflare Edge Gateway Endpoint** to connect your Android or iOS device to your personal edge deployment!
