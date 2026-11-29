# Pi-AAMPS Web Frontend & PWA Portal

Web-based control interface and application distribution portal served directly by the Raspberry Pi backend.

## Web Applications & Views
- `index.html`: Spotify-style desktop and mobile web player with full queue controls, volume management, and real-time WebSocket state synchronization.
- `download.html`: Direct local APK / IPA download portal with automated device detection, QR codes, and version changelogs.
- `design_showcase.html`: Interactive design showcase exhibiting AMOLED theme tokens, 10-band equalizer mockups, and mobile UI flows.
- `sw.js` & `manifest.json`: Progressive Web App (PWA) service worker enabling standalone home-screen installation on iOS Safari and Android Chrome.

## Serving
The frontend is statically mounted by FastAPI in `backend/main.py` at `/` and accessible via `http://<pi-ip>:8000`.
