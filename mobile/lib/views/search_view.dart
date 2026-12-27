import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/track.dart';
import '../services/youtube_service.dart';
import '../services/download_service.dart';
import '../services/settings_service.dart';
import '../services/artist_metadata_service.dart';
import '../services/recognition_service.dart';
import '../services/query_parser.dart';
import '../widgets/artist_portrait.dart';
import '../widgets/app_alert.dart';
import '../services/cloudflare_spotify_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchView extends StatefulWidget {
  final Function(Track) onPlayTrack;

  const SearchView({super.key, required this.onPlayTrack});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView>
    with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final YoutubeService _ytService = YoutubeService();
  late TabController _tabController;
  List<Track> _searchResults = [];
  List<Track> _spotifyResults = [];
  List<Track> _youtubeResults = [];
  String _selectedSourceFilter = 'All';
  bool _isLoading = false;
  String _activeSearchQuery = '';

  List<String> _searchHistory = [];
  static const String _searchHistoryKey = 'search_history_v1';
  static const int _maxSearchHistory = 10;

  // Algorithmic curated recommendations
  final List<Track> _curatedQuickPicks = [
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
      id: 'G7KNmW9a75Y',
      title: 'Flowers',
      artist: 'Miley Cyrus',
      album: 'Endless Summer Vacation',
      duration: const Duration(minutes: 3, seconds: 20),
      artworkUrl: 'https://i.ytimg.com/vi/G7KNmW9a75Y/hqdefault.jpg',
      streamUrl: '',
      codec: 'FLAC 24-bit',
    ),
  ];

  // Visual Explore categories
  final List<Map<String, dynamic>> _exploreGenres = [
    {
      'title': 'Acoustic & Unplugged',
      'subtitle': 'Warm guitars, stripped vocals',
      'query': 'Acoustic unplugged official audio',
      'icon': Icons.audiotrack_rounded,
      'gradient': [const Color(0xFF2E1C14), const Color(0xFF16100E)],
      'accent': const Color(0xFFFF9E7D),
    },
    {
      'title': 'Lo-Fi & Study Beats',
      'subtitle': 'Chill instrumental focus',
      'query': 'Lo-Fi chill beats study music',
      'icon': Icons.headphones_rounded,
      'gradient': [const Color(0xFF1E2638), const Color(0xFF111420)],
      'accent': const Color(0xFF70A1FF),
    },
    {
      'title': 'Synthwave & Retrowave',
      'subtitle': '80s neon synthesizers',
      'query': 'Synthwave retrowave official music',
      'icon': Icons.auto_awesome_rounded,
      'gradient': [const Color(0xFF2A153A), const Color(0xFF150B20)],
      'accent': const Color(0xFF00F2FE),
    },
    {
      'title': 'Audiophile & Lossless',
      'subtitle': 'High-fidelity acoustic masters',
      'query': 'Audiophile acoustic FLAC master audio',
      'icon': Icons.equalizer_rounded,
      'gradient': [const Color(0xFF10281F), const Color(0xFF0A1812)],
      'accent': const Color(0xFF2ECC71),
    },
    {
      'title': 'Pure Rock & Alternative',
      'subtitle': 'Raw guitar riffs & drums',
      'query': 'Rock alternative official audio',
      'icon': Icons.music_note_rounded,
      'gradient': [const Color(0xFF2A1616), const Color(0xFF160A0A)],
      'accent': const Color(0xFFFF5252),
    },
    {
      'title': 'Neo-Soul & R&B',
      'subtitle': 'Smooth grooves & harmonies',
      'query': 'Neo soul RnB official track',
      'icon': Icons.radio_rounded,
      'gradient': [const Color(0xFF261D32), const Color(0xFF130E1A)],
      'accent': const Color(0xFFD980FA),
    },
    {
      'title': 'Deep Bass & Electronic',
      'subtitle': 'Sub-bass, club & drops',
      'query': 'Electronic deep bass music',
      'icon': Icons.graphic_eq_rounded,
      'gradient': [const Color(0xFF0F2538), const Color(0xFF07121C)],
      'accent': const Color(0xFF54A0FF),
    },
    {
      'title': 'Cinema & Soundtracks',
      'subtitle': 'Grand orchestral movements',
      'query': 'Epic orchestral cinematic soundtrack',
      'icon': Icons.movie_filter_rounded,
      'gradient': [const Color(0xFF2E2413), const Color(0xFF171209)],
      'accent': const Color(0xFFFFC048),
    },
  ];

  final List<String> _musicEras = [
    '80s Retro Hits',
    '90s Golden Era',
    '2000s Pop & Rock',
    '2010s Club Anthems',
    '2020s Today',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadSearchHistory();
  }

  Future<void> _loadSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_searchHistoryKey) ?? [];

    if (!mounted) return;

    setState(() {
      _searchHistory = history;
    });
  }

  Future<void> _saveSearchHistory(String query) async {
    final prefs = await SharedPreferences.getInstance();

    final updatedHistory = List<String>.from(_searchHistory);

    // Remove duplicates so the newest search appears first.
    updatedHistory.removeWhere(
      (item) => item.toLowerCase() == query.toLowerCase(),
    );

    updatedHistory.insert(0, query);

    // Keep only the 10 most recent searches.
    if (updatedHistory.length > _maxSearchHistory) {
      updatedHistory.removeRange(_maxSearchHistory, updatedHistory.length);
    }

    await prefs.setStringList(_searchHistoryKey, updatedHistory);

    if (!mounted) return;

    setState(() {
      _searchHistory = updatedHistory;
    });
  }

  Future<void> _clearSearchHistory() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_searchHistoryKey);

    if (!mounted) return;

    setState(() {
      _searchHistory = [];
    });
  }

  Future<void> _performSearch([String? explicitQuery]) async {
    final rawInput = explicitQuery ?? _searchController.text;

    // Normalize whitespace
    final normalizedQuery = rawInput.trim().replaceAll(RegExp(r'\s+'), ' ');

    // Validate empty input
    if (normalizedQuery.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a song, artist, or genre to search.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Validate maximum query length
    if (normalizedQuery.length > 100) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Search query cannot exceed 100 characters.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    // Parse natural language queries and correct common typos
    final parsed = NaturalQueryParser.instance.parse(normalizedQuery);
    final cleanTerm = parsed.cleanSearchTerm.isNotEmpty
        ? parsed.cleanSearchTerm
        : normalizedQuery;

    if (!mounted) return;
    try {
      await _saveSearchHistory(cleanTerm);
    } catch (_) {
      // Search should still work if saving history fails.
    }

    if (!mounted) return;

    // Update the search field without unnecessarily resetting its cursor
    if (_searchController.text != cleanTerm) {
      _searchController.value = TextEditingValue(
        text: cleanTerm,
        selection: TextSelection.collapsed(offset: cleanTerm.length),
      );
    }

    setState(() {
      _isLoading = true;
      _activeSearchQuery = cleanTerm;
    });

    String searchQuery = cleanTerm;

    if (!searchQuery.toLowerCase().contains('audio') &&
        !searchQuery.toLowerCase().contains('song') &&
        !searchQuery.toLowerCase().contains('track') &&
        !searchQuery.toLowerCase().contains('music')) {
      searchQuery = '$cleanTerm official audio';
    }

    try {
      final futures = await Future.wait([
        _ytService.searchTracks(searchQuery).catchError((_) => <Track>[]),
        CloudflareSpotifyService.instance
            .search(cleanTerm)
            .catchError((_) => {'tracks': <Track>[]}),
      ]);

      final ytTracks = (futures[0] as List<Track>)
          .map((t) => t.copyWith(codec: 'YT Hi-Res'))
          .toList();

      final spotData = futures[1] as Map<String, dynamic>;

      final spotTracks = ((spotData['tracks'] as List<Track>?) ?? [])
          .map((t) => t.copyWith(codec: 'Spotify'))
          .toList();

      if (mounted) {
        setState(() {
          _youtubeResults = ytTracks;
          _spotifyResults = spotTracks;
          _updateFilteredResults();
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  int _getSearchRelevance(Track track) {
    final query = _activeSearchQuery.toLowerCase().trim();
    final title = track.title.toLowerCase().trim();
    final artist = track.artist.toLowerCase().trim();

    if (query.isEmpty) return 0;

    if (title == query) return 5;
    if (title.startsWith(query)) return 4;
    if (title.contains(query)) return 3;
    if (artist == query) return 2;
    if (artist.contains(query)) return 1;

    return 0;
  }

  void _updateFilteredResults() {
    if (_selectedSourceFilter == 'Spotify') {
      _searchResults = List<Track>.from(_spotifyResults);
    } else if (_selectedSourceFilter == 'YouTube Music') {
      _searchResults = List<Track>.from(_youtubeResults);
    } else {
      final combined = <Track>[];
      final maxLen = max(_spotifyResults.length, _youtubeResults.length);

      for (int i = 0; i < maxLen; i++) {
        if (i < _spotifyResults.length) {
          combined.add(_spotifyResults[i]);
        }

        if (i < _youtubeResults.length) {
          final ytTrack = _youtubeResults[i];

          final alreadyExists = combined.any(
            (t) =>
                t.title.toLowerCase().trim() ==
                    ytTrack.title.toLowerCase().trim() &&
                t.artist.toLowerCase().trim() ==
                    ytTrack.artist.toLowerCase().trim(),
          );

          if (!alreadyExists) {
            combined.add(ytTrack);
          }
        }
      }

      _searchResults = combined;
    }

    final rankedResults = _searchResults.asMap().entries.toList();

    rankedResults.sort((a, b) {
      final relevanceComparison = _getSearchRelevance(
        b.value,
      ).compareTo(_getSearchRelevance(a.value));

      if (relevanceComparison != 0) return relevanceComparison;

      return a.key.compareTo(b.key);
    });

    _searchResults = rankedResults.map((entry) => entry.value).toList();
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _searchResults = [];
      _spotifyResults = [];
      _youtubeResults = [];
      _activeSearchQuery = '';
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    _ytService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = SettingsService.instance.accentColor;
    final isSearching =
        _searchResults.isNotEmpty ||
        _isLoading ||
        _activeSearchQuery.isNotEmpty;

    return Scaffold(
      backgroundColor: const Color(0xFF000000),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Search Bar
              _buildSearchBar(accent),
              const SizedBox(height: 12),

              // Recent Searches
              if (!isSearching && _searchHistory.isNotEmpty) ...[
                _buildRecentSearches(),
                const SizedBox(height: 16),
              ],

              // Content Area
              if (_isLoading)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            accent == Colors.white ? Colors.white : accent,
                          ),
                          strokeWidth: 2.5,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Discovering "$_activeSearchQuery"...',
                          style: const TextStyle(
                            color: Color(0xFFA1A1AA),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (isSearching)
                Expanded(child: _buildSearchResultsList(accent))
              else
                Expanded(
                  child: Column(
                    children: [
                      // Distinct TabBar for Explore vs Suggestions
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF121216),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.06),
                          ),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          indicator: BoxDecoration(
                            color: const Color(0xFF22222A),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          dividerColor: Colors.transparent,
                          labelColor: Colors.white,
                          unselectedLabelColor: const Color(0xFF71717A),
                          labelStyle: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                          unselectedLabelStyle: const TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: 13,
                          ),
                          tabs: const [
                            Tab(
                              iconMargin: EdgeInsets.only(bottom: 2),
                              icon: Icon(Icons.explore_outlined, size: 18),
                              text: 'Explore',
                            ),
                            Tab(
                              iconMargin: EdgeInsets.only(bottom: 2),
                              icon: Icon(Icons.auto_awesome_rounded, size: 18),
                              text: 'Suggestions',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Tab Views
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            _buildExploreTab(accent),
                            _buildSuggestionsTab(accent),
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
  }

  // --- RECENT SEARCHES WIDGET ---
  Widget _buildRecentSearches() {
    if (_searchHistory.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Searches',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: _clearSearchHistory,
                child: const Text(
                  'Clear',
                  style: TextStyle(color: Color(0xFF9999A3), fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _searchHistory.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final query = _searchHistory[index];

              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => _performSearch(query),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF18181F),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.history_rounded,
                        color: Color(0xFF9999A3),
                        size: 15,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        query,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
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

  // --- SEARCH BAR WIDGET ---
  Widget _buildSearchBar(Color accent) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF141418),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        onSubmitted: (val) => _performSearch(val),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: 'Search songs, pure artists, or genres',
          hintStyle: const TextStyle(color: Color(0xFF71717A), fontSize: 13),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: Colors.white70,
            size: 20,
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_searchController.text.isNotEmpty)
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: Colors.white54,
                    size: 18,
                  ),
                  tooltip: 'Clear search',
                  onPressed: _clearSearch,
                ),
              // Working Voice & Hum Song Recognition Button
              IconButton(
                icon: Icon(
                  Icons.mic_rounded,
                  color: accent == Colors.white ? Colors.white : accent,
                  size: 20,
                ),
                tooltip: 'Voice & Hum Song Detection',
                onPressed: () => _openVoiceAndHumSearch(context, accent),
              ),
              IconButton(
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white70,
                  size: 20,
                ),
                tooltip: 'Search',
                onPressed: () => _performSearch(),
              ),
            ],
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      ),
    );
  }

  // --- TAB 1: EXPLORE (Visual Genre Cards & Eras) ---
  Widget _buildExploreTab(Color accent) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        // Section: Dual Ecosystem Trending Picks
        const Row(
          children: [
            Text(
              'Trending Playlists & Top Charts',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Spacer(),
            Text(
              'Spotify & YT',
              style: TextStyle(
                color: Color(0xFF1DB954),
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            children: [
              _buildTrendingPill(
                'Top 50 Global',
                Icons.show_chart_rounded,
                const Color(0xFF1DB954),
              ),
              const SizedBox(width: 8),
              _buildTrendingPill(
                'Viral 50 Global',
                Icons.trending_up_rounded,
                const Color(0xFF1DB954),
              ),
              const SizedBox(width: 8),
              _buildTrendingPill(
                "Today's Top Hits",
                Icons.whatshot_rounded,
                const Color(0xFFFF5252),
              ),
              const SizedBox(width: 8),
              _buildTrendingPill(
                'YouTube Music Trending',
                Icons.play_circle_fill_rounded,
                const Color(0xFFFF5252),
              ),
              const SizedBox(width: 8),
              _buildTrendingPill(
                'Lo-Fi Chill Beats',
                Icons.headphones_rounded,
                const Color(0xFFD980FA),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Section: Browse Genres & Moods
        const Row(
          children: [
            Text(
              'Browse by Vibe & Genre',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Spacer(),
            Text(
              'Pure Audio',
              style: TextStyle(color: Color(0xFF71717A), fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // 2-Column Grid of Beautiful Category Cards
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _exploreGenres.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.22,
          ),
          itemBuilder: (context, index) {
            final genre = _exploreGenres[index];
            final Color cardAccent = genre['accent'] as Color;
            final List<Color> gradientColors = genre['gradient'] as List<Color>;

            return InkWell(
              onTap: () {
                _performSearch(genre['query'] as String);
              },
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: cardAccent.withValues(alpha: 0.25),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(
                          genre['icon'] as IconData,
                          color: cardAccent,
                          size: 20,
                        ),
                        Icon(
                          Icons.north_east_rounded,
                          color: Colors.white.withValues(alpha: 0.3),
                          size: 14,
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          genre['title'] as String,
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
                          genre['subtitle'] as String,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.6),
                            fontSize: 10,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        // Section: Eras & Decades
        const Text(
          'Explore Musical Decades',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 38,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _musicEras.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final era = _musicEras[index];
              return InkWell(
                onTap: () => _performSearch('$era official audio'),
                borderRadius: BorderRadius.circular(19),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16161E),
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      era,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 28),
      ],
    );
  }

  // --- TAB 2: SUGGESTIONS (Algorithmic & Personalized Picks) ---
  Widget _buildSuggestionsTab(Color accent) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        // Section 1: Quick Picks For You
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Quick Picks For You',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Acoustic DNA',
              style: TextStyle(
                color: accent == Colors.white ? Colors.white70 : accent,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Curated Track List
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _curatedQuickPicks.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final track = _curatedQuickPicks[index];
            final rank = index + 1;

            return InkWell(
              onTap: () {
                widget.onPlayTrack(track);
                AppAlert.show(
                  context,
                  'Playing "${track.title}"',
                  icon: Icons.play_arrow_rounded,
                  isSuccess: true,
                );
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF141418),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text(
                        '$rank',
                        style: const TextStyle(
                          color: Color(0xFF71717A),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        track.artworkUrl,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 44,
                          height: 44,
                          color: const Color(0xFF22222A),
                          child: const Icon(
                            Icons.music_note_rounded,
                            color: Colors.white38,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            track.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 13.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            track.artist,
                            style: const TextStyle(
                              color: Color(0xFFA1A1AA),
                              fontSize: 11.5,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.play_circle_fill_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                      tooltip: 'Play',
                      onPressed: () => widget.onPlayTrack(track),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: Colors.white38,
                        size: 18,
                      ),
                      tooltip: 'Options',
                      onPressed: () => _showTrackModal(context, track),
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        const SizedBox(height: 24),

        // Section 2: Pure Artists Spotlight (Dynamic user affinity & verified portraits)
        const Text(
          'Featured Pure Artists',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 105,
          child: Builder(
            builder: (context) {
              final artists = ArtistMetadataService.instance
                  .getDynamicArtists();
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: artists.length,
                separatorBuilder: (context, index) => const SizedBox(width: 14),
                itemBuilder: (context, index) {
                  final a = artists[index];
                  final name = a['name'] ?? 'Artist';
                  final url = a['url'];
                  return _buildArtistSpotlightTile(name, url);
                },
              );
            },
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildArtistSpotlightTile(String name, String? imageUrl) {
    return GestureDetector(
      onTap: () => _performSearch('$name greatest hits official audio'),
      child: Column(
        children: [
          ArtistPortrait(
            artistName: name,
            fallbackUrl: imageUrl,
            size: 64,
            isCircle: true,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1.5,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: 72,
            child: Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- SEARCH RESULTS LIST WIDGET ---
  Widget _buildSearchResultsList(Color accent) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Results for "$_activeSearchQuery"',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              icon: const Icon(
                Icons.close_rounded,
                size: 14,
                color: Colors.white70,
              ),
              label: const Text(
                'Clear',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              onPressed: _clearSearch,
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Dual-Engine Source Filter Pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildSourceChip(
                'All',
                'All Dual-Engine (${_spotifyResults.length + _youtubeResults.length})',
                accent,
              ),
              const SizedBox(width: 8),
              _buildSourceChip(
                'Spotify',
                'Spotify (${_spotifyResults.length})',
                const Color(0xFF1DB954),
              ),
              const SizedBox(width: 8),
              _buildSourceChip(
                'YouTube Music',
                'YouTube Music (${_youtubeResults.length})',
                const Color(0xFFFF5252),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (_searchResults.isEmpty)
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.music_off_rounded,
                    color: Colors.white38,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No pure music tracks found',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Try searching with an artist name or song title',
                    style: TextStyle(color: Color(0xFF71717A), fontSize: 12),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white12,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _clearSearch,
                    child: const Text('Back to Explore'),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: ListView.separated(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 110),
              itemCount: _searchResults.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final track = _searchResults[index];
                return Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFF141418),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    onTap: () {
                      widget.onPlayTrack(track);
                      AppAlert.show(
                        context,
                        'Playing "${track.title}"',
                        icon: Icons.play_arrow_rounded,
                      );
                    },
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
                          color: const Color(0xFF22222A),
                          child: const Icon(
                            Icons.music_note_rounded,
                            color: Colors.white54,
                            size: 24,
                          ),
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
                    subtitle: Row(
                      children: [
                        if (track.codec.contains('Spotify')) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFF1DB954,
                              ).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: const Color(
                                  0xFF1DB954,
                                ).withValues(alpha: 0.4),
                                width: 0.6,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.graphic_eq_rounded,
                                  color: Color(0xFF1DB954),
                                  size: 10,
                                ),
                                SizedBox(width: 3),
                                Text(
                                  'SPOTIFY',
                                  style: TextStyle(
                                    color: Color(0xFF1DB954),
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: const Color(
                                0xFFFF0000,
                              ).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: const Color(
                                  0xFFFF0000,
                                ).withValues(alpha: 0.4),
                                width: 0.6,
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.play_arrow_rounded,
                                  color: Color(0xFFFF5252),
                                  size: 10,
                                ),
                                SizedBox(width: 2),
                                Text(
                                  'YT MUSIC',
                                  style: TextStyle(
                                    color: Color(0xFFFF5252),
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (track.canvasUrl != null &&
                            track.canvasUrl!.isNotEmpty)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1.5,
                            ),
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              'CANVAS',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 8.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        Expanded(
                          child: Text(
                            track.artist,
                            style: const TextStyle(
                              color: Color(0xFFA1A1AA),
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.play_circle_fill_rounded,
                            color: Colors.white,
                            size: 30,
                          ),
                          tooltip: 'Play',
                          onPressed: () => widget.onPlayTrack(track),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.more_vert_rounded,
                            color: Colors.white54,
                            size: 18,
                          ),
                          tooltip: 'Options',
                          onPressed: () => _showTrackModal(context, track),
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

  Widget _buildSourceChip(String id, String label, Color chipColor) {
    final isSel = _selectedSourceFilter == id;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        setState(() {
          _selectedSourceFilter = id;
          _updateFilteredResults();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSel
              ? chipColor.withValues(alpha: 0.18)
              : const Color(0xFF141418),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSel ? chipColor : Colors.white.withValues(alpha: 0.08),
            width: isSel ? 1.2 : 0.8,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSel ? Colors.white : const Color(0xFFA1A1AA),
            fontSize: 11.5,
            fontWeight: isSel ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildTrendingPill(String title, IconData icon, Color color) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => _performSearch(title),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: const Color(0xFF141418),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.35), width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WORKING VOICE & HUM SONG DETECTION MODAL ---
  void _openVoiceAndHumSearch(BuildContext context, Color accent) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return _VoiceAndHumRecognitionSheet(
          accentColor: accent,
          onQueryRecognized: (query) {
            Navigator.pop(ctx);
            _performSearch(query);
          },
          onPlayTrack: (track) {
            Navigator.pop(ctx);
            widget.onPlayTrack(track);
          },
        );
      },
    );
  }

  void _showTrackModal(BuildContext context, Track track) {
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
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.music_note_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  title: Text(
                    track.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    track.artist,
                    style: const TextStyle(
                      color: Color(0xFFA1A1AA),
                      fontSize: 12,
                    ),
                  ),
                ),
                const Divider(color: Colors.white12),
                ListTile(
                  leading: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                  ),
                  title: const Text(
                    'Play Now',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    widget.onPlayTrack(track);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.download_rounded,
                    color: Color(0xFFA1A1AA),
                  ),
                  title: const Text(
                    'Download for Offline',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    DownloadService.instance.downloadTrack(track, _ytService);
                    AppAlert.show(
                      context,
                      'Downloading "${track.title}" offline...',
                      icon: Icons.download_rounded,
                      isSuccess: true,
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
}

// --- PRODUCTION-GRADE VOICE & HUM RECOGNITION SHEET ---
class _VoiceAndHumRecognitionSheet extends StatefulWidget {
  final Color accentColor;
  final Function(String) onQueryRecognized;
  final Function(Track) onPlayTrack;

  const _VoiceAndHumRecognitionSheet({
    required this.accentColor,
    required this.onQueryRecognized,
    required this.onPlayTrack,
  });

  @override
  State<_VoiceAndHumRecognitionSheet> createState() =>
      _VoiceAndHumRecognitionSheetState();
}

class _VoiceAndHumRecognitionSheetState
    extends State<_VoiceAndHumRecognitionSheet>
    with SingleTickerProviderStateMixin {
  final AudioRecognitionService _recService = AudioRecognitionService.instance;
  late AnimationController _pulseController;
  StreamSubscription<double>? _levelSub;
  double _smoothLevel = 0.0;
  bool _isHumMode = false;

  final List<String> _quickHumPrompts = [
    'Blinding Lights',
    'Starboy',
    'Yellow',
    'As It Was',
    'Levitating',
    'Flowers',
    'Bohemian Rhapsody',
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _recService.addListener(_onServiceChanged);

    _levelSub = _recService.soundLevelStream.listen((lvl) {
      if (mounted) {
        setState(() {
          _smoothLevel = (_smoothLevel * 0.4) + (lvl * 0.6);
        });
      }
    });

    _startCurrentMode();
  }

  void _onServiceChanged() {
    if (mounted) setState(() {});
  }

  void _startCurrentMode() {
    if (_isHumMode) {
      _recService.startHummingRecognition(
        onRecognized: (res) {
          if (mounted) setState(() {});
        },
        onError: (err) {
          if (mounted) setState(() {});
        },
      );
    } else {
      _recService.startVoiceSearch(
        onRecognized: (res) {
          if (mounted) setState(() {});
        },
        onError: (err) {
          if (mounted) setState(() {});
        },
      );
    }
  }

  void _switchMode(bool humMode) {
    if (_isHumMode != humMode) {
      _recService.stopListening();
      setState(() {
        _isHumMode = humMode;
        _smoothLevel = 0.0;
      });
      _startCurrentMode();
    }
  }

  @override
  void dispose() {
    _levelSub?.cancel();
    _recService.removeListener(_onServiceChanged);
    _recService.stopListening();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveAccent = widget.accentColor == Colors.white
        ? const Color(0xFF10B981)
        : widget.accentColor;
    final isListening = _recService.isListening;
    final lastResult = _recService.lastResult;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F13),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Grab Handle
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Mode Selector Pills
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildModePill(
                    'Voice Search',
                    !_isHumMode,
                    () => _switchMode(false),
                    effectiveAccent,
                  ),
                  const SizedBox(width: 10),
                  _buildModePill(
                    'Hum & Melody',
                    _isHumMode,
                    () => _switchMode(true),
                    effectiveAccent,
                  ),
                ],
              ),
              const SizedBox(height: 26),

              // Animated Pulsing Mic Ring & Waveform Visualizer
              GestureDetector(
                onTap: () {
                  if (isListening) {
                    _recService.stopListening();
                  } else {
                    _startCurrentMode();
                  }
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // Outer Glow Ring
                    if (isListening)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        width: 108 + (_smoothLevel * 30),
                        height: 108 + (_smoothLevel * 30),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: effectiveAccent.withValues(
                            alpha: 0.15 + (_smoothLevel * 0.18),
                          ),
                          border: Border.all(
                            color: effectiveAccent.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                        ),
                      ),

                    // Inner Core
                    ScaleTransition(
                      scale: Tween<double>(begin: 0.95, end: 1.05).animate(
                        CurvedAnimation(
                          parent: _pulseController,
                          curve: Curves.easeInOut,
                        ),
                      ),
                      child: Container(
                        width: 86,
                        height: 86,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isListening
                              ? const Color(0xFF1A1A24)
                              : const Color(0xFF141418),
                          border: Border.all(
                            color: isListening
                                ? effectiveAccent
                                : Colors.white24,
                            width: 2,
                          ),
                          boxShadow: isListening
                              ? [
                                  BoxShadow(
                                    color: effectiveAccent.withValues(
                                      alpha: 0.4,
                                    ),
                                    blurRadius: 20,
                                    spreadRadius: 2,
                                  ),
                                ]
                              : null,
                        ),
                        child: Center(
                          child: Icon(
                            _isHumMode
                                ? Icons.graphic_eq_rounded
                                : Icons.mic_rounded,
                            color: isListening
                                ? effectiveAccent
                                : Colors.white70,
                            size: 36,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Real-Time 7-Bar Audio Waveform Visualizer
              if (isListening) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(7, (index) {
                    final factor = sin((index + 1) * 0.6).abs();
                    final barHeight = (10 + (_smoothLevel * 32 * factor)).clamp(
                      8.0,
                      42.0,
                    );
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: 4,
                      height: barHeight,
                      decoration: BoxDecoration(
                        color: effectiveAccent.withValues(
                          alpha: 0.65 + (factor * 0.35),
                        ),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 14),
              ],

              // Status Message
              Text(
                _recService.statusMessage,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                _isHumMode
                    ? 'Acoustic FFT & Melodic contour tracking active'
                    : 'Speak song title, artist, or natural query',
                style: const TextStyle(color: Color(0xFF71717A), fontSize: 12),
              ),

              // Live Spoken Transcript (Voice Mode)
              if (!_isHumMode && _recService.liveTranscript.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E26),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: effectiveAccent.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.check_circle_outline_rounded,
                        color: Colors.white70,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _recService.liveTranscript,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: effectiveAccent,
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                        onPressed: () {
                          widget.onQueryRecognized(
                            _recService.liveTranscript.trim(),
                          );
                        },
                        child: const Text(
                          'Search',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Matched Song Card (Humming or Voice result)
              if (lastResult != null) ...[
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFF181822),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: effectiveAccent.withValues(alpha: 0.6),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: effectiveAccent.withValues(alpha: 0.2),
                        blurRadius: 16,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              lastResult.track.artworkUrl,
                              width: 52,
                              height: 52,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 52,
                                height: 52,
                                color: const Color(0xFF22222E),
                                child: const Icon(
                                  Icons.music_note_rounded,
                                  color: Colors.white70,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: effectiveAccent.withValues(
                                          alpha: 0.18,
                                        ),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${lastResult.confidencePercentage} Melodic Match',
                                        style: TextStyle(
                                          color: effectiveAccent,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  lastResult.track.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  lastResult.track.artist,
                                  style: const TextStyle(
                                    color: Color(0xFFA1A1AA),
                                    fontSize: 12,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: effectiveAccent,
                                foregroundColor: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                              ),
                              icon: const Icon(
                                Icons.play_arrow_rounded,
                                size: 20,
                              ),
                              label: const Text(
                                'Play Now',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              onPressed: () {
                                widget.onPlayTrack(lastResult.track);
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white24),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(
                                vertical: 10,
                                horizontal: 14,
                              ),
                            ),
                            onPressed: () {
                              widget.onQueryRecognized(lastResult.track.title);
                            },
                            child: const Text(
                              'Search',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 22),

              // Quick Melodic Prompts
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  _isHumMode ? 'Quick Melodic Cues' : 'Voice Query Examples',
                  style: const TextStyle(
                    color: Color(0xFF71717A),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _quickHumPrompts.map((song) {
                  return InkWell(
                    onTap: () {
                      if (_isHumMode) {
                        _recService.startHummingRecognition(
                          onRecognized: (res) {
                            if (mounted) setState(() {});
                          },
                          onError: (_) {},
                        );
                      } else {
                        widget.onQueryRecognized(song);
                      }
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF181820),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Text(
                        _isHumMode ? 'Hum "$song"' : song,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModePill(
    String title,
    bool isSelected,
    VoidCallback onTap,
    Color accent,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF242432) : const Color(0xFF141418),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? accent.withValues(alpha: 0.6) : Colors.white12,
            width: isSelected ? 1.2 : 1.0,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF71717A),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
