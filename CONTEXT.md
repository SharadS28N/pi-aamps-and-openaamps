# OpenAAMPS & Pi-AAMPS — System Architecture & Context

Comprehensive master developer documentation, reverse-engineering blueprint, and competitive playbook for the **pi-aamps** hardware streamer, **OpenAAMPS** cross-platform audiophile client, and **Cloudflare Edge Gateway**.

---

## 1. Executive Summary & The Competitive Thesis

### 1.1 The Mission: Reverse-Engineer and Beat Spotify
Spotify dominates music streaming through walled-garden distribution, platform lock-in, and aggressive monetization. However, Spotify's technical foundation suffers from inherent architectural compromises:
- Audio quality is capped at lossy 320kbps OGG Vorbis (or 160kbps on free tiers), heavily compressed through dynamic volume leveling. Spotify HiFi has remained unreleased for years.
- Free-tier users face forced shuffle, 6 track skips per hour, intrusive audio advertisements every 15 minutes, and disabled lyrics.
- Rich media like vertical Canvas MP4 videos and synchronized lyrics are restricted or conditioned on corporate agreements.
- Hardware streaming ("Spotify Connect") depends on proprietary Spirc protocols and cloud relay servers, restricting multi-room casting to certified commercial hardware.
- User privacy is compromised through extensive telemetry tracking, algorithmic listening profiles, and advertising ID collection.

**OpenAAMPS** systematically reverse-engineers the Spotify ecosystem, couples it with YouTube Music's global catalog, and surpasses both platforms in audio fidelity, interface responsiveness, user freedom, and hardware integration.

### 1.2 Feature-by-Feature Competitive Matrix

| Feature | Spotify Free | Spotify Premium | OpenAAMPS + Pi-AAMPS |
| :--- | :--- | :--- | :--- |
| **Audio Bitrate / Codec** | 160kbps OGG Vorbis (Lossy) | 320kbps OGG Vorbis (Lossy) | **24-bit 96kHz FLAC / 320kbps AAC / 160kbps OPUS** |
| **Subscription Cost** | Free (Ad-supported) | $11.99 / month | **100% Free & Open-Source** |
| **Catalog Access** | Spotify Catalog (Restricted) | Spotify Catalog | **Dual-Engine: Spotify + YouTube Music (Unrestricted)** |
| **Playback Control** | Forced Shuffle, 6 Skips/Hr | Full On-Demand Playback | **Full On-Demand, Unlimited Skips, Zero Queuing Limits** |
| **Advertising** | Audio & Banner Ads | Ad-Free | **100% Ad-Free at Edge & Client** |
| **Artist Canvas Videos** | Disabled or Restricted | Enabled | **Reverse-Engineered 9:16 Vertical Looping MP4s** |
| **Real-Time Lyrics** | Restricted / Paywalled | Syllable-Synced (Musixmatch) | **Synced LRC & Word-Level Highlighting (LRCLIB Edge)** |
| **Equalizer / DSP** | Basic 6-band graphic EQ | Basic 6-band graphic EQ | **15-Band Studio Parametric EQ + Calibrated Presets** |
| **Spatial Audio** | None | None | **8D / 16D Binaural Orbital Engine with Doppler & HRTF** |
| **Loudness Normalization** | ReplayGain (Lossy Limiter) | ReplayGain (Lossy Limiter) | **Studio EBU R128 (-14 LUFS Continuous Target)** |
| **Hardware Casting** | Spotify Connect (Cloud Relay) | Spotify Connect (Cloud Relay) | **Bit-Perfect Local PCM DAC Streamer via PipeWire/ALSA** |
| **Collaborative Jam** | Premium Only (Cloud Dependent) | Premium Only (Cloud Dependent) | **Local UDP/mDNS & Cloudflare KV WebSockets (Zero Setup)** |
| **Account Synchronization** | N/A | N/A | **1-Tap Zero-Setup Sync (`sp_dc` session vault)** |
| **Platform Distribution** | App Store / Play Store | App Store / Play Store | **In-App Auto-Updater (FileProvider) + AltStore / F-Droid** |
| **Telemetry & Privacy** | Heavy Telemetry & Ad Profiling | Telemetry & Behavioral Tracking | **Zero Telemetry, Local Acoustic Taste Vector AI** |

