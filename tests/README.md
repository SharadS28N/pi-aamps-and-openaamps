# Backend Test Suite

Automated integration and contract tests for the Pi-AAMPS FastAPI backend and real-time party synchronization engine.

## Test Modules
- `test_api.py`: FastAPI REST endpoint tests covering audio output switching, Bluetooth toggling, Hi-Fi DSP endpoints, playlist CRUD, lyrics proxy, system metrics, and auto-update checks.
- `test_party_service.py`: Real-time party manager unit tests covering room creation, token generation, user joining, playback drift sync, queue management, and voting.

## Running Tests
Run pytest from the repository root:
```bash
# Using pytest directly
pytest

# Or via uv (isolated standalone environment)
uv run pytest
```
Configuration is managed in [`pytest.ini`](../pytest.ini).
