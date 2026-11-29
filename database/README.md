# Pi-AAMPS Database Storage

This directory holds local SQLite database files and migration artifacts for the Pi-AAMPS audio server.

## Overview
- **Active Database**: `pi_aamps.db` (or `piplayer.db` in legacy installations)
- **Engine**: SQLite3
- **ORM / Interface**: `backend/database.py` via Python `sqlite3`
- **Tables**:
  - `playlists`: User-curated playlists and metadata
  - `playlist_tracks`: Association mapping tracks to playlists with ordering
  - `settings`: System configurations, audio device preferences, and hardware volume
  - `history`: Track playback history and timestamp records
  - `rooms`: Ephemeral party-sync session records

## Git Hygiene Note
SQLite binary database files (`*.db`, `*.db-journal`, `*.sqlite`) are ignored by `.gitignore` to prevent committing binary local state to version control.
