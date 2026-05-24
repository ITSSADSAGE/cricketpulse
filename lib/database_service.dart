import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'journal_manager.dart';
import 'match_event_model.dart';

class DatabaseService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Initializes Firestore with offline persistence enabled.
  static Future<void> initialize() async {
    _db.settings = const Settings(
      persistenceEnabled: true,
      cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    );
    print("DatabaseService: Firestore persistence initialized.");
  }

  // Helper to get the current user ID
  static String? get _userId => _auth.currentUser?.uid;

  /// --------------------------------------------------------------------------
  /// 1. USER PROFILE DATA (Favorite Team, Seat Number, etc.)
  /// --------------------------------------------------------------------------
  static Future<void> saveUserProfile(Map<String, dynamic> data) async {
    if (_userId == null) return;
    try {
      await _db.collection('users').doc(_userId).set(data, SetOptions(merge: true));
      print("DatabaseService: Saved user profile to Firestore.");
    } catch (e) {
      print("Error saving profile to Firestore: $e");
    }
  }

  static Future<Map<String, dynamic>?> getUserProfile() async {
    if (_userId == null) return null;
    try {
      final doc = await _db.collection('users').doc(_userId).get();
      return doc.data();
    } catch (e) {
      print("Error fetching profile from Firestore: $e");
      return null;
    }
  }

  /// --------------------------------------------------------------------------
  /// 2. MATCH EVENTS & FAN INTELLIGENCE
  /// --------------------------------------------------------------------------
  static Future<void> logMatchEvent(MatchEventModel event) async {
    if (_userId == null) return;
    try {
      final eventData = event.toJson();
      eventData['syncedBy'] = _userId;
      eventData['timestamp'] ??= FieldValue.serverTimestamp();
      
      // Store globally for live stadium sync, and also under the user's log
      await _db.collection('match_events').doc(event.eventId).set(eventData);
      
      await _db
          .collection('users')
          .doc(_userId)
          .collection('my_match_events')
          .doc(event.eventId)
          .set(eventData);
          
      print("DatabaseService: Logged match event ${event.eventId} to Firestore.");
    } catch (e) {
      print("Error logging match event to Firestore: $e");
    }
  }

  static Stream<QuerySnapshot> streamMatchEvents() {
    return _db
        .collection('match_events')
        .orderBy('timestamp', descending: true)
        .limit(20)
        .snapshots();
  }

  /// --------------------------------------------------------------------------
  /// 3. MATCH DIARY / JOURNAL ENTRIES
  /// --------------------------------------------------------------------------
  static Future<void> syncJournalEntry(JournalEntry entry) async {
    if (_userId == null) return;
    try {
      await _db
          .collection('users')
          .doc(_userId)
          .collection('journals')
          .doc(entry.timestamp)
          .set({
            'content': entry.content,
            'timestamp': entry.timestamp,
            'type': entry.type, // e.g., 'cricket_cheer', 'drs_commentary', 'stadium_memory'
          });
      print("DatabaseService: Synced fan diary entry ${entry.timestamp} to Firestore.");
    } catch (e) {
      print("Error syncing journal to Firestore: $e");
    }
  }

  static Stream<QuerySnapshot> streamJournals() {
    if (_userId == null) return const Stream.empty();
    return _db
        .collection('users')
        .doc(_userId)
        .collection('journals')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }
}
