import 'package:cloud_functions/cloud_functions.dart';

class ModerationSubmission {
  const ModerationSubmission({
    required this.id,
    required this.ownerUid,
    required this.fileName,
    required this.status,
    required this.integrityStatus,
    required this.malwareStatus,
  });

  final String id;
  final String ownerUid;
  final String fileName;
  final String status;
  final String integrityStatus;
  final String malwareStatus;

  factory ModerationSubmission.fromMap(Map<Object?, Object?> map) {
    String text(Object? value, String fallback) =>
        value is String ? value : fallback;
    return ModerationSubmission(
      id: text(map['id'], ''),
      ownerUid: text(map['ownerUid'], ''),
      fileName: text(map['fileName'], 'archivo.apk'),
      status: text(map['status'], 'pending_review'),
      integrityStatus: text(map['integrityStatus'], 'not_scanned'),
      malwareStatus: text(map['malwareStatus'], 'not_scanned'),
    );
  }
}

class AdminModerationService {
  AdminModerationService({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  final FirebaseFunctions _functions;

  Future<List<ModerationSubmission>> listSubmissions() async {
    final result = await _functions
        .httpsCallable('listSubmissions')
        .call();
    final raw = result.data;
    if (raw is! List) return const [];
    return raw
        .whereType<Map<Object?, Object?>>()
        .map(ModerationSubmission.fromMap)
        .toList(growable: false);
  }

  Future<void> reviewSubmission({
    required String submissionId,
    required bool approved,
  }) {
    return _functions
        .httpsCallable('reviewSubmission')
        .call({
      'submissionId': submissionId,
      'decision': approved ? 'approved' : 'rejected',
    })
        .then((_) {});
  }
}