---

## 2. End-to-End System Architecture

```
                                  +---------------------------------------------+
                                  |         Cloudflare Edge Gateway             |
                                  |  - Anonymous Web Player Token Minting       |
                                  |  - sp_dc Cookie Session Vault Engine        |
                                  |  - Canvas Looping MP4 Video Scraper         |
                                  |  - Audio Stream Resolver (320k AAC / OPUS)  |
                                  |  - HTTP 206 Byte-Range Partial Proxy        |
                                  |  - Synced Millisecond LRC Lyrics Engine     |
                                  |  - Distributed KV Jam Session Rooms         |
                                  +----------------------+----------------------+
                                                         |
                                       HTTPS / WSS Edge Network
                                                         |
              +------------------------------------------+------------------------------------------+
              |                                                                                     |
    +---------v---------------------------+                               +-------------------------v---------+
    |       Raspberry Pi (pi-aamps)       |                               |      OpenAAMPS Mobile Client      |
    |  - FastAPI Backend (Port 8000)      |                               |  - Flutter 3.29+ (Android 16 & iOS) |
    |  - PipeWire / ALSA DAC Hi-Fi Engine |                               |  - Dual-Engine Search & Discovery |
    |  - Hardware Telemetry & Web Player  |     Wi-Fi LAN / UDP / mDNS    |  - 15-Band Studio Parametric EQ   |
    |  - System Health & Discord RPC      |<=============================>|  - 8D/16D Binaural Orbital Engine |
    |  - Local P2P Wi-Fi Jam Host (8765)  |                               |  - Spotify Canvas Looping Layer   |
    |  - Low-Latency Sub-15ms PCM Buffer  |                               |  - Native In-App APK Installer    |
    +-------------------------------------+                               +-----------------------------------+
```

---

## 3. Spotify Reverse-Engineering Blueprint

### 3.1 Anonymous Web Player Token Minting
Spotify's official web player architecture (`open.spotify.com`) mints client bearer tokens without requiring user login credentials. OpenAAMPS leverages this mechanism to retrieve complete catalog metadata without requiring user registration:
- **Endpoint**: `https://open.spotify.com/get_access_token?reason=transport&productType=web_player`
- **Method**: `GET`
- **Request Headers**:
  ```http
  User-Agent: Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36
  Accept: application/json
  Referer: https://open.spotify.com/
  Origin: https://open.spotify.com
  ```
- **Response Structure**:
  ```json
  {
    "clientId": "65b50dcd844e4b5ab69324a350a86bf5",
    "accessToken": "BQB...",
    "accessTokenExpirationTimestampMs": 1740000000000,
    "isAnonymous": true
  }
  ```
