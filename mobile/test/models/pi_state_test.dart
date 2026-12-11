
import 'package:flutter_test/flutter_test.dart';
import 'package:open_aamps/models/pi_state.dart';

void main() {
  group('PiAudioDevice Tests', () {
    test('creates audio device with default type', () {
      final device = PiAudioDevice(
        id: 'jack',
        name: 'Headphone Jack',
        active: true,
      );

      expect(device.id, 'jack');
      expect(device.name, 'Headphone Jack');
      expect(device.active, true);
      expect(device.type, 'analog');
    });

    test('creates audio device from JSON', () {
      final device = PiAudioDevice.fromJson({
        'id': 'usb-1',
        'name': 'USB DAC',
        'active': true,
        'type': 'usb',
      });

      expect(device.id, 'usb-1');
      expect(device.name, 'USB DAC');
      expect(device.active, true);
      expect(device.type, 'usb');
    });

    test('uses fallback values for missing JSON fields', () {
      final device = PiAudioDevice.fromJson({});

      expect(device.id, 'jack');
      expect(device.name, 'Audio Output');
      expect(device.active, false);
      expect(device.type, 'analog');
    });
  });

  group('PiState Tests', () {
    test('creates PiState with default values', () {
      final state = PiState();

      expect(state.isConnected, false);
      expect(state.port, 8000);
      expect(state.volume, 60);
      expect(state.isMuted, false);
      expect(state.eqPreset, 'normal');
      expect(state.isPlaying, false);
      expect(state.currentTrackTitle, 'Nothing Playing');
      expect(state.audioDevices, isEmpty);
      expect(state.duration, 0.0);
    });

    test('creates PiState from status and metrics', () {
      final state = PiState.fromStatusAndMetrics(
        status: {
          'player': {
            'volume': 75,
            'equalizer': 'rock',
            'position': 30.5,
            'duration': 210.0,
            'paused': false,
          },
          'current_song': {
            'title': 'Test Song',
            'artist': 'Test Artist',
            'thumbnail': 'cover.png',
            'url': 'song.mp3',
          },
          'audio': [
            {
              'id': 'usb-1',
              'name': 'USB DAC',
              'active': true,
              'type': 'usb',
            },
          ],
        },
        metrics: {
          'cpu_usage_percent': 25.5,
          'memory': {
            'percent': 60.0,
            'used_mb': 600,
            'total_mb': 1024,
          },
          'storage': {
            'used_gb': 20.0,
            'total_gb': 100.0,
            'percent': 20.0,
          },
          'temperature_celsius': 45.0,
          'temperature_fahrenheit': 113.0,
          'hostname': 'test-pi',
          'uptime': '2h',
        },
        btStatus: {'powered': false},
        ip: '192.168.1.10',
        port: 9000,
      );

      expect(state.isConnected, true);
      expect(state.ipAddress, '192.168.1.10');
      expect(state.port, 9000);
      expect(state.volume, 75);
      expect(state.isMuted, false);
      expect(state.eqPreset, 'rock');
      expect(state.isBluetoothEnabled, false);
      expect(state.hostname, 'test-pi');

      expect(state.currentTrackTitle, 'Test Song');
      expect(state.currentArtist, 'Test Artist');
      expect(state.currentArtworkUrl, 'cover.png');
      expect(state.currentTrackUrl, 'song.mp3');
      expect(state.currentPosition, 30.5);
      expect(state.currentDuration, 210.0);
      expect(state.isPlaying, true);

      expect(state.cpuUsage, 25.5);
      expect(state.ramUsage, 60.0);
      expect(state.ramUsedMb, 600);
      expect(state.ramTotalMb, 1024);

      expect(state.tempCelsius, 45.0);
      expect(state.tempFahrenheit, 113.0);
      expect(state.storageUsedGb, 20.0);
      expect(state.storageTotalGb, 100.0);
      expect(state.storagePercent, 20.0);

      expect(state.uptime, '2h');
      expect(state.activeDac, 'USB DAC');
      expect(state.audioDevices.length, 1);
    });

    test('uses fallback values when status fields are missing', () {
      final state = PiState.fromStatusAndMetrics(
        status: {},
        ip: '127.0.0.1',
      );

      expect(state.isConnected, true);
      expect(state.volume, 60);
      expect(state.eqPreset, 'normal');
      expect(state.currentTrackTitle, 'Nothing Playing');
      expect(state.currentArtist, 'pi-aamps Hub');
      expect(state.isPlaying, false);
      expect(state.currentPosition, 0.0);
      expect(state.currentDuration, 0.0);
      expect(state.audioDevices, isEmpty);
    });

    test('detects muted state when player volume is zero', () {
      final state = PiState.fromStatusAndMetrics(
        status: {
          'player': {'volume': 0},
        },
        ip: '127.0.0.1',
      );

      expect(state.volume, 0);
      expect(state.isMuted, true);
    });

    test('uses active audio device as active DAC', () {
      final state = PiState.fromStatusAndMetrics(
        status: {
          'audio': [
            {
              'id': 'analog-1',
              'name': 'Analog Output',
              'active': false,
            },
            {
              'id': 'usb-1',
              'name': 'USB DAC',
              'active': true,
            },
          ],
        },
        ip: '127.0.0.1',
      );

      expect(state.activeDac, 'USB DAC');
    });

    test('copyWith updates selected properties', () {
      final original = PiState();

      final updated = original.copyWith(
        isConnected: true,
        volume: 85,
        isPlaying: true,
        currentTrackTitle: 'New Song',
        cpuUsage: 35.5,
      );

      expect(updated.isConnected, true);
      expect(updated.volume, 85);
      expect(updated.isPlaying, true);
      expect(updated.currentTrackTitle, 'New Song');
      expect(updated.cpuUsage, 35.5);

      expect(updated.port, original.port);
      expect(updated.eqPreset, original.eqPreset);
      expect(updated.hostname, original.hostname);
    });

    test('copyWith preserves original state', () {
      final original = PiState(volume: 50);

      final updated = original.copyWith(volume: 90);

      expect(original.volume, 50);
      expect(updated.volume, 90);
    });
  });
}

