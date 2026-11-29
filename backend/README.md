# Pi-AAMPS Backend Engine

FastAPI-powered audio management and streaming server designed for Raspberry Pi hardware and headless network nodes.

## Module Architecture

| Module | Responsibility |
| :--- | :--- |
| `main.py` | FastAPI application entrypoint, REST route handlers, static asset mounting, and lifecycle events |
| `player.py` | MPV IPC controller interface for low-latency playback, gapless transitions, and volume attenuation |
| `audio_service.py` | ALSA audio routing, hardware output selection (3.5mm jack, USB DAC, I2S HAT, HDMI) |
| `bluetooth_service.py` | BlueZ D-Bus controller for A2DP sink pairing, discovery, and connection state management |
| `party_service.py` | Real-time synchronized room session manager with server timestamp drift compensation |
| `queue_service.py` | Playback queue state machine, history tracking, and queue mutations |
| `hifi_services.py` | Audio DSP processing, 10-band equalizer profiles, loudness compensation, and bit-perfect mode |
| `youtube.py` | Audio stream URL resolver via `yt-dlp` with local cache fallback |
| `websocket.py` | WebSocket pub/sub broadcaster for real-time player state propagation to clients |
| `database.py` | SQLite schema management, connection pools, and playlist/track persistence |
| `config.py` | Environment configurations, port bindings, and directory paths |

## Running the Server
From the repository root:
```bash
python run.py
```
Or directly from `backend/`:
```bash
uvicorn main:app --host 0.0.0.0 --port 8000 --reload
```
