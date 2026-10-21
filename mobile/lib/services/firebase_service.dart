import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// FirebaseService — wraps Firestore and Auth operations for OpenAAMPS.
///
/// Provides complete cloud sync for concerts, live stage telemetry,
/// ticket reservations, cloud playlists, favorites, and listening preferences.
class FirebaseService extends ChangeNotifier {
  static final FirebaseService instance = FirebaseService._internal();
  FirebaseService._internal();

  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  FirebaseAuth? get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  bool _isConnected = false;
  DateTime? _lastSyncTime;
  String _statusMessage = 'Ready';

  bool get isConnected => _isConnected;
  DateTime? get lastSyncTime => _lastSyncTime;
  String get statusMessage => _statusMessage;
  String? get currentUserId => _auth?.currentUser?.uid;

  // Compatibility flags
  bool get isConfigured => true;
  String get projectId {
    try {
      return _firestore?.app.options.projectId ?? 'openaamps';
    } catch (_) {
      return 'openaamps';
    }
  }

  String get apiKey {
    try {
      return _firestore?.app.options.apiKey ?? '';
    } catch (_) {
      return '';
    }
  }

  /// Initialize — wires up auth state listener to track connection status.
  Future<void> initialize() async {
    try {
      final auth = _auth;
      if (auth == null) return;

      // Auto sign-in anonymously if not signed in, guaranteeing an active UID for cloud sync
      if (auth.currentUser == null) {
        try {
          await auth.signInAnonymously();
        } catch (e) {
          debugPrint('[FirebaseService] Anonymous sign-in fallback: $e');
        }
      }

      auth.authStateChanges().listen((user) {
        if (user != null) {
          _isConnected = true;
          _statusMessage = user.isAnonymous
              ? 'Cloud Sync Active (Guest UID: ${user.uid.substring(0, user.uid.length > 6 ? 6 : user.uid.length)})'
              : 'Connected as ${user.email ?? user.uid}';
        } else {
          _isConnected = false;
          _statusMessage = 'Not signed in';
        }
        notifyListeners();
      });
    } catch (e) {
      debugPrint('[FirebaseService] Auth listener init skipped: $e');
    }
  }

  /// Write or merge a document in Firestore.
  Future<bool> syncDocumentToFirestore({
    required String collection,
    required String documentId,
    required Map<String, dynamic> fields,
  }) async {
    final auth = _auth;
    final firestore = _firestore;
    if (auth == null || firestore == null) {
      return false;
    }

    var user = auth.currentUser;
    if (user == null) {
      try {
        final cred = await auth.signInAnonymously();
        user = cred.user;
      } catch (_) {}
    }

    final targetDocId = documentId.isNotEmpty ? documentId : (user?.uid ?? 'guest_user');

    try {
      await firestore
          .collection(collection)
          .doc(targetDocId)
          .set(fields, SetOptions(merge: true));

      _lastSyncTime = DateTime.now();
      _isConnected = true;
      _statusMessage = 'Cloud synced ${_lastSyncTime!.toLocal()}';
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('[FirebaseService] Firestore write error: $e');
      _isConnected = false;
      _statusMessage = 'Sync failed: $e';
      notifyListeners();
      return false;
    }
  }

  // =========================================================================
  // CONCERTS & VIRTUAL STAGE TELEMETRY
  // =========================================================================