- **Edge Implementation** ([`cloudflare/src/index.ts`](file:///d:/Code/Projects/raspberry-pi-music-player/cloudflare/src/index.ts)):
  The Cloudflare Edge Worker caches this token in edge memory, monitoring its expiration timestamp. The gateway automatically rotates and requests a new token 5 minutes before expiration. If the anonymous web endpoint becomes rate-limited, it falls back to an automated Client Credentials token exchange.

### 3.2 Session Authentication via `sp_dc` Cookie Vault
Spotify users authenticate through the session cookie `sp_dc`. This cookie provides direct access to the user's private library:
- **Cookie Mechanism**: Upon logging into Spotify Web Player, Spotify issues an HTTP-only cookie named `sp_dc`.
- **OpenAAMPS 1-Tap Session Linking**:
  When a user links their `sp_dc` cookie in Settings:
  1. The client sends the cookie to the edge endpoint `/api/auth/session`.
  2. The edge passes `Cookie: sp_dc=<value>` to `https://open.spotify.com/get_access_token`.
  3. Spotify returns an authorized access token with private user scopes:
     - `user-read-private`
     - `playlist-read-private`
     - `user-top-read`
     - `user-read-recently-played`
     - `user-library-read`
  4. The client immediately hydrates the user profile, importing:
     - Liked Songs (Top 50 / Full Library)
     - Discover Weekly 2026
     - Release Radar
     - User-created and followed playlists
- **Acoustic Taste Vector Ingestion**: The client calculates the user's acoustic profile (`energy`, `valence`, `danceability`, `acousticness`) based on audio feature vectors extracted from their top tracks, feeding the on-device discovery engine without remote telemetry.

### 3.3 Spotify Canvas Looping Video Scraper
Spotify displays 9:16 vertical looping MP4 video clips ("Canvas") for popular releases:
- **Upstream Host**: `https://canvaz.scdn.co/canvases`
- **Method**: `POST`
- **Protocol**: Protocol Buffers (`application/x-protobuf`)
- **Payload Schema**:
  ```json
  {
    "tracks": [
      {
        "track_uri": "spotify:track:<track_id>"
      }
    ]
  }
  ```
- **Edge Resolution Strategy**:
  1. The edge gateway issues an authenticated POST request using the cached token and mobile client headers (`User-Agent: Spotify/8.8.84 iOS/17.4`).
  2. The binary protobuf response is decoded to extract direct CDN video paths (`https://canvaz.scdn.co/canvases/...mp4`).
  3. The mobile player ([`player_view.dart`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/lib/views/player_view.dart)) renders the looping MP4 video as a hardware-accelerated background layer underneath playback controls, complete with ambient color breathing and a 1-tap Canvas visibility toggle.

### 3.4 DRM Decoupling: Audio Resolution & HTTP 206 Byte-Range Proxy
Spotify encrypts raw audio binaries with Widevine DRM, requiring proprietary decryption keys restricted to certified closed clients. OpenAAMPS bypasses this restriction by decoupling metadata from audio delivery:
1. **Metadata & ISRC Extraction**: OpenAAMPS scrapes exact track metadata (Title, Artist, Album, Duration, International Standard Recording Code `ISRC`) via Spotify's catalog endpoints.
2. **Lossless Stream Matching**: The track metadata is resolved against high-fidelity audio streams via `YoutubeExplode` and direct audio endpoints:
   - Primary: itag 140 (AAC 320kbps stereo) or itag 251 (OPUS 160kbps).
   - High-Res Local / Cloud: 24-bit 96kHz FLAC audio when available.
   - Fallback: itag 18 (360p MP4 muxed AAC stereo with `ratebypass=yes`).
3. **HTTP 206 Partial Content Proxy** ([`cloudflare/src/index.ts`](file:///d:/Code/Projects/raspberry-pi-music-player/cloudflare/src/index.ts)):
   - Native Android ExoPlayer and iOS AVPlayer require standard HTTP Range header support (`Range: bytes=start-end`) for fluid seeking and scrubbing.
   - Direct media CDN links frequently fail or drop range headers due to ISP throttling, token expiration, and strict CORS restrictions.
   - The Cloudflare proxy sits between the client and the media stream, parsing the incoming `Range` header, fetching upstream chunks, and responding with `HTTP 206 Partial Content` along with:
     ```http
     HTTP/1.1 206 Partial Content
     Accept-Ranges: bytes
     Content-Range: bytes <start>-<end>/<total>
     Content-Type: audio/mp4
     Access-Control-Allow-Origin: *
     ```
   - This provides instantaneous scrubbing and zero buffering latency.

### 3.5 Millisecond Synchronized LRC Lyrics
- **Edge Endpoint**: `GET /api/lyrics?title=...&artist=...&duration=...`
- Resolves synchronized lyrics through Cloudflare KV cache with multi-tiered fallback:
  1. Internal Edge Lyrics Cache (KV store keyed by acoustic hash).
  2. LRCLIB public mirror API.
  3. Syllable-level token parser (`[mm:ss.xx]`, word tokens `<mm:ss.xx>`, and translation tracks).
- Renders in [`lyrics_view.dart`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/lib/views/lyrics_view.dart) with auto-scrolling, spring animations, and active line glow.

---

## 4. OpenAAMPS Mobile Client Architecture

### 4.1 Native In-App APK Auto-Updater Pipeline
OpenAAMPS incorporates a fully native in-app auto-update engine on Android, eliminating browser redirects and third-party store friction:

```
[ Update Check via GitHub Releases API / Cloudflare Edge ]
                           |
                           v
             [ Update Available Sheet (v1.2.7) ]
                           | User Taps "Download & Install Update"
                           v
  [ Streaming Chunk Downloader (tempDir/openaamps-v1.2.7.apk) ]
                           | Real-Time Progress Stream (MBs & Percentage)
                           v
        [ Android 8+ REQUEST_INSTALL_PACKAGES Verification ]
             |                                     |
        Permission Granted                    Permission Denied
             |                                     |
             |                         [ Show Settings Guidance Modal ]
             |                         [ Launch ACTION_MANAGE_UNKNOWN_APP_SOURCES ]
             v                                     |
    [ MethodChannel: installApk ] <----------------+
             |
             v
    [ FileProvider.getUriForFile() -> content:// URI ]
             |
             v
    [ Intent: ACTION_VIEW (application/vnd.android.package-archive) ]
    [ Flags: FLAG_GRANT_READ_URI_PERMISSION | FLAG_ACTIVITY_NEW_TASK ]
             |
             v
    [ Native Android Package Installer Sheet Launched ("Update / Cancel") ]
```

#### Key Implementation Components
1. **Manifest Configuration** ([`AndroidManifest.xml`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/android/app/src/main/AndroidManifest.xml)):
   ```xml
   <uses-permission android:name="android.permission.REQUEST_INSTALL_PACKAGES"/>
   
   <application ...>
       <provider
           android:name="androidx.core.content.FileProvider"
           android:authorities="${applicationId}.fileprovider"
           android:exported="false"
           android:grantUriPermissions="true">
           <meta-data
               android:name="android.support.FILE_PROVIDER_PATHS"
               android:resource="@xml/file_paths" />
       </provider>
   </application>
   ```
2. **FileProvider Storage Declarations** ([`file_paths.xml`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/android/app/src/main/res/xml/file_paths.xml)):
   ```xml
   <?xml version="1.0" encoding="utf-8"?>
   <paths>
       <external-path name="external_files" path="." />
       <external-cache-path name="external_cache" path="." />
       <cache-path name="cache" path="." />
       <files-path name="files" path="." />
   </paths>
   ```
3. **Platform Channel Bridge** ([`MainActivity.kt`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/android/app/src/main/kotlin/com/openaamps/open_aamps/MainActivity.kt)):
   - Exposes MethodChannel `com.openaamps.open_aamps/app_installer`.
   - `installApk(filePath)`: Resolves `FileProvider.getUriForFile()`, sets flags, and starts `ACTION_VIEW` intent.
   - `canRequestPackageInstalls()`: Checks `packageManager.canRequestPackageInstalls()`.
   - `openUnknownAppSourcesSettings()`: Launches `ACTION_MANAGE_UNKNOWN_APP_SOURCES` targeting `package:${packageName}`.
4. **Dart Service Layer** ([`update_service.dart`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/lib/services/update_service.dart)):
   - Downloads binary chunks over HTTP with real-time transfer tracking.
   - Updates progress state (percentage, received bytes, total bytes).
   - Prompts the user with clear guidance if installation permission is required.

### 4.2 Dual-Engine Search & Discovery
Located in [`search_view.dart`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/lib/views/search_view.dart):
- **Concurrent Dispatch**: Queries are dispatched concurrently to Spotify metadata search and YouTube Music audio search.
- **Engine Filter Tabs**:
  - `All Dual-Engine (N)`: Merged, de-duplicated search results ranked by query relevance.
  - `Spotify (N)`: Catalog tracks carrying `#1DB954` badges and Canvas availability flags.
  - `YouTube Music (N)`: Results carrying red/white badges with direct high-bitrate audio tokens.
- **Quick Charts Carousel**: Single-tap exploration for *Top 50 Global*, *Viral 50 Global*, *Today's Top Hits*, *YT Music Trending*, and *Lo-Fi Beats*.

### 4.3 Audiophile Audio DSP & 8D/16D Spatial Audio Engine
Located in [`audio_player_service.dart`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/lib/services/audio_player_service.dart) and [`equalizer_service.dart`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/lib/services/equalizer_service.dart):
- **15-Band Parametric Equalizer**:
  - Frequency centers: 32Hz, 64Hz, 125Hz, 250Hz, 500Hz, 800Hz, 1kHz, 2kHz, 4kHz, 8kHz, 16kHz, etc.
  - Audiophile Presets: Flat, Bass Boost, Vocal Clarity, Treble Air, Acoustic Master, 8D Surround.
- **8D & 16D Binaural Orbital Engine**:
  - Panning Azimuth:
    $$\theta(t) = \omega \cdot t$$
    where $\omega_{8D} = 0.08\text{ rad/s}$ (12.5s orbital period) and $\omega_{16D} = 0.16\text{ rad/s}$ with vertical elevation modulation.
  - Doppler Micro-Pitch Modulation:
    $$\Delta f(t) = 1.0 + 0.008 \cdot \sin(\theta(t))$$
  - Pinna HRTF Treble Attenuation:
    When $\cos(\theta(t)) < 0$ (sound source behind listener), bands between 2.5kHz and 16kHz are attenuated dynamically up to -6.0dB to simulate human ear pinna acoustic shadowing.
- **EBU R128 Loudness Normalization**:
  - Real-time gain adjustment maintaining an integrated loudness target of -14 LUFS, preventing jarring volume jumps between tracks without crushing dynamic peaks.

### 4.4 Dynamic Codec Detection & UI Indicator
In [`player_view.dart`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/lib/views/player_view.dart), an active codec pill highlights the real-time stream fidelity:
- **FLAC 24-bit 96kHz**: High-resolution lossless audio.
- **AAC 320kbps**: Studio-quality streaming equivalent to Spotify Premium.
- **OPUS 160kbps**: Low-latency, efficient mobile bandwidth streaming.

### 4.5 Multi-Device Jamming / Party Mode
Located in [`party_service.dart`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/lib/services/party_service.dart):
- **Dual Transport Options**:
  1. Edge Rooms: Cloudflare KV-backed WebSocket sessions for global remote listening.
  2. Local P2P Subnet: UDP broadcast discovery on port 8765 for local Wi-Fi / Hotspot sessions with sub-25ms latency.
- **Host / Guest Sync**:
  - Host broadcasts timestamped playback position:
    $$T_{\text{target}} = T_{\text{playback}} + (T_{\text{now}} - T_{\text{sent}})$$
  - Guests synchronize playback positions and submit tracks to the shared party queue.

---

## 5. Pi-AAMPS Hardware Streamer Architecture

The Raspberry Pi hardware streamer (`backend/`) transforms a Raspberry Pi 4/5 or Zero 2W into a dedicated audiophile DAC streamer:
1. **Bit-Perfect DAC Output**:
   - Audio rendered through PipeWire and ALSA direct hardware drivers, bypassing standard operating system audio resamplers.
   - Supports USB DACs (e.g., Schiit, Topping, AudioQuest Dragonfly) and I2S DAC HATs (HiFiBerry DAC+ Pro).
2. **FastAPI Microservice (Port 8000)**:
   - Exposes REST and WebSocket endpoints for play, pause, seek, volume, and queue management.
   - Transmits live hardware telemetry: CPU temperature, core load, RAM usage, DAC sample rate, and buffer health.
3. **Discord Rich Presence Daemon** ([`discord_rpc.py`](file:///d:/Code/Projects/raspberry-pi-music-player/backend/discord_rpc.py)):
   - Broadcasts real-time listening status, track titles, album art, and elapsed time to Discord.
4. **Bluetooth A2DP Sink** ([`bluetooth_service.py`](file:///d:/Code/Projects/raspberry-pi-music-player/backend/bluetooth_service.py)):
   - Operates a BlueZ A2DP sink to accept wireless audio streams from smartphones and laptops.

---

## 6. Complete Directory Structure

```
raspberry-pi-music-player/
|-- CONTEXT.md                                    # Master architectural context & blueprint (this file)
|-- README.md                                     # Repository overview & quickstart guide
|-- CHANGELOG.md                                  # Complete release history
|-- .gitignore                                    # Git hygiene configuration
|-- .github/workflows/
|   |-- android-build.yml                         # Automated standalone Android Release APK build
|   |-- ios-build.yml                             # Standalone iOS IPA packaging (AltStore / TrollStore)
|   `-- release.yml                               # Unified multi-platform release pipeline
|-- cloudflare/                                   # Cloudflare Edge Gateway
|   |-- package.json                              # Worker dependencies & build scripts
|   |-- tsconfig.json                             # TypeScript compiler configuration (DOM, ES2021)
|   |-- wrangler.toml                             # Cloudflare Worker deployment manifest
|   `-- src/
|       `-- index.ts                              # Edge gateway implementation
|-- backend/                                      # Python FastAPI hardware streamer
|   |-- main.py                                   # REST API endpoints, WebSockets, telemetry
|   |-- player.py                                 # MPV / ALSA bit-perfect playback engine
|   |-- youtube.py                                # YouTube stream resolver
|   |-- bluetooth_service.py                      # BlueZ A2DP sink manager
|   |-- hifi_services.py                          # Hardware DAC telemetry & thermal monitor
|   |-- discord_rpc.py                            # Discord Rich Presence daemon
|   `-- party_service.py                          # Multi-room synchronized jamming backend
|-- frontend/                                     # Web player & distribution hub
|   |-- index.html                                # Browser Hi-Fi web player
|   |-- download.html                             # App showcase & binary installer page
|   |-- altstore.json                             # AltStore repository feed
|   `-- assets/                                   # Icons, branding, vector badges
|-- mobile/                                       # Flutter mobile application (OpenAAMPS)
|   |-- pubspec.yaml                              # Version 1.2.7+23 specification
|   |-- android/
|   |   |-- app/
|   |   |   |-- build.gradle.kts                  # Android build config (SDK 36, applicationId)
|   |   |   |-- src/main/AndroidManifest.xml      # REQUEST_INSTALL_PACKAGES, FileProvider
|   |   |   |-- src/main/res/xml/file_paths.xml   # FileProvider path definitions
|   |   |   `-- src/main/kotlin/com/openaamps/open_aamps/
|   |   |       `-- MainActivity.kt               # MethodChannel for in-app APK installer
|   |   `-- local.properties                      # Flutter version 1.2.7 (Build 23)
|   |-- lib/
|   |   |-- models/                               # Domain models (Track, Playlist, UserProfile)
|   |   |-- repositories/                         # Data layer repositories
|   |   |-- services/
|   |   |   |-- firebase_service.dart             # Cloud Firestore real-time engine (concerts, tickets, telemetry)
|   |   |   |-- concert_service.dart              # Pure Concert System & virtual arena telemetry
|   |   |   |-- cloudflare_spotify_service.dart   # Edge gateway client (search, canvas, stream)
|   |   |   |-- spotify_service.dart              # Spotify Web API & embed scraper
|   |   |   |-- youtube_service.dart              # YouTube Explode stream extractor
|   |   |   |-- audio_player_service.dart         # JustAudio, DSP, 8D/16D, and dynamic queue manager
|   |   |   |-- equalizer_service.dart            # 15-band parametric equalizer
|   |   |   |-- lyrics_service.dart               # Edge prioritized synced LRC lyrics
|   |   |   |-- party_service.dart                # Collaborative Jam room sync
|   |   |   |-- pi_aamps_service.dart             # Raspberry Pi DAC casting client
|   |   |   |-- settings_service.dart             # SharedPreferences settings persistence
|   |   |   `-- update_service.dart               # In-app APK downloader & installer bridge
|   |   |-- widgets/                              # Reusable UI components & modals
|   |   |   |-- concert_ticket_pass_modal.dart    # Digital boarding pass ticket with vector QR/barcode
|   |   |   |-- singer_studio_modal.dart          # Singer live telemetry broadcast console
|   |   |   |-- sleep_timer_modal.dart            # Sleep timer with countdown & fade-out
|   |   |   `-- queue_manager_sheet.dart          # Musify/BoomingMusic inspired reorderable queue
|   |   `-- views/                                # HomeView, SearchView, LibraryView, PlayerView, ConcertView, SettingsView
|   `-- test/                                     # Architecture & unit tests
`-- releases/                                     # Output release binaries
    |-- OpenAamps-release.apk                     # Current signed Android APK
    `-- altstore.json                             # AltStore source distribution manifest
```

---

## 7. 9-Week Production Sprint Roadmap

A structured engineering roadmap for the core team to redeploy, scale, and maintain the OpenAAMPS platform:

```
[Weeks 1-2: Core Edge & Auth Decoupling]
- Deploy Cloudflare Worker Edge Gateway across global edge points of presence (`npm run deploy`).
- Implement automatic anonymous token rotation with 5-minute pre-expiry refresh.
- Harden the `sp_dc` cookie session vault for authentic user library imports.
- Establish the HTTP 206 chunked byte-range stream proxy with `Accept-Ranges: bytes`.
- Milestone: Zero-failure anonymous catalog search and 1-tap account sync.

[Weeks 3-4: Multi-Engine Audio Pipeline & Canvas]
- Finalize concurrent query dispatch (Spotify metadata + YouTube 320kbps streams).
- Configure dynamic audio codec fallback: FLAC 24-bit -> AAC 320kbps -> OPUS 160kbps.
- Integrate the Spotify Canvas vertical looping MP4 scraper into the player background layer.
- Deploy the low-latency synchronized LRC lyrics engine with word tokens.
- Milestone: Full-screen player with live Canvas video and syllable-synced lyrics.

[Weeks 5-6: Audiophile DSP & Spatial Audio Core]
- Optimize the 15-band parametric equalizer native bridge for Android and iOS.
- Calibrate the 8D/16D binaural orbital spatial audio engine (Doppler shifts, pinna HRTF).
- Enforce continuous EBU R128 loudness normalization (-14 LUFS target).
- Conduct audio latency benchmarking on physical test devices.
- Milestone: Studio-grade acoustic processing with 0 audio dropout or distortion.

[Weeks 7-8: Hardware Casting & Collaborative Jamming]
- Optimize Raspberry Pi Wi-Fi/UDP streaming bridge with mDNS auto-discovery.
- Deploy Cloudflare KV edge-backed Jam Rooms with sub-25ms synchronization.
- Implement offline-first local P2P Wi-Fi jamming fallback on port 8765.
- Validate native in-app APK installer workflow with SHA-256 package verification.
- Milestone: Simultaneous casting to Pi hardware and multi-device collaborative jamming.

[Week 9: Hardening, Packaging & Release]
- Configure automated GitHub Actions build matrix for Android APK and iOS IPA.
- Validate cross-platform compatibility across Android 12-16 and iOS 16-18.
- Conduct final release audit (0 compiler warnings, 0 lints, strictly zero emojis).
- Deploy production release artifacts to GitHub and the web distribution portal.
- Milestone: Production v1.3.0 release ready for worldwide deployment.
```

---

## 8. Verification & Quality Standards

Every pull request and deployment must satisfy these strict quality gates:

| Component | Target Directory | Verification Command | Required Result |
| :--- | :--- | :--- | :--- |
| **Mobile Client** | `mobile/` | `flutter analyze lib/` | **0 errors, 0 warnings, 0 lints** |
| **Edge Gateway** | `cloudflare/` | `npx tsc --noEmit` | **Clean exit code 0** |
| **Test Suite** | `mobile/` | `flutter test` | **All test suites pass** |
| **Physical Hardware** | Connected Device | `adb install -r ...` | **Streamed install success** |
| **Emoji Policy** | Entire Workspace | Visual & Automated Audit | **Strictly zero emojis** |

---

## 9. Hardware & Deployment Runbook

### Deploy Cloudflare Edge Gateway
```bash
cd cloudflare
npm install
npm run deploy
```

### Build Android Release APK
```bash
cd mobile
flutter build apk --release
```

### Install and Launch on Physical Android Device
```bash
adb devices
adb -s <device_id> install -r build/app/outputs/flutter-apk/app-release.apk
adb -s <device_id> shell am start -n com.aamps.openaamps/com.openaamps.open_aamps.MainActivity
```

### Build iOS IPA (AltStore / TrollStore)
```bash
cd mobile
flutter build ipa --no-codesign
```

### Run Raspberry Pi Backend
```bash
cd backend
python -m uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```

---

## 10. Pure Concert Telemetry System & Virtual Arena Architecture

### 10.1 The Hybrid Virtual & Physical Concert Paradigm
Physical concerts present physical, geographical, and economic limitations for both artists and global listeners. OpenAAMPS introduces a decentralized **Pure Concert System** that bridges physical stadiums and virtual living-room arenas through real-time telemetry, synchronized lighting, live audio streams, and scannable digital passes:
- **Cloud Firestore Synchronization**: Powered by high-speed Firestore document snapshots and collections:
  - `concerts`: Metadata, artist identity, arena status, venue coordinates, virtual stream URL, seat tier pricing, and active setlist.
  - `concert_telemetry`: Real-time stage ambiance (RGB hex, beam pulse rate), current track broadcast, live artist voice announcements, and crowd energy.
  - `tickets`: Cryptographically verifiable user boarding passes with unique pass IDs, seat designations, tier levels, validation timestamps, and gate admittance status.
  - `shoutouts`: Real-time fan chat feed synchronized to the arena jumbotron.
  - `cheers`: Live crowd engagement meter aggregating fan taps into virtual decibel energy.

### 10.2 Real-Time Singer Telemetry Live Studio
Singers and creators host live concerts directly from their mobile device or workstation using the **Singer Live Studio Console** ([`mobile/lib/widgets/singer_studio_modal.dart`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/lib/widgets/singer_studio_modal.dart)):
- **Master Broadcast Switch**: Instantly toggles the concert state from standby to live broadcast across the global cloud.
- **Stage Lighting Ambiance Sync**: Six calibrated stage lighting profiles (Laser Neon `#22C55E`, Cyber Cyan `#06B6D4`, Crimson Flame `#EF4444`, Golden VIP `#EAB308`, Deep Violet `#A855F7`, Pure Strobe `#FFFFFF`) broadcast to all fan devices simultaneously to illuminate screen glow and lightsticks.
- **Live Setlist Broadcaster**: One-tap track broadcasting initiates simultaneous playback on both artist and attendee devices.
- **Microphone Stage Announcements**: Pushes urgent notifications and stage text to the arena top banner.
- **Telemetry Health Dashboard**: Real-time display of active attendees, tickets sold, gross box-office revenue, and live audience cheer energy.

### 10.3 Digital Boarding Pass Ticket Management
Digital ticketing in OpenAAMPS replicates premium airline boarding passes with high-fidelity visual aesthetics ([`mobile/lib/widgets/concert_ticket_pass_modal.dart`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/lib/widgets/concert_ticket_pass_modal.dart)):
- **Tear-Away Perforation**: Custom canvas clip paths and dashed line divider simulating physical ticket perforations and security stubs.
- **Zero-Dependency Vector QR Matrix**: Pure mathematical 21x21 QR finder pattern and alignment matrix painter operating offline with zero external package overhead.
- **Dynamic Code-128 Barcode**: High-contrast vector barcode painter encoding the pass ID for optical laser venue scanners.
- **Gate Check-In Admittance**: One-tap ticket validation updating the ticket status in Firestore to prevent ticket duplication or double-entry.
- **Multi-Pass Wallet Switcher**: Horizontally swipeable pass selector allowing attendees with multiple tier reservations (VIP, Front Row, General Admission) to manage their passes seamlessly.

### 10.4 Musify & BoomingMusic Feature Integration
Synthesizing community-requested features from top open-source music players (Musify and BoomingMusic):
- **Reorderable Playing Queue Manager** ([`mobile/lib/widgets/queue_manager_sheet.dart`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/lib/widgets/queue_manager_sheet.dart)):
  - Drag-and-drop reordering with persistent index realignment.
  - Swipe-to-dismiss track removal with red trash indicator.
  - Pinned "Now Playing" live banner showing current track progress and queue count.
  - Direct actions: Play Next, Remove from Queue, and Clear Upcoming Queue.
- **Smart Sleep Timer Engine** ([`mobile/lib/widgets/sleep_timer_modal.dart`](file:///d:/Code/Projects/raspberry-pi-music-player/mobile/lib/widgets/sleep_timer_modal.dart)):
  - Quick presets: 15m, 30m, 45m, 60m, and End of Song.
  - Custom duration slider (1 to 120 minutes) with real-time countdown badge in the player top bar.
  - Gradual logarithmic volume fade-out over the final 30 seconds to prevent abrupt silence.

### 10.5 AMOLED Dark Aesthetics & Clean Home Screen Policy
To uphold audiophile presentation and user clarity:
- **Zero Promotional Banners**: Removed all extraneous ecosystem banners ("Spotify Live", "YT 320k Lossless", "Pi-Aamps Hi-Fi") from the home feed.
- **Streamlined Quick Actions**: Compact, high-contrast action chips providing direct one-tap routing to the Live Concert Arena, My Tickets Wallet, and Sleep Timer.
- **Pure AMOLED Obsidian Theme**: Deep `#0A0A0C` background with subtle `#16161C` surface cards and refined typography for maximum OLED battery efficiency and visual focus.