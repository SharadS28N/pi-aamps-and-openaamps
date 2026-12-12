
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:open_aamps/services/settings_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SettingsService service;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    service = SettingsService();

    // Allow the asynchronous settings load to finish.
    await Future<void>.delayed(const Duration(milliseconds: 50));
  });

  tearDown(() {
    service.dispose();
  });

  group('SettingsService defaults', () {
    test('loads default settings when preferences are empty', () {
      expect(service.playerStyle, PlayerStyle.modern);
      expect(service.backgroundStyle, BackgroundStyle.customWallpaper);
      expect(service.accentVibe, AccentVibe.spotifyGreen);
      expect(service.equalizerPreset, EqualizerPreset.flat);
      expect(service.customWallpaperUrl,
          SettingsService.defaultCustomWallpaper);
      expect(service.playbackSpeed, 1.0);
      expect(service.pitch, 1.0);
      expect(service.crossfadeDuration, 3.0);
      expect(service.loudnessNormalization, true);
      expect(service.autoDownloadFavorites, true);
      expect(service.autoCacheOnPlay, false);
      expect(service.enableSpotifyCanvas, true);
      expect(service.showWallpaperOnHome, true);
    });

    test('returns the correct accent color', () async {
      await service.setAccentVibe(AccentVibe.electricRed);

      expect(service.accentColor, const Color(0xFFEF4444));
    });
  });

  group('Settings persistence', () {
    test('saves and restores player style', () async {
      await service.setPlayerStyle(PlayerStyle.vinyl);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('pref_player_style'), PlayerStyle.vinyl.index);
    });

    test('saves background style', () async {
      await service.setBackgroundStyle(BackgroundStyle.deepNebula);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('pref_bg_style'),
          BackgroundStyle.deepNebula.index);
    });

    test('saves accent vibe', () async {
      await service.setAccentVibe(AccentVibe.cyberCyan);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('pref_accent_vibe'),
          AccentVibe.cyberCyan.index);
    });

    test('saves playback settings', () async {
      await service.setPlaybackSpeed(1.5);
      await service.setPitch(1.2);
      await service.setCrossfade(5.0);

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getDouble('pref_playback_speed'), 1.5);
      expect(prefs.getDouble('pref_pitch'), 1.2);
      expect(prefs.getDouble('pref_crossfade'), 5.0);
    });

    test('saves boolean preferences', () async {
      await service.setLoudnessNormalization(false);
      await service.setAutoDownloadFavorites(false);
      await service.setAutoCacheOnPlay(true);
      await service.setEnableSpotifyCanvas(false);
      await service.setShowWallpaperOnHome(false);

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getBool('pref_loudness_norm'), false);
      expect(prefs.getBool('pref_auto_download_favs'), false);
      expect(prefs.getBool('pref_auto_cache_play'), true);
      expect(prefs.getBool('pref_enable_spotify_canvas'), false);
      expect(prefs.getBool('pref_show_wallpaper_home'), false);
    });

    test('trims and saves Gemini API key', () async {
      await service.setGeminiApiKey('  test-api-key  ');

      final prefs = await SharedPreferences.getInstance();

      expect(service.geminiApiKey, 'test-api-key');
      expect(prefs.getString('pref_gemini_api_key'), 'test-api-key');
    });
  });

  group('Wallpaper handling', () {
    test('trims wallpaper URLs', () {
      expect(
        SettingsService.sanitizeWallpaperUrl(
            '  https://example.com/wallpaper.jpg  '),
        'https://example.com/wallpaper.jpg',
      );
    });

    test('returns empty string for empty wallpaper URL', () {
      expect(SettingsService.sanitizeWallpaperUrl('   '), '');
    });

    test('normalizes Reddit image URLs', () {
      expect(
        SettingsService.sanitizeWallpaperUrl(
            'https://i.redd.it/abcdefgh1234.png'),
        'https://i.redd.it/abcdefgh1234.jpg',
      );
    });

    test('uses default wallpaper when an empty URL is saved', () async {
      await service.setCustomWallpaperUrl('');

      expect(service.customWallpaperUrl,
          SettingsService.defaultCustomWallpaper);
      expect(service.backgroundStyle, BackgroundStyle.customWallpaper);
    });

    test('saves custom wallpaper and background style', () async {
      await service.setCustomWallpaperUrl(
          'https://example.com/custom.jpg');

      final prefs = await SharedPreferences.getInstance();

      expect(service.customWallpaperUrl,
          'https://example.com/custom.jpg');
      expect(prefs.getString('pref_custom_wallpaper'),
          'https://example.com/custom.jpg');
      expect(prefs.getInt('pref_bg_style'),
          BackgroundStyle.customWallpaper.index);
    });
  });

  group('Notifications', () {
    test('notifies listeners when a setting changes', () async {
      var notificationCount = 0;

      service.addListener(() {
        notificationCount++;
      });

      await service.setPlaybackSpeed(1.25);

      expect(notificationCount, 1);
    });
  });
}