  /// Stream all concerts in real time from Firestore.
  Stream<List<Map<String, dynamic>>> streamConcerts() {
    final firestore = _firestore;
    if (firestore == null) {
      return const Stream.empty();
    }

    return firestore
        .collection('concerts')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    }).handleError((e) {
      debugPrint('[FirebaseService] Error streaming concerts: $e');
      return <Map<String, dynamic>>[];
    });
  }

  /// Save or publish a concert event to Firestore.
  Future<bool> saveConcert(Map<String, dynamic> concertData) async {
    final concertId = concertData['id']?.toString() ?? 'concert_${DateTime.now().millisecondsSinceEpoch}';
    final uid = _auth?.currentUser?.uid ?? 'anonymous_artist';

    return syncDocumentToFirestore(
      collection: 'concerts',
      documentId: concertId,
      fields: {
        ...concertData,
        'host_uid': uid,
        'updated_at': FieldValue.serverTimestamp(),
      },
    );
  }

  /// Update live stage telemetry for a concert (lighting, audience, setlist, announcements).
  Future<bool> updateConcertTelemetry(String concertId, Map<String, dynamic> telemetry) async {
    final firestore = _firestore;
    if (firestore == null || concertId.isEmpty) return false;

    try {
      await firestore.collection('concerts').doc(concertId).set(
        {
          ...telemetry,
          'updated_at': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      return true;
    } catch (e) {
      debugPrint('[FirebaseService] Error updating telemetry: $e');
      return false;
    }
  }

  /// Stream live telemetry of a specific concert in real time.
  Stream<Map<String, dynamic>?> streamConcertTelemetry(String concertId) {
    final firestore = _firestore;
    if (firestore == null || concertId.isEmpty) {
      return const Stream.empty();
    }

    return firestore
        .collection('concerts')
        .doc(concertId)
        .snapshots()
        .map((doc) => doc.exists ? doc.data() : null)
        .handleError((e) {
      debugPrint('[FirebaseService] Error streaming telemetry: $e');
      return null;
    });
  }

  // =========================================================================
  // CONCERT TICKET MANAGEMENT
  // =========================================================================

  /// Save a booked concert ticket pass to Firestore.
  Future<bool> saveConcertTicket(Map<String, dynamic> ticketData) async {
    final auth = _auth;
    final uid = auth?.currentUser?.uid ?? 'guest_user';
    final ticketId = ticketData['id']?.toString() ?? 'ticket_${DateTime.now().millisecondsSinceEpoch}';

    final payload = {
      ...ticketData,
      'user_id': uid,
      'booked_at': ticketData['booked_at'] ?? FieldValue.serverTimestamp(),
      'status': ticketData['status'] ?? 'valid',
    };

    // Save under both user collection and global ticket ledger
    await syncDocumentToFirestore(
      collection: 'users/$uid/tickets',
      documentId: ticketId,
      fields: payload,
    );

    return syncDocumentToFirestore(
      collection: 'tickets',
      documentId: ticketId,
      fields: payload,
    );
  }

  /// Stream the current user's booked concert tickets in real time.
  Stream<List<Map<String, dynamic>>> streamUserTickets() {
    final firestore = _firestore;
    final uid = _auth?.currentUser?.uid;
    if (firestore == null || uid == null) {
      return const Stream.empty();
    }

    return firestore
        .collection('users/$uid/tickets')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    }).handleError((e) {
      debugPrint('[FirebaseService] Error streaming user tickets: $e');
      return <Map<String, dynamic>>[];
    });
  }

  /// Validate/admit a ticket (used for venue check-in verification).
  Future<bool> validateConcertTicket(String ticketId) async {
    final firestore = _firestore;
    final uid = _auth?.currentUser?.uid ?? 'guest_user';
    if (firestore == null || ticketId.isEmpty) return false;

    try {
      final update = {
        'status': 'admitted',
        'validated_at': FieldValue.serverTimestamp(),
      };
      await firestore.collection('tickets').doc(ticketId).set(update, SetOptions(merge: true));
      await firestore.collection('users/$uid/tickets').doc(ticketId).set(update, SetOptions(merge: true));
      return true;
    } catch (e) {
      debugPrint('[FirebaseService] Error validating ticket: $e');
      return false;
    }
  }

  // =========================================================================
  // FAN SHOUTOUTS & REAL-TIME CROWD CHEERS
  // =========================================================================

  /// Post a backstage fan shoutout to a live concert in Firestore.
  Future<bool> postConcertShoutout(String concertId, Map<String, dynamic> shoutout) async {
    final firestore = _firestore;
    if (firestore == null || concertId.isEmpty) return false;

    try {
      await firestore
          .collection('concerts')
          .doc(concertId)
          .collection('shoutouts')
          .add({
        ...shoutout,
        'timestamp': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      debugPrint('[FirebaseService] Error posting shoutout: $e');
      return false;
    }
  }

  /// Stream live shoutouts for an arena concert.
  Stream<List<Map<String, dynamic>>> streamConcertShoutouts(String concertId) {
    final firestore = _firestore;
    if (firestore == null || concertId.isEmpty) {
      return const Stream.empty();
    }

    return firestore
        .collection('concerts')
        .doc(concertId)
        .collection('shoutouts')
        .orderBy('timestamp', descending: true)
        .limit(40)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final d = doc.data();
        d['id'] = doc.id;
        return d;
      }).toList();
    }).handleError((e) {
      debugPrint('[FirebaseService] Error streaming shoutouts: $e');
      return <Map<String, dynamic>>[];
    });
  }

  /// Send a real-time cheer/reaction to the live concert stage.
  Future<bool> sendConcertCheer(String concertId, String cheerType) async {
    final firestore = _firestore;
    if (firestore == null || concertId.isEmpty) return false;

    try {
      await firestore
          .collection('concerts')
          .doc(concertId)
          .collection('cheers')
          .add({
        'type': cheerType,
        'timestamp': FieldValue.serverTimestamp(),
      });

      // Increment aggregate cheer counter on concert document
      await firestore.collection('concerts').doc(concertId).update({
        'cheer_count': FieldValue.increment(1),
      });

      return true;
    } catch (_) {
      return false;
    }
  }

  // =========================================================================
  // PLAYLISTS & USER FAVORITES
  // =========================================================================

  /// Sync playlist directly to Firestore.
  Future<bool> syncPlaylistToFirestore(Map<String, dynamic> playlistJson) async {
    final auth = _auth;
    final uid = auth?.currentUser?.uid ?? 'default_user';
    final playlistId = playlistJson['id']?.toString() ?? 'pl_${DateTime.now().millisecondsSinceEpoch}';

    return syncDocumentToFirestore(
      collection: 'users/$uid/playlists',
      documentId: playlistId,
      fields: {
        ...playlistJson,
        'syncedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  /// Sync favorites tracks to Firestore.
  Future<bool> syncFavoritesToFirestore(List<Map<String, dynamic>> tracksJson) async {
    final auth = _auth;
    final uid = auth?.currentUser?.uid ?? 'default_user';

    return syncDocumentToFirestore(
      collection: 'users/$uid/library',
      documentId: 'favorites',
      fields: {
        'totalTracks': tracksJson.length,
        'tracks': tracksJson,
        'lastUpdated': FieldValue.serverTimestamp(),
      },
    );
  }

  /// Sync acoustic listening preferences for the signed-in user.
  Future<bool> syncAcousticPreferences(Map<String, dynamic> prefs) async {
    final auth = _auth;
    final uid = auth?.currentUser?.uid ?? 'default_user';

    return syncDocumentToFirestore(
      collection: 'user_preferences',
      documentId: uid,
      fields: {
        ...prefs,
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );
  }

  /// Read acoustic preferences for the signed-in user.
  Future<Map<String, dynamic>?> loadAcousticPreferences() async {
    final auth = _auth;
    final firestore = _firestore;
    if (auth == null || firestore == null) return null;

    final uid = auth.currentUser?.uid;
    if (uid == null) return null;

    try {
      final doc = await firestore
          .collection('user_preferences')
          .doc(uid)
          .get();
      return doc.exists ? doc.data() : null;
    } catch (e) {
      debugPrint('[FirebaseService] Firestore read error: $e');
      return null;
    }
  }

  /// Save a play event to the user's listening history.
  Future<void> recordPlayEvent({
    required String trackId,
    required String title,
    required String artist,
    double listenedSeconds = 0,
  }) async {
    final auth = _auth;
    final firestore = _firestore;
    if (auth == null || firestore == null) return;

    final uid = auth.currentUser?.uid ?? 'default_user';

    try {
      await firestore
          .collection('listening_history')
          .doc(uid)
          .collection('events')
          .add({
        'trackId': trackId,
        'title': title,
        'artist': artist,
        'listenedSeconds': listenedSeconds,
        'playedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('[FirebaseService] History write error: $e');
    }
  }
}
