import 'package:flutter/material.dart';
import '../models/track.dart';
import '../services/audio_player_service.dart';
import '../services/pi_aamps_service.dart';
import '../services/account_service.dart';
import '../services/youtube_service.dart';
import '../services/settings_service.dart';
import '../services/download_service.dart';
import '../widgets/account_switcher_modal.dart';
import '../widgets/output_target_modal.dart';
import '../widgets/app_alert.dart';
import '../widgets/concert_ticket_pass_modal.dart';
import '../widgets/sleep_timer_modal.dart';
import 'settings_view.dart';
import 'concert_view.dart';
import 'stats_view.dart';
import 'artist_view.dart';
import '../services/concert_service.dart';
import '../services/integration_service.dart';
import '../services/artist_metadata_service.dart';
import '../widgets/artist_portrait.dart';
import '../services/cloudflare_spotify_service.dart';

class HomeView extends StatefulWidget {
  final Function(Track) onPlayTrack;
  final AudioTarget? currentTarget;
  final PiAampsService? piService;
  final AudioPlayerService? audioService;

  const HomeView({
    super.key,
    required this.onPlayTrack,
    this.currentTarget,
    this.piService,
    this.audioService,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  String _selectedCategory = 'Feel good';
  bool _isLoadingCategory = false;
  bool _showAllQuickPicks = false;

  final List<String> _categories = [
    'Feel good',
    'Sad',
    'Energize',
    'Relax',
    'Romance',
    'Focus',
    'Pop',
    'Rock',
    'Hip Hop',
  ];

  List<Map<String, String>> get _currentArtists => ArtistMetadataService.instance.getDynamicArtists();

  final Map<String, List<Track>> _categoryCache = {};

  final Map<String, List<Track>> _seedCategories = {
    'Feel good': [
      Track(
        id: 'G7KNmW9a75Y',
        title: 'Flowers',
        artist: 'Miley Cyrus',
        album: 'Endless Summer Vacation',
        duration: const Duration(minutes: 3, seconds: 20),
        artworkUrl: 'https://i.ytimg.com/vi/G7KNmW9a75Y/hqdefault.jpg',
        streamUrl: '',
        codec: 'AAC 320kbps',
      ),
      Track(
        id: 'H5v3kku4y6Q',
        title: 'As It Was',
        artist: 'Harry Styles',
        album: "Harry's House",
        duration: const Duration(minutes: 2, seconds: 47),
        artworkUrl: 'https://i.ytimg.com/vi/H5v3kku4y6Q/hqdefault.jpg',
        streamUrl: '',
        codec: 'AAC 320kbps',
      ),
      Track(
        id: 'TUVcZfQe-Kw',
        title: 'Levitating',
        artist: 'Dua Lipa',
        album: 'Future Nostalgia',
        duration: const Duration(minutes: 3, seconds: 23),
        artworkUrl: 'https://i.ytimg.com/vi/TUVcZfQe-Kw/hqdefault.jpg',
        streamUrl: '',
        codec: 'OPUS 160kbps',
      ),
      Track(
        id: '4NRXx6U8ABQ',
        title: 'Blinding Lights',
        artist: 'The Weeknd',
        album: 'After Hours',
        duration: const Duration(minutes: 3, seconds: 20),
        artworkUrl: 'https://i.ytimg.com/vi/4NRXx6U8ABQ/hqdefault.jpg',
        streamUrl: '',
        codec: 'OPUS 160kbps',
      ),
      Track(
        id: 'fJ9rUzIMcZQ',
        title: 'Bohemian Rhapsody',
        artist: 'Queen',
        album: 'A Night at the Opera',
        duration: const Duration(minutes: 5, seconds: 55),
        artworkUrl: 'https://i.ytimg.com/vi/fJ9rUzIMcZQ/hqdefault.jpg',
        streamUrl: '',
        codec: 'FLAC 24-bit',
      ),
    ],
    'Sad': [
      Track(
        id: 'rYEDA3JcQqw',
        title: 'Rolling in the Deep',
        artist: 'Adele',
        album: '21',
        duration: const Duration(minutes: 3, seconds: 48),
        artworkUrl: 'https://i.ytimg.com/vi/rYEDA3JcQqw/hqdefault.jpg',
        streamUrl: '',
        codec: 'FLAC 24-bit',
      ),
      Track(
        id: 'bCuhuePlP8o',
        title: 'Someone You Loved',
        artist: 'Lewis Capaldi',
        album: 'Divinely Uninspired',
        duration: const Duration(minutes: 3, seconds: 2),
        artworkUrl: 'https://i.ytimg.com/vi/bCuhuePlP8o/hqdefault.jpg',
        streamUrl: '',
        codec: 'AAC 320kbps',
      ),
      Track(
        id: 'HUHC9tYz8ik',
        title: 'When the Party\'s Over',
        artist: 'Billie Eilish',
        album: 'WHEN WE ALL FALL ASLEEP',
        duration: const Duration(minutes: 3, seconds: 16),
        artworkUrl: 'https://i.ytimg.com/vi/HUHC9tYz8ik/hqdefault.jpg',
        streamUrl: '',
        codec: 'OPUS 160kbps',
      ),
      Track(
        id: 'RBumgq5yVrA',
        title: 'Let Her Go',
        artist: 'Passenger',
        album: 'All the Little Lights',
        duration: const Duration(minutes: 4, seconds: 12),
        artworkUrl: 'https://i.ytimg.com/vi/RBumgq5yVrA/hqdefault.jpg',
        streamUrl: '',
        codec: 'AAC 320kbps',
      ),
    ],
    'Energize': [
      Track(
        id: '34Na4j8AVgA',
        title: 'Starboy',
        artist: 'The Weeknd ft. Daft Punk',
        album: 'Starboy (Deluxe)',
        duration: const Duration(minutes: 3, seconds: 50),
        artworkUrl: 'https://i.ytimg.com/vi/34Na4j8AVgA/hqdefault.jpg',
        streamUrl: '',
        codec: 'FLAC 24-bit',
      ),
      Track(
        id: '_ovdm2yX4MA',
        title: 'Wake Me Up',
        artist: 'Avicii',
        album: 'True',
        duration: const Duration(minutes: 4, seconds: 9),
        artworkUrl: 'https://i.ytimg.com/vi/_ovdm2yX4MA/hqdefault.jpg',
        streamUrl: '',
        codec: 'AAC 320kbps',
      ),
      Track(
        id: 'kXYiU_JCYtU',
        title: 'Numb',
        artist: 'Linkin Park',
        album: 'Meteora',
        duration: const Duration(minutes: 3, seconds: 7),
        artworkUrl: 'https://i.ytimg.com/vi/kXYiU_JCYtU/hqdefault.jpg',
        streamUrl: '',
        codec: 'FLAC 24-bit',
      ),
    ],
    'Relax': [
      Track(
        id: 'jfKfPfyJRdk',
        title: 'Lofi Hip Hop Beats - Chill Session',
        artist: 'Lofi Girl',
        album: 'Chilled Beats 2026',
        duration: const Duration(minutes: 3, seconds: 45),
        artworkUrl: 'https://i.ytimg.com/vi/jfKfPfyJRdk/hqdefault.jpg',
        streamUrl: '',
        codec: 'AAC 320kbps',
      ),
      Track(
        id: '5yx6BWlEVcY',
        title: 'Stay With Me',
        artist: 'Miki Matsubara',
        album: 'Pocket Park',
        duration: const Duration(minutes: 4, seconds: 59),
        artworkUrl: 'https://i.ytimg.com/vi/5yx6BWlEVcY/hqdefault.jpg',
        streamUrl: '',
        codec: 'AAC 320kbps',
      ),
    ],
    'Romance': [
      Track(
        id: 'lp-EO5I60KA',
        title: 'Thinking Out Loud',
        artist: 'Ed Sheeran',
        album: 'x (Deluxe)',
        duration: const Duration(minutes: 4, seconds: 41),
        artworkUrl: 'https://i.ytimg.com/vi/lp-EO5I60KA/hqdefault.jpg',
        streamUrl: '',
        codec: 'AAC 320kbps',
      ),
      Track(
        id: 'JGwWNGJdvx8',
        title: 'Shape of You',
        artist: 'Ed Sheeran',
        album: '÷ (Divide)',
        duration: const Duration(minutes: 3, seconds: 53),
        artworkUrl: 'https://i.ytimg.com/vi/JGwWNGJdvx8/hqdefault.jpg',
        streamUrl: '',
        codec: 'AAC 320kbps',
      ),
    ],
    'Focus': [
      Track(
        id: 'pUZa33hSYWg',
        title: 'Experience',
        artist: 'Ludovico Einaudi',
        album: 'In a Time Lapse',
        duration: const Duration(minutes: 5, seconds: 15),
        artworkUrl: 'https://i.ytimg.com/vi/pUZa33hSYWg/hqdefault.jpg',
        streamUrl: '',
        codec: 'FLAC 24-bit',
      ),
      Track(
        id: '1d4C1ZQKfq4',
        title: 'Interstellar Main Theme',
        artist: 'Hans Zimmer',
        album: 'Interstellar OST',
        duration: const Duration(minutes: 4, seconds: 5),
        artworkUrl: 'https://i.ytimg.com/vi/1d4C1ZQKfq4/hqdefault.jpg',
        streamUrl: '',
        codec: 'FLAC 24-bit',
      ),
    ],
    'Pop': [
      Track(
        id: 'b1kbLwvqugk',
        title: 'Anti-Hero',
        artist: 'Taylor Swift',
        album: 'Midnights',
        duration: const Duration(minutes: 3, seconds: 20),
        artworkUrl: 'https://i.ytimg.com/vi/b1kbLwvqugk/hqdefault.jpg',
        streamUrl: '',
        codec: 'AAC 320kbps',
      ),
    ],
    'Rock': [
      Track(
        id: 'hTWKbfoikeg',
        title: 'Smells Like Teen Spirit',
        artist: 'Nirvana',
        album: 'Nevermind',
        duration: const Duration(minutes: 5, seconds: 1),
        artworkUrl: 'https://i.ytimg.com/vi/hTWKbfoikeg/hqdefault.jpg',
        streamUrl: '',
        codec: 'FLAC 24-bit',
      ),
    ],
    'Hip Hop': [
      Track(
        id: 'tvTRZJ-4EyI',
        title: 'HUMBLE.',
        artist: 'Kendrick Lamar',
        album: 'DAMN.',
        duration: const Duration(minutes: 2, seconds: 57),
        artworkUrl: 'https://i.ytimg.com/vi/tvTRZJ-4EyI/hqdefault.jpg',
        streamUrl: '',
        codec: 'OPUS 160kbps',
      ),
    ],
  };

  List<Track> _quickPicks = [];
  List<Track> _spotifyTop50 = [];
  List<Track> _spotifyViral50 = [];
  bool _showViral50 = false;
  bool _isLoadingSpotifyCharts = false;

  @override
  void initState() {
    super.initState();
    AccountService.instance.addListener(_refresh);
    SettingsService.instance.addListener(_refresh);
    _quickPicks = List.from(_seedCategories['Feel good']!);
    _fetchCategoryFromYoutube('Feel good');
    _loadSpotifyCharts();
  }

  Future<void> _loadSpotifyCharts() async {
    if (_isLoadingSpotifyCharts) return;
    setState(() => _isLoadingSpotifyCharts = true);
    try {
      final charts = await CloudflareSpotifyService.instance.fetchCharts();
      final top50 = charts['top50']?['tracks'] as List<Track>? ?? [];
      final viral50 = charts['viral50']?['tracks'] as List<Track>? ?? [];
      if (mounted) {
        setState(() {
          if (top50.isNotEmpty) _spotifyTop50 = top50;
          if (viral50.isNotEmpty) _spotifyViral50 = viral50;
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoadingSpotifyCharts = false);
    }
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    AccountService.instance.removeListener(_refresh);
    SettingsService.instance.removeListener(_refresh);
    super.dispose();
  }

  Future<void> _selectCategory(String cat) async {
    setState(() {
      _selectedCategory = cat;
      _quickPicks = List.from(_categoryCache[cat] ?? _seedCategories[cat] ?? _seedCategories['Feel good']!);
    });

    if (!_categoryCache.containsKey(cat)) {
      await _fetchCategoryFromYoutube(cat);
    }
  }

  Future<void> _fetchCategoryFromYoutube(String category) async {
    if (_isLoadingCategory) return;
    setState(() => _isLoadingCategory = true);

    try {
      final query = '$category top music hits playlist';
      final tracks = await YoutubeService().searchTracks(query);
      if (tracks.isNotEmpty && mounted) {
        setState(() {
          _categoryCache[category] = tracks;
          if (_selectedCategory == category) {
            _quickPicks = tracks;
          }
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLoadingCategory = false);
    }
  }

  String _customQuickPickBias = '';

  void _openCustomizeQuickPicksModal() {
    final textController = TextEditingController(text: _customQuickPickBias);
    final accent = SettingsService.instance.accentColor;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF0F0F0F),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Customize Quick Picks',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white70),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const Text(
                    'Tailor your real-time recommendations with custom genres, artist influences, or acoustic vibes.',
                    style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'FAVORITE VIBE & GENRES',
                    style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((cat) {
                      final isSelected = cat == _selectedCategory;
                      return ChoiceChip(
                        label: Text(
                          cat,
                          style: TextStyle(
                            color: isSelected ? Colors.black : Colors.white,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: accent == Colors.white ? Colors.white : accent,
                        backgroundColor: const Color(0xFF1A1A1A),
                        side: BorderSide(
                          color: isSelected ? Colors.transparent : Colors.white10,
                        ),
                        onSelected: (selected) {
                          setModalState(() {
                            _selectCategory(cat);
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'CUSTOM ARTIST OR KEYWORD BIAS',
                    style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.white12),
                    ),
                    child: TextField(
                      controller: textController,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                      decoration: const InputDecoration(
                        hintText: 'e.g. Coldplay, Acoustic Guitar, Lo-Fi, Synthwave',
                        hintStyle: TextStyle(color: Colors.white38, fontSize: 12),
                        prefixIcon: Icon(Icons.search_rounded, color: Colors.white38, size: 18),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent == Colors.white ? Colors.white : accent,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 18),
                      label: const Text('Apply & Regenerate Picks', style: TextStyle(fontWeight: FontWeight.bold)),
                      onPressed: () async {
                        final query = textController.text.trim();
                        setState(() {
                          _customQuickPickBias = query;
                        });
                        Navigator.pop(context);
                        if (query.isNotEmpty) {
                          await _fetchCategoryFromYoutube(query);
                        } else {
                          await _fetchCategoryFromYoutube(_selectedCategory);
                        }
                        if (mounted) {
                          AppAlert.show(
                            this.context,
                            'Quick Picks regenerated for ${query.isNotEmpty ? query : _selectedCategory}',
                            icon: Icons.check_circle_rounded,
                            isSuccess: true,
                          );
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
          },
        );
      },
    );
  }

  Future<void> _playArtist(String artistName) async {
    AppAlert.show(context, 'Loading $artistName tracks...', icon: Icons.music_note_rounded);
    try {
      final tracks = await YoutubeService().searchTracks('$artistName greatest hits');
      if (tracks.isNotEmpty && mounted) {
        widget.onPlayTrack(tracks.first);
        return;
      }
    } catch (_) {}

    final match = _quickPicks.where((t) => t.artist.toLowerCase().contains(artistName.toLowerCase())).firstOrNull;
    if (match != null) {
      widget.onPlayTrack(match);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsService.instance;
    final showAmbientWallpaper = settings.showWallpaperOnHome && settings.customWallpaperUrl.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: Stack(
        children: [
          // Ambient Wallpaper Header Backdrop (Spotify Style)
          if (showAmbientWallpaper)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 260,
              child: ShaderMask(
                shaderCallback: (rect) {
                  return const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black87,
                      Colors.transparent,
                    ],
                    stops: [0.0, 1.0],
                  ).createShader(rect);
                },
                blendMode: BlendMode.dstIn,
                child: Opacity(
                  opacity: 0.28,
                  child: Image.network(
                    settings.customWallpaperUrl,
                    fit: BoxFit.cover,
                    headers: const {
                      'User-Agent':
                          'Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0 Mobile Safari/537.36',
                    },
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),

          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20.0, 12.0, 20.0, 110.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Header with Monochrome Branding & Action Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFF141414),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1),
                              ),
                              child: Center(
                                child: Icon(Icons.graphic_eq_rounded, color: settings.accentColor, size: 20),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Flexible(
                              child: Text(
                                'OpenAamps',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: -0.5,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.all(6),
                            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                            icon: const Icon(Icons.bar_chart_rounded, color: Colors.white70, size: 20),
                            tooltip: 'Stats & AI Music DNA',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const StatsView()),
                              );
                            },
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.all(6),
                            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                            icon: const Icon(Icons.speaker_group_outlined, color: Colors.white70, size: 20),
                            tooltip: 'Audio Output & Streamer',
                            onPressed: () {
                              final audio = widget.audioService;
                              showModalBottomSheet(
                                context: context,
                                backgroundColor: Colors.transparent,
                                builder: (modalCtx) => OutputTargetModal(
                                  currentTarget: audio?.target ?? AudioTarget.phoneLocal,
                                  onSelectTarget: (target) => audio?.setAudioTarget(target),
                                  piService: PiAampsService.instance,
                                ),
                              );
                            },
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.all(6),
                            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                            icon: const Icon(Icons.settings_outlined, color: Colors.white70, size: 20),
                            tooltip: 'Settings & Profile',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => SettingsView(audioService: widget.audioService)),
                              );
                            },
                          ),
                          GestureDetector(
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder: (context) => AccountSwitcherModal(
                                  accountService: AccountService.instance,
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.only(left: 4.0),
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: const Color(0xFF222222),
                                backgroundImage: AccountService.instance.activeAccount.avatarUrl.isNotEmpty
                                    ? NetworkImage(AccountService.instance.activeAccount.avatarUrl)
                                    : null,
                                child: AccountService.instance.activeAccount.avatarUrl.isEmpty
                                    ? const Icon(Icons.person_rounded, size: 16, color: Colors.white)
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
              const SizedBox(height: 14),

              // Plain & Sleek Quick Actions: Concerts, My Tickets, Sleep Timer
              _buildCleanQuickActionsBar(context),
              const SizedBox(height: 16),

              // Reference Image 2 Screen 1: Bold Display Heading
              const Text(
                'Let The Music\nTake You Away',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 20),

              // Reference Image 2 Screen 1: Recent Squircle Cards
              _buildRecentSection(SettingsService.instance.accentColor),
              const SizedBox(height: 18),

              // OpenAAMPS Live Concert Arena Hero Banner (Online Livestream & Physical Stage)
              _buildConcertLiveArenaBanner(SettingsService.instance.accentColor),
              const SizedBox(height: 18),

              // Category / Mood Filter Chips (Monochrome)
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final isSelected = cat == _selectedCategory;
                    final accent = SettingsService.instance.accentColor;
                    return ChoiceChip(
                      label: Text(
                        cat,
                        style: TextStyle(
                          color: isSelected ? (accent.computeLuminance() > 0.5 ? Colors.black : Colors.white) : Colors.white,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                      selected: isSelected,
                      selectedColor: accent,
                      backgroundColor: const Color(0xFF141414),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? accent : Colors.white.withValues(alpha: 0.1),
                        ),
                      ),
                      onSelected: (selected) => _selectCategory(cat),
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              // Quick Picks Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        const Flexible(
                          child: Text(
                            'Quick picks',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${_quickPicks.length} tracks',
                            style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        if (_isLoadingCategory) ...[
                          const SizedBox(width: 8),
                          const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white70),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.tune_rounded, color: Colors.white70, size: 20),
                        tooltip: 'Customize Quick Picks',
                        onPressed: _openCustomizeQuickPicksModal,
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() => _showAllQuickPicks = !_showAllQuickPicks);
                        },
                        child: Text(
                          _showAllQuickPicks ? 'Show less' : 'See all (${_quickPicks.length})',
                          style: const TextStyle(color: Color(0xFFA1A1AA)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),

              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _showAllQuickPicks ? _quickPicks.length : (_quickPicks.length > 5 ? 5 : _quickPicks.length),
                separatorBuilder: (context, index) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final track = _quickPicks[index];
                  return Material(
                    color: const Color(0xFF141414),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      onTap: () => widget.onPlayTrack(track),
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          track.artworkUrl,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            width: 48,
                            height: 48,
                            color: const Color(0xFF222222),
                            child: const Icon(Icons.music_note_rounded, color: Colors.white70),
                          ),
                        ),
                      ),
                      title: Text(
                        track.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        track.artist,
                        style: const TextStyle(
                          color: Color(0xFFA1A1AA),
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 28),
                            tooltip: 'Play',
                            onPressed: () => widget.onPlayTrack(track),
                          ),
                          IconButton(
                            icon: const Icon(Icons.more_vert_rounded, color: Colors.white54, size: 20),
                            tooltip: 'Options',
                            onPressed: () => _showTrackOptions(context, track),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),

              // Spotify Global Top 50 Charts
              _buildSpotifyChartsSection(SettingsService.instance.accentColor),
              const SizedBox(height: 28),

              // Keep Listening (Circular Artist Avatars)
              const Text(
                'Keep listening',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              ListenableBuilder(
                listenable: Listenable.merge([
                  IntegrationService.instance,
                  ArtistMetadataService.instance,
                ]),
                builder: (context, _) {
                  final artists = _currentArtists;
                  return SizedBox(
                    height: 125,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: artists.length,
                      separatorBuilder: (context, index) => const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        final artist = artists[index];
                        final name = artist['name'] ?? 'Artist';
                        final url = artist['url'];
                        return GestureDetector(
                          onTap: () {
                            if (widget.audioService != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ArtistView(
                                    artistName: name,
                                    avatarUrl: url ?? '',
                                    audioService: widget.audioService!,
                                    onPlayTrack: widget.onPlayTrack,
                                  ),
                                ),
                              );
                            } else {
                              _playArtist(name);
                            }
                          },
                          child: Column(
                            children: [
                              ArtistPortrait(
                                artistName: name,
                                fallbackUrl: url,
                                size: 76,
                                isCircle: true,
                                border: Border.all(color: Colors.white.withValues(alpha: 0.2), width: 1.5),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: 84,
                                child: Text(
                                  name,
                                  textAlign: TextAlign.center,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 28),

              // Popular Featured Tracks
              _buildPopularSongsSection(SettingsService.instance.accentColor),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    ],
  ),
);
  }

  Widget _buildCleanQuickActionsBar(BuildContext context) {
    return ListenableBuilder(
      listenable: ConcertService.instance,
      builder: (context, _) {
        final concert = ConcertService.instance;
        final passCount = concert.userPasses.length;
        final isLive = concert.isStageLive;

        return Row(
          children: [
            // Concert Arena
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConcertView(
                        audioService: widget.audioService ?? AudioPlayerService.instance,
                      ),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141418),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isLive ? const Color(0xFFEF4444) : Colors.white12,
                      width: isLive ? 1.2 : 0.8,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isLive ? const Color(0xFFEF4444).withValues(alpha: 0.2) : Colors.white10,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.stadium_rounded,
                          color: isLive ? const Color(0xFFEF4444) : const Color(0xFF1DB954),
                          size: 15,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isLive ? 'LIVE ARENA' : 'CONCERTS',
                              style: TextStyle(
                                color: isLive ? const Color(0xFFEF4444) : Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              isLive ? '${concert.liveAudienceCount} fans' : 'Virtual Stages',
                              style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 9.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),

            // My Tickets Pass
            Expanded(
              child: GestureDetector(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (_) => ConcertTicketPassModal(
                      audioService: widget.audioService ?? AudioPlayerService.instance,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141418),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white12, width: 0.8),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.white10,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.confirmation_number_rounded, color: Color(0xFFFFB800), size: 15),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'MY TICKETS',
                              style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              passCount > 0 ? '$passCount passes active' : 'Digital Passes',
                              style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 9.5),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),

            // Sleep Timer
            GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (_) => SleepTimerModal(
                    audioService: widget.audioService ?? AudioPlayerService.instance,
                  ),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFF141418),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white12, width: 0.8),
                ),
                child: const Icon(Icons.bedtime_rounded, color: Color(0xFF38BDF8), size: 18),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildSpotifyChartsSection(Color accent) {
    final activeList = _showViral50 && _spotifyViral50.isNotEmpty ? _spotifyViral50 : _spotifyTop50;
    if (activeList.isEmpty && !_isLoadingSpotifyCharts) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1DB954).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.show_chart_rounded, color: Color(0xFF1DB954), size: 18),
                ),
                const SizedBox(width: 8),
                Text(
                  _showViral50 ? 'Spotify Viral 50' : 'Spotify Top 50',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                if (_spotifyViral50.isNotEmpty)
                  InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => setState(() => _showViral50 = !_showViral50),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      margin: const EdgeInsets.only(right: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1DB954).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFF1DB954).withValues(alpha: 0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _showViral50 ? Icons.trending_up_rounded : Icons.star_rounded,
                            color: const Color(0xFF1DB954),
                            size: 11,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _showViral50 ? 'VIRAL 50' : 'TOP 50',
                            style: const TextStyle(color: Color(0xFF1DB954), fontSize: 9.5, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1DB954).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFF1DB954).withValues(alpha: 0.3)),
                  ),
                  child: const Text(
                    'LIVE EDGE',
                    style: TextStyle(color: Color(0xFF1DB954), fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 178,
          child: _isLoadingSpotifyCharts && activeList.isEmpty
              ? const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1DB954)),
                  ),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: activeList.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final track = activeList[index];
                    final rank = index + 1;
                    return InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => widget.onPlayTrack(track),
                      child: Container(
                        width: 130,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF141414),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    track.artworkUrl,
                                    width: 114,
                                    height: 100,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) => Container(
                                      width: 114,
                                      height: 100,
                                      color: const Color(0xFF222222),
                                      child: const Icon(Icons.music_note_rounded, color: Colors.white38),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 4,
                                  left: 4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.75),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(color: Colors.white24, width: 0.6),
                                    ),
                                    child: Text(
                                      '#$rank',
                                      style: TextStyle(
                                        color: rank <= 3 ? const Color(0xFF1DB954) : Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 4,
                                  right: 4,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF1DB954),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.play_arrow_rounded, color: Colors.black, size: 16),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              track.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              track.artist,
                              style: const TextStyle(
                                color: Color(0xFFA1A1AA),
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  void _showTrackOptions(BuildContext context, Track track) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF141414),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      track.artworkUrl,
                      width: 44,
                      height: 44,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.music_note_rounded, color: Colors.white),
                    ),
                  ),
                  title: Text(track.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text('${track.artist} • ${track.album}', style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 12)),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading: const Icon(Icons.play_arrow_rounded, color: Colors.white),
                  title: const Text('Play Track', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(ctx);
                    widget.onPlayTrack(track);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.download_rounded, color: Color(0xFFA1A1AA)),
                  title: const Text('Download Offline', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(ctx);
                    DownloadService.instance.downloadTrack(track, YoutubeService());
                    AppAlert.show(
                      context,
                      'Downloading "${track.title}" offline...',
                      icon: Icons.download_rounded,
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConcertLiveArenaBanner(Color accent) {
    return ListenableBuilder(
      listenable: ConcertService.instance,
      builder: (context, _) {
        final concert = ConcertService.instance.currentConcert;
        final audience = ConcertService.instance.liveAudienceCount;
        final venue = ConcertService.instance.currentVenue;
        final isStageLive = ConcertService.instance.isStageLive;

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ConcertView(
                  audioService: widget.audioService ?? AudioPlayerService.instance,
                ),
              ),
            );
          },
          child: Container(
            height: 135,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: isStageLive
                    ? venue.primaryColor.withValues(alpha: 0.6)
                    : Colors.white.withValues(alpha: 0.12),
                width: isStageLive ? 1.5 : 1.0,
              ),
              boxShadow: isStageLive
                  ? [
                      BoxShadow(
                        color: venue.primaryColor.withValues(alpha: 0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(21),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    concert.bannerUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(color: const Color(0xFF141414)),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.black.withValues(alpha: 0.95),
                          Colors.black.withValues(alpha: 0.75),
                          isStageLive ? venue.primaryColor.withValues(alpha: 0.3) : Colors.black45,
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isStageLive ? const Color(0xFFEF4444) : Colors.white12,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          isStageLive ? Icons.fiber_manual_record_rounded : Icons.calendar_today_rounded,
                                          size: 8,
                                          color: isStageLive ? Colors.white : Colors.white70,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          isStageLive ? 'LIVE ARENA' : 'ONLINE CONCERT HALL',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 1.0,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      isStageLive
                                          ? '$audience FANS LIVE'
                                          : concert.scheduledTime.toUpperCase(),
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isStageLive ? venue.secondaryColor : Colors.white60,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                concert.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${concert.artist} • ${venue.name}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: isStageLive ? venue.secondaryColor : const Color(0xFFA1A1AA),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isStageLive ? venue.primaryColor : const Color(0xFF222222),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isStageLive ? Colors.transparent : Colors.white24,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                isStageLive ? 'ENTER' : 'RESERVE',
                                style: TextStyle(
                                  color: isStageLive ? Colors.black : Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                Icons.arrow_forward_ios_rounded,
                                size: 10,
                                color: isStageLive ? Colors.black : Colors.white,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static final List<Track> _trendingHits = [
    Track(
      id: 'H5v3kku4y6Q',
      title: 'As It Was',
      artist: 'Harry Styles',
      album: "Harry's House",
      duration: const Duration(minutes: 2, seconds: 47),
      artworkUrl: 'https://i.ytimg.com/vi/H5v3kku4y6Q/hqdefault.jpg',
      streamUrl: '',
      codec: 'AAC 320kbps',
    ),
    Track(
      id: '4NRXx6U8ABQ',
      title: 'Blinding Lights',
      artist: 'The Weeknd',
      album: 'After Hours',
      duration: const Duration(minutes: 3, seconds: 20),
      artworkUrl: 'https://i.ytimg.com/vi/4NRXx6U8ABQ/hqdefault.jpg',
      streamUrl: '',
      codec: 'OPUS 160kbps',
    ),
    Track(
      id: 'TUVcZfQe-Kw',
      title: 'Levitating',
      artist: 'Dua Lipa',
      album: 'Future Nostalgia',
      duration: const Duration(minutes: 3, seconds: 23),
      artworkUrl: 'https://i.ytimg.com/vi/TUVcZfQe-Kw/hqdefault.jpg',
      streamUrl: '',
      codec: 'OPUS 160kbps',
    ),
    Track(
      id: 'G7KNmW9a75Y',
      title: 'Flowers',
      artist: 'Miley Cyrus',
      album: 'Endless Summer Vacation',
      duration: const Duration(minutes: 3, seconds: 20),
      artworkUrl: 'https://i.ytimg.com/vi/G7KNmW9a75Y/hqdefault.jpg',
      streamUrl: '',
      codec: 'AAC 320kbps',
    ),
    Track(
      id: '34Na4j8AVgA',
      title: 'Starboy',
      artist: 'The Weeknd ft. Daft Punk',
      album: 'Starboy (Deluxe)',
      duration: const Duration(minutes: 3, seconds: 50),
      artworkUrl: 'https://i.ytimg.com/vi/34Na4j8AVgA/hqdefault.jpg',
      streamUrl: '',
      codec: 'FLAC 24-bit',
    ),
    Track(
      id: 'JGwWNGJdvx8',
      title: 'Shape of You',
      artist: 'Ed Sheeran',
      album: '÷ (Divide)',
      duration: const Duration(minutes: 3, seconds: 53),
      artworkUrl: 'https://i.ytimg.com/vi/JGwWNGJdvx8/hqdefault.jpg',
      streamUrl: '',
      codec: 'AAC 320kbps',
    ),
    Track(
      id: 'kTJczUoc26U',
      title: 'Stay',
      artist: 'The Kid LAROI & Justin Bieber',
      album: 'F*CK LOVE 3: OVERKILL',
      duration: const Duration(minutes: 2, seconds: 21),
      artworkUrl: 'https://i.ytimg.com/vi/kTJczUoc26U/hqdefault.jpg',
      streamUrl: '',
      codec: 'AAC 320kbps',
    ),
    Track(
      id: '1r-b_fEQIio',
      title: 'Bad Habits',
      artist: 'Ed Sheeran',
      album: '= (Equals)',
      duration: const Duration(minutes: 3, seconds: 51),
      artworkUrl: 'https://i.ytimg.com/vi/1r-b_fEQIio/hqdefault.jpg',
      streamUrl: '',
      codec: 'AAC 320kbps',
    ),
  ];

  static final List<Track> _popularFeatured = [
    Track(
      id: '34Na4j8AVgA',
      title: 'Starboy',
      artist: 'The Weeknd ft. Daft Punk',
      album: 'Starboy (Deluxe)',
      duration: const Duration(minutes: 3, seconds: 50),
      artworkUrl: 'https://i.ytimg.com/vi/34Na4j8AVgA/hqdefault.jpg',
      streamUrl: '',
      codec: 'FLAC 24-bit',
    ),
    Track(
      id: 'TUVcZfQe-Kw',
      title: 'Levitating',
      artist: 'Dua Lipa',
      album: 'Future Nostalgia',
      duration: const Duration(minutes: 3, seconds: 23),
      artworkUrl: 'https://i.ytimg.com/vi/TUVcZfQe-Kw/hqdefault.jpg',
      streamUrl: '',
      codec: 'OPUS 160kbps',
    ),
    Track(
      id: 'H5v3kku4y6Q',
      title: 'As It Was',
      artist: 'Harry Styles',
      album: "Harry's House",
      duration: const Duration(minutes: 2, seconds: 47),
      artworkUrl: 'https://i.ytimg.com/vi/H5v3kku4y6Q/hqdefault.jpg',
      streamUrl: '',
      codec: 'AAC 320kbps',
    ),
    Track(
      id: '4NRXx6U8ABQ',
      title: 'Blinding Lights',
      artist: 'The Weeknd',
      album: 'After Hours',
      duration: const Duration(minutes: 3, seconds: 20),
      artworkUrl: 'https://i.ytimg.com/vi/4NRXx6U8ABQ/hqdefault.jpg',
      streamUrl: '',
      codec: 'OPUS 160kbps',
    ),
    Track(
      id: 'G7KNmW9a75Y',
      title: 'Flowers',
      artist: 'Miley Cyrus',
      album: 'Endless Summer Vacation',
      duration: const Duration(minutes: 3, seconds: 20),
      artworkUrl: 'https://i.ytimg.com/vi/G7KNmW9a75Y/hqdefault.jpg',
      streamUrl: '',
      codec: 'AAC 320kbps',
    ),
  ];

  Widget _buildRecentSection(Color accent) {
    final history = widget.audioService?.history ?? [];
    final bool hasHistory = history.isNotEmpty;
    final tracks = hasHistory ? history : _trendingHits;
    final sectionTitle = hasHistory ? 'Recently Played' : 'Trending Hits';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          sectionTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 140,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: tracks.length > 8 ? 8 : tracks.length,
            separatorBuilder: (context, index) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final track = tracks[index];
              return GestureDetector(
                onTap: () {
                  widget.audioService?.setQueue(tracks, startIndex: index, autoPlay: false);
                  widget.onPlayTrack(track);
                },
                child: SizedBox(
                  width: 95,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          width: 95,
                          height: 95,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E22),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Colors.white.withValues(alpha: 0.1), width: 1),
                          ),
                          child: Image.network(
                            track.artworkUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) => Container(
                              color: const Color(0xFF1A1A1A),
                              child: const Icon(Icons.music_note_rounded, color: Colors.white54, size: 36),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        track.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        track.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFFA1A1AA),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPopularSongsSection(Color accent) {
    final tracks = _popularFeatured;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Popular Songs',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 145,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: tracks.length > 5 ? 5 : tracks.length,
            separatorBuilder: (context, index) => const SizedBox(width: 16),
            itemBuilder: (context, index) {
              final track = tracks[index];
              return GestureDetector(
                onTap: () {
                  widget.audioService?.setQueue(tracks, startIndex: index, autoPlay: false);
                  widget.onPlayTrack(track);
                },
                child: Container(
                  width: 240,
                  height: 145,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 1),
                    image: DecorationImage(
                      image: NetworkImage(track.artworkUrl),
                      fit: BoxFit.cover,
                      colorFilter: ColorFilter.mode(
                        Colors.black.withValues(alpha: 0.40),
                        BlendMode.darken,
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.7),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            gradient: const LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, Color(0xDD000000)],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 14,
                        bottom: 14,
                        right: 58,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              track.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              track.artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFFD4D4D8),
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        right: 12,
                        bottom: 12,
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: accent,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: accent.withValues(alpha: 0.45),
                                blurRadius: 12,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: accent.computeLuminance() > 0.5 ? Colors.black : Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
