import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

enum SubmissionStatus { pendingReview, inReview, rejected, approved }

class ApkSubmission {
  const ApkSubmission({
    required this.id,
    required this.fileName,
    required this.sizeBytes,
    required this.status,
  });

  final String id;
  final String fileName;
  final int sizeBytes;
  final SubmissionStatus status;

  static SubmissionStatus statusFromString(Object? value) {
    return switch (value) {
      'in_review' => SubmissionStatus.inReview,
      'rejected' => SubmissionStatus.rejected,
      'approved' => SubmissionStatus.approved,
      _ => SubmissionStatus.pendingReview,
    };
  }

  factory ApkSubmission.fromSnapshot(
    QueryDocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    return ApkSubmission(
      id: snapshot.id,
      fileName: data['fileName'] is String ? data['fileName'] as String : 'archivo.apk',
      sizeBytes: data['sizeBytes'] is int ? data['sizeBytes'] as int : 0,
      status: statusFromString(data['status']),
    );
  }
}

class SubmissionService {
  SubmissionService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _storage = storage ?? FirebaseStorage.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final FirebaseStorage _storage;

  static const maxApkBytes = 2 * 1024 * 1024 * 1024;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw FirebaseAuthException(code: 'no-auth-user');
    return user.uid;
  }

  Stream<List<ApkSubmission>> submissions() {
    return _firestore
        .collection('submissions')
        .where('ownerUid', isEqualTo: _uid)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map(ApkSubmission.fromSnapshot).toList(growable: false),
        );
  }

  Future<String> submitApk({
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (!fileName.toLowerCase().endsWith('.apk')) {
      throw const FormatException('Solo se permiten archivos APK.');
    }
    if (bytes.isEmpty) throw const FormatException('El archivo APK está vacío.');
    if (bytes.length > maxApkBytes) {
      throw const FormatException('El APK excede el límite de 2 GB.');
    }

    final uid = _uid;
    final submissionRef = _firestore.collection('submissions').doc();
    final storageRef = _storage
        .ref()
        .child('submissions')
        .child(uid)
        .child(submissionRef.id)
        .child(fileName);

    await storageRef.putData(
      bytes,
      SettableMetadata(
        contentType: 'application/vnd.android.package-archive',
      ),
    );

    await submissionRef.set({
      'ownerUid': uid,
      'fileName': fileName,
      'sizeBytes': bytes.length,
      'storagePath': storageRef.fullPath,
      'status': 'pending_review',
      'createdAt': FieldValue.serverTimestamp(),
      'integrityStatus': 'not_scanned',
      'malwareStatus': 'not_scanned',
      'reviewResult': null,
    });

    return submissionRef.id;
  }
}
