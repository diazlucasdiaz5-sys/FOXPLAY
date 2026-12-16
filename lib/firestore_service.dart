import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirestoreService {
  FirestoreService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-auth-user');
    return user.uid;
  }

  Future<void> saveProfile({
    required String displayName,
  }) {
    return _firestore.collection('users').doc(_uid).set({
      'displayName': displayName.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> saveFavorite(String gameId) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites')
        .doc(gameId)
        .set({
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFavorite(String gameId) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites')
        .doc(gameId)
        .delete();
  }

  Stream<Set<String>> favoriteIds() {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('favorites')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => doc.id).toSet());
  }

  Future<void> saveStudioDraft(Map<String, Object?> draft) {
    return _firestore
        .collection('users')
        .doc(_uid)
        .collection('studioDrafts')
        .doc('current')
        .set({
      ...draft,
      'status': 'draft',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<Map<String, Object?>?> loadStudioDraft() async {
    final snapshot = await _firestore
        .collection('users')
        .doc(_uid)
        .collection('studioDrafts')
        .doc('current')
        .get();
    return snapshot.data();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> verifiedGames() {
    return _firestore
        .collection('games')
        .where('status', isEqualTo: 'verified')
        .snapshots();
  }
}
