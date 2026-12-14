import 'package:flutter_test/flutter_test.dart';
import 'package:open_aamps/models/track.dart';
import 'package:open_aamps/models/playback_source.dart';
import 'package:open_aamps/providers/music_provider.dart';
import 'package:open_aamps/providers/provider_manager.dart';

class FakeMusicProvider extends MusicProvider {
  @override
  final String id;

  final PlaybackSource? result;
  final bool shouldThrow;

  FakeMusicProvider({required this.id, this.result, this.shouldThrow = false});

  @override
  String get name => 'Fake Provider';

  @override
  String get version => '1.0.0';

  @override
  ProviderStatus get status => ProviderStatus.active;

  @override
  Set<ProviderCapability> get capabilities => {
    ProviderCapability.sourceResolution,
  };

  @override
  Future<void> initialize() async {}

  @override
  Future<List<Track>> search(String query, {int limit = 20}) async => [];

  @override
  Future<Track?> getTrack(String id) async => null;

  @override
  Future<PlaybackSource?> resolvePlaybackSource(Track track) async {
    if (shouldThrow) {
      throw Exception('Provider failed');
    }
    return result;
  }
}

void main() {
  late ProviderManager manager;

  final track = Track(
    id: 'test-track',
    title: 'Test Track',
    artist: 'Test Artist',
    artworkUrl: '',
    streamUrl: '',
  );

  PlaybackSource createSource(String providerId) {
    return PlaybackSource(
      uri: Uri.parse('https://example.com/audio.mp3'),
      providerId: providerId,
    );
  }

  setUp(() {
    manager = ProviderManager.forTesting();
  });

  tearDown(() {
    manager.dispose();
  });

  test('uses fallback when primary provider throws', () async {
    final fallbackSource = createSource('fallback');

    manager.setDefaultProvider('primary');
    manager.registerProvider(
      FakeMusicProvider(id: 'primary', shouldThrow: true),
    );
    manager.registerProvider(
      FakeMusicProvider(id: 'fallback', result: fallbackSource),
    );

    final result = await manager.resolveSourceWithFallback(track);

    expect(result, same(fallbackSource));
  });

  test('uses fallback when primary provider returns null', () async {
    final fallbackSource = createSource('fallback');

    manager.setDefaultProvider('primary');
    manager.registerProvider(FakeMusicProvider(id: 'primary'));
    manager.registerProvider(
      FakeMusicProvider(id: 'fallback', result: fallbackSource),
    );

    final result = await manager.resolveSourceWithFallback(track);

    expect(result, same(fallbackSource));
  });

  test('returns null when all providers fail', () async {
    manager.setDefaultProvider('primary');
    manager.registerProvider(
      FakeMusicProvider(id: 'primary', shouldThrow: true),
    );
    manager.registerProvider(
      FakeMusicProvider(id: 'fallback', shouldThrow: true),
    );

    final result = await manager.resolveSourceWithFallback(track);

    expect(result, isNull);
  });
}
