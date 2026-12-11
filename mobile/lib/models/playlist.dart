import 'track.dart';

class Playlist {
  final String id;
  final String title;
  final String description;
  final String coverUrl;
  final List<Track> tracks;
  final bool isAiGenerated;
  final String aiPrompt;
  final String mood;
  final DateTime createdAt;
  final String ownerUid;
  final bool isCollaborative;
  final int likesCount;

  Playlist({
    required this.id,
    required this.title,
    this.description = '',
    this.coverUrl = '',
    this.tracks = const [],
    this.isAiGenerated = false,
    this.aiPrompt = '',
    this.mood = 'General',
    DateTime? createdAt,
    this.ownerUid = 'current_user',
    this.isCollaborative = false,
    this.likesCount = 0,
  }) : createdAt = createdAt ?? DateTime.now();

  int get trackCount => tracks.length;

  Duration get totalDuration {
    return tracks.fold(Duration.zero, (prev, track) => prev + track.duration);
  }


  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      id: json['id'] is String
          ? json['id']
          : DateTime.now().millisecondsSinceEpoch.toString(),

      title: json['title'] is String
          ? json['title']
          : 'Untitled Playlist',

      description: json['description'] is String
          ? json['description']
          : '',

      coverUrl: json['cover_url'] is String
          ? json['cover_url']
          : '',

      tracks: _parseTracks(json['tracks']),

      isAiGenerated: json['is_ai_generated'] is bool
          ? json['is_ai_generated']
          : false,

      aiPrompt: json['ai_prompt'] is String
          ? json['ai_prompt']
          : '',

      mood: json['mood'] is String
          ? json['mood']
          : 'General',

      createdAt: json['created_at'] is String
          ? DateTime.tryParse(json['created_at']) ?? DateTime.now()
          : DateTime.now(),

      ownerUid: json['owner_uid'] is String
          ? json['owner_uid']
          : 'current_user',

      isCollaborative: json['is_collaborative'] is bool
          ? json['is_collaborative']
          : false,

      likesCount: _parseLikesCount(json['likes_count']),
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'cover_url': coverUrl,
      'tracks': tracks.map((t) => t.toJson()).toList(),
      'is_ai_generated': isAiGenerated,
      'ai_prompt': aiPrompt,
      'mood': mood,
      'created_at': createdAt.toIso8601String(),
      'owner_uid': ownerUid,
      'is_collaborative': isCollaborative,
      'likes_count': likesCount,
    };
  }

  Playlist copyWith({
    String? id,
    String? title,
    String? description,
    String? coverUrl,
    List<Track>? tracks,
    bool? isAiGenerated,
    String? aiPrompt,
    String? mood,
    DateTime? createdAt,
    String? ownerUid,
    bool? isCollaborative,
    int? likesCount,
  }) {
    return Playlist(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      coverUrl: coverUrl ?? this.coverUrl,
      tracks: tracks ?? this.tracks,
      isAiGenerated: isAiGenerated ?? this.isAiGenerated,
      aiPrompt: aiPrompt ?? this.aiPrompt,
      mood: mood ?? this.mood,
      createdAt: createdAt ?? this.createdAt,
      ownerUid: ownerUid ?? this.ownerUid,
      isCollaborative: isCollaborative ?? this.isCollaborative,
      likesCount: likesCount ?? this.likesCount,
    );
  }
}

int _parseLikesCount(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}

List<Track> _parseTracks(dynamic value) {
  if (value is! List) return [];

  final List<Track> parsedTracks = [];

  for (final item in value) {
    if (item is Map) {
      try {
        final track = Track.fromJson(
          Map<String, dynamic>.from(item),
        );
        parsedTracks.add(track);
      } catch (_) {
        // Skip invalid track entries.
      }
    }
  }

  return parsedTracks;
}
